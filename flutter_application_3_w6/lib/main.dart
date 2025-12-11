import 'package:flutter/material.dart';
import 'contact.dart';
import 'ScreenArguments.dart';
import 'secondScreen.dart';
import 'AddPerson.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      initialRoute: '/',
      routes: {
        '/': (context) => const MyHomePage(),
        '/second': (context) => const SecondScreen(),
        '/addPerson': (context) => const AddPerson(),
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // removed home to avoid conflict with initialRoute
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Contact> contactList = [
    Contact("Ahmad-aduwa Da-oh", "092-370-7727", "assets/images/ahmad.jpg"),
    Contact("Thanakrit Pakkothanang ", "065-242-6896", "assets/images/thankrit.gif"),
    Contact("Niti Singchao", "096-226-3843", "assets/images/niti.jpg"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact App"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
         actions: [
           IconButton(
            onPressed: () async {
              final result = await Navigator.pushNamed(context, '/addPerson');
              
              if (result != null && result is Map<String, dynamic>) {
                setState(() {
                  contactList.add(
                    Contact(
                      result['name'],
                      result['phoneNumber'],
                      "assets/images/profile.jpg", // default image
                    ),
                  );
                });
              }
            },
            icon: const Icon(Icons.add),
          ),
         ],
      ),
      body: ListView.builder(
        itemCount: contactList.length,
        itemBuilder: (BuildContext context, int index) {
          Contact contact = contactList[index];
          return ListTile(
            leading: CircleAvatar(
              radius: 24,
              backgroundImage: AssetImage(contact.imagePath),
              backgroundColor: Colors.transparent,
            ),
            title: Text(contact.name),
            subtitle: Text(contact.phoneNumber),
            trailing: IconButton(
              icon: const Icon(
                Icons.account_circle,
                color: Colors.blue,   
                size: 32,          
              ),
              onPressed: () {
            
                Navigator.pushNamed(
                  context,
                  '/second',
                  arguments: contact, 
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class ExtractArgumentsScreen extends StatelessWidget {
  const ExtractArgumentsScreen({super.key});

  static const routeName = '/extractArguments';

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as ScreenArguments;

    return Scaffold(
      appBar: AppBar(
        title: Text(args.title),
      ),
      body: Center(
        child: Text(args.message),
      ),
    );
  }
}