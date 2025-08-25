import 'dart:convert';
import 'dart:io';
import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yapping/extra/servicekey.dart';
import 'package:yapping/model/message.dart';
import 'package:yapping/model/userdata.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'dart:typed_data';

class Apis {
  static FirebaseAuth auth = FirebaseAuth.instance;
  static FirebaseFirestore firestore = FirebaseFirestore.instance;
  static late UserD me;

  static const String cloudinaryCloudName =
      "dm9nb4lvc"; // Replace with your Cloudinary Cloud Name
  static const String cloudinaryUploadPreset =
      "yap_upload"; // Replace with your Upload Preset

  // Check if user exists in Firestore
  static Future<bool> userExists() async {
    return (await firestore.collection("user").doc(user.uid).get()).exists;
  }

// to add a new user/friend
  static Future<bool> adduser(String email) async {
    try {
      final data = await firestore
          .collection("user")
          .where('email', isEqualTo: email)
          .get();

      if (data.docs.isNotEmpty && data.docs.first.id != user.uid) {
        await firestore
            .collection('user')
            .doc(user.uid)
            .collection('my_users')
            .doc(data.docs.first.id)
            .set({}); // ✅ Fix: Ensure a document is created

        return true;
      } else {
        return false;
      }
    } catch (e) {
      log("Error adding user: $e");
      return false;
    }
  }

  // Update user information in Firestore
  static Future<void> updateUserInfo() async {
    try {
      if (me == null) {
        log("User data (me) is null. Fetching self info...");
        await getSelfInfo(); // Ensure user data is loaded
      }

      await firestore.collection("user").doc(user.uid).set({
        "Name": me.name,
        "About": me.about,
      }, SetOptions(merge: true)); // ✅ Fix: Merge ensures fields are updated

      log("User information updated successfully: Name - ${me.name}, About - ${me.about}");
    } catch (e) {
      log("Error updating user info: $e"); // ✅ Fix: Log error
    }
  }


  // Update profile picture in Firestore
  static Future<void> updateProfilePicture(String imageUrl) async {
    await firestore.collection("user").doc(user.uid).update({
      "image": imageUrl,
    });
    log("Profile picture updated: $imageUrl");
  }

  // Fetch self info from Firestore
  static Future<void> getSelfInfo() async {
    await firestore.collection("user").doc(user.uid).get().then((user)
    async{
      if (user.exists){
        me = UserD.fromJson(user.data()!);
      } else{
       await createUser().then((value)=>getSelfInfo());
      }
    });
  }

  // Get current Firebase user
  static User get user => auth.currentUser!;

  // Create a new user in Firestore
  static Future<void> createUser() async {
    final Userd = UserD(
      id: user.uid,
      name: user.displayName ?? "Unnamed User",
      email: user.email ?? "No Email",
      image: user.photoURL ?? "",
      createdAt: DateTime.now().toString(),
      isOnline: false,
      lastActive: DateTime.now().toString(),
      pushToken: "",
      about: 'I’m Yapping!',
    );
    return await firestore.collection("user").doc(user.uid).set(Userd.toJson());
  }

  // Stream all users except the current user
  static Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers(
      List<String> userIds) {
    return firestore
        .collection("user")
        .where('id', whereIn: userIds)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getMyUsersId() {
    return firestore
        .collection("user")
        .doc(user.uid)
        .collection('my_users')
        .snapshots();
  }

  static Future<String> getProfilePicture() async {
    final userDoc = await firestore.collection("user").doc(user.uid).get();
    return userDoc.data()?["image"] ?? user.photoURL ?? "";
  }

  /// .............Chat Screen.................

  // Stream all messages
  static Stream<QuerySnapshot<Map<String, dynamic>>> getAllMessages(
      UserD user) {
    return firestore
        .collection('chats/${getConversationId(user.id)}/messages/')
        .orderBy('sent', descending: true)
        .snapshots();
  }

  // Get conversation ID
  static String getConversationId(String id) => user.uid.hashCode <= id.hashCode
      ? '${user.uid}_$id'
      : '${id}_${user.uid}';

  // Sending text message
  static Future<void> sendFirstmessage(
      UserD Cuser, String msg, Type type) async {
    await firestore
        .collection("user")
        .doc(Cuser.id)
        .collection('my_users')
        .doc(user.uid)
        .set({}).then((value) => sendMessage(msg, Cuser, type));
  }

// Sending text message
  static Future<void> sendMessage(
      String msg,
      UserD Cuser,
      Type type, // Add the missing type parameter here
      ) async {
    final time = DateTime.now().microsecondsSinceEpoch.toString();
    final Message message = Message(
      fromId: user.uid,
      message: msg,
      read: "",
      sent: time,
      toId: Cuser.id,
      type: type, // Pass the type explicitly
    );
    final ref =
    firestore.collection('chats/${getConversationId(Cuser.id)}/messages/');
    await ref.doc().set(message.toJson()).then(
            (value) => sendPushNotification(Cuser, type == Type.text ? msg : 'image'));
  }


  // Separate method to send image messages
  static Future<void> sendImageMessage(File imageFile, UserD recipient) async {
    try {
      // Upload image to Cloudinary
      final String? imageUrl = await uploadToCloudinary(imageFile);
      if (imageUrl == null) {
        log("Image upload failed");
        return;
      }

      // Create an image message
      final time = DateTime.now().microsecondsSinceEpoch.toString();
      final Message message = Message(
        fromId: user.uid,
        message: imageUrl,
        read: "",
        sent: time,
        toId: recipient.id,
        type: Type.image,
      );

      // Store the message in Firestore
      final ref = firestore
          .collection('chats/${getConversationId(recipient.id)}/messages/');
      await ref.doc().set(message.toJson());
      log("Image message sent successfully");
    } catch (e) {
      log("Error sending image message: $e");
    }
  }

  // Upload image to Cloudinary
  static Future<String?> uploadToCloudinary(File imageFile) async {
    try {
      final url = Uri.parse(
          "https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload");
      final request = http.MultipartRequest("POST", url)
        ..fields['upload_preset'] = cloudinaryUploadPreset
        ..files.add(await http.MultipartFile.fromPath("file", imageFile.path));

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = json.decode(responseBody);
        return jsonResponse["secure_url"];
      } else {
        log("Cloudinary upload failed: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      log("Error uploading image to Cloudinary: $e");
      return null;
    }
  }

  static Future<void> updateReadStatus(Message message) async {
    try {
      final ref = firestore
          .collection('chats/${getConversationId(message.fromId)}/messages/');
      final querySnapshot =
          await ref.where('sent', isEqualTo: message.sent).get();
      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs.first.id;
        await ref
            .doc(docId)
            .update({'read': DateTime.now().millisecondsSinceEpoch.toString()});
        log("Read status updated successfully for document ID: $docId");
      } else {
        log("Document with 'sent'=${message.sent} not found.");
      }
    } catch (e) {
      log("Error updating read status: $e");
    }
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getlastMessages(
      UserD user) {
    return firestore
        .collection('chats/${getConversationId(user.id)}/messages/')
        .orderBy("sent", descending: true)
        .limit(1)
        .snapshots();
  }

  // Download Image Logic
  static Future<String?> downloadImage(String imageUrl) async {
    try {
      // Request storage permission
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          return "Storage permission denied";
        }
      }

      // Download and save the image
      final response = await http.get(Uri.parse(imageUrl));
      final directory = await getExternalStorageDirectory();
      final filePath =
          '${directory?.path}/yapping_image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      return filePath; // Return file path on success
    } catch (e) {
      return "Failed to download image: $e";
    }
  }

  static Future<void> updateActiveStatus(bool isOnline) async {
    firestore.collection("user").doc(user.uid).update({
      'is_online': isOnline,
      'last_active': DateTime.now().millisecondsSinceEpoch.toString(),
      'push_token': me.pushToken,

    });
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getuserinfo(UserD user) {
    return firestore
        .collection('user')
        .where('id', isEqualTo: user.id)
        .snapshots();
  }

  static Future<void> sendChatImage(UserD user, File file) async {}

  static Future<void> deleteMessage(Message message,
      [bool deleteForEveryone = true]) async {
    try {
      final ref = firestore
          .collection('chats/${getConversationId(message.toId)}/messages/');

      // Find the message document by its 'sent' timestamp
      final querySnapshot =
          await ref.where('sent', isEqualTo: message.sent).get();

      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs.first.id;
        final messageData = querySnapshot.docs.first.data();

        // ✅ Delete for Me (Hide the message only for the current user)
        if (!deleteForEveryone) {
          await ref.doc(docId).update({
            'deletedFor': FieldValue.arrayUnion([user.uid])
          });
          log("Message deleted only for me: $docId");
          return; // Exit function early (don't delete for everyone)
        }

        // ✅ Delete for Everyone (Remove message + Cloudinary image if applicable)
        if (messageData.containsKey('message') &&
            messageData['message'] != null) {
          final String imageUrl = messageData['message'];

          if (messageData['type'] == Type.image.name) {
            final String? publicId = _extractCloudinaryPublicId(imageUrl);
            if (publicId != null) {
              await _deleteImageFromCloudinary(publicId);
            }
          }
        }

        // Delete message from Firestore
        await ref.doc(docId).delete();
        log("Message deleted successfully for everyone: $docId");
      } else {
        log("Document with 'sent'=${message.sent} not found.");
      }
    } catch (e) {
      log("Error deleting message and/or image: $e");
    }
  }

// ✅ Function to extract Cloudinary Public ID from the Image URL
  static String? _extractCloudinaryPublicId(String imageUrl) {
    try {
      final uri = Uri.parse(imageUrl);
      final segments = uri.pathSegments;

      if (segments.length >= 3) {
        final publicIdWithExt =
            segments.last; // Last segment contains "publicId.ext"
        final publicId = publicIdWithExt.split('.').first; // Remove extension
        return publicId;
      }
    } catch (e) {
      log("Error extracting Cloudinary Public ID: $e");
    }

    return null;
  }

// ✅ Function to delete an image from Cloudinary
  static Future<void> _deleteImageFromCloudinary(String publicId) async {
    try {
      final cloudName = dotenv.env['dm9nb4lvc']; // Your Cloudinary cloud name
      final apiKey = dotenv.env['142561321271772']; // Your Cloudinary API Key
      final apiSecret = dotenv.env['gD3BoKHTfgzGFyQ1o7XILKKBiE4'];

      if (cloudName == null || apiKey == null || apiSecret == null) {
        log("Cloudinary credentials are missing.");
        return;
      }

      final auth = base64Encode(utf8.encode("$apiKey:$apiSecret"));
      final url =
          Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/destroy");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Basic $auth",
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "public_id": publicId,
        },
      );

      if (response.statusCode == 200) {
        log("Cloudinary image deleted successfully: $publicId");
      } else {
        log("Failed to delete Cloudinary image: ${response.body}");
      }
    } catch (e) {
      log("Error deleting image from Cloudinary: $e");
    }
  }

  static Future<void> updateMessage(Message msg, String updatedMsg) async {
    try {
      final ref = firestore
          .collection('chats/${getConversationId(msg.toId)}/messages/');

      // Find the message document by its 'sent' timestamp
      final querySnapshot = await ref.where('sent', isEqualTo: msg.sent).get();

      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs.first.id;
        final messageData = querySnapshot.docs.first.data();

        // Only update the message if it's a text message
        if (messageData['type'] == Type.text.name) {
          await ref.doc(docId).update({'message': updatedMsg});
          log("Message updated successfully for document ID: $docId");
        } else {
          log("Cannot update non-text messages.");
        }
      } else {
        log("Message with 'sent'=${msg.sent} not found.");
      }
    } catch (e) {
      log("Error updating message: $e");
    }
  }

  static Future<bool> requestStoragePermission() async {
    PermissionStatus status;

    if (await Permission.storage.isGranted ||
        await Permission.photos.isGranted) {
      return true;
    }

    if (await Permission.storage.isPermanentlyDenied ||
        await Permission.photos.isPermanentlyDenied) {
      log('Storage permission is permanently denied, guiding user to settings.');
      openAppSettings(); // Open settings if permanently denied
      return false;
    }

    status = await Permission.storage.request();
    if (status.isGranted) return true;

    status = await Permission.photos.request();
    return status.isGranted;
  }

  // ✅ Save Network Image to Gallery
  static Future<bool> saveNetworkImage(String imageUrl) async {
    try {
      // 1️⃣ Download image from URL
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        final Uint8List bytes = response.bodyBytes;

        // 2️⃣ Get temporary directory to save the file
        final Directory tempDir = await getTemporaryDirectory();
        final String filePath =
            '${tempDir.path}/image_${DateTime.now().millisecondsSinceEpoch}.jpg';

        // 3️⃣ Write bytes to file
        final File file = File(filePath);
        await file.writeAsBytes(bytes);

        // 4️⃣ Save image to gallery
        final bool? success =
            await GallerySaver.saveImage(file.path, albumName: 'We Chat');

        return success ?? false;
      }
    } catch (e) {
      log('Error saving image: $e');
    }
    return false;
  }

  static FirebaseMessaging fmessaging =FirebaseMessaging.instance;

  static Future<void>getFirebaseMessageingToken()async{
    await fmessaging.requestPermission();

    await fmessaging.getToken().then((t){
      if(t!=null){
        me.pushToken = t;
        log('push token:$t');

      }
    });
  }

  static Future<void> sendPushNotification(
      UserD user, String msg) async {
    try {
      final body = {
        "message": {
          "token": user.pushToken,
          "notification": {
            "title": me.name,
            "body": msg,
          },
        }
      };

      const projectID = 'lets-yapp-5d062';
      // get firebase admin token
      final bearerToken = await NotificationAccessToken.getToken;
      log('bearerToken: $bearerToken');
      // handle null token
      if (bearerToken == null) return;

      var res = await http.post(
        Uri.parse(
            'https://fcm.googleapis.com/v1/projects/$projectID/messages:send'),
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          HttpHeaders.authorizationHeader: 'Bearer $bearerToken'
        },
        body: jsonEncode(body),
      );

      log('Response status: ${res.statusCode}');
      log('Response body: ${res.body}');
    } catch (e) {
      log('\nsendPushNotificationE: $e');
    }
  }

}
