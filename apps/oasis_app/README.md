# oasis_app

Al Marmoom Oasis guest app (Flutter, iOS, Android, web). Staff screens come later in the same app, shown by `user_type`.

- Run: `flutter run --dart-define-from-file=../../env/dev.json` (copy `env/dev.example.json` to `env/dev.json` first)
- Demo with a signed-in guest, balance and live orders: `flutter run -d chrome --dart-define=DEMO_SEED=true`
- Test: `flutter test`
- Code: `lib/app` (app, router, shell), `lib/core` (providers and shared widgets), `lib/features/<feature>/presentation` (screens)

See `docs/architecture.md`.
