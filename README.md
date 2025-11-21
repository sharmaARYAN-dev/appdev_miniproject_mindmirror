# MindMirror - Cognitive Bias Training App 🧠✨

<p align="center">
  <img src="screenshots/home.jpeg" alt="MindMirror Home Screen" width="250"/>
  <img src="screenshots/scenariopage.jpeg" alt="Scenario Screen" width="250"/>
  <img src="screenshots/resultpage.jpeg" alt="Result Screen" width="250"/>
</p>

**MindMirror** is an interactive mobile application that helps users identify and overcome cognitive biases through gamified scenario-based learning. Make better decisions by training your mind to recognize mental shortcuts that lead to flawed thinking.

[![Flutter](https://img.shields.io/badge/Flutter-3.9.2-blue.svg)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Enabled-orange.svg)](https://firebase.google.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 📱 Features

### 🎯 Core Features
- **50+ Interactive Scenarios**: Real-world decision-making challenges
- **Instant Bias Detection**: AI-powered analysis of your choices
- **Comprehensive Encyclopedia**: 53 documented cognitive biases with examples
- **Flashcard Study Mode**: Learn biases through spaced repetition
- **Progress Analytics**: Visual charts tracking your improvement

### 🎮 Gamification
- **XP & Leveling System**: Quadratic progression (harder as you advance)
- **Daily Streaks**: Maintain engagement with streak tracking
- **Achievement Badges**: Unlock milestones as you progress
- **Leaderboards**: Coming soon!

### 📊 Personalization
- **Smart Recommendations**: Scenarios tailored to your learning pattern
- **Detailed History**: Track all attempts with relative timestamps
- **Profile Statistics**: View total scenarios, accuracy, biases detected
- **Daily Quotes**: Inspirational wisdom to start your day

### 🔗 Social Features
- **Share Results**: Challenge friends with your achievements
- **Social Sharing**: Share on social media platforms

---

## 🛠️ Tech Stack

### Frontend
- **Framework**: [Flutter](https://flutter.dev/) (Dart 3.9.2)
- **State Management**: [Riverpod](https://riverpod.dev/) 2.6.1
- **Navigation**: [GoRouter](https://pub.dev/packages/go_router) 14.6.0
- **Animations**: [flutter_animate](https://pub.dev/packages/flutter_animate) 4.5.2
- **Charts**: [fl_chart](https://pub.dev/packages/fl_chart) 0.69.0

### Backend & Services
- **Authentication**: [Firebase Auth](https://firebase.google.com/docs/auth) (Google Sign-In)
- **Cloud Database**: [Cloud Firestore](https://firebase.google.com/docs/firestore) (optional sync)
- **Local Storage**: [Hive](https://pub.dev/packages/hive) 2.2.3 (NoSQL)
- **Analytics**: [Firebase Analytics](https://firebase.google.com/docs/analytics) 11.3.5
- **Crash Reporting**: [Firebase Crashlytics](https://firebase.google.com/docs/crashlytics) 4.1.5

### Additional Libraries
- **Fonts**: [Google Fonts](https://pub.dev/packages/google_fonts) 6.2.1
- **HTTP Client**: [http](https://pub.dev/packages/http) 1.1.0
- **Social Sharing**: [share_plus](https://pub.dev/packages/share_plus) 7.2.0
- **Code Generation**: [Freezed](https://pub.dev/packages/freezed) 2.5.2, [JSON Serializable](https://pub.dev/packages/json_serializable) 6.8.0

---

## 🏗️ Project Architecture

### Clean Architecture Pattern
```
lib/
├── app/
│   ├── app.dart                 # Main app widget
│   └── router.dart              # GoRouter configuration
├── core/
│   ├── constants/               # App colors, themes
│   ├── providers/               # Global providers
│   ├── services/                # Share service, etc.
│   ├── utils/                   # Helpers, extensions
│   └── widgets/                 # Reusable widgets
├── features/
│   ├── auth/                    # Authentication
│   │   ├── application/         # Auth providers
│   │   └── presentation/        # Login screens
│   ├── scenarios/               # Scenario engine
│   │   ├── domain/              # Scenario, Choice models
│   │   ├── data/                # JSON loading
│   │   ├── application/         # Scenario engine, providers
│   │   └── presentation/        # Scenario & Result screens
│   ├── bias_library/            # Encyclopedia
│   │   ├── domain/              # Bias model
│   │   ├── data/                # Bias repository
│   │   └── presentation/        # Library & Detail screens
│   ├── progress/                # XP, Levels, Achievements
│   │   ├── domain/              # UserProgress model
│   │   ├── data/                # Progress repository
│   │   ├── application/         # Progress provider
│   │   └── presentation/        # Progress screen
│   ├── profile/                 # User profile & history
│   │   └── presentation/        # Profile screen
│   ├── home/                    # Dashboard
│   │   └── presentation/        # Home screen
│   ├── onboarding/              # First-time user flow
│   │   └── presentation/        # Onboarding screen
│   └── settings/                # App settings
│       └── presentation/        # Settings screen
└── main.dart                    # Entry point
```

### Key Design Patterns
- **Repository Pattern**: Data abstraction layer
- **Provider Pattern**: State management with Riverpod
- **Factory Pattern**: Model instantiation
- **Observer Pattern**: Reactive state updates

---

## 🎨 Screenshots

<details>
<summary>📸 View All Screenshots</summary>

### Authentication
<img src="screenshots/authLogin.jpeg" alt="Login Screen" width="250"/>

### Home & Dashboard
<img src="screenshots/home.jpeg" alt="Home Screen" width="250"/>
<img src="screenshots/home2.jpeg" alt="Home Screen Alt" width="250"/>

### Bias Encyclopedia
<img src="screenshots/bias.jpeg" alt="Bias Library" width="250"/>
<img src="screenshots/biasdetails.jpeg" alt="Bias Details" width="250"/>

### Flashcards
<img src="screenshots/flashcards.jpeg" alt="Flashcards" width="250"/>

### Scenarios & Results
<img src="screenshots/scenariopage.jpeg" alt="Scenario Page" width="250"/>
<img src="screenshots/resultpage.jpeg" alt="Result Page" width="250"/>

### Profile & Settings
<img src="screenshots/profilepage.jpeg" alt="Profile Page" width="250"/>
<img src="screenshots/settings.jpeg" alt="Settings" width="250"/>

</details>

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.9.2 or higher
- Dart SDK 3.9.0 or higher
- Android Studio / VS Code
- Firebase project (optional, for cloud features)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/mind_mirror.git
   cd mind_mirror
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase** (Optional)
   - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
   - Download `google-services.json` (Android) and place in `android/app/`
   - Download `GoogleService-Info.plist` (iOS) and place in `ios/Runner/`

4. **Generate code**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

---

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Generate Coverage
```bash
flutter test --coverage
```

---

## 🎯 Key Features Explained

### 1. Quadratic Leveling System
Unlike linear progression, MindMirror uses a quadratic formula:
```dart
Level = floor(sqrt(XP / 100)) + 1
```
This means:
- Level 5 requires 1,600 XP
- Level 10 requires 8,100 XP
- Level 20 requires 36,100 XP

### 2. Bias Detection Engine
The `ScenarioEngine` analyzes user choices and detects cognitive biases:
```dart
final result = await engine.evaluateChoice(
  scenario: currentScenario,
  choice: selectedChoice,
  allBiases: biasLibrary,
);
```

### 3. Offline-First Architecture
- All data stored locally with Hive
- Works completely offline
- Optional cloud sync for signed-in users
- Guest mode supported

---

## 📊 Project Statistics

- **Total Files**: 50+ Dart files
- **Lines of Code**: ~8,000+
- **Features**: 12 major features
- **Biases Documented**: 53
- **Scenarios**: 50+
- **Test Coverage**: TBD

---

## 🔮 Roadmap

### Phase 1: Core Features ✅
- [x] Scenario engine
- [x] Bias encyclopedia
- [x] Progress tracking
- [x] Gamification

### Phase 2: Polish & Enhancement ✅
- [x] Flashcards
- [x] Social sharing
- [x] Profile & history
- [x] UI animations

### Phase 3: Future Enhancements 🚧
- [ ] Multiplayer challenges
- [ ] AI-generated scenarios
- [ ] Voice narration
- [ ] Custom scenario creator
- [ ] Global leaderboards

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Aryan Sharma**

- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your LinkedIn](https://linkedin.com/in/yourprofile)

---

## 🙏 Acknowledgments

- **Cognitive Bias Data**: Based on research from psychology and behavioral economics
- **Icons**: Material Design Icons
- **Inspiration**: Daniel Kahneman's "Thinking, Fast and Slow"

---

## 📞 Support

For support, email [your.email@example.com](mailto:your.email@example.com) or open an issue in the repository.

---

<p align="center">Made with ❤️ using Flutter</p>
