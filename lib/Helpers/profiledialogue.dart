import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/main.dart';
import 'package:yapping/model/userdata.dart';
import 'package:yapping/views/view_user_profile.dart';

class ProfileDialogue extends StatefulWidget {
  const ProfileDialogue({super.key, required this.user});
  final UserD user;

  @override
  State<ProfileDialogue> createState() => _ProfileDialogueState();
}

class _ProfileDialogueState extends State<ProfileDialogue> {
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();

    // Use user's existing image first
    _profileImageUrl = widget.user.image;

    // If it's the logged-in user, fetch the latest profile image
    if (widget.user.id == Apis.user.uid) {
      _fetchProfileImage();
    }
  }

  // Fetch Profile Image from Firestore (Only for logged-in user)
  Future<void> _fetchProfileImage() async {
    final fetchedUrl = await Apis.getProfilePicture();

    if (fetchedUrl != null && fetchedUrl.isNotEmpty) {
      setState(() {
        _profileImageUrl = fetchedUrl;
      });
    } else {
      log("Failed to fetch profile picture");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
    contentPadding: EdgeInsets.zero ,
      backgroundColor: Colors.blueGrey.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: SizedBox(
        height: mq.height * .35,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(left:10,top:10),
              child: Text(widget.user.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 20,
                  )),
            ),
            Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(mq.height * .2),
                  child: CachedNetworkImage(
                    height: mq.height * .24,
                    fit: BoxFit.cover,
                    imageUrl: _profileImageUrl ?? widget.user.image,
                    placeholder: (context, url) =>
                        const CircularProgressIndicator(),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.person, size: 60),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => UserProfile(user:widget.user)));
                  },
                  icon: Icon(
                    Icons.info_outline,
                    color: Colors.blue,
                    size: 35,
                  )),
            )
          ],
        ),
      ),
    );
  }
}
