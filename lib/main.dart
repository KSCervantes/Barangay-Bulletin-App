import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'services/notification_service.dart';
import 'screens/user_home_screen.dart';
import 'theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://ndvtamjjqglyjjokmjex.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5kdnRhbWpqcWdseWpqb2ttamV4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDY2Nzc1MzYsImV4cCI6MjA2MjI1MzUzNn0._SW6gE4jZY1ZZOYv-KGAF1aYhyHhKgtOSzgosl8IJrY',
  );
  await NotificationService.initialize();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const BulletinApp(),
    ),
  );
}

class BulletinApp extends StatelessWidget {
  const BulletinApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Community Bulletin',
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
      ),
      home: const UserHomeScreen(),
    );
  }
}
