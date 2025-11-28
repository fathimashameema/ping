import 'dart:developer';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ping/providers/authentication_provider.dart';
import 'package:ping/utils/colors.dart';
import 'package:ping/widgets/custom_elevated_button.dart';

class AddProfileScreen extends ConsumerWidget {
  AddProfileScreen(this.uid, {super.key});
  final String uid;
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> pickImage(WidgetRef ref) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 50,
        maxWidth: 150,
      );

      if (picked == null) return;

      ref.read(profileImageProvider.notifier).state = File(picked.path);
    } catch (e) {
      log(e.toString());
    }
  }

  void onSubmit(WidgetRef ref, BuildContext context) async {
    try {
      final pickedImage = ref.read(profileImageProvider);

      if (pickedImage == null) {
        log("No image selected");
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Take image')));
        return;
      }
      log("Picked file exists: ${File(pickedImage.path).existsSync()}");

      final storedProfile = FirebaseStorage.instance
          .ref()
          .child('user_profile')
          .child('$uid.jpg');
      log(storedProfile.fullPath);

      final putfile = await storedProfile.putFile(pickedImage);
      log("Upload complete: ${putfile.bytesTransferred}");

      final imageUrl = await storedProfile.getDownloadURL();
      log(imageUrl);
    } catch (e) {
      log(e.toString());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pickedImage = ref.watch(profileImageProvider);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 30),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Add your profile photo', style: TextStyle(fontSize: 16)),
              SizedBox(height: 20),
              GestureDetector(
                onTap: () => pickImage(ref),
                child: CircleAvatar(
                  radius: 80,
                  backgroundColor: secondaryTheme,
                  foregroundColor: Colors.black,
                  backgroundImage:
                      pickedImage != null ? FileImage(pickedImage) : null,
                  child:
                      pickedImage == null
                          ? Icon(Icons.photo_camera, size: 30)
                          : null,
                ),
              ),
              SizedBox(height: 40),

              CustomElevatedButton(
                title: 'Submit',
                onTap: () {
                  log('submit clicked');
                  onSubmit(ref, context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
