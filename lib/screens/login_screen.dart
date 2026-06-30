import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final _emailController =
  TextEditingController();
  final _passwordController =
  TextEditingController();
  bool _hidePassword = true;
  bool _isLoading = false;

  // Only this email can access admin app
  static const String adminEmail =
      'cravequestdelights@gmail.com';

  Future<void> _login() async {
    // Check empty fields
    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      _showMessage('Please fill all fields!');
      return;
    }

    // Check if email is admin email
    if (_emailController.text.trim() !=
        adminEmail) {
      _showMessage(
          'Access denied! This app is for admin only.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password:
        _passwordController.text.trim(),
      );

      if (mounted) {
        Navigator.pushReplacementNamed(
            context, '/dashboard');
      }
    } on FirebaseAuthException catch (e) {
      String message = '';
      if (e.code == 'user-not-found') {
        message = 'Admin account not found!';
      } else if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message = 'Wrong password!';
      } else {
        message = 'Login failed! Try again.';
      }
      _showMessage(message);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.lato(
              color: whiteColor),
        ),
        backgroundColor: blackColor,
        behavior: SnackBarBehavior.floating,
        duration:
        const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(10),
          side: const BorderSide(
              color: goldColor),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: blackColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.center,
            children: [

              const SizedBox(height: 50),

              // Admin icon
              Container(
                padding:
                const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: creamColor,
                  borderRadius:
                  BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: goldColor
                          .withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.admin_panel_settings,
                  size: 70,
                  color: blackColor,
                ),
              ),

              const SizedBox(height: 30),

              // Title
              Text(
                'Admin Login',
                style:
                GoogleFonts.playfairDisplay(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: whiteColor,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Crave Quest Control Panel',
                style: GoogleFonts.lato(
                  fontSize: 14,
                  color: greyColor,
                ),
              ),

              const SizedBox(height: 40),

              // Email field
              TextField(
                controller: _emailController,
                keyboardType:
                TextInputType.emailAddress,
                style: GoogleFonts.lato(
                    color: whiteColor),
                decoration: InputDecoration(
                  labelText: 'Admin Email',
                  labelStyle: GoogleFonts.lato(
                      color: greyColor),
                  prefixIcon: const Icon(
                    Icons.email_outlined,
                    color: goldColor,
                  ),
                  filled: true,
                  fillColor:
                  whiteColor.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(12),
                    borderSide:
                    const BorderSide(
                        color: goldColor),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Password field
              TextField(
                controller: _passwordController,
                obscureText: _hidePassword,
                style: GoogleFonts.lato(
                    color: whiteColor),
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: GoogleFonts.lato(
                      color: greyColor),
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: goldColor,
                  ),
                  filled: true,
                  fillColor:
                  whiteColor.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(12),
                    borderSide:
                    const BorderSide(
                        color: goldColor),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _hidePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: goldColor,
                    ),
                    onPressed: () => setState(
                            () => _hidePassword =
                        !_hidePassword),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Login button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : _login,
                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor: goldColor,
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                          12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                      color: blackColor)
                      : Text(
                    'LOGIN AS ADMIN',
                    style: GoogleFonts.lato(
                      fontSize: 16,
                      fontWeight:
                      FontWeight.bold,
                      color: blackColor,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}