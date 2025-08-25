import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/Helpers/dateutil.dart';
import 'package:yapping/Helpers/profiledialogue.dart';
import 'package:yapping/main.dart';
import 'package:yapping/model/message.dart';
import 'package:yapping/model/userdata.dart';
import 'package:yapping/views/ChatScreen.dart';

class UserChats extends StatefulWidget {
  final UserD user;

  const UserChats({super.key, required this.user});

  @override
  State<UserChats> createState() => _UserChatsState();
}

class _UserChatsState extends State<UserChats> {
  Message? _message;

  @override
  Widget build(BuildContext context) {
    return Card(
        margin: EdgeInsets.symmetric(horizontal: mq.width * 0.04, vertical: 4),
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: InkWell(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(user: widget.user),
                  ));
            },
            child: StreamBuilder(
                stream: Apis.getlastMessages(widget.user),
                builder: (context, snapshot) {
                  final data = snapshot.data?.docs;
                  final list = data
                      ?.map((e) => Message.fromJson(e.data()))
                      .toList() ??
                      [];
                  if (list.isNotEmpty) {
                    _message = list[0];
                  }

                  // Debugging Logs
                  if (_message != null) {
                    log('Original Timestamp: ${_message!.sent}');
                    final DateTime sentDateTime = DateTime.fromMicrosecondsSinceEpoch(int.parse(_message!.sent)).toLocal();
                    log('Converted to Local Time: $sentDateTime');
                  }

                  return ListTile(
                    trailing: _message == null
                        ? null
                        : _message!.read.isEmpty &&
                        _message!.fromId != Apis.user.uid
                        ? Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                          color: Colors.greenAccent.shade400,
                          borderRadius: BorderRadius.circular(10)),
                    )
                        : Text(
                      dateUtil.getLastMessageTime(
                          context: context,
                          time: _message!.sent),
                      style: const TextStyle(color: Colors.black54),
                    ),
                    title: Text(widget.user.name),
                    subtitle: Text(
                      _message != null
                          ? _message!.type == Type.image
                          ? "Image"
                          : _message!.message
                          : widget.user.about,
                      maxLines: 1,
                    ),
                    leading: InkWell(
                      onTap: (){
                        showDialog(context: (context), builder:(_)=> ProfileDialogue(user: widget.user,));
                      },
                      child: ClipRRect(

                        borderRadius: BorderRadius.circular(mq.height * .1),
                        child: CachedNetworkImage(
                          width: mq.height * 0.055,
                          height: mq.height * 0.055,
                          imageUrl: widget.user.image,
                          errorWidget: (context, url, error) =>
                          const Icon(Icons.person),
                        ),
                      ),
                    ),
                  );
                })));
  }
}
