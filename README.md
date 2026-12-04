# Hey Calc — Luminous Voice Command Calculator (Flutter)

A bright, airy light-mode Voice Command Calculator & Smart Converter built in Flutter, combining all three UI designs:

1. **Home Calculator & Floating Voice Pill** (`lib/ui/features/calculator/views/home_calculator_view.dart`)
2. **Active Voice Listening & Flowing Aurora Wave Orb** (`lib/ui/features/voice/views/voice_listening_view.dart` + `lib/ui/core/widgets/aurora_wave_orb.dart`)
3. **Smart Voice History & Breakdown Timeline** (`lib/ui/features/history/views/voice_history_view.dart`)
4. **9-Tool Convert Hub (Finger + Voice)** (`lib/ui/features/convert/views/convert_hub_view.dart`): Currency, Length (`ft + in → cm`), BMI, Age, Area, Data, Discount, Weight, and Temperature.

## Setup & Run (Once Flutter SDK Is Installed)

Flutter SDK was not found in `PATH` when this project was generated. To generate platform runner folders (`ios/`, `android/`, `macos/`, `web/`) and run the app:

```bash
# 1. Install Flutter (if not yet installed)
brew install --cask flutter

# 2. Generate platform runners without overwriting lib/, test/, or pubspec.yaml
flutter create . --project-name voice_calculator

# 3. Install dependencies & run
flutter pub get
flutter test
flutter run
```

## Microphone Permissions for `speech_to_text`

- **iOS (`ios/Runner/Info.plist`):** Add `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription`.
- **Android (`android/app/src/main/AndroidManifest.xml`):** Add `<uses-permission android:name="android.permission.RECORD_AUDIO"/>`.
