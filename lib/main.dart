// MAIN - The first file that runs when you open the app
// =============================================================================
// If Firebase isn't configured, the app still runs: you choose log in (after setup) or offline mode.

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'app_session.dart';
import 'config/app_config.dart';
import 'config/placeholders.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/gate_screen.dart';
import 'services/auth_service.dart';
import 'services/offline_feed_notifier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final session = AppSession();
  await session.init();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase not configured: $e');
  }
  final offlineFeed = OfflineFeedNotifier();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppSession>.value(value: session),
        ChangeNotifierProvider<OfflineFeedNotifier>.value(value: offlineFeed),
      ],
      child: const SocialFeedApp(),
    ),
  );
}

class SocialFeedApp extends StatelessWidget {
  const SocialFeedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Placeholders.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          brightness: Brightness.light,
          primary: Colors.black,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppSession>();
    if (!session.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return StreamBuilder<User?>(
      stream: firebaseReady ? AuthService().authStateChanges : Stream<User?>.value(null),
      builder: (context, snapshot) {
        if (firebaseReady && snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = firebaseReady ? snapshot.data : null;
        if (firebaseReady && user != null) {
          return const _LoggedInClearsOffline(child: HomeScreen());
        }
        if (!session.offlineMode) {
          return const GateScreen();
        }
        return const HomeScreen();
      },
    );
  }
}

/// Persisted "offline mode" is cleared when Firebase restores a session without going through the login flow.
class _LoggedInClearsOffline extends StatefulWidget {
  const _LoggedInClearsOffline({required this.child});

  final Widget child;

  @override
  State<_LoggedInClearsOffline> createState() => _LoggedInClearsOfflineState();
}

class _LoggedInClearsOfflineState extends State<_LoggedInClearsOffline> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final session = context.read<AppSession>();
      if (session.offlineMode) {
        await session.setOfflineMode(false);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
