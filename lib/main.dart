import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:app_links/app_links.dart';

import 'View/cancel_screen.dart';
import 'View/sign_in.dart';
import 'View/success_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    // ✅ Handle initial link
    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null && initialUri.scheme == 'myapp') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (initialUri.host == 'success') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const SuccessScreen()),
          );
        } else if (initialUri.host == 'cancel') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CancelScreen()),
          );
        }
      });
    }

    // ✅ Handle link stream (app already running)
    _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri == null) return;
      if (uri.scheme == 'myapp') {
        if (uri.host == 'success') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SuccessScreen()),
          );
        } else if (uri.host == 'cancel') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CancelScreen()),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(), // Start from splash screen
    );
  }
}

// ---------------------- SplashScreen ----------------------

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/images/bank_logo.jpeg',
          width: 200,
          height: 200,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
