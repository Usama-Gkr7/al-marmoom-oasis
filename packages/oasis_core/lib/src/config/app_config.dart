/// Backend the app talks to: Supabase on the Mac (`local`) or the hosted project (`live`).
enum AppEnvironment { local, live }

/// Typed app configuration, read once from `--dart-define-from-file=env/<env>.json`.
///
/// The rest of the code asks [AppConfig] and never reads the environment directly.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.useStaticData,
    this.supabaseUrl = '',
    this.supabasePublishableKey = '',
    this.firebase = const FirebaseConfig(),
    this.sentryDsn = '',
    this.webUrl = defaultWebUrl,
  });

  /// The public website, used for the terms and privacy pages until a custom domain is set.
  static const defaultWebUrl = 'https://al-marmoom-oasis.vercel.app';

  /// Reads the values passed with `--dart-define-from-file`.
  factory AppConfig.fromEnvironment() {
    const env = String.fromEnvironment('APP_ENV', defaultValue: 'local');
    return AppConfig(
      environment: AppEnvironment.values.firstWhere((e) => e.name == env, orElse: () => AppEnvironment.local),
      useStaticData: const bool.fromEnvironment('USE_STATIC_DATA', defaultValue: true),
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
      firebase: const FirebaseConfig(
        projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
        senderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
        webApiKey: String.fromEnvironment('FIREBASE_WEB_API_KEY'),
        webAppId: String.fromEnvironment('FIREBASE_WEB_APP_ID'),
        webPushKey: String.fromEnvironment('FIREBASE_WEB_PUSH_KEY'),
        androidApiKey: String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
        androidAppId: String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
      ),
      sentryDsn: const String.fromEnvironment('SENTRY_DSN'),
      webUrl: const String.fromEnvironment('WEB_URL', defaultValue: defaultWebUrl),
    );
  }

  final AppEnvironment environment;

  /// True while the app runs on fixtures instead of the backend.
  final bool useStaticData;
  final String supabaseUrl;

  /// The project's publishable key: safe in the app, access is limited by Row Level Security.
  final String supabasePublishableKey;

  /// Push notifications; empty in the static demo.
  final FirebaseConfig firebase;

  /// Where crash and error reports go (Sentry). Empty means reporting is off: nothing is sent.
  /// A DSN is safe in the app: it can only send reports, not read them.
  final String sentryDsn;

  /// The website that serves `/terms.html` and `/privacy.html` (no trailing slash).
  final String webUrl;
}

/// The Firebase project used for push. These are public identifiers, not secrets: the private
/// service account that sends push lives only in Supabase secrets.
class FirebaseConfig {
  const FirebaseConfig({
    this.projectId = '',
    this.senderId = '',
    this.webApiKey = '',
    this.webAppId = '',
    this.webPushKey = '',
    this.androidApiKey = '',
    this.androidAppId = '',
  });

  final String projectId;
  final String senderId;
  final String webApiKey;
  final String webAppId;

  /// The public key of the Web Push certificate (VAPID).
  final String webPushKey;
  final String androidApiKey;
  final String androidAppId;

  /// Whether push can be set up for the web build.
  bool get web => projectId.isNotEmpty && webApiKey.isNotEmpty && webAppId.isNotEmpty && webPushKey.isNotEmpty;

  /// Whether push can be set up for the Android build.
  bool get android => projectId.isNotEmpty && androidApiKey.isNotEmpty && androidAppId.isNotEmpty;
}
