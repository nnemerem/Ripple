# Sparrow Supabase + Android test build

## What this automates

`.github/workflows/build-android.yml` can run the reusable
`.github/workflows/supabase-deploy.yml` workflow and then produce a downloadable
Android APK. It uses only GitHub Actions secrets; it does **not** use the old
BookNest endpoints, keys, project references, signing files, or branch names
that remain in historical parts of this template repository.

The workflow pins Supabase CLI **3.7.0**, Flutter **3.50.3**, and Java **17**.
The checked-in `pubspec.lock` is stale relative to `pubspec.yaml`, so the build
runs `flutter pub get` and resolves compatible dependencies on the runner. For
reproducible future releases, regenerate and review that lockfile with the same
Flutter SDK and commit the result.

## Actions secrets

Confirm that every value belongs to the **same existing Sparrow project**:

| Secret | Use in these workflows |
| --- | --- |
| `SUPABASE_ACCESS_TOKEN` | Management API/CLI authentication in the migration job only. The CLI can initialize a temporary database login role; a separate database password is not normally required. |
| `SUPABASE_ID` | Explicit `--remote="$SUPABASE_ID"` project target in the migration job only. Expected format: 20 lowercase letters. |
| `SUPABASE_URL` | Project matching, read-only health checks, and the Flutter `--dart-define`. |
| `SUPABASE_ANON_KEY` | Public anon JWT or `sb_publishable_…` key for read-only smoke checks and the Flutter `--dart-define`. Privileged JWT roles and `sb_secret_…` keys are rejected. |
| `SUPABASE_SECRET_KEY` | **Intentionally unused.** It is never sent to the Flutter build and is never embedded in the APK. |

The access token you described as full-access and non-expiring must be treated as
a long-lived, highly privileged credential. Supabase legacy full-access tokens
can have account-wide scope, not just access to Sparrow. A future token scoped to
this project and only the required database/project permissions reduces that
risk. No secret values are printed by the workflow validation steps.

## Run once to review, then build

1. Back up the configured Supabase project and confirm that its URL, project
   reference, and public key are the Sparrow values listed above. Review the
   pending SQL in `supabase/migrations/`.
2. On GitHub open **Actions → Build Android → Run workflow**.
3. Select the branch containing these workflow files. Leave
   **`apply_migrations` off (`false`)** for the first run.
4. Select **Run workflow**. This performs a migration-history read and
   `supabase db push --dry-run`; it does not apply schema migrations. It then
   checks Storage bucket status, Auth/Data API connectivity, analyzes and tests
   the Flutter source, and builds the APK if all required checks pass.
5. Read the dry-run and any warning in the run logs/summary. If history drift or
   a connection/permission error appears, stop and reconcile it rather than
   repeatedly applying migrations.

For a brand-new project whose schema is absent, the Data API smoke check can fail
after the dry run because the tables do not exist yet. That is expected; review
the listed migrations and use the apply run below.

## Apply migrations and build

Only after reviewing the dry run and confirming that the configured project is
the intended Sparrow target:

1. Open **Actions → Build Android → Run workflow** again.
2. Enable **`apply_migrations` (`true`)** and run it.
3. The workflow still performs the dry run first, then runs
   `supabase db push --skip-vault --remote="$SUPABASE_ID" --yes`, reads migration
   history again, and performs the public Auth/Data API checks before building.

Automatic pushes and pull requests **never** apply migrations. Pushes to `main`
and `arena/*`, plus same-repository pull requests, can still produce an APK after
public-configuration and connection checks. Fork pull requests run source checks
with placeholder public configuration but cannot access repository secrets and
do not produce an APK. The separate **Actions → Supabase Migrations** workflow
offers the same dry-run/apply choice without an APK build.

Even a dry run connects to the selected project and can initialize the CLI's
temporary database login role. “Dry run” means no schema migrations are applied;
it is not an offline or completely side-effect-free operation.

### Migration safety limits

- Applying is forward-only and can change data as well as schema. Current
  migrations include saved-row deduplication/splitting, RLS changes, profile
  field migration, pin/count changes, and recommendation functions. They are not
  a one-click rollback.
- The workflow deliberately does **not** use `--include-all`, seeds, custom
  roles, vault updates, Edge Function deployment, or raw query execution as a
  replacement for Supabase migration-history tracking.
- If local files and `supabase_migrations.schema_migrations` disagree, the run
  fails for review. Do not blindly use `migration repair`, delete history rows,
  or replay old SQL to make the error disappear.
- The CLI target is explicit; there is no dependency on the old `booknest`
  `project_id` or a saved `supabase link` selection.
- Auth provider settings, email confirmation, redirect URLs, and other dashboard
  configuration are not reset by `db push`. Test registration/sign-in may still
  require those project settings to be configured separately.

## Storage and privacy are not silently “fixed”

The original schema leaves `avatars`, `posts`, `reels`, and `stories` bucket
creation as manual work. The migration job makes a **read-only** bucket-status
query and reports missing or non-public buckets. It does not create buckets or
change their visibility.

The current Flutter client constructs public media URLs. Public buckets bypass
RLS for downloads, so making every bucket public would also expose private or
close-friends media to anyone who obtains its URL. That requires a signed-url
and audience-policy redesign; it is not solved by this build workflow. Media
upload/playback and privacy therefore remain explicit device-test items.

## Download and install the APK

When the **Build Android** run is green:

1. Open the run and download the **`sparrow-test-apk`** artifact.
2. Extract the ZIP. Install **`sparrow-test.apk`** on an Android test device and
   allow installation from that source when Android asks.
3. Optionally compare the APK with the included **`SHA256SUMS`** file.
4. Test sign-in/guest behavior, navigation/back stacks, feed boundaries, Reels
   playback, reporting, and media behavior on the device.

This is a **debug-signed test APK**, not a Play Store release. A different
signature on an already installed app can prevent an in-place update; use a
separate test installation and preserve any data you need before uninstalling.
The artifact is retained for 30 days. Failure diagnostics are retained for 14
days when available.

## Retired BookNest automation

The legacy Android probes/releases, library import/CDN jobs, desktop auto-release,
indiscriminate Actions-storage cleanup, and BookNest Edge Function deploy
templates were removed from the active workflow set. They targeted another project and could commit/push diagnostics or
mutate remote data. `supabase/config.toml` now names `sparrow`, and the current
Flutter app has no call sites for the legacy `booknest-api` Edge Function.

These workflows are source-reviewed configuration, not evidence that a hosted
run, production migration, APK build, or device test has already succeeded.
