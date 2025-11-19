import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Save or update a user
  Future<void> saveUser(String uid, String nickname, String contact, String role) async {
    await _db.collection('users').doc(uid).set({
      'nickname': nickname,
      'contact': contact,
      'role': role,
      'created_at': DateTime.now(),
    }, SetOptions(merge: true));
  }

  // Stream chat messages
  Stream<QuerySnapshot> getMessages(String board) {
    return _db
        .collection('boards')
        .doc(board)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots();
  }

  // Send message (skip empty messages)
  Future<DocumentReference?> sendMessage(String board, String name, String message) async {
    final trimmedMsg = message.trim();
    if (trimmedMsg.isEmpty) return null; // Ignore empty messages

    return await _db.collection('boards').doc(board).collection('messages').add({
      'name': name,
      'message': trimmedMsg,
      'timestamp': DateTime.now(),
    });
  }

  // Get a user document
  Future<DocumentSnapshot> getUserDoc(String uid) async {
    return await _db.collection('users').doc(uid).get();
  }
}
