import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'services/supabase_service.dart';
import 'config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  try {
    if (SupabaseConfig.url != 'YOUR_SUPABASE_URL' &&
        SupabaseConfig.anonKey != 'YOUR_SUPABASE_ANON_KEY') {
      await SupabaseService.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
      );
    } else {
      debugPrint(
        '⚠️ Supabase not configured. Please update lib/config/supabase_config.dart with your credentials.',
      );
    }
  } catch (e) {
    debugPrint('❌ Error initializing Supabase: $e');
    debugPrint(
      'Please check your Supabase configuration in lib/config/supabase_config.dart',
    );
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Clothery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}
