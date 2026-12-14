import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis_auth/googleapis_auth.dart';

import '../data/repository/notes_repository.dart';
import '../sync/google_account.dart';
import 'app_settings.dart';
import 'quick_unlock.dart';
import 'vault.dart';

final vaultProvider = Provider<Vault>((ref) => Vault());

final quickUnlockProvider = Provider<QuickUnlock>((ref) => QuickUnlock());

/// Uygulamanın hangi ekranda olacağını belirleyen oturum durumu.
sealed class SessionState {
  const SessionState();
}

class SessionLoading extends SessionState {
  const SessionLoading();
}

/// Kasa hiç kurulmamış: ilk açılış.
class SessionNeedsSetup extends SessionState {
  const SessionNeedsSetup();
}

class SessionLocked extends SessionState {
  const SessionLocked();
}

class SessionUnlocked extends SessionState {
  final NotesRepository repository;
  const SessionUnlocked(this.repository);
}

final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

class SessionNotifier extends Notifier<SessionState> {
  Vault get _vault => ref.read(vaultProvider);
  QuickUnlock get _quick => ref.read(quickUnlockProvider);

  @override
  SessionState build() {
    _init();
    return const SessionLoading();
  }

  /// Kilitsiz modda kasa doğrudan açılır; PIN modunda, ayda bir parola
  /// gününde ya da cihaz anahtarı yoksa kilit ekranı gelir.
  Future<void> _init() async {
    if (!await _vault.isInitialized()) {
      state = const SessionNeedsSetup();
      return;
    }
    if (await unlockWithDevice()) return;
    state = const SessionLocked();
  }

  /// Kilitsiz açılış. Açılamazsa (PIN modu, parola günü, cihaz anahtarı yok
  /// ya da bozuk) false döner; o zaman kilit ekranı kullanılır.
  Future<bool> unlockWithDevice() async {
    try {
      final st = await _quick.state();
      if (st == null ||
          !st.hasDevice ||
          st.hasPin ||
          st.passwordDue(DateTime.now())) {
        return false;
      }
      final key = await _quick.unlockWithDevice();
      await _vault.unlockWithDataKey(key);
      state = SessionUnlocked(_vault.repository);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Kasayı kurar ve kurtarma anahtarını döner. Oturum hemen açılmaz;
  /// kullanıcı anahtarı kaydettiğini onayladıktan sonra [finishSetup] çağrılır.
  Future<String> createVault(String password) => _vault.create(password);

  Future<void> finishSetup() async {
    await _rememberDevice();
    state = SessionUnlocked(_vault.repository);
  }

  /// Başka bir cihazdaki kasaya katılır. Google oturumu da saklanır; ana
  /// ekran açılınca ilk eşitleme bütün notları getirir.
  ///
  /// Masaüstünde Google oturum bilgisi [googleCredentials] şifreli saklanır;
  /// telefonda oturumu Google Play Hizmetleri tuttuğu için yalnızca bağlı
  /// hesabın e-postası ([mobileEmail]) kaydedilir.
  Future<void> joinVault(
    Uint8List keyring,
    String password, {
    AccessCredentials? googleCredentials,
    bool mobileConnected = false,
    String? mobileEmail,
  }) async {
    await _vault.join(keyring, password);
    if (googleCredentials != null) {
      await saveGoogleCredentials(
          _vault.repository, _vault.subkey, googleCredentials);
    }
    if (mobileConnected) {
      await markMobileGoogleConnected(_vault.repository, mobileEmail);
    }
    await _rememberDevice();
    state = SessionUnlocked(_vault.repository);
  }

  Future<void> unlock(String password) async {
    await _vault.unlock(password);
    try {
      await _quick.notePasswordUsed();
    } catch (_) {}
    await _rememberDevice();
    state = SessionUnlocked(_vault.repository);
  }

  /// Yanlış PIN'de [WrongPinException], kurulum yoksa ya da bozuksa
  /// [QuickUnlockUnavailable] fırlatır.
  Future<void> unlockWithPin(String pin) async {
    final key = await _quick.unlockWithPin(pin);
    await _vault.unlockWithDataKey(key);
    await _rememberDevice();
    state = SessionUnlocked(_vault.repository);
  }

  /// İşletim sisteminin parmak izi doğrulaması önceden yapılmış olmalı.
  Future<void> unlockWithBiometric() async {
    final key = await _quick.unlockWithBiometric();
    await _vault.unlockWithDataKey(key);
    await _rememberDevice();
    state = SessionUnlocked(_vault.repository);
  }

  Future<void> resetPassword(String recoveryKey, String newPassword) async {
    await _vault.resetPasswordWithRecoveryKey(recoveryKey, newPassword);
    try {
      await _quick.notePasswordUsed();
    } catch (_) {}
    await _rememberDevice();
    state = SessionUnlocked(_vault.repository);
  }

  /// Kilit türünü uygular (Kilit ve güvenlik penceresi). PIN moduna geçiş
  /// için PIN, [QuickUnlock.enable] ile ayrıca kurulur; burada yalnızca
  /// kilitsiz moda geçişte cihaz anahtarı yazılır.
  Future<void> setLockMode(LockMode mode) async {
    if (mode == LockMode.none) {
      await _quick.enableDevice(_vault.dataKeyCopy());
    }
    ref.read(lockModeProvider.notifier).set(mode);
  }

  /// Kasa açıldıktan sonra: kilitsiz moddaysa ve cihaz anahtarı yoksa yazar.
  ///
  /// Bu sürümden önceki kurulumlarda kilit türü kayıtlı değildir: PIN
  /// kuruluysa PIN modu, değilse kilitsiz mod seçilir. PIN modunda PIN
  /// silinmişse (5 yanlış deneme) kendiliğinden kilitsize geçilmez; kullanıcı
  /// Kilit ve güvenlik penceresinden PIN'i yeniden belirler.
  Future<void> _rememberDevice() async {
    try {
      final st = await _quick.state();
      var mode = ref.read(lockModeProvider);
      if (mode == null) {
        mode = st?.hasPin == true ? LockMode.pin : LockMode.none;
        ref.read(lockModeProvider.notifier).set(mode);
      }
      if (mode == LockMode.none && st?.hasDevice != true) {
        await _quick.enableDevice(_vault.dataKeyCopy());
      }
    } catch (_) {
      // Güvenli depoya yazılamazsa uygulama yine açılır; bir sonraki
      // açılışta parola sorulur.
    }
  }

  /// Önce ekran kilit ekranına geçer, ardından veritabanı kapanır.
  /// Böylece açık ekranlar kapalı veritabanından okumaya çalışmaz.
  Future<void> lock() async {
    state = const SessionLocked();
    await Future<void>.delayed(Duration.zero);
    await _vault.lock();
  }
}
