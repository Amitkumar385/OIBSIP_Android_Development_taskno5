# Stopwatch App

A simple stopwatch application built with Flutter.

## Features

- Start, Stop, and Hold buttons
- Lap recording with split times
- Best and worst lap highlighted
- Circular progress indicator showing elapsed time within the current minute
- Running / Paused / Ready status indicator
- Reset when stopped

## Button Behaviour

| State   | Left button | Center button | Right button |
|---------|-------------|---------------|--------------|
| Idle    | Lap (disabled) | Start | Hold (disabled) |
| Running | Lap | Stop | Hold (pauses) |
| Paused  | Reset | Start (resume) | Hold (disabled) |

## Getting Started

```bash
cd stopwatch_app
flutter pub get
flutter run
```

## Build APK

```bash
flutter build apk --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk`

## Internship Task Submission

**Developer**: [Your Name]  
**Institution**: [Your Institution]  
**Technology Stack**: Flutter (Dart), Material Design 3
