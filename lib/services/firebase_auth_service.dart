import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Thin wrapper around FirebaseAuth + Firestore so controllers never
/// talk to the Firebase SDK directly. Keeps auth logic in one testable place.
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Creates a new account with email/password and stores the profile
  /// (name, phone, role) inside the `users` collection in Firestore.
  Future<User?> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await credential.user?.updateDisplayName(fullName);

    await _firestore.collection('users').doc(credential.user!.uid).set({
      'fullName': fullName,
      'email': email.trim(),
      'phone': phone,
      'role': null, // set later in Select Role screen
      'createdAt': FieldValue.serverTimestamp(),
    });

    return credential.user;
  }

  Future<User?> login({
    required String emailOrPhone,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: emailOrPhone.trim(),
      password: password,
    );
    return credential.user;
  }

  Future<User?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // user cancelled

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);

    // Create a users/{uid} doc on first-ever Google sign in.
    final docRef = _firestore.collection('users').doc(userCredential.user!.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'fullName': userCredential.user?.displayName ?? '',
        'email': userCredential.user?.email ?? '',
        'phone': userCredential.user?.phoneNumber ?? '',
        'role': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    return userCredential.user;
  }

  /// Saves the chosen role ("rider" or "driver") against the logged-in user.
  Future<void> saveUserRole(String role) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).update({'role': role});
  }

  /// Returns the user's previously-saved role ("rider"/"driver"), or null
  /// if they haven't picked one yet (e.g. right after signing up).
  Future<String?> fetchUserRole() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data()?['role'] as String?;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Converts raw FirebaseAuthException codes into user-friendly messages.
  String mapAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No account found with this email.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Password should be at least 6 characters.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'network-request-failed':
          return 'Network error. Please check your connection.';
        default:
          return error.message ?? 'Something went wrong. Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
