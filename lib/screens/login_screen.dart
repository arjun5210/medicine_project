import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:noviindusproject/authentication_bloc/bloc/auth_bloc.dart';
import 'package:noviindusproject/paitent_bloc/bloc/patient_bloc.dart';
import 'package:noviindusproject/screens/patient_list_screen.dart';
import '../repository/patient_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _checkingLogin = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("authToken");
    if (token != null && token.isNotEmpty) {
      _navigateToPatientList(token);
    } else {
      setState(() => _checkingLogin = false);
    }
  }

  Future<void> _saveLogin(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("authToken", token);
  }

  void _navigateToPatientList(String token) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RepositoryProvider(
          create: (_) => PatientRepository(token),
          child: BlocProvider(
            create: (context) => PatientBloc(context.read<PatientRepository>()),
            child: PatientListScreen(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingLogin) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) async {
            if (state is AuthSuccess) {
              final token = state.token;
              await _saveLogin(token);
              _navigateToPatientList(token);
            } else if (state is AuthFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            return Expanded(
              child: ListView(
                children: [
                  Container(
                    height: 190,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          "assets/images/logos.jpg",
                          fit: BoxFit.cover,
                        ),

                        BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
                          child: Container(color: Colors.black.withOpacity(0)),
                        ),

                        Center(
                          child: Image.asset(
                            "assets/images/actual_logo.png",
                            height: 80,
                            width: 80,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 70),

                  // Title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "Login Or Register To Book",
                              style: GoogleFonts.manrope(
                                fontSize: 33,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              "Your Appoinments",
                              style: GoogleFonts.manrope(
                                fontSize: 33,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 50),
                  Padding(
                    padding: const EdgeInsets.only(left: 25, bottom: 5),
                    child: Row(
                      children: [
                        Text("Email", style: GoogleFonts.manrope(fontSize: 18)),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: TextField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        fillColor: Color.fromRGBO(217, 217, 217, 0.25),
                        filled: true,
                        labelText: "Enter your email",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.only(left: 25, bottom: 5),
                    child: Row(
                      children: [
                        Text(
                          "Password",
                          style: GoogleFonts.manrope(fontSize: 18),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        fillColor: Color.fromRGBO(217, 217, 217, 0.25),
                        filled: true,
                        labelText: "Enter password",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 80),

                  // Login button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: state is AuthLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF006837),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              onPressed: () {
                                final username = _usernameController.text
                                    .trim();
                                final password = _passwordController.text
                                    .trim();
                                context.read<AuthBloc>().add(
                                  LoginRequested(username, password),
                                );
                              },
                              child: const Text(
                                "Login",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ),
                  ),

                  const Spacer(),
                  Spacer(),

                  // Terms and Privacy
                  Padding(
                    padding: EdgeInsets.only(top: 80, left: 15, right: 15),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                        ),
                        children: [
                          const TextSpan(
                            text:
                                "By creating or logging into an account you are agreeing with our ",
                          ),
                          TextSpan(
                            text: "Terms and Conditions",
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const TextSpan(text: " and "),
                          TextSpan(
                            text: "Privacy Policy.",
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
