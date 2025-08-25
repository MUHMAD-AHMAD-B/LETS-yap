import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/Helpers/dialogs.dart';
import 'package:yapping/Widgets/userchat.dart';
import 'package:yapping/main.dart';
import 'package:yapping/model/userdata.dart';
import 'package:yapping/views/ai_screen.dart';
import 'package:yapping/views/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<UserD> list = [];
  final List<UserD> Searchlist = [];
  bool _issearching = false;

  @override
  void initState() {
    super.initState();

    Apis.getSelfInfo();
    SystemChannels.lifecycle.setMessageHandler((message) {
      if (Apis.auth.currentUser != null) {
        if (message.toString().contains("resume")) {
          Apis.updateActiveStatus(true);
        }
        if (message.toString().contains("pause")) {
          Apis.updateActiveStatus(false);
        }
      }
      return Future.value(message);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: WillPopScope(
        onWillPop: () {
          if (_issearching) {
            setState(() {
              _issearching = false;
            });
            return Future.value(false);
          } else {
            return Future.value(true);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: _issearching
                ? TextField(
                decoration: InputDecoration(
                  hintText: 'Search for Users',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
                style: TextStyle(fontSize: 16),
                onChanged: (value) {
                  setState(() {
                    Searchlist.clear();
                    for (var i in list) {
                      if (i.name
                          .toLowerCase()
                          .contains(value.toLowerCase()) ||
                          i.email
                              .toLowerCase()
                              .contains(value.toLowerCase())) {
                        Searchlist.add(i);
                      }
                    }
                  });
                })
                : Text("Lets Yapp"),
            leading:  IconButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => AiScreen()));
                },
                icon: const Icon(Icons.all_inclusive,color: Colors.purple,)),
            actions: [
              IconButton(
                  onPressed: () {
                    setState(() {
                      _issearching = !_issearching;
                    });
                  },
                  icon: Icon(_issearching
                      ? CupertinoIcons.clear_thick_circled
                      : Icons.search)),
              IconButton(
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                ProfileScreen(user: Apis.me)));
                  },
                  icon: const Icon(Icons.more_vert)),
            ],
          ),
          floatingActionButton: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FloatingActionButton(
              onPressed: () async {
                _adduserdialogue();
              },
              child: const Icon(Icons.add_comment_outlined),
            ),
          ),
          body: StreamBuilder(
              stream: Apis.getMyUsersId(),
              builder: (context, snapshot) {
                switch (snapshot.connectionState) {
                  case ConnectionState.waiting:
                  case ConnectionState.none:
                  case ConnectionState.active:
                  case ConnectionState.done:
                    final ids = snapshot.data?.docs.map((e) => e.id).toList() ?? [];
                    if (ids.isEmpty) {
                      return const Center(
                          child: Text(
                            "Start Yapping!",
                            style: TextStyle(fontSize: 30),
                          ));
                    }
                    return StreamBuilder(
                      stream: Apis.getAllUsers(ids),
                      builder: (context, snapshot) {
                        switch (snapshot.connectionState) {
                          case ConnectionState.waiting:
                          case ConnectionState.none:
                            return const Center(
                                child: CircularProgressIndicator());
                          case ConnectionState.active:
                          case ConnectionState.done:
                            final data = snapshot.data?.docs;
                            list = data
                                ?.map((e) => UserD.fromJson(e.data()))
                                .toList() ??
                                [];

                            if (list.isNotEmpty) {
                              return ListView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  padding:
                                  EdgeInsets.only(top: mq.height * .01),
                                  itemCount: _issearching
                                      ? Searchlist.length
                                      : list.length,
                                  itemBuilder: (context, index) {
                                    return UserChats(
                                      user: _issearching
                                          ? Searchlist[index]
                                          : list[index],
                                    );
                                  });
                            } else {
                              return const Center(
                                child: Text(
                                  "Start Yapping!",
                                  style: TextStyle(
                                    fontSize: 30,
                                  ),
                                ),
                              );
                            }
                        }
                      },
                    );
                }
              }),
        ),
      ),
    );
  }

  void _adduserdialogue() {
    String email = "";

    showDialog(
        context: context,
        builder: (_) => AlertDialog(
          contentPadding: const EdgeInsets.only(
              left: 24, right: 24, top: 20, bottom: 10),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20))),
          title: Row(
            children: [
              const Icon(
                Icons.person_add_outlined,
                color: Colors.blue,
                size: 28,
              ),
              const Text(' Add someone to Yap?!',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 19.2))
            ],
          ),
          content: TextFormField(
            maxLines: null,
            onChanged: (value) => email = value,
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.email_outlined, color: Colors.blue),
                hintText: "Email???",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(15)))),
          ),
          actions: [
            MaterialButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.blue, fontSize: 16),
                )),
            MaterialButton(
                onPressed: () async {
                  Navigator.pop(context);
                  if (email.isNotEmpty) {
                    await Apis.adduser(email).then((Value) {
                      if (!Value) {
                        Dialogs.showSnackbar(
                            context, "User does not Exist ;(");
                      } else {
                        Dialogs.showSnackbar(
                            context, "User added successfully!!!");
                      }
                    });
                  }
                },
                child: const Text(
                  'Add',
                  style: TextStyle(color: Colors.blue, fontSize: 16),
                ))
          ],
        ));
  }
}
