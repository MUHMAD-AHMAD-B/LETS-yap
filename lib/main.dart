import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:yapping/views/splash_screen.dart';
import 'firebase_options.dart';

// Declare mq as a global variable to store screen size
late Size mq;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp( // Initialize Firebase
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Initialize Firebase before runApp()

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky); // Set full-screen immersive mode
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]); // Lock portrait orientation

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        // Initialize mq here, where MediaQuery is available
        mq = MediaQuery.of(context).size;

        return MaterialApp(
          title: 'Yap App',
          theme: ThemeData(
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              titleTextStyle: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
              backgroundColor: Colors.white,
              iconTheme: IconThemeData(color: Colors.black),
            ),
            useMaterial3: true,
          ),
          debugShowCheckedModeBanner: false,
          home: const splashScreen(), // Replace with your splash screen widget
        );
      },
    );
  }
}
