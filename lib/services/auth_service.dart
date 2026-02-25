import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService extends ChangeNotifier {
  FirebaseAuth? _auth;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  User? _user;

  User? get user => _user;
  bool get isLoggedIn => _user != null;

  AuthService() {
    try {
      _auth = FirebaseAuth.instance;
      _auth!.authStateChanges().listen((User? user) {
        _user = user;
        notifyListeners();
      });
    } catch (e) {
      debugPrint("AuthService (Demo Mode): Firebase Auth not available. $e");
    }
  }

  // Google Sign In
  Future<User?> signInWithGoogle() async {
    if (_auth == null) return null;
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User cancelled

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth!.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      debugPrint("Google Sign In Error: $e");
      return null;
    }
  }

  // Store Web Confirmation Result
  ConfirmationResult? _webConfirmationResult;

  // Phone Auth (Step 1: Verify Number)
  Future<void> verifyPhoneNumber(
    String phoneNumber, {
    required Function(String, int?) onCodeSent,
    required Function(FirebaseAuthException) onVerificationFailed,
    required Function(PhoneAuthCredential) onVerificationCompleted, // Auto-resolve (Android only)
    required Function(String) onCodeAutoRetrievalTimeout,
  }) async {
    if (_auth == null) return;
    try {
      if (kIsWeb) {
        // Web: Use signInWithPhoneNumber
        _webConfirmationResult = await _auth!.signInWithPhoneNumber(phoneNumber);
        // Call callback with dummy ID, as Web uses the object directly
        onCodeSent("WEB_VERIF_ID", null);
      } else {
        // Mobile: Use verifyPhoneNumber
        await _auth!.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          verificationCompleted: onVerificationCompleted,
          verificationFailed: onVerificationFailed,
          codeSent: onCodeSent,
          codeAutoRetrievalTimeout: onCodeAutoRetrievalTimeout,
        );
      }
    } catch (e) {
      debugPrint("Phone Auth Error: $e");
      if (e is FirebaseAuthException) {
          onVerificationFailed(e);
      }
    }
  }

  // Phone Auth (Step 2: Sign in with SMS Code)
  Future<User?> signInWithSmsCode(String verificationId, String smsCode) async {
    if (_auth == null) return null;
    try {
      if (kIsWeb && _webConfirmationResult != null) {
          // Web: Confirm using the result object
          final UserCredential userCredential = await _webConfirmationResult!.confirm(smsCode);
          return userCredential.user;
      } else {
          // Mobile: Credential way
          final AuthCredential credential = PhoneAuthProvider.credential(
            verificationId: verificationId,
            smsCode: smsCode,
          );
          final UserCredential userCredential = await _auth!.signInWithCredential(credential);
          return userCredential.user;
      }
    } catch (e) {
      debugPrint("SMS Sign In Error: $e");
      return null;
    }
  }

  Future<void> signInAnonymously() async {
    if (_auth == null) return;
    try {
      await _auth!.signInAnonymously();
    } catch (e) {
      debugPrint("Auth Error: $e");
    }
  }

  Future<void> signOut() async {
    if (_auth == null) return;
    try {
        await _googleSignIn.signOut();
        await _auth!.signOut();
    } catch (e) {
        debugPrint("Sign Out Error: $e");
    }
  }
}
