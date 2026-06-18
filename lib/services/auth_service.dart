import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // SIGN UP: username + email + password
  Future<String?> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _db.collection('users').doc(cred.user!.uid).set({
        'username': username,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null; // null = sukses
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // LOGIN: email atau username + password
  Future<String?> login({
    required String emailOrUsername,
    required String password,
  }) async {
    try {
      String email = emailOrUsername;
      if (!emailOrUsername.contains('@')) {
        // Cari email berdasarkan  username di firestore
        final q = await _db
            .collection('users')
            .where('username', isEqualTo: emailOrUsername)
            .limit(1)
            .get();
        if (q.docs.isEmpty) return 'Username tidak ditemukan';
        email = q.docs.first['email'] as String;
      }
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // GET USERNAME
  Future<String?> getUsername() async {
    if (currentUser == null) return null;
    final doc = await _db.collection('users').doc(currentUser!.uid).get();
    return doc.data()?['username'] as String?;
  }

  Future<void> logout() => _auth.signOut();
}
