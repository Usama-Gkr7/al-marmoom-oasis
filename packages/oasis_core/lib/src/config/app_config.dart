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
  });

  /// Reads the values passed with `--dart-define-from-file`.
  factory AppConfig.fromEnvironment() {
    const env = String.fromEnvironment('APP_ENV', defaultValue: 'local');
    return AppConfig(
      environment: AppEnvironment.values.firstWhere((e) => e.name == env, orElse: () => AppEnvironment.local),
      useStaticData: const bool.fromEnvironment('USE_STATIC_DATA', defaultValue: true),
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    );
  }

  final AppEnvironment environment;

  /// True while the app runs on fixtures instead of the backend.
  final bool useStaticData;
  final String supabaseUrl;

  /// The project's publishable key: safe in the app, access is limited by Row Level Security.
  final String supabasePublishableKey;
}
