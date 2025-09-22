import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:notes_app_flutter/filter.dart';
import 'package:notes_app_flutter/home.dart';
import 'package:notes_app_flutter/screens/auth/login.dart';
import 'package:notes_app_flutter/screens/auth/signup.dart';
import 'package:notes_app_flutter/screens/categories/add.dart';
//import 'package:firebase_app_check/firebase_app_check.dart';


void main() async{
  WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(
 
);
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
   //Initialize App Check
//await FirebaseAppCheck.instance.activate(
    // For debug builds
//androidProvider: AndroidProvider.debug,
    // For release builds, use:
    // androidProvider: AndroidProvider.playIntegrity,
//);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  
@override
  void initState() {
    FirebaseAuth.instance
  .authStateChanges()
  .listen((User? user) {
    if (user == null) {
      print('User is currently signed out!');
    } else {
      print('User is signed in!');
    }
  });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[100],
          titleTextStyle: TextStyle(
            color: Colors.orangeAccent,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(
            color: Colors.orangeAccent
          ),
        )
      ),
     debugShowCheckedModeBanner: false,
     home:FirebaseAuth.instance.currentUser != null && 
     FirebaseAuth.instance.currentUser!.emailVerified ? Home(): Login(),
     //FilterFirestore(),
     
  routes: {
    "signup" : (context) => Signup(),
    "login" : (context) => Login(),
    "home" : (context) => Home(),
    "add_category" : (context) => AddCategory(),

  },
    );
  }
}

