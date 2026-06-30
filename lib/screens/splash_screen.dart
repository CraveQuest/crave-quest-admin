import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState
    extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _titleFade;
  late Animation<double> _taglineFade;

  // Your admin email — only this can login
  static const String adminEmail =
      'cravequestdelights@gmail.com';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration:
      const Duration(milliseconds: 2500),
      vsync: this,
    );

    _logoFade = Tween<double>(
        begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35,
          curve: Curves.easeIn),
    ));

    _logoScale = Tween<double>(
        begin: 0.9, end: 1.0)
        .animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35,
          curve: Curves.easeOut),
    ));

    _titleFade = Tween<double>(
        begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.65,
          curve: Curves.easeIn),
    ));

    _taglineFade = Tween<double>(
        begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.65, 1.0,
          curve: Curves.easeIn),
    ));

    _controller.forward();

    // After animation → check login state
    Future.delayed(
        const Duration(milliseconds: 3000),
            () {
          if (mounted) {
            final user =
                FirebaseAuth.instance.currentUser;

            if (user != null &&
                user.email == adminEmail) {
              // Admin is logged in → Dashboard
              Navigator.pushReplacementNamed(
                  context, '/dashboard');
            } else {
              // Not logged in → Login Screen
              Navigator.pushReplacementNamed(
                  context, '/login');
            }
          }
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: blackColor,
      body: Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [

            // Logo container
            FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: _logoScale,
                child: Container(
                  padding:
                  const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: creamColor,
                    borderRadius:
                    BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: goldColor
                            .withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.admin_panel_settings,
                    size: 100,
                    color: blackColor,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // App name
            FadeTransition(
              opacity: _titleFade,
              child: Text(
                'CRAVE QUEST',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: whiteColor,
                  letterSpacing: 3,
                ),
              ),
            ),

            const SizedBox(height: 6),

            // Admin tagline
            FadeTransition(
              opacity: _taglineFade,
              child: Text(
                'Admin Control Panel',
                style: GoogleFonts.lato(
                  fontSize: 13,
                  color: goldColor,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 1.2,
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}