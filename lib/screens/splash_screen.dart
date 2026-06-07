import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/onboarding_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Give shared preferences time to load the onboarding status
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    try {
      final onboardingState = ref.read(onboardingProvider);
      
      if (!mounted) return;
      
      onboardingState.when(
        data: (hasCompletedOnboarding) {
          if (mounted) {
            context.go(hasCompletedOnboarding ? '/signin' : '/onboarding');
          }
        },
        loading: () {
          // Wait a bit more and retry
          Future.delayed(const Duration(milliseconds: 500)).then((_) {
            if (mounted) _navigateToNext();
          });
        },
        error: (_, __) {
          // Default to onboarding on error
          if (mounted) context.go('/onboarding');
        },
      );
    } catch (e) {
      debugPrint('Error in splash navigation: $e');
      // Default to onboarding on error
      if (mounted) context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'images/hand.jpg',
              width: 150,
              height: 150,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            const Text(
              'Clothery',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
