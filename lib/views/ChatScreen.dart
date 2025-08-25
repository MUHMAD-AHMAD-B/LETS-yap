import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/Helpers/dateutil.dart';
import 'package:yapping/Helpers/messagecard.dart';
import 'package:yapping/main.dart';
import 'package:yapping/model/message.dart';
import 'package:yapping/model/userdata.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:yapping/views/view_user_profile.dart';

class ChatScreen extends StatefulWidget {
  final UserD user;
  const ChatScreen({super.key, required this.user});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  bool _showEmoji = false;
  bool _isUploading = false; // State to track if an image is being uploaded
  List<Message> _list = [];

  @override
  void initState() {
    super.initState();
    Apis.updateActiveStatus(true); // Mark user as online when opening chat
  }

  @override
  void dispose() {
    Apis.updateActiveStatus(false); // Mark user as offline when exiting chat
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  Future<void> _pickAndSendImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _isUploading = true; // Start uploading
        });

        // Upload and send the image
        await Apis.sendImageMessage(File(image.path), widget.user).then((_) {
          setState(() {
            _isUploading = false; // Stop uploading
          });
        }).catchError((e) {
          setState(() {
            _isUploading = false; // Stop uploading on error
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Image upload failed: $e")),
          );
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (_showEmoji) {
          setState(
                  () =>
              _showEmoji = false); // Close emoji bar when tapping outside
        } else {
          FocusScope.of(context).unfocus(); // Hide keyboard
        }
      },
      child: WillPopScope(
        onWillPop: () {
          if (_showEmoji) {
            setState(() {
              _showEmoji = false; // Close emoji picker on back button press
            });
            return Future.value(false);
          } else {
            return Future.value(true);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            elevation: 0,
            backgroundColor: Colors.white,
            title: _appBar(),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                color: Colors.yellow,
                height: 3,
              ),
            ),
          ),
          backgroundColor: Colors.yellowAccent.shade100,
          body: Column(
            children: [
              Expanded(
                child: StreamBuilder(
                  stream: Apis.getAllMessages(widget.user),
                  builder: (context, snapshot) {
                    final data = snapshot.data?.docs;
                    _list =
                        data?.map((e) => Message.fromJson(e.data())).toList() ??
                            [];
                    _list.sort((a, b) =>
                        int.parse(a.sent).compareTo(int.parse(b.sent)));
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _scrollToBottom();
                    });
                    return _list.isNotEmpty
                        ? ListView.builder(
                      controller: _scrollController,
                      itemCount: _list.length,
                      itemBuilder: (context, index) =>
                          messagecard(message: _list[index]),
                    )
                        : const Center(child: Text("Start The Yapping!"));
                  },
                ),
              ),
              if (_isUploading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(width: 10),
                      Text("Uploading image..."),
                    ],
                  ),
                ),
              _chatInput(),
              if (_showEmoji)
                SizedBox(
                    height: mq.height * .30,
                    child: EmojiPicker(
                        textEditingController:
                        _textController,
                        // pass here the same [TextEditingController] that is connected to your input field, usually a [TextFormField]
                        config: Config(
                          checkPlatformCompatibility: true,
                          emojiViewConfig: EmojiViewConfig(
                            columns: 6,
                            emojiSizeMax: 28 *
                                (Platform == TargetPlatform.android
                                    ? 1.20
                                    : 1.0),
                          ),
                        )))
            ],
          ),
        ),
      ),
    );
  }

  Widget _appBar() {
    return InkWell(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    UserProfile(
                      user: widget.user,
                    )));
      },
      child: StreamBuilder(
          stream: Apis.getuserinfo(widget.user),
          builder: (context, snapshot) {
            final data = snapshot.data?.docs;

            final list =
                data?.map((e) => UserD.fromJson(e.data())).toList() ?? [];
            return Row(
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back, color: Colors.black54),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(mq.height * .15),
                  child: CachedNetworkImage(
                    width: mq.height * 0.055,
                    height: mq.height * 0.055,
                    imageUrl:
                    list.isNotEmpty ? list[0].image : widget.user.image,
                    errorWidget: (context, url, error) =>
                    const Icon(Icons.person),
                  ),
                ),
                SizedBox(width: mq.width * 0.03),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      list.isNotEmpty ? list[0].name : widget.user.name,
                      style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w500),
                    ),
                    Text(
                      list.isNotEmpty
                          ? list[0].isOnline
                          ? 'online'
                          : dateUtil.getLastActiveTime(
                          context: context,
                          lastActive: list[0].lastActive)
                          : dateUtil.getLastActiveTime(
                          context: context,
                          lastActive: widget.user.lastActive),
                      style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            );
          }),
    );
  }

  Widget _chatInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3, left: 3, right: 3),
      child: Row(
        children: [
          Expanded(
            child: Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              elevation: 2,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                // ✅ Align text field properly
                children: [
                  IconButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus(); // Hide keyboard first
                      Future.delayed(const Duration(milliseconds: 100), () {
                        setState(() {
                          _showEmoji = !_showEmoji; // Toggle emoji state
                        });
                      });
                    },
                    icon: Icon(
                      Icons.emoji_emotions,
                      color: _showEmoji
                          ? Colors.orange
                          : Colors.blueAccent, // Change color when active
                    ),
                  ),
                  Expanded(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: mq.height *
                            0.25, // ✅ Prevents excessive expansion
                      ),
                      child: SingleChildScrollView(
                        reverse: true,
                        // ✅ Ensures text stays visible while typing
                        child: TextField(
                          controller: _textController,
                          keyboardType: TextInputType.multiline,
                          maxLines: null,
                          // ✅ Allows the text field to expand
                          minLines: 1,
                          // ✅ Starts with a single line
                          onTap: () {
                            if (_showEmoji) setState(() =>
                            _showEmoji = !_showEmoji);
                          },
                          decoration: const InputDecoration(
                            hintText: "Yap It Away!!!",
                            hintStyle: TextStyle(color: Colors.blueAccent),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _pickAndSendImage(ImageSource.gallery),
                    icon: const Icon(Icons.image, color: Colors.blueAccent),
                  ),
                  IconButton(
                    onPressed: () => _pickAndSendImage(ImageSource.camera),
                    icon: const Icon(
                        Icons.camera_alt, color: Colors.blueAccent),
                  ),
                ],
              ),
            ),
          ),
          MaterialButton(
            elevation: 3,
            onPressed: () {
              if (_textController.text.isNotEmpty) {
                if(_list.isNotEmpty){
                  Apis.sendFirstmessage(widget.user,_textController.text, Type.text );
                  _textController.text = "";
                }else{
                Apis.sendMessage(_textController.text, widget.user ,Type.text);
                _textController.text = "";
              }}
            },
            minWidth: 0,
            child: const Icon(Icons.send, color: Colors.white, size: 30),
            shape: const CircleBorder(),
            color: Colors.lightGreenAccent,
          ),
        ],
      ),
    );
  }
}