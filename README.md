# AI-Lingo

AI-Lingo is a Flutter app that helps users improve their English through AI conversations, practice scenarios, vocabulary building, and progress tracking.
![AI-Lingo project poster](assets/images/ai-lingo-depi-poster.jpg)


## Features

- Sign up and sign in with email or Google, phone verification, and password reset
- Profile setup with language level and interests
- AI tutor chat: free practice and scenario practice (for example, ordering coffee)
- My Vocabulary screen
- Conversation history and progress tracking
- Daily challenge and push notifications
- Offline screen when there is no internet

## Tech stack

- Flutter and Dart
- State management: flutter_bloc (Cubit)
- Firebase: Authentication, Cloud Firestore, Cloud Messaging
- Google Sign-In
- Lottie animations, shared_preferences, http, intl

## Project structure

```
lib/
  core/       routing, services (Firestore, Google sign-in, validators), notifications, shared widgets, utils
  feature/    auth, home, chat, scenarios, vocabulary, profile, profile_setup, onboarding, splash
test/         unit tests
```

## Getting started

1. Install [Flutter](https://docs.flutter.dev/get-started/install) (Dart SDK ^3.10.7).
2. Clone the repo and install packages:
   ```
   git clone https://github.com/AhmedMedhatHamed/ai_lingo.git
   cd ai_lingo
   flutter pub get
   ```
3. Firebase: the project includes a Firebase configuration. To use your own, create a Firebase project and run `flutterfire configure`.
4. Run the app:
   ```
   flutter run
   ```

## Tests

```
flutter test
```

## Author

Ahmed Medhat - [GitHub](https://github.com/AhmedMedhatHamed) - [Portfolio](https://ahmedmedhathamed.github.io)
