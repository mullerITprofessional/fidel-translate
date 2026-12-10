# Offline data assets

This directory is reserved for versioned offline data resources. The current dictionary
and learning content remain in `lib/data/seed_data.dart`; no runtime data has been
moved or removed as part of this maintenance change.

Future JSON or prebuilt SQLite assets should be added here only with a migration plan
that preserves existing user favorites and locally stored data.
