import 'package:ann_khang/screen/home.dart';
import 'package:ann_khang/screen/login/landing.dart';
import 'package:ann_khang/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final authService = AuthService();
  await authService.initialize();

  runApp(
    ChangeNotifierProvider.value(value: authService, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    return MaterialApp(
      title: 'Book App',
      theme: AppTheme.lightTheme,
      home: auth.isLoggedIn ? HomeScreen() : const LandingScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
