import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/image_service.dart';
import 'dart:io';

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final contact = ModalRoute.of(context)!.settings.arguments as Contact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Profile Image
                CircleAvatar(
                  radius: 80,
                  backgroundColor: Colors.deepPurple[100],
                  onBackgroundImageError: !ImageService.isValidImagePath(contact.imagePath)
                      ? null
                      : (exception, stackTrace) {
                          // Handle broken image
                        },
                  backgroundImage: ImageService.isValidImagePath(contact.imagePath)
                      ? FileImage(File(contact.imagePath))
                      : null,
                  child: !ImageService.isValidImagePath(contact.imagePath)
                      ? Icon(
                          Icons.person,
                          size: 80,
                          color: Colors.deepPurple[400],
                        )
                      : null,
                ),
                const SizedBox(height: 30),
                // Name
                Text(
                  contact.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                // Phone
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.phone, color: Colors.deepPurple),
                    const SizedBox(width: 10),
                    Text(
                      contact.phoneNumber,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}