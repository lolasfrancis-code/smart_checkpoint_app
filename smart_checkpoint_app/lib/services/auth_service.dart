import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

/// Handles Firebase Authentication with Google Sign-In
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── IMPORTANT ─────────────────────────────────────────────────────────────
  // Add the Google email address(es) that should have Admin role here.
  // All other signed-in users will be treated as standard users.
  // ──────────────────────────────────────────────────────────────────────────
  static const List<String> adminEmails = [
    'admin@gmail.com', // <-- Replace with your actual admin email
  ];

  /// Sign in with Google and return the AppUser, or null on failure
  Future<AppUser?> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User cancelled

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await _auth.signInWithCredential(credential);
      final user = userCred.user!;

      // Determine role based on email
      final role = adminEmails.contains(user.email) ? 'admin' : 'user';

      // Save or update user document in Firestore
      await _db.collection('users').doc(user.uid).set({
        'email': user.email,
        'displayName': user.displayName,
        'role': role,
        'lastLogin': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return AppUser(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? 'User',
        role: role,
      );
    } catch (e) {
      print('AuthService.signInWithGoogle error: $e');
      return null;
    }
  }

  /// Sign out from both Firebase and Google
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Fetch the current user and their role from Firestore
  Future<AppUser?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _db.collection('users').doc(user.uid).get();
      if (!doc.exists) return null;

      final data = doc.data()!;
      return AppUser(
        uid: user.uid,
        email: data['email'] ?? '',
        displayName: data['displayName'] ?? 'User',
        role: data['role'] ?? 'user',
      );
    } catch (e) {
      print('AuthService.getCurrentUser error: $e');
      return null;
    }
  }
}
