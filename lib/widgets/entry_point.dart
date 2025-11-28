import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ping/providers/authentication_provider.dart';
import 'package:ping/screens/add_profile_screen.dart';
import 'package:ping/screens/authentication.dart';
import 'package:ping/screens/home_screen.dart';

class EntryPoint extends ConsumerWidget {
  const EntryPoint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return authState.when(
      data:
          (user) =>
              user == null
                  ? Authentication()
                  : user.photoURL == null
                  ? AddProfileScreen(user.uid)
                  : HomeScreen(),
      loading: () => Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}
