import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mylaptopharbor/admin/dashboardscreen.dart';


import 'package:mylaptopharbor/home_screen.dart';
import 'package:mylaptopharbor/loginscreen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Laptop Harbor',
      home: FirebaseAuth.instance.currentUser == null
          ? LoginScreen()
          : FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .get(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return  Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData && snapshot.data!.exists) {
            String role = (snapshot.data!.data() as Map)['role'] ?? 'user';
            return role == 'admin' ? AdminDashboardScreen() : Homescreen();
          }

          return LoginScreen();
        },
      ),
    );
  }
}