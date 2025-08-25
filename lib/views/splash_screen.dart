
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/views/home_screen.dart';

import 'auth/loginScreen.dart';

class splashScreen extends StatefulWidget {
  const splashScreen({super.key});

  @override
  State<splashScreen> createState() => _splashScreen();
}

class _splashScreen extends State<splashScreen> {

  @override
  void initState(){
    super.initState();
    Future.delayed(Duration(seconds: 2),() {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      //exitfullscreen
      SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(systemNavigationBarColor: Colors.white, statusBarColor:Colors.white));

      if (Apis.auth.currentUser != null) {
        log('\nUser:${Apis.auth.currentUser!= null}');
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => HomeScreen()));
      }
        else{
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => loginScreen()));
      }

    });
  }
  @override
  Widget build(BuildContext context) {
    var mq = MediaQuery.of(context).size;
    return Scaffold(
        appBar: AppBar(
          title: Text("Welcome to Lets Yapp"),
        ),
        body: Stack(
          children: [
            AnimatedPositioned(
                top:mq.height*.15,
                right:  mq.width * .25,
                width: mq.width* .5,
                child: Image.asset("assets/loginsicon.png"), duration: Duration(seconds: 1)),

            Positioned(
                bottom: mq.height * .15,
                width: mq.width,
                child:Text("Made by Ahmad 😎",textAlign: TextAlign.center,style: TextStyle(fontSize: 23,color:Colors.black87)
                ))],
        ));
  }
}
