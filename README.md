# ERTMS Swipe Learning: standalone Android Flutter project

## What works without accounts or internet
- Baseline 3 Release 2 / Baseline 4 Release 1 selector
- 35 educational introduction cards on UNISIG subsets and ETCS packets
- Vertical swipe feed, subset/packet lists, search, saved cards, knowledge-check reveal
- Offline completion tracking using shared_preferences
- GitHub Actions cloud APK build, without Supabase or Android Studio

## Build using existing GitHub repository
1. Extract this ZIP. Upload **all** files and folders to the root of `ERTMS-TRAINING`, preserving `.github/workflows/build-apk.yml` (the leading dot matters).
2. Remove/disable the older `main.yml` workflow to prevent duplicate builds.
3. Commit to branch `main`.
4. In GitHub Actions, open `Build ERTMS Android APK` and inspect the run. On success download `ERTMS-TRAINING-APK` under Artifacts.
5. Extract ZIP to find `app-release.apk`. It uses Flutter's default debug signing for testing; do not distribute as a production-signed app.

## Scope and verification
This is a complete **standalone app project** in the sense that its UI, lesson data, offline state, and cloud build workflow are included. It is **not** a complete or certified UNISIG normative library. The 35 cards are illustrative learning summaries, not full official requirement text, packet field layouts, bit lengths, or validated baseline differences. Baseline selection changes the reference label, not the lesson text. The official ERA source must be used for exact requirements, and reproduction permissions must be checked before embedding specification content. Do not use this app for safety-critical engineering decisions.

Official source: https://www.era.europa.eu/domains/technical-specifications-interoperability/control-command-and-signalling-tsi_en

## Extending the content
Add authorized, reviewed learning summaries to `lib/lessons.dart` using the `Lesson(id, title, topic, detail, question, answer)` format. `topic` should be `Specifications` or `Packets`. A separate version-controlled normative database and crosswalk are needed for genuine Baseline 3/4 comparisons.

## Build validation
The Dart/Flutter SDK was not available in the authoring environment. The included workflow runs `flutter analyze` before the APK build, so a successful GitHub Actions run is the validation checkpoint.

## Beginner to advanced learning paths
Select Beginner, Intermediate, or Advanced using the level chips. 15 additional staged lessons introduce fundamentals, position, modes, RBC sessions, braking, packet validation, baseline compatibility, and safety/testing. These are introductory teaching summaries rather than comprehensive certified training modules.

## Extended topic map
Added 64 topic-introduction cards across Foundations, ETCS Operation, Supervision, Packet Engineering and Assurance. These are *study prompts* rather than full courses or normative requirement records. The application does not claim exhaustive UNISIG coverage.
