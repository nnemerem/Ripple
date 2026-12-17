# Sparrow — Setup Guide

Sparrow (formerly Ripple) is an Instagram-inspired Flutter app based on the BookNest codebase/template. Its features and current limitations are tracked in [`docs/INSTAGRAM_PARITY.md`](docs/INSTAGRAM_PARITY.md); do not assume every visible screen is backed by a deployed or verified feature.

## Requirements

- Flutter SDK 3.24.4 or later (the Android build workflow uses 3.24.4; `pubspec.yaml` currently requires Flutter 3.22+).
- A Supabase project for backend-backed app flows.
- Android Studio/Xcode as applicable to your target platform.

## Run locally

Install dependencies:

```bash
flutter pub get
```

Start the app and provide Supabase credentials interactively (the script does not write credentials to source):

```bash
./scripts/local_dev.sh
```

Or pass them directly:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-public-anon-key
```

The client must only receive the public anon/publishable key. Never embed a Supabase service-role key in the app. For non-interactive use, environment variables `SUPABASE_URL` and `SUPABASE_ANON_KEY` can be set before running `scripts/local_dev.sh`.

## Supabase setup

Before enabling backend-backed journeys:

1. Review the migrations in `supabase/migrations/` and apply them to the intended project in order (using the Supabase CLI or dashboard SQL editor).
2. Verify row-level security policies, grants, indexes, storage bucket visibility/limits/policies, and Realtime publication settings.
3. Configure authentication providers required by the flows you intend to test.
4. Exercise both authorized and unauthorized access paths. A migration existing in Git does not mean it has been deployed or is secure.

The app uses `SUPABASE_URL` and `SUPABASE_ANON_KEY` compile-time defines in `lib/config/constants.dart`. If missing, Sparrow shows a configuration error rather than silently starting with invalid credentials.

## Build and test

```bash
flutter analyze
flutter test
python3 tools/dart_static_audit.py
```

Android debug build:

```bash
flutter build apk --debug \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-public-anon-key
```

For store releases, review the release workflows and signing configuration first. Do not create release tags or publish artifacts as part of routine development.

## CI

`.github/workflows/build-android.yml` runs on pushes to `main` and `arena/*`, pull requests to `main`, and manual dispatch. It uses GitHub Actions secrets `SUPABASE_URL` and `SUPABASE_ANON_KEY` for the release build and uploads a `sparrow-release-apk` artifact. The anon key is public by design, but should still be supplied using the configured secret rather than committed into source. Verify the workflow result before relying on its APK.

## Product verification

Use `docs/INSTAGRAM_PARITY.md` for acceptance criteria. Critical work remains around deployed-schema/RLS verification, end-to-end account and privacy journeys, media editing/upload robustness, push delivery, and device/platform QA. UI and source-level tests alone do not establish production readiness or Instagram parity.
