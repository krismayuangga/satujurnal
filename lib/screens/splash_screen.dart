import 'package:flutter/material.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacementNamed('/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: SplashLogoWithTagline()),
    );
  }
}

class SplashLogoWithTagline extends StatefulWidget {
  const SplashLogoWithTagline({super.key});

  @override
  State<SplashLogoWithTagline> createState() => _SplashLogoWithTaglineState();
}

class _SplashLogoWithTaglineState extends State<SplashLogoWithTagline>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final Animation<double> _logoScale;
  late final AnimationController _taglineController;
  late final Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _taglineController, curve: Curves.easeIn),
    );

    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 900), () {
      _taglineController.forward();
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ScaleTransition(
          scale: _logoScale,
          child: Image.asset(
            'assets/images/splash.png',
            width: 160,
            height: 160,
          ),
        ),
        const SizedBox(height: 24),
        FadeTransition(
          opacity: _taglineFade,
          child: Text(
            'Anda baca Anda tahu',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: const Color.fromARGB(255, 8, 41, 228),
              letterSpacing: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}
