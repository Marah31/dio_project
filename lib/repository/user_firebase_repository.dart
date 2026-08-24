import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userFirestoreRepositoryProvider = Provider<UserFirestoreRepository>((ref) {
  return UserFirestoreRepository(FirebaseFirestore.instance);
});

class UserFirestoreRepository {
  final FirebaseFirestore _firestore;

  UserFirestoreRepository(this._firestore);
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  Future<void> saveUserProfile({
    required String uid,
    required String email,
    String? name,
    String? photoUrl,
    String? fcmToken,
  }) async {
    await _usersCollection.doc(uid).set({
      'uid': uid,
      'email': email,
      'name': name ?? '',
      'photoUrl': photoUrl ?? '',
      if (fcmToken != null) 'fcmToken': fcmToken,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile(String uid) async {
    return await _usersCollection.doc(uid).get();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> userProfileStream(String uid) {
    return _usersCollection.doc(uid).snapshots();
  }

  Future<void> updateProfilePicture(String downloadUrl) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await user.updatePhotoURL(downloadUrl);
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .update({'photoUrl': downloadUrl});
  }
  
}