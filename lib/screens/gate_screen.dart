// First screen: log in (cloud) or continue with local placeholder feed.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_session.dart';
import '../config/app_config.dart';
import '../config/placeholders.dart';
import 'login_screen.dart';
import '../widgets/app_logo.dart';

class GateScreen extends StatelessWidget {
  const GateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppLogo(size: 80),
              const SizedBox(height: 12),
              Text(
                Placeholders.appName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Sign in to use your account and sync with Firebase, or browse with sample posts on this device only.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, height: 1.4, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 40),
              FilledButton(
                onPressed: () async {
                  if (!firebaseReady) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Firebase is not configured. Add google-services.json (Android), GoogleService-Info.plist (iOS), or run flutterfire configure, then rebuild.',
                          ),
                        ),
                      );
                    }
                    return;
                  }
                  if (!context.mounted) return;
                  await Navigator.of(context).push<void>(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Log in or sign up'),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () async {
                  await context.read<AppSession>().setOfflineMode(true);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Colors.grey.shade400),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Continue in offline mode'),
              ),
              const SizedBox(height: 24),
              Text(
                'Offline mode uses sample data. Likes and saves work only on this device until you sign in.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
