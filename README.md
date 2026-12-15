# ConjuRojo

> A Flutter application for mastering Spanish verbs and adjectives.

## Overview

ConjuRojo turns Spanish grammar practice into a clear and playful experience. Learners study verbs and adjectives, listen to their pronunciation, answer progressive quizzes and play a timed conjugation game. The entire interface is in Spanish to encourage immersion.

## Project Objectives

- Help learners memorize Spanish verb conjugations and adjectives.
- Combine reading, listening and active practice.
- Keep motivation high through levels, streaks and games.

## Features

### Learning

- Verb lists covering common verbs.
- Adjective lists with examples.
- Spanish pronunciation through text-to-speech.
- Built-in viewer for the bundled PDF of conjugated verbs.

### Practice

- Multiple-choice quiz with explanations and unlockable levels.
- Conjugation Rush, a timed game with lives, points and streak bonuses.

### Guidance

- Progress summary with correct answers, errors and completed levels.
- Help page with a quick guide and frequently asked questions.

## Technologies Used

| Technology | Usage |
|---|---|
| Flutter | Cross-platform UI framework (Material Design) |
| Dart `^3.6.1` | Programming language |
| `flutter_tts` 4.2 | Spanish text-to-speech |
| `syncfusion_flutter_pdfviewer` 24.2 | PDF viewer |
| `provider` 6.1 | Declared for state management |
| `shared_preferences` 2.2 | Declared for local storage |
| `file_saver` 0.2 | Declared for saving files |

## UI/UX Design

- A distinctive red palette (`#E53935`, `#C62828`) with soft pink surfaces.
- Large cards that lead directly to each learning area.
- Listen buttons placed next to vocabulary.
- Animated splash screen, scaling cards and smooth transitions.

## Project Architecture

| Location | Responsibility |
|---|---|
| `lib/app.dart` | Theme, routes and page transitions |
| `lib/core/tts_service.dart` | Single shared text-to-speech service |
| `lib/screens/` | Learning, practice, progress and help screens |
| `lib/widgets/` | Shared scaffold and pronunciation button |

The speech service looks for a suitable Spanish voice on the device and falls back to `es-ES`.

## Installation

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart `^3.6.1`
- Android Studio, Xcode or Chrome, depending on the target platform
- Git

### Setup

```bash
git clone https://github.com/dhiasaied/ConjuRojo.git
cd ConjuRojo
flutter pub get
```

## Getting Started

List the available devices, then launch the app:

```bash
flutter devices
flutter run
```

Run it in the browser:

```bash
flutter run -d chrome
```

Create release builds:

```bash
flutter build apk --release   # Android
flutter build web --release   # Web
```

Check the code with the static analyzer:

```bash
flutter analyze
```

## Project Structure

```text
ConjuRojo/
├── asset/pdf/                          # Conjugated verbs document
├── lib/main.dart                       # Application entry point
├── lib/app.dart                        # Theme and routes
├── lib/core/tts_service.dart           # Text-to-speech service
├── lib/screens/verbs_screen.dart       # Verbs
├── lib/screens/adjectives_screen.dart  # Adjectives
├── lib/screens/quiz_screen.dart        # Level-based quiz
├── lib/screens/games_screen.dart       # Conjugation Rush
├── lib/widgets/                        # Shared widgets
└── pubspec.yaml                        # Dependencies and assets
```

## Configuration

No API key is required. Pronunciation depends on the voices installed on the device; install a Spanish voice in the system settings for the best result. To replace the reference document, update `asset/pdf/verbos_conjugados.pdf`.

## Screenshots & Preview

Screenshots have not been added to this repository yet. To preview the project, run it locally as described in [Getting Started](#getting-started).

## Video Presentation

No video presentation is currently available for this project.

## Performance & Optimization

- One shared speech instance is initialized only when it is first needed.
- Grid items are built on demand.
- Timers and animation controllers are released when screens close.

## Responsive Design

`LayoutBuilder` and `SafeArea` adjust the main screens to the available space on phones and wider displays.

## Security

- No account or personal data is required.
- Learning content is bundled locally; only decorative images are loaded from the internet.

## Future Improvements

- Save quiz results and unlocked levels between sessions.
- Add more tenses and irregular verbs.
- Introduce spaced repetition.
- Bundle images for complete offline use.

## Author

**Dhia Eddine Saied** - Full Stack Developer and UI/UX Designer

- GitHub: [@dhiasaied](https://github.com/dhiasaied)
- LinkedIn: [saied-dhia](https://www.linkedin.com/in/saied-dhia/)
- TikTok: [@devdhia](https://www.tiktok.com/@devdhia)

## License

© Dhia Eddine Saied — All Rights Reserved.
