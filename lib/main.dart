import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_local_database/ui/create_user.dart';
import 'package:firebase_local_database/ui/google_map_screen.dart';
import 'package:firebase_local_database/ui/user_data_screen.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: MapSample(),
    );
  }
}

// class MyHomePage extends StatefulWidget {
//   const MyHomePage({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }
//
// class _MyHomePageState extends State<MyHomePage> {
//   Future<void> addUser(String name, String email, int age) {
//     CollectionReference users = FirebaseFirestore.instance.collection('users');
//
//     return users.add({
//       'name': name,
//       'email': email,
//       'age': age,
//     })
//         .then((value) => print("User added successfully!"))
//         .catchError((error) => print("Failed to add user: $error"));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(backgroundColor: Theme.of(context).colorScheme.inversePrimary, title: Text(widget.title)),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: <Widget>[const Text('You have pushed the button this many times:')],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           addUser('John', 'john@gmail.com', 50);
//         },
//         tooltip: 'Increment',
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }
