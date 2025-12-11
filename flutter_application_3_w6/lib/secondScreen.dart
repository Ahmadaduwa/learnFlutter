import 'package:flutter/material.dart';
import 'contact.dart'; 

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final contact = ModalRoute.of(context)!.settings.arguments as Contact;

    return Scaffold(
 
      appBar: AppBar(
        title: const Text("Second Screen"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
     
      body: Column(
        children: [
          Image.asset(contact.imagePath, width: 200, height: 200), 
          Text(contact.name),
          Text(contact.phoneNumber),
        ],
      ),
    );
  }
}