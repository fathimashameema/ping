import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ping/providers/simple_providers.dart';
import 'package:ping/utils/colors.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 30,
        toolbarHeight: height * 0.2,
        backgroundColor: secondaryTheme,
        title: Row(
          children: [
            Icon(
              Icons.messenger_outline_rounded,
              color: Colors.white,
              size: 50,
            ),
            SizedBox(width: 5),
            Text(
              'Ping',
              style: TextStyle(
                fontSize: 50,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actionsPadding: EdgeInsets.only(right: 20),
        actions: [
          IconButton(
            onPressed: () async {
              try {
                await FirebaseAuth.instance.signOut();
                ref.read(loadingProvider.notifier).state = false;
              } on FirebaseAuthException catch (e) {
                log(e.toString());
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.message ?? 'Logout Failed to complete'),
                  ),
                );
              }
            },
            icon: Icon(Icons.logout, size: 30, color: Colors.white),
          ),
        ],
      ),
      body: Center(child: Text('Home screen')),
    );
  }
}
