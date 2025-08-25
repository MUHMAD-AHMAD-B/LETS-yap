
import 'dart:developer';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/Helpers/dialogs.dart';

import '../home_screen.dart';
class loginScreen extends StatefulWidget {
  const loginScreen({super.key});

  @override
  State<loginScreen> createState() => _loginScreenState();
}

class _loginScreenState extends State<loginScreen> {
  bool _animate = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(microseconds: 500), () {
      setState(() {
        _animate = true;
      });
    });
  }

  googlebtn() {
    Dialogs.showProgressBar(context);
    _signInWithGoogle().then((user) async {
      Navigator.pop(context);
      if (user != null) {
        log('\nUser:${user.user}');
        print("User signed in successfully: ${user}");
        if ((await Apis.userExists())) {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => HomeScreen()));
        }
        else {
         await Apis.createUser().then((value) {
           Navigator.pushReplacement(
               context, MaterialPageRoute(builder: (_) => HomeScreen()));
         });
        }

      } });
  }

  Future<UserCredential?> _signInWithGoogle() async {
    try { // Trigger the authentication flow
      await InternetAddress.lookup("google.com");
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      // Obtain the auth details from the request
      final GoogleSignInAuthentication? googleAuth = await googleUser
          ?.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth?.accessToken,
        idToken: googleAuth?.idToken,
      );

      // Once signed in, return the UserCredential
      return await Apis.auth.signInWithCredential(credential);
    }
    catch (e) {
      log("Google sign in failed: $e");
      Dialogs.showSnackbar(context, "something went wrong, Check internet");
    }
    return null;
  }

    @override
    Widget build(BuildContext context) {
      var mq = MediaQuery
          .of(context)
          .size;
      return Scaffold(
          appBar: AppBar(
            title: Text("Welcome to Lets Yapp"),
          ),
          body: Stack(
            children: [
              AnimatedPositioned(
                  top: mq.height * .15,
                  right: _animate ? mq.width * .25 : -mq.width * .5,
                  width: mq.width * .5,
                  child: Image.asset("assets/loginsicon.png"),
                  duration: Duration(seconds: 1)),

              Positioned(
                  bottom: mq.height * .15,
                  left: mq.width * .05,
                  width: mq.width * .9,
                  height: mq.height * .05,
                  child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 219, 255, 178),
                          shape: StadiumBorder()
                          ,
                          elevation: 1),
                      onPressed: () {
                        //Navigate to home page
                        googlebtn();
                      },
                      icon: Image.asset(
                          "assets/google.png", height: mq.height * .04),
                      label: RichText(text: TextSpan(
                          style: TextStyle(color: Colors.black, fontSize: 19),
                          children: [
                            TextSpan(text: "login with"),
                            TextSpan(text: " Google",
                                style: TextStyle(fontWeight: FontWeight.w500))
                          ]))
                  ))
            ],
          ));
    }
  }

