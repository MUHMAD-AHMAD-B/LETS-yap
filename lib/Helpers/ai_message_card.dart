import 'package:cached_network_image/cached_network_image.dart';
import 'package:lottie/lottie.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/model/message.dart';

import '../main.dart';
import 'package:flutter/material.dart';


class AiMessageCard extends StatelessWidget {
  final AiMessage message;
  final List<dynamic> list;
  final dynamic widget;

  const AiMessageCard({super.key, required this.message, required this.list, this.widget});

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(15);


    return message.msgType == MessageType.bot

    //bot
        ? Row(children: [
      const SizedBox(width: 6),

      CircleAvatar(
        radius: 18,
        backgroundColor: Colors.white,
        child: Image.asset('assets/loginsicon.png', width: 24),
      ),

      //
      Container(
        constraints: BoxConstraints(maxWidth: mq.width * .6),
        margin: EdgeInsets.only(
            bottom: mq.height * .02, left: mq.width * .02),
        padding: EdgeInsets.symmetric(
            vertical: mq.height * .01, horizontal: mq.width * .02),
        decoration: BoxDecoration(
            border: Border.all(color: Colors.blue),
            borderRadius: const BorderRadius.only(
                topLeft: r, topRight: r, bottomRight: r)),
        child: message.msg.isEmpty
            ? Lottie.asset('assets/Ai-Animate.json', width: 35)
            : Text(message.msg, textAlign: TextAlign.center),
      )
    ])

    //user
        : Row(mainAxisAlignment: MainAxisAlignment.end, children: [
      //
      Container(
          constraints: BoxConstraints(maxWidth: mq.width * .6),
          margin: EdgeInsets.only(
              bottom: mq.height * .02, right: mq.width * .02),
          padding: EdgeInsets.symmetric(
              vertical: mq.height * .01, horizontal: mq.width * .02),
          decoration: BoxDecoration(
              border: Border.all(color: Colors.green),
              borderRadius: const BorderRadius.only(
                  topLeft: r, topRight: r, bottomLeft: r)),
          child: Text(
            message.msg,
            textAlign: TextAlign.center,
          )),

      FutureBuilder<String?>(
        future: Apis.getProfilePicture(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const CircularProgressIndicator(); // Show a loader while fetching data
          }

          final imageUrl = snapshot.data;
          return ClipRRect(
            borderRadius: BorderRadius.circular(mq.height * .15),
            child: CachedNetworkImage(
              width: mq.height * 0.055,
              height: mq.height * 0.055,
              imageUrl: imageUrl ??
                  'https://via.placeholder.com/150',
              // Fallback if imageUrl is null
              errorWidget: (context, url, error) => const Icon(Icons.person),
            ),
          );
        },
      ),

      const SizedBox(width: 6),
    ]);
  }}