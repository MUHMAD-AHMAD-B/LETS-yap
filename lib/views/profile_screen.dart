import 'dart:developer';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/Helpers/dialogs.dart';
import 'package:yapping/main.dart';
import 'package:yapping/model/userdata.dart';
import 'package:yapping/views/auth/loginScreen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfileScreen extends StatefulWidget {
  final UserD user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formkey = GlobalKey<FormState>();
  String? _image; // Local image path
  String _profileImageUrl = ""; // Store updated image URL

  @override
  void initState() {
    super.initState();
    Apis.getSelfInfo();
    _fetchProfileImage();
    // Fetch the profile image URL on init
  }

  // Fetch Profile Image from Firestore
  Future<void> _fetchProfileImage() async {
    final fetchedUrl = await Apis.getProfilePicture();
    if (fetchedUrl != null) {
      setState(() {
        _profileImageUrl = fetchedUrl;
      });
    } else {
      log("Failed to fetch profile picture");
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Profile"),
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.all(8.0),
          child: FloatingActionButton.extended(
            backgroundColor: Colors.redAccent,
            onPressed: () async {
              Dialogs.showProgressBar(context);
              await Apis.updateActiveStatus(false);

              //signout
              await Apis.auth.signOut().then((value) async {
                await GoogleSignIn().signOut().then((value) {
                  Navigator.pop(context);
                  Navigator.pop(context);

                  Apis.auth=FirebaseAuth.instance;

                  Navigator.pushReplacement(
                      context, MaterialPageRoute(builder: (_) => loginScreen()));
                });
              });
            },
            label: Text(
              "Logout",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ),
        body: Form(
          key: _formkey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: mq.width * .1),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: mq.height * .03),
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(mq.height * .1),
                        child: _image != null
                            ? Image.file(
                          File(_image!),
                          width: mq.height * .2,
                          height: mq.height * .2,
                          fit: BoxFit.cover,
                        )
                            : CachedNetworkImage(
                          width: mq.height * .2,
                          height: mq.height * .2,
                          fit: BoxFit.cover,
                          imageUrl: _profileImageUrl.isNotEmpty
                              ? _profileImageUrl
                              : widget.user.image,
                          placeholder: (context, url) =>
                          const CircularProgressIndicator(),
                          errorWidget: (context, url, error) =>
                          const Icon(Icons.person, size: 60),
                        ),
                      ),
                      MaterialButton(
                        onPressed: _showBottomSheet,
                        elevation: 1,
                        shape: const CircleBorder(),
                        color: Colors.white,
                        child: const Icon(
                          Icons.edit_outlined,
                          color: Colors.lightBlue,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: mq.height * .03),
                  Text(
                    widget.user.email,
                    style: const TextStyle(color: Colors.black54, fontSize: 16),
                  ),
                  SizedBox(height: mq.height * .05),
                  TextFormField(
                    initialValue: widget.user.name,
                    onSaved: (val) => Apis.me.name = val ?? "",
                    validator: (val) =>
                    val != null && val.isNotEmpty ? null : "Don't leave it!",
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person, color: Colors.cyan),
                      label: const Text("Name"),
                      hintText: 'e.g., Yapper',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 15),
                    ),
                  ),
                  SizedBox(height: mq.height * .01),
                  TextFormField(
                    initialValue: widget.user.about,
                    onSaved: (val) => Apis.me.about = val ?? "",
                    validator: (val) =>
                    val != null && val.isNotEmpty ? null : "Add something!",
                    decoration: InputDecoration(
                      prefixIcon:
                      const Icon(Icons.edit_note, color: Colors.cyan),
                      label: const Text("About"),
                      hintText: 'e.g., Let\'s Yapp!',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 15),
                    ),
                  ),
                  SizedBox(height: mq.height * .02),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_formkey.currentState!.validate()) {
                        _formkey.currentState!.save();
                        Apis.updateUserInfo();
                        Dialogs.showSnackbar(context, "Profile Updated!");
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                      backgroundColor: Colors.blueAccent,
                      minimumSize: Size(mq.width * .5, mq.height * .06),
                    ),
                    icon: const Icon(Icons.edit, color: Colors.white, size: 25),
                    label: const Text("Update",
                        style: TextStyle(color: Colors.white, fontSize: 20)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return ListView(
          shrinkWrap: true,
          padding: EdgeInsets.only(top: mq.height * .03, bottom: mq.height * .05),
          children: [
            const Text(
              "Pick Your Profile Picture",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: mq.height * .02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    _pickImage(ImageSource.gallery);
                  },
                  child: Image.asset("assets/uploadimage.jpg"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: const CircleBorder(),
                    fixedSize: Size(mq.width * .35, mq.height * .15),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    _pickImage(ImageSource.camera);
                  },
                  child: Image.asset("assets/camera.png"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: const CircleBorder(),
                    fixedSize: Size(mq.width * .35, mq.height * .15),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _image = image.path;
      });
      final cloudinaryUrl = await _uploadToCloudinary(File(image.path));
      if (cloudinaryUrl != null) {
        setState(() {
          _profileImageUrl = cloudinaryUrl;
        });
        await Apis.updateProfilePicture(cloudinaryUrl);
      }
    }
    Navigator.pop(context);
  }

  Future<String?> _uploadToCloudinary(File imageFile) async {
    const String cloudName = "dm9nb4lvc"; // Your Cloudinary Cloud Name
    const String uploadPreset = "yap_upload"; // Your Cloudinary Upload Preset
    final url = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
    final request = http.MultipartRequest("POST", url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath("file", imageFile.path));
    final response = await request.send();
    if (response.statusCode == 200) {
      final responseBody = await response.stream.bytesToString();
      final jsonResponse = json.decode(responseBody);
      log("Cloudinary upload response: $jsonResponse");
      return jsonResponse["secure_url"];
    } else {
      log("Cloudinary upload failed: ${response.statusCode}");
      return null;
    }
  }
}
