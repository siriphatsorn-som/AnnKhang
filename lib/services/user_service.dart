import 'package:ann_khang/models/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final CollectionReference _usersCollection =
      FirebaseFirestore.instance.collection('users');

  Future<void> setUser(User user) async {
    await _usersCollection
        .doc(user.uid)
        .set(user.toMap(serverTimestamp: true), SetOptions(merge: true));
  }

  Future<User?> getUser(String uid) async {
    final doc = await _usersCollection.doc(uid).get();
    if (doc.exists) {
      return User.fromDoc(doc);
    }
    return null;
  }

  Stream<User?> streamUser(String uid) {
    return _usersCollection.doc(uid).snapshots().map((doc) {
      if (doc.exists) return User.fromDoc(doc);
      return null;
    });
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _usersCollection.doc(uid).update(data);
  }
}