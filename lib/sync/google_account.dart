import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../app/l10n.dart';
import '../app/session.dart';
import '../core/crypto/blob_cipher.dart';
import '../core/crypto/subkeys.dart';
import '../core/net/http_client.dart';
import '../data/repository/notes_repository.dart';
import '../ui/home/home_state.dart';
import 'google_config.dart';
import 'google_mobile_auth.dart';
import 'sync_store.dart';
import 'transport_client.dart';

/// Google hesabı bağlantısı.
///
/// Giriş, tarayıcıda Google'ın kendi sayfasında yapılır; uygulama parolanı
/// hiç görmez. Google'ın verdiği oturum bilgisi (yenileme anahtarı) veri
/// anahtarından türetilen bir anahtarla şifrelenip cihazda saklanır.
class GoogleAccount extends ChangeNotifier {
  static const _kCredentials = 'google_credentials';
  static const _kEmail = 'google_email';
  static const _kMobile = 'google_mobile';

  final NotesRepository _repo;
  final Future<Uint8List> Function(String purpose) _subkey;
  final AppLocalizations Function() _l10n;
  final _base = TransportClient();

  GoogleAccount({
    required NotesRepository repo,
    required Future<Uint8List> Function(String purpose) subkey,
    AppLocalizations Function()? l10n,
  })  : _repo = repo,
        _subkey = subkey,
        _l10n = l10n ?? (() => lookupAppLocalizations(fallbackLocale));

  bool loaded = false;
  bool busy = false;
  String? email;
  String? error;
  String? testResult;

  /// Giriş sürerken: tarayıcı açılmazsa kullanıcı bu adresi kopyalayabilir.
  String? pendingAuthUrl;

  /// Drive istekleri için istemci: masaüstünde [_desktop], telefonda
  /// Google Play Hizmetleri'nden anahtar alan [MobileAuthClient].
  http.Client? _client;
  AutoRefreshingAuthClient? _desktop;
  StreamSubscription<AccessCredentials>? _updates;
  bool _disposed = false;

  bool get connected => _client != null;

  /// Senkronizasyon motoru bu istemciyle Drive'a erişir.
  http.Client? get client => _client;

  ClientId get _clientId => ClientId(googleClientId, googleClientSecret);

  Future<void> start() async {
    try {
      email = await _repo.getMeta(_kEmail);
      if (isMobilePlatform) {
        if (await _repo.getMeta(_kMobile) == 'true' &&
            await GoogleMobileAuth.isAuthorized()) {
          _client = MobileAuthClient();
        }
      } else {
        final creds = await _loadCredentials();
        if (creds != null) {
          _attach(autoRefreshingClient(_clientId, creds, _base));
        }
      }
    } catch (e) {
      error = _l10n().googleSessionLoadFailed('$e');
    }
    loaded = true;
    _notify();
  }

  void _attach(AutoRefreshingAuthClient client) {
    _updates?.cancel();
    _client?.close();
    _desktop = client;
    _client = client;
    // Erişim anahtarı yenilendikçe yeni hali saklanır.
    _updates = client.credentialUpdates.listen(_saveCredentials);
  }

  // ----------------------------------------------------------- Bağlanma

  Future<void> connect() async {
    if (!googleConfigured) {
      error = _l10n().joinGoogleNotConfigured;
      _notify();
      return;
    }
    busy = true;
    error = null;
    testResult = null;
    _notify();

    try {
      if (isMobilePlatform) {
        await GoogleMobileAuth.authorize();
        _client?.close();
        _client = MobileAuthClient();
        await _repo.setMeta(_kMobile, 'true');
        await _loadEmail();
      } else {
        final client = await googleConsent((url) {
          pendingAuthUrl = url;
          _notify();
        });
        await _saveCredentials(client.credentials);
        _attach(client);
        await _loadEmail();
      }
    } on TimeoutException {
      error = _l10n().joinSignInTimeout;
    } catch (e) {
      error = _l10n().joinConnectFailed(_describe(e));
    } finally {
      pendingAuthUrl = null;
      busy = false;
      _notify();
    }
  }

  /// Bağlantıyı kaldırır: Google'daki izni geri alır ve oturumu siler.
  Future<void> disconnect() async {
    busy = true;
    _notify();
    try {
      if (isMobilePlatform) await GoogleMobileAuth.disconnect();
      final token = _desktop?.credentials.refreshToken ??
          _desktop?.credentials.accessToken.data;
      if (token != null) {
        await httpSend(
          'POST',
          Uri.parse('https://oauth2.googleapis.com/revoke'),
          headers: {'content-type': 'application/x-www-form-urlencoded'},
          body: utf8.encode('token=${Uri.encodeQueryComponent(token)}'),
        );
      }
    } catch (_) {
      // İnternet yoksa da yerel oturum silinir.
    }
    await _updates?.cancel();
    _client?.close();
    _client = null;
    _desktop = null;
    email = null;
    testResult = null;
    await _repo.setMeta(_kMobile, null);
    await _repo.setMeta(_kCredentials, null);
    await _repo.setMeta(_kEmail, null);
    busy = false;
    _notify();
  }

  Future<void> _loadEmail() async {
    try {
      final about = await drive.DriveApi(_client!)
          .about
          .get($fields: 'user(emailAddress)');
      email = about.user?.emailAddress;
      await _repo.setMeta(_kEmail, email);
    } catch (_) {
      // E-posta yalnızca gösterim için; alınamazsa bağlantı yine geçerli.
    }
  }

  // --------------------------------------------------------------- Test

  /// Uygulama klasörüne küçük bir dosya yazar, geri okur ve siler.
  Future<void> test() async {
    final c = _client;
    if (c == null || busy) return;
    busy = true;
    error = null;
    testResult = null;
    _notify();

    try {
      final api = drive.DriveApi(c);
      final sw = Stopwatch()..start();
      final content =
          utf8.encode('Müsvedde bağlantı testi ${DateTime.now().toIso8601String()}');

      final created = await api.files.create(
        drive.File()
          ..name = 'baglanti-testi.txt'
          ..parents = ['appDataFolder'],
        uploadMedia: drive.Media(Stream.value(content), content.length),
      );
      final media = await api.files.get(
        created.id!,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;
      final back = await media.stream.expand((chunk) => chunk).toList();
      await api.files.delete(created.id!);
      final list = await api.files.list(
          spaces: 'appDataFolder', $fields: 'files(id)', pageSize: 100);

      if (!listEquals(back, content)) {
        throw StateError('Okunan içerik yazılanla aynı değil.');
      }
      if (email == null) await _loadEmail();
      testResult = _l10n()
          .googleTestOk(sw.elapsedMilliseconds, list.files?.length ?? 0);
    } catch (e) {
      error = _l10n().googleTestFailed(_describe(e));
    } finally {
      busy = false;
      _notify();
    }
  }

  // ------------------------------------------------------------ Saklama

  Future<void> _saveCredentials(AccessCredentials c) =>
      saveGoogleCredentials(_repo, _subkey, c);

  Future<AccessCredentials?> _loadCredentials() async {
    final stored = await _repo.getMeta(_kCredentials);
    if (stored == null) return null;
    final key = SecretKey(await _subkey(KeyPurpose.sync));
    final clear = await BlobCipher().decrypt(key, base64Decode(stored), aad: _credentialsAad);
    return AccessCredentials.fromJson(
        jsonDecode(utf8.decode(clear)) as Map<String, dynamic>);
  }

  String _describe(Object e) => describeGoogleError(e, _l10n());

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _updates?.cancel();
    _client?.close();
    super.dispose();
  }
}

// ------------------------------------------------ Kasa açılmadan önce de

final _credentialsAad = utf8.encode('musvedde/google-credentials/v1');

/// Tarayıcıda Google girişini başlatır. [onUrl], tarayıcı açılmazsa
/// kullanıcıya gösterilecek giriş adresiyle çağrılır.
Future<AutoRefreshingAuthClient> googleConsent(void Function(String url) onUrl) {
  return clientViaUserConsent(
    ClientId(googleClientId, googleClientSecret),
    googleScopes,
    (url) {
      onUrl(url);
      openInBrowser(url);
    },
    baseClient: TransportClient(),
    customPostAuthPage: _successPage,
  ).timeout(const Duration(minutes: 5));
}

void openInBrowser(String url) {
  if (Platform.isWindows) {
    Process.start('rundll32', ['url.dll,FileProtocolHandler', url]);
  } else if (Platform.isLinux) {
    Process.start('xdg-open', [url]);
  } else {
    // Android: varsayılan tarayıcıda (uygulama içinde değil) açılır; Google
    // giriş sayfaları gömülü tarayıcıları kabul etmez.
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}

/// Google oturum bilgisini veri anahtarından türetilen anahtarla şifreleyip saklar.
Future<void> saveGoogleCredentials(
  NotesRepository repo,
  Future<Uint8List> Function(String purpose) subkey,
  AccessCredentials c,
) async {
  final key = SecretKey(await subkey(KeyPurpose.sync));
  final blob = await BlobCipher()
      .encrypt(key, utf8.encode(jsonEncode(c.toJson())), aad: _credentialsAad);
  await repo.setMeta(GoogleAccount._kCredentials, base64Encode(blob));
}

/// Telefonda Google oturumunu Play Hizmetleri tutar; yalnızca bağlı olduğu
/// ve e-posta adresi kaydedilir.
Future<void> markMobileGoogleConnected(NotesRepository repo, String? email) async {
  await repo.setMeta(GoogleAccount._kMobile, 'true');
  await repo.setMeta(GoogleAccount._kEmail, email);
}

/// Bağlı Google hesabının e-posta adresi (yalnızca gösterim için).
Future<String?> fetchGoogleEmail(http.Client client) async {
  try {
    final about = await drive.DriveApi(client).about.get($fields: 'user(emailAddress)');
    return about.user?.emailAddress;
  } catch (_) {
    return null;
  }
}

/// Drive'daki anahtar dosyası; senkronizasyon hiç kurulmamışsa null.
Future<Uint8List?> fetchRemoteKeyring(http.Client client) async {
  final store = DriveSyncStore(drive.DriveApi(client));
  final file = (await store.list('keyring.json'))
      .where((f) => f.name == 'keyring.json')
      .firstOrNull;
  return file == null ? null : store.read(file.id);
}

/// Google ve ağ hatalarını anlaşılır bir dile çevirir. [l10n] verilmezse
/// Türkçe.
String describeGoogleError(Object e, [AppLocalizations? l10n]) {
  final l = l10n ?? lookupAppLocalizations(fallbackLocale);
  if (e is GoogleSignInException) {
    // Android, yapılandırma hatalarında da (paket adı, SHA-1, web istemci
    // kimliği) "canceled" dönebiliyor; asıl sebep açıklamada yazar.
    final detail = e.description == null ? '' : l.googleDetail(e.description!);
    if (e.code == GoogleSignInExceptionCode.canceled) {
      return l.googleSignInCanceled(detail);
    }
    return l.googleSignInFailed(e.code.name, detail);
  }
  if (e is drive.DetailedApiRequestError) {
    return l.googleApiError('${e.status}', e.message ?? '');
  }
  if (e is AccessDeniedException) return l.googleAccessDenied(e.message);
  if (e is UserConsentException) return l.googleConsentIncomplete(e.message);
  if (e is ServerRequestFailedException) {
    return l.googleRefreshFailed(e.message);
  }
  return describeNetworkError(e, l);
}

/// Girişten sonra tarayıcıda görünen sayfa. Uygulamanın dili buraya
/// ulaşmadığı için iki dillidir.
const _successPage = '''<!doctype html>
<html><head><meta charset="utf-8"><title>Müsvedde</title></head>
<body style="font-family:Segoe UI,sans-serif;padding:48px;color:#1D2733">
<h2>Müsvedde Google hesabına bağlandı</h2>
<p>Bu pencereyi kapatıp uygulamaya dönebilirsin.</p>
<hr style="border:none;border-top:1px solid #ccd;margin:28px 0">
<h2>Müsvedde is connected to your Google account</h2>
<p>You can close this window and return to the app.</p>
</body></html>''';

/// Kasa açık olduğu sürece geçerli Google bağlantısı.
final googleAccountProvider = Provider.autoDispose<GoogleAccount>((ref) {
  final repo = ref.watch(repositoryProvider);
  final vault = ref.read(vaultProvider);
  final account = GoogleAccount(
      repo: repo,
      subkey: vault.subkey,
      l10n: () => ref.read(appL10nProvider));
  account.start();
  ref.onDispose(account.dispose);
  return account;
});
