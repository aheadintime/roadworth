# car_management_supabase

Supabase-backed adapters for the RoadWorth Car Management App monorepo.

## Database Diagram

```mermaid
erDiagram
    AUTH_USERS ||--o{ VEHICLES : owns
    AUTH_USERS ||--o{ FUEL_LOGS : owns
    AUTH_USERS ||--o{ ODOMETER_LOGS : owns
    AUTH_USERS ||--o{ MAINTENANCE_HISTORY : owns
    AUTH_USERS ||--o{ MAINTENANCE_SCHEDULES : owns
    AUTH_USERS ||--o{ WEB_PUSH_SUBSCRIPTIONS : configures
    VEHICLES ||--o{ FUEL_LOGS : has
    VEHICLES ||--o{ ODOMETER_LOGS : has
    VEHICLES ||--o{ MAINTENANCE_HISTORY : has
    VEHICLES ||--o{ MAINTENANCE_SCHEDULES : schedules
    MAINTENANCE_SCHEDULES ||--o{ NOTIFICATION_DELIVERIES : triggers

    AUTH_USERS {
        uuid id PK
    }

    VEHICLES {
        text id PK
        uuid owner_id FK
        text make
        text model
        integer year
        text plate
        text vin
        integer starting_odometer
        text nickname
    }

    FUEL_LOGS {
        text id PK
        uuid owner_id FK
        text vehicle_id FK
        timestamptz date
        integer current_odometer_value
        numeric amount_of_litres
        numeric total_cost
        text currency
    }

    ODOMETER_LOGS {
        text id PK
        uuid owner_id FK
        text vehicle_id FK
        timestamptz date
        integer odometer_value
    }

    MAINTENANCE_HISTORY {
        text id PK
        uuid owner_id FK
        text vehicle_id FK
        timestamptz date
        text note
        text category
        numeric cost
        text currency
        text_array attachment_references
    }

    MAINTENANCE_SCHEDULES {
        text id PK
        uuid owner_id FK
        text vehicle_id FK
        text category
        timestamptz due_date
        integer due_odometer
        integer recurrence_days
        integer recurrence_odometer
        boolean is_active
    }

    WEB_PUSH_SUBSCRIPTIONS {
        uuid id PK
        uuid owner_id FK
        text endpoint
        text p256dh
        text auth
    }

    NOTIFICATION_DELIVERIES {
        uuid id PK
        uuid owner_id FK
        text vehicle_id FK
        text schedule_id FK
        text notification_type
        text dedupe_key
        text status
    }
```

## Authentication

Initialize Supabase and pass its client to `SupabaseAuthenticationRepository`.
The authentication contract's `username` login argument is treated as an
email address because Supabase password authentication uses email or phone.

```dart
import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

await Supabase.initialize(
  url: supabaseUrl,
  publishableKey: supabasePublishableKey,
);
final supabase = Supabase.instance.client;
final authentication = SupabaseAuthenticationRepository(supabase);

await authentication.register(
  email: 'driver@example.com',
  password: 'a-secure-password',
);
await authentication.login(
  username: 'driver@example.com',
  password: 'a-secure-password',
);
await authentication.forgotPassword(email: 'driver@example.com');
```

Supabase authentication errors are allowed to propagate to the caller.

## Database setup

Apply the migrations in `supabase/migrations/` in filename order in the
Supabase SQL Editor (or with the Supabase CLI) to create the tables, foreign
keys, and owner-only RLS policies. Every row gets an `owner_id` from
`auth.uid()` by default. The child tables also require their vehicle to belong
to the same owner.

The migration is for a new/empty schema. If these tables already contain data,
backfill each row's real owner before adding the `owner_id` `NOT NULL` constraint.
Do not assign existing rows to an owner without verifying ownership.

The CSV files in `supabase/templates/` contain one synthetic sample row each
so Supabase's CSV importer can infer column types. The sample `owner_id` is a
placeholder UUID, not a real account. Replace it with a real user's UUID before
importing into tables created by the migration. If importing separate files,
import `vehicles.csv` first; log rows use that sample vehicle's ID and owner.

CSV import can create tables, but it doesn't add the migration's foreign keys,
defaults, grants, or RLS policies. For a secured production schema, apply the
migration instead of importing the CSVs to create tables; you can import the
CSV rows into the migration-created tables after replacing the placeholder
owner ID. Do not run the `CREATE TABLE` migration after CSV import has already
created tables with the same names.

The maintenance and web-push migration also adds creation timestamps to
vehicles and odometer/fuel logs. These timestamps support the weekly stale
odometer reminder. It adds `complete_maintenance_schedule` to atomically
record completed work and advance recurring schedules.

The notification read-tracking migration adds per-user read state and grants
authenticated users owner-scoped access to sent notification records. Apply it
after the maintenance and web-push migration to use the app's notification
inbox and unread badge.

Apply
[`supabase/migrations/20261230100000_generalize_vehicle_schedules.sql`](supabase/migrations/20261230100000_generalize_vehicle_schedules.sql)
after the notification read-tracking migration. It adds maintenance, tax,
insurance, and custom reminder types; completing non-maintenance reminders
does not create maintenance-history entries.

### Scheduled browser notifications

The dispatcher lives in
[`supabase/functions/dispatch-maintenance-notifications/`](supabase/functions/dispatch-maintenance-notifications/).
It sends push notifications for due schedules and vehicles without a recent
reading. Follow the root
[Schedules and Notifications setup](../README.md#schedules-and-notifications) for
VAPID key generation, Edge Function secrets, browser configuration, and the
hourly `pg_cron` job. Keep the VAPID private key and service-role key on the
server only.

## Repositories

The package provides Supabase implementations of the interfaces from
`car_management_repository`. By default they use the tables `vehicles`,
`fuel_logs`, `odometer_logs`, and `maintenance_history`. Table names can be
overridden in each repository constructor. The adapters use snake_case column
names corresponding to the DTO fields (for example, `vehicle_id` and
`starting_odometer`).

```dart
final vehicles = SupabaseVehicleRepository(supabase);
final fuelLogs = SupabaseFuelLogRepository(supabase);

final vehicle = await vehicles.getById('vehicle-id');
final logs = await fuelLogs.getByVehicleId('vehicle-id');
```

A complete initialization and repository example is available in
[`example/supabase_example.dart`](example/supabase_example.dart).
