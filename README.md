# RoadWorth Car Management App Monorepo

RoadWorth Car Management App is a cross-platform Flutter workspace for managing vehicles,
fuel logs, odometer readings, maintenance history, profiles, and
authentication.

The repository is organized as a collection of independent Dart and Flutter
packages linked by local path dependencies. It does not use a pub workspace or
a monorepo build runner, so install dependencies and run checks separately in
each package you are working on.

## Screenshots

### Light mode

| Vehicle overview | Maintenance history |
| --- | --- |
| ![Vehicle overview](./car_management_app/test/goldens/app_sections/vehicle_overview.png) | ![Maintenance history](./car_management_app/test/goldens/app_sections/maintenance_history.png) |

### Dark mode

| Vehicle overview | Maintenance history |
| --- | --- |
| ![Vehicle overview in dark mode](./car_management_app/test/goldens/app_sections/dark/vehicle_overview.png) | ![Maintenance history in dark mode](./car_management_app/test/goldens/app_sections/dark/maintenance_history.png) |

## Repository Structure

```text
car-management/
├── car_management_app/             # Main cross-platform Flutter application
├── car_management_authentication/  # Authentication contracts
├── car_management_data/            # Shared DTO and model definitions
├── car_management_repository/      # Repository contracts and in-memory implementations
├── car_management_supabase/        # Supabase authentication and repository adapters
└── README.md
```

### Packages

| Package | Role |
| --- | --- |
| [`car_management_app`](./car_management_app/) | Flutter UI, Riverpod providers, routing, localization, services, tests, and platform runners. |
| [`car_management_authentication`](./car_management_authentication/) | Backend-neutral authentication interface for login, registration, password reset, and session checks. |
| [`car_management_data`](./car_management_data/) | Shared serializable DTOs for vehicles and log data. |
| [`car_management_repository`](./car_management_repository/) | Repository interfaces plus in-memory implementations for local development and tests. |
| [`car_management_supabase`](./car_management_supabase/) | Supabase authentication and repository implementations, migrations, and import templates. |

## Package Diagram

```mermaid
flowchart TD
    App[car_management_app<br/>Flutter application]
    Auth[car_management_authentication<br/>Authentication contract]
    Data[car_management_data<br/>Shared DTOs]
    Repository[car_management_repository<br/>Repository contracts and in-memory implementations]
    Supabase[car_management_supabase<br/>Supabase adapters and database assets]

    App --> Auth
    App --> Data
    App --> Repository
    App --> Supabase
    Repository --> Data
    Supabase --> Auth
    Supabase --> Repository
```

## Architecture

The packages follow a dependency-injection style that separates the application
from backend-specific code:

```text
Flutter app
    ↓
Riverpod providers and app services
    ↓
Repository and authentication interfaces
    ↓
Supabase adapters (active) or in-memory/Future implementations
```

- `car_management_app` owns screens and presentation state.
- `car_management_data` defines the shared data shapes.
- `car_management_repository` defines repository operations and exports the
  data package.
- `car_management_authentication` defines authentication operations.
- `car_management_supabase` implements both repository and authentication
  contracts using Supabase.
- Local package dependencies are declared with `path: ../<package>` entries in
  each package's `pubspec.yaml`.

## Prerequisites

- Flutter SDK and Dart 3.13.3 or newer
- Platform-specific tooling for Android, iOS, web, or desktop targets
- A Supabase project and credentials when using the Supabase-backed app

Use `flutter doctor` to inspect the available Flutter toolchain.

## Getting Started

Run dependency resolution and commands from the package directory. For example,
to use the app:

```sh
cd car_management_app
flutter pub get
flutter run
```

For a specific target:

```sh
flutter run -d chrome
flutter run -d windows
flutter run -d android
```

Repeat `flutter pub get` or `dart pub get` in a library package after changing
dependencies.

## Supabase Setup

The main app initializes Supabase from Dart environment values:

```sh
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-publishable-key
```

Do not use Supabase secret/service-role keys in the app. Only a publishable
key belongs in client configuration.

To prepare a Supabase database:

1. Open the Supabase SQL Editor or use the Supabase CLI.
2. Apply
   `car_management_supabase/supabase/migrations/20261130091500_create_car_management_tables.sql`.
3. Apply the later migrations in
   `car_management_supabase/supabase/migrations/` in filename order. This adds
   maintenance schedules and browser-push notification support.
4. Optionally use the CSV templates in
   `car_management_supabase/supabase/templates/` after replacing their
   placeholder owner and vehicle IDs.

The migration creates the vehicle, fuel, odometer, and maintenance tables,
owner relationships, and row-level security policies. See the
[Supabase package README](./car_management_supabase/README.md) for details.

## Development

From the relevant package directory:

```sh
# Format source and tests
dart format .

# Analyze the package
flutter analyze
# or, for a pure Dart package:
# dart analyze

# Run tests
flutter test
# or, for a pure Dart package:
# dart test
```

Packages containing generated code may need code generation:

```sh
dart run build_runner build --delete-conflicting-outputs
```

## Generated and Build Files

Generated platform directories, `build/` output, `.dart_tool/`, and package lock
files may appear in the workspace. Source of truth remains the package
`pubspec.yaml`, `lib/`, `test/`, and platform configuration directories.

## Package READMEs

Additional package-specific notes are available in each package:

- [App](./car_management_app/README.md)
- [Authentication](./car_management_authentication/README.md)
- [Data](./car_management_data/README.md)
- [Repository](./car_management_repository/README.md)
- [Supabase](./car_management_supabase/README.md)

## Continuous Integration

GitHub Actions tests every package when a pull request is opened, updated, or
reopened, and can also be started manually. It does not run on pushes. Each
package produces a JUnit XML report and Markdown summary. The workflow also
uploads a combined report with package totals as a downloadable artifact.

## GitHub Pages Deployment

Try the [RoadWorth web app](https://aheadintime.github.io/roadworth/) in your
browser.

The web app is built and published to the `gh-pages` branch when a pushed tag
points to a commit on `main`, or when manually started from a commit on `main`.
For example:

```sh
git switch main
git pull
git tag v1.0.0
git push origin v1.0.0
```

In the repository's **Settings → Secrets and variables → Actions**, add the
`SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` repository secrets. The key is
embedded in the public web app, so use only a Supabase publishable key, never a
secret/service-role key.

In **Settings → Pages**, select **Deploy from a branch**, choose `gh-pages`,
and select the repository root (`/`) as the folder. The workflow replaces the
contents of `gh-pages` with each new web build.

## Schedules and Notifications

The main navigation has a Schedules tab for reminders across all vehicles.
Schedules can cover maintenance, vehicle tax, insurance, and custom reminders.
Date-based reminders can recur annually; maintenance can also use odometer
thresholds. Completing maintenance creates a maintenance-history record,
while completing other reminder types does not.

Web push can notify users about newly due schedules and remind them to update
their odometer after a week without a fuel or odometer log. Reminders repeat
weekly until a new reading is recorded. Push delivery requires the Supabase
database migration, an Edge Function, and a scheduled database job:

1. Apply
   `car_management_supabase/supabase/migrations/20261228224500_add_maintenance_schedules_and_web_push.sql`
   after the initial schema migration, then apply
   `car_management_supabase/supabase/migrations/20261229142500_add_notification_read_tracking.sql`
   to enable the in-app notification inbox and unread state, then apply
   `car_management_supabase/supabase/migrations/20261230100000_generalize_vehicle_schedules.sql`
   to enable reminder types beyond maintenance.
2. Generate a VAPID key pair with `npx --yes web-push generate-vapid-keys`.
   Keep the private key secret; the public key is embedded in the web client.
3. Deploy the dispatcher and configure its server-only secrets:

   ```sh
   cd car_management_supabase
   PROJECT_REF=your-project-ref
   SUPABASE_URL=https://your-project-ref.supabase.co
   supabase functions deploy dispatch-maintenance-notifications --project-ref "$PROJECT_REF"
   supabase secrets set --project-ref "$PROJECT_REF" \
     SUPABASE_URL="$SUPABASE_URL" \
     SUPABASE_SERVICE_ROLE_KEY="your-service-role-key" \
     VAPID_PUBLIC_KEY="your-vapid-public-key" \
     VAPID_PRIVATE_KEY="your-vapid-private-key" \
     VAPID_SUBJECT=mailto:you@example.com
   ```

4. In the Supabase Dashboard, enable `pg_cron`, `pg_net`, and Vault. Store the
   project URL and service-role key in Vault as `supabase_project_url` and
   `supabase_service_role_key`. For example, from the SQL Editor:

   ```sql
   select vault.create_secret(
     'https://your-project-ref.supabase.co',
     'supabase_project_url'
   );
   select vault.create_secret(
     'your-service-role-key',
     'supabase_service_role_key'
   );
   ```

   Replace the placeholders with your project values; do not commit the
   service-role key or include it in client-side configuration. Then run
   `car_management_supabase/supabase/setup_maintenance_notifications_cron.sql`
   in the SQL Editor. It schedules the function hourly.
5. Add `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, and
   `WEB_PUSH_VAPID_PUBLIC_KEY` to the repository's Actions secrets for Pages
   deployment. The publishable and VAPID public keys are client-visible; never
   put a service-role or VAPID private key in Actions settings used by the web
   build.
6. Users sign in, open Profile in the deployed web app, and enable browser
   notifications. Their browser must allow notifications for the site.
7. Sent reminders appear in the Notifications screen from the vehicle-list
   bell icon. Unread reminders are counted on the icon; opening a reminder marks
   it read and opens its vehicle.

For local browser testing, pass the VAPID public key along with the Supabase
values to `flutter run -d chrome`:

```sh
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://your-project-ref.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-publishable-key \
  --dart-define=WEB_PUSH_VAPID_PUBLIC_KEY=your-vapid-public-key
```

Vehicles without a dated reading receive a one-week grace period from the
vehicle's creation timestamp. This uses `created_at` added by the migration.

## Security

The app uses a Supabase publishable key only. Keep any Supabase secret or
service-role key and the VAPID private key outside the repository and never
place them in client-side configuration.

## License

No license is currently specified. A license must be chosen before third-party
reuse or redistribution.
