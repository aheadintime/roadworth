# RoadWorth Product Roadmap

This roadmap sequences the next product improvements around trustworthy
statistics, secure document handling, and faster fuel-log entry. It builds on
the current Flutter and Supabase architecture and preserves manual workflows
where automation is uncertain.

## Current baseline

- Fuel logs contain a date, odometer reading, fuel volume, and cost. The app
  already calculates basic fuel metrics in
  [`Vehicle`](./car_management_app/lib/models/vehicle.dart) and displays them
  through
  [`FuelStatisticsOverview`](./car_management_app/lib/screens/widgets/fuel_statistics_overview.dart).
- Maintenance history records have attachment references, but files are not
  currently uploaded, managed, or previewed by the app. See
  [`MaintenanceHistory`](./car_management_app/lib/models/maintenance_history.dart)
  and
  [`MaintenanceHistoryDetailScreen`](./car_management_app/lib/screens/maintenance_history_detail/maintenance_history_detail.dart).
- Schedules and reminders already exist, providing a foundation for tying
  future vehicle documents to expiry dates.

## Roadmap

### 1. Data quality and statistics foundation

Before expanding charts, define how fuel and odometer data should be
interpreted:

- Decide how partial fill-ups affect fuel-economy calculations. If required,
  add an explicit full-tank indicator rather than implying precision the data
  does not support.
- Validate and handle corrected, duplicate, or out-of-order odometer readings.
- Define date-range and currency behavior for reports.

Then expand the existing per-vehicle metrics into an insights view:

- Fuel economy trends, including clear units such as km/L and L/100 km.
- Fuel spending over time and cost per distance.
- Maintenance spending over time and by category.
- Useful date ranges and clear empty or insufficient-data states.
- Keep totals grouped by currency. Do not combine currencies without an
  explicit conversion policy.

**Completion criteria**

- Calculation tests cover missing data, partial fill-ups, irregular readings,
  date boundaries, and multiple currencies.
- Charts and summary values identify their units and avoid presenting
  unsupported precision.
- Existing vehicle and fuel-log workflows continue to work.

### 2. Secure maintenance document storage

Replace string-only attachment handling with managed document metadata linked
to maintenance records:

- Store documents in a private Supabase Storage bucket.
- Enforce owner access through both database row-level security and Storage
  policies.
- Use short-lived signed URLs rather than public file links.
- Support PDF and common image formats, with upload progress, retry/error
  handling, preview, and delete.
- Preserve or migrate existing attachment references so historical records
  remain usable.

**Completion criteria**

- Users can upload, view, and delete documents associated with maintenance
  records.
- Access-control tests confirm one user cannot retrieve another user's
  documents, including by guessing an object path.
- Upload and preview failures are visible and do not lose the maintenance
  record.

### 3. OCR-assisted fuel logging

Add receipt capture/import to prefill the fuel-log form:

- Suggest date, station, litres, total cost, and unit price when those fields
  can be read reliably.
- Keep all extracted values editable and require user confirmation before
  saving. OCR must never save a log automatically.
- Retain manual entry as a complete fallback.
- Reuse the secure attachment foundation to optionally retain the receipt.
- Prefer on-device OCR where supported. Because RoadWorth also targets web,
  provide a web-compatible path or keep manual entry available there.
- Do not send receipts to a third-party OCR service without clear user consent.

**Completion criteria**

- Tests cover English and Italian receipt examples, unclear or incomplete
  scans, and parsing failures.
- Users can correct every suggested field before saving.
- OCR errors do not block manual entry or create partial/duplicate fuel logs.

### 4. Vehicle document vault

Extend secure document storage to vehicle-level documents such as insurance,
vehicle tax, and inspection records:

- Organize documents by vehicle and type.
- Track relevant expiry dates.
- Link expiry dates to the existing schedule and reminder system.

**Completion criteria**

- Users can find the current document for a vehicle and see its expiry date.
- Existing schedules and notifications remain the source of reminder behavior.
- Document access follows the same private-storage ownership rules.

### 5. Unified vehicle timeline and search

Bring fuel, odometer, maintenance, schedule, and document activity together:

- Show a chronological vehicle history.
- Add practical filters, such as activity type and date range.
- Make it easy to open a related log, maintenance record, or document from the
  timeline.

**Completion criteria**

- Timeline entries navigate to their source records.
- Filtering works with empty histories and large date ranges.
- The view remains usable on mobile and wide screens.

### 6. Export and backup

Give users portable copies of their records:

- Export structured records as CSV or JSON.
- Provide a shareable vehicle report, with document inclusion as an explicit
  option.
- Keep currencies separate unless the user explicitly chooses a conversion
  policy.

**Completion criteria**

- Exports are complete, readable, and tested for empty and multi-vehicle
  accounts.
- Exported documents do not expose public or permanent storage URLs.
- Users can tell which records and date ranges are included.

## Recommended sequencing

1. Establish data-quality rules and deliver per-vehicle statistics using
   existing records.
2. Build private maintenance-document storage, including migration of legacy
   attachment references.
3. Add OCR-assisted fuel logging on top of the secure attachment foundation.
4. Extend the storage and schedules foundations into a vehicle document vault.
5. Add a unified timeline/search and data export once the underlying records
   and attachments are stable.

## Cross-cutting requirements

- Maintain English and Italian localization for new UI and user-facing errors.
- Keep upload, OCR, and export failures explicit; preserve manual alternatives.
- Test calculations, repository behavior, access policies, and key responsive
  screens.
- Protect user documents with private storage and least-privilege access.
- Avoid mixing currencies or implying accuracy when the underlying records do
  not support it.
