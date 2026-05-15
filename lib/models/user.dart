import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  String uid;
  String name;
  String email;
  DateTime? createdAt;
  DateTime? lastLogin;

  User({
    required this.uid,
    required this.name,
    required this.email,
    this.createdAt,
    this.lastLogin,
  });

  factory User.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return User(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      lastLogin: data['lastLogin'] != null
          ? (data['lastLogin'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap({bool serverTimestamp = false}) {
    return {
      'name': name,
      'email': email,
      'createdAt': serverTimestamp && createdAt == null
          ? FieldValue.serverTimestamp()
          : createdAt,
      'lastLogin': lastLogin,
    };
  }
}
