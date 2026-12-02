import 'package:ai_lingo/core/services/firestore_service.dart';
import 'package:ai_lingo/feature/auth/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:ai_lingo/feature/auth/forgot_password/screen/forgot_password_screen.dart';
import 'package:ai_lingo/feature/auth/forgot_password/screen/new_password_screen.dart';
import 'package:ai_lingo/feature/auth/repo/user_repo.dart';
import 'package:ai_lingo/feature/auth/sign_in/cubit/sign_in_cubit.dart';
import 'package:ai_lingo/feature/auth/signup/cubit/signup_cubit.dart';
import 'package:ai_lingo/feature/auth/verification/cubit/phone_verification_cubit.dart';
import 'package:ai_lingo/feature/auth/verification/verification_screen.dart';
import 'package:ai_lingo/feature/auth/login/screen/login_screen.dart';
import 'package:ai_lingo/feature/auth/sign_in/sign_in_screen.dart';
import 'package:ai_lingo/feature/auth/signup/signup_screen.dart';
import 'package:ai_lingo/feature/chat/screen/chat_screen.dart';
import 'package:ai_lingo/feature/home/cubit/home_cubit.dart';
import 'package:ai_lingo/feature/home/repo/home_repo.dart';
import 'package:ai_lingo/feature/home/screen/screen/conversation_history_screen.dart';
import 'package:ai_lingo/feature/home/screen/screen/progress_screen.dart';
import 'package:ai_lingo/feature/profile/cubit/auth_cubit.dart';
import 'package:ai_lingo/feature/profile/screen/help_support_screen.dart';
import 'package:ai_lingo/feature/profile/screen/verify_account.dart';
import 'package:ai_lingo/feature/scenarios/cubit/scenarios_cubit.dart';
import 'package:ai_lingo/feature/scenarios/model/scenario.dart';
import 'package:ai_lingo/feature/scenarios/repo/scenario_repo.dart';
import 'package:ai_lingo/feature/splash/splash_screen.dart';
import 'package:ai_lingo/main_navigation.dart';
import 'package:ai_lingo/feature/onboarding/screen/onboarding_screen.dart';
import 'package:ai_lingo/feature/profile_setup/screen/profile_setup_screen.dart';
import 'package:ai_lingo/feature/profile/screen/change_password_screen.dart';
import 'package:ai_lingo/feature/profile/screen/edit_profile_screen.dart';
import 'package:ai_lingo/feature/vocabulary/screen/vocabulary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_routes.dart';

class AppRouter {
  static Route? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splashScreen:
        return MaterialPageRoute(builder: (_) => SplashScreen());

      case AppRoutes.loginScreen:
        return MaterialPageRoute(builder: (_) => LoginScreen());

      case AppRoutes.signupScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) =>
                SignupCubit(UserRepository(FirestoreService())),
            child: const SignupScreen(),
          ),
        );

      case AppRoutes.signInScreen:
        return MaterialPageRoute(
          builder: (_) =>
              BlocProvider(create: (_) => SignInCubit(), child: SignInScreen()),
        );

      case AppRoutes.forgotPasswordScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => ForgotPasswordCubit(),
            child: ForgotPasswordScreen(),
          ),
        );

      case AppRoutes.verificationScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => PhoneVerificationCubit(),
            child: const VerificationScreen(),
          ),
        );

      case AppRoutes.newPasswordScreen:
        return MaterialPageRoute(builder: (_) => NewPasswordScreen());

      case AppRoutes.helpSupportScreen:
        return MaterialPageRoute(builder: (_) => HelpSupportScreen());

      case AppRoutes.profileSetupScreen:
        return MaterialPageRoute(builder: (_) => const ProfileSetupScreen());
      case 'onboardingScreen':
        return PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const OnboardingScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        );

      case AppRoutes.editProfileScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => AuthCubit(),
            child: EditProfileScreen(),
          ),
        );

      case AppRoutes.changePasswordScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => AuthCubit(),
            child: ChangePasswordScreen(),
          ),
        );

      case AppRoutes.mainNavigation:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => ScenariosCubit(
                  scenarioRepository: ScenarioRepository(
                    firestoreService: FirestoreService(),
                  ),
                ),
              ),
              BlocProvider(
                create: (context) => HomeCubit(
                  homeRepository: HomeRepository(
                    firestoreService: FirestoreService(),
                  ),
                ),
              ),
            ],
            child: MainNavigation(),
          ),
        );

      case AppRoutes.vocabularyScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => HomeCubit(
              homeRepository: HomeRepository(
                firestoreService: FirestoreService(),
              ),
            ),
            child: VocabularyScreen(),
          ),
        );

      case AppRoutes.conversationHistoryScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => HomeCubit(
              homeRepository: HomeRepository(
                firestoreService: FirestoreService(),
              ),
            ),
            child: ConversationHistoryScreen(),
          ),
        );

      case AppRoutes.progressScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => HomeCubit(
              homeRepository: HomeRepository(
                firestoreService: FirestoreService(),
              ),
            ),
            child: ProgressScreen(),
          ),
        );

      case AppRoutes.verifyAccount:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => PhoneVerificationCubit(),
            child: VerifyAccount(),
          ),
        );

      case AppRoutes.chatScreen:
        final args = settings.arguments;
        final scenario = args is Scenario ? args : null;
        final isDailyChallenge = args is bool ? args : false;

        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => HomeCubit(
              homeRepository: HomeRepository(
                firestoreService: FirestoreService(),
              ),
            ),
            child: ChatScreen(
              scenario: scenario,
              isDailyChallenge: isDailyChallenge,
            ),
          ),
        );
    }

    return null;
  }
}
