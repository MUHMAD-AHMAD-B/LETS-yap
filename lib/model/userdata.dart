class UserD {
  String image;
  String createdAt;
  String lastActive;
  String id;
  bool isOnline;
  String email;
  String pushToken;
  String name;
  String about;

  UserD({
    required this.image,
    required this.createdAt,
    required this.lastActive,
    required this.id,
    required this.isOnline,
    required this.email,
    required this.pushToken,
    required this.name,
    required this.about,
  });

  // Static method to create a User object from JSON
  static UserD fromJson(Map<String, dynamic> json) {
    return UserD(
      image: json['image'] ?? "",
      createdAt: json['created_at'] ?? "",
      lastActive: json['last_active'] ?? "",
      id: json['id'] ?? "",
      isOnline: json['is_online'] ?? false,
      email: json['email'] ?? "",
      pushToken: json['push_token'] ?? "",
      name: json['Name'] ?? "",
      about: json['About'] ?? "",
    );
  }

  // Convert a User object to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'image': image,
      'created_at': createdAt,
      'last_active': lastActive,
      'id': id,
      'is_online': isOnline,
      'email': email,
      'push_token': pushToken,
      'Name': name,
      'About': about,
    };
  }
}
