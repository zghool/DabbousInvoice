# Zghool Invoice

An offline-first Android invoice app for a car repair and parts shop. Invoice data is stored locally in SQLite. PDFs can be previewed/printed, saved in the app's documents folder, or shared.

## Requirements

- Flutter stable with Dart 3
- Android SDK and an Android device or emulator

## Setup

```sh
flutter pub get
flutter run
```

To build a release APK:

```sh
flutter build apk --release --target-platform android-arm64
```

The ARM64 APK is written to `build/app/outputs/flutter-apk/app-release.apk` and is about 18 MB with the current dependencies. To create separate APKs for ARMv7, ARM64, and x64, use `flutter build apk --release --split-per-abi`; each generated APK is under 25 MB. A universal APK built without a target or split flag includes all three architectures and is larger.

## PDF and invoices

Use **Export PDF** to open Android's print dialog. Choose **Save as PDF** there to export through the system print flow. The menu beside the export button also provides **Save to device** and **Share PDF**. Files saved directly by the app go into its private documents directory under `invoices/`.

The first saved invoice receives an incrementing ID; the PDF uses it to form an invoice number such as `INV-2026-0001`. The currency symbol is configured in `lib/utils/formatters.dart`.

## Optional logo

Add a PNG named `assets/logo.png`. The PDF service automatically uses it when present and falls back to the Zghool text wordmark otherwise.

## Add invoice templates later

Keep invoice data and persistence independent from presentation. Add a template selector and implement each layout as a separate PDF builder (for example, `ClassicInvoiceTemplate` and `CompactInvoiceTemplate`) behind a shared interface that receives an `Invoice`. Store a template key on each invoice only if old invoices must retain their original layout; otherwise apply the selected template when exporting.
