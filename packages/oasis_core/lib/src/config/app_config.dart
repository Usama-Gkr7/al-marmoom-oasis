/// Environment the app runs in.
enum AppEnvironment { dev, staging, prod }

/// Typed app configuration, read once from `--dart-define-from-file=env/<env>.json`.
///
/// The rest of the code asks [AppConfig] and never reads the environment directly.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.useStaticData,
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
  });

  /// Reads the values passed with `--dart-define-from-file`.
  factory AppConfig.fromEnvironment() {
    const env = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    return AppConfig(
      environment: AppEnvironment.values.firstWhere((e) => e.name == env, orElse: () => AppEnvironment.dev),
      useStaticData: const bool.fromEnvironment('USE_STATIC_DATA', defaultValue: true),
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    );
  }

  final AppEnvironment environment;

  /// True while the app runs on fixtures instead of the backend.
  final bool useStaticData;
  final String supabaseUrl;
  final String supabaseAnonKey;
}
