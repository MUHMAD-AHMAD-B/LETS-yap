import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/Helpers/dateutil.dart';
import 'package:yapping/main.dart';
import 'package:yapping/model/userdata.dart';

class UserProfile extends StatefulWidget {
  final UserD user;

  const UserProfile({super.key, required this.user});

  @override
  State<UserProfile> createState() => _UserProfile();
}

class _UserProfile extends State<UserProfile> {
  String? _profileImageUrl;
  String? about; // Store updated about text

  @override
  void initState() {
    super.initState();

    // Use user's existing image and about first
    _profileImageUrl = widget.user.image;
    about = widget.user.about;

    // Fetch the latest user info
    _fetchUserInfo();
  }

  /// Fetch the latest user info from Firestore
  Future<void> _fetchUserInfo() async {
    final userStream = Apis.getuserinfo(widget.user);

    userStream.listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final updatedUser = UserD.fromJson(snapshot.docs.first.data());

        setState(() {
          _profileImageUrl = updatedUser.image;
          about = updatedUser.about; // Update about dynamically
        });
      } else {
        log("User data not found in Firestore");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: Text(widget.user.name)),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: mq.width * .26),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: mq.height * .03),

                // Profile Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(mq.height * .1),
                  child: CachedNetworkImage(
                    width: mq.height * .2,
                    height: mq.height * .2,
                    fit: BoxFit.cover,
                    imageUrl: _profileImageUrl ?? widget.user.image,
                    placeholder: (context, url) =>
                    const CircularProgressIndicator(),
                    errorWidget: (context, url, error) =>
                    const Icon(Icons.person, size: 60),
                  ),
                ),
                SizedBox(height: mq.height * .045),

                // User Email
                Text(
                  widget.user.email,
                  style: const TextStyle(color: Colors.black87, fontSize: 14),
                  maxLines: 1,
                ),
                SizedBox(height: mq.height * .001),

                // User About Section (Updated Dynamically)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "About: ",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                        fontSize: 14,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        about?.isNotEmpty == true
                            ? about!
                            : "No information available",
                        style: const TextStyle(color: Colors.black54, fontSize: 14),
                        maxLines: null,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: mq.height * .40),

                // Joined Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Joined On: ",
                      style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                          fontSize: 14),
                    ),
                    Text(
                      dateUtil.getFormattedDate(time: widget.user.createdAt),
                      style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                          fontSize: 14),
                    ),
                  ],
                ),
                SizedBox(height: mq.height * .4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
