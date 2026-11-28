import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'screens/authentication/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'services/auth_service.dart';
import 'services/backend_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  String? backendError;

  if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
    backendError = 'Supabase is not configured for this build.';
  } else {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabasePublishableKey,
      );
      BackendConfig.isConfigured = true;
    } catch (error) {
      backendError = 'Supabase could not be initialized: $error';
    }
  }

  runApp(VeloraBank(backendError: backendError));
}

class VeloraBank extends StatelessWidget {
  const VeloraBank({super.key, this.backendError});

  final String? backendError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Velora Bank',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: backendError == null
          ? const AppGate()
          : BackendSetupScreen(message: backendError!),
    );
  }
}

class BackendSetupScreen extends StatelessWidget {
  const BackendSetupScreen({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.midnight,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: AppColors.gold,
                    size: 38,
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Connect your backend',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Create a Supabase project, run supabase/schema.sql in its SQL Editor, then launch with your project URL and publishable anon key:',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const SelectableText(
                      'flutter run -d chrome --no-web-resources-cdn --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_KEY',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Do not put a service-role key in the app. Transfers here are simulated between Velora demo accounts.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  late final Future<_AppGateDestination> _destinationFuture;

  @override
  void initState() {
    super.initState();
    _destinationFuture = _destination();
  }

  Future<_AppGateDestination> _destination() async {
    final onboardingComplete = await AuthService.hasCompletedOnboarding();
    if (!onboardingComplete) {
      return _AppGateDestination.onboarding;
    }
    final loggedIn = await AuthService.isLoggedIn();
    return loggedIn ? _AppGateDestination.dashboard : _AppGateDestination.login;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_AppGateDestination>(
      future: _destinationFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.midnight,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.gold),
            ),
          );
        }

        switch (snapshot.data) {
          case _AppGateDestination.onboarding:
            return const OnboardingScreen();
          case _AppGateDestination.dashboard:
            return const DashboardScreen();
          case _AppGateDestination.login:
          case null:
            return const LoginScreen();
        }
      },
    );
  }
}

enum _AppGateDestination { onboarding, login, dashboard }
