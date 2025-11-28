import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ping/providers/simple_providers.dart';
import 'package:ping/screens/add_profile_screen.dart';
import 'package:ping/screens/home_screen.dart';
import 'package:ping/utils/colors.dart';
import 'package:ping/utils/images.dart';
import 'package:ping/widgets/custom_elevated_button.dart';
import 'package:ping/widgets/custom_text_field.dart';

final _firebase = FirebaseAuth.instance;

class Authentication extends ConsumerStatefulWidget {
  const Authentication({super.key});

  @override
  ConsumerState<Authentication> createState() => _AuthenticationState();
}

class _AuthenticationState extends ConsumerState<Authentication> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void onSubmitSignup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    try {
      ref.read(loadingProvider.notifier).state = true;
      final userCredentials = await _firebase.createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );

      log(userCredentials.user.toString());
      // if (!mounted) {
      //   return;
      // }
      // Navigator.of(context).pushAndRemoveUntil(
      //   MaterialPageRoute(builder: (ctx) => AddProfileScreen()),
      //   (Route<dynamic> route) => false,
      // );
      ref.read(loadingProvider.notifier).state = false;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Email already exist")));
      } else {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'AUthentication failed')),
        );
      }
    } finally {
      ref.read(loadingProvider.notifier).state = false;
    }
    _emailController.clear();
    _passwordController.clear();
  }

  void onSubmitLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    try {
      ref.read(loadingProvider.notifier).state = true;

      final userCredentials = await _firebase.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );

      log(userCredentials.user.toString());
      // if (!mounted) {
      //   return;
      // }
      // Navigator.of(context).pushAndRemoveUntil(
      //   MaterialPageRoute(builder: (ctx) => HomeScreen()),
      //   (Route<dynamic> route) => false,
      // );
    } on FirebaseAuthException catch (e) {
      log(e.code);
      if (e.code == 'invalid-credential') {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Incorrect Email or Password')));
      } else {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'AUthentication failed')),
        );
      }
    } finally {
      ref.read(loadingProvider.notifier).state = false;
    }
    _emailController.clear();
    _passwordController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final passVisible = ref.watch(passwordVisibilityProvider);
    final isLogin = ref.watch(loginCheckProvider);
    final isLoading = ref.watch(loadingProvider);
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    log(isLoading.toString());

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40.0,
                    vertical: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        pingLogo,
                        width: width * 0.4,
                        height: height * 0.3,
                        color: secondaryTheme,
                      ),

                      CustomTextField(
                        keyBoard: TextInputType.emailAddress,
                        controller: _emailController,
                        hint: 'Email',
                        validator: (val) {
                          final regex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');

                          if (val == null || val.trim().isEmpty) {
                            return "Enter your email";
                          } else if (!regex.hasMatch(val)) {
                            return 'Enter a valid Email';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20),
                      CustomTextField(
                        suffix: IconButton(
                          onPressed: () {
                            ref
                                .read(passwordVisibilityProvider.notifier)
                                .state = !passVisible;
                          },
                          icon: Icon(
                            size: 18,
                            passVisible
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                        obscureText: passVisible,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return "Enter the Password";
                          } else if (val.trim().length < 6) {
                            return 'Password must be more than 6 characters';
                          }
                          return null;
                        },
                        controller: _passwordController,
                        hint: 'Password',
                      ),
                      SizedBox(height: 8),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            isLogin
                                ? "Don't have an account?"
                                : 'alread have an account?',
                          ),
                          SizedBox(width: 10),
                          GestureDetector(
                            onTap: () {
                              ref.read(loginCheckProvider.notifier).state =
                                  !isLogin;
                            },
                            child: Text(
                              isLogin ? 'Create an accound' : 'Login',
                              style: TextStyle(
                                color: secondaryTheme,
                                decoration: TextDecoration.underline,
                                decorationColor: themeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      CustomElevatedButton(
                        title: isLogin ? 'Log In' : 'Sign In',
                        onTap: isLogin ? onSubmitLogin : onSubmitSignup,
                        child:
                            isLoading
                                ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black,
                                  ),
                                )
                                : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
