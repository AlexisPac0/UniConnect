import 'package:cloud_firestore/cloud_firestore.dart';

/// Low-level persistence of FCM device tokens on user profiles.
abstract interface class FcmTokenDataSource {
  /// Adds [token] to `users/{userId}.fcmTokens` if not already present.
  Future<void> addToken(String userId, String token);

  /// Removes [token] from `users/{userId}.fcmTokens` if present.
  Future<void> removeToken(String userId, String token);
}

/// [FcmTokenDataSource] writing to `users/{userId}` in Cloud Firestore.
///
/// Updates only `fcmTokens` and `updatedAt`, matching the `users` update rule
/// in `firestore.rules`.
class FirestoreFcmTokenDataSource implements FcmTokenDataSource {
  const FirestoreFcmTokenDataSource(this._firestore);

  static const String collection = 'users';

  final FirebaseFirestore _firestore;

  @override
  Future<void> addToken(String userId, String token) async {
    await _firestore.collection(collection).doc(userId).update(<String, Object>{
      'fcmTokens': FieldValue.arrayUnion(<String>[token]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> removeToken(String userId, String token) async {
    await _firestore.collection(collection).doc(userId).update(<String, Object>{
      'fcmTokens': FieldValue.arrayRemove(<String>[token]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
