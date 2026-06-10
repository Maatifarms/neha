import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _verificationId;
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  User? get currentUser => _auth.currentUser;

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Send OTP to Phone
  Future<void> verifyPhone({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    _setLoading(true);
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          _setLoading(false);
        },
        verificationFailed: (FirebaseAuthException e) {
          _setLoading(false);
          onError(e.message ?? "Verification failed. Please check the number.");
        },
        codeSent: (String verId, int? resendToken) {
          _verificationId = verId;
          _setLoading(false);
          onCodeSent(verId);
        },
        codeAutoRetrievalTimeout: (String verId) {
          _verificationId = verId;
        },
      );
    } catch (e) {
      _setLoading(false);
      onError(e.toString());
    }
  }

  // Sign in with OTP
  Future<void> signInWithOTP({
    required String smsCode,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (_verificationId == null) return;
    _setLoading(true);
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );
      await _auth.signInWithCredential(credential);
      _setLoading(false);
      onSuccess();
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      onError(e.message ?? "Invalid OTP code.");
    } catch (e) {
      _setLoading(false);
      onError(e.toString());
    }
  }

  // Auto sign-in anonymously (no phone/OTP needed)
  Future<void> signInAnonymously() async {
    try {
      await _auth.signInAnonymously();
    } catch (_) {}
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
