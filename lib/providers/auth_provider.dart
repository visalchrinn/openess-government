import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../models/user_profile.dart';

enum AuthState { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  AuthState _authState = AuthState.unknown;
  User? _user;
  UserProfile? _userProfile;
  String? _error;
  bool _loading = false;

  AuthProvider() {
    _auth.authStateChanges().listen((user) {
      _user = user;
      _authState =
          user != null ? AuthState.authenticated : AuthState.unauthenticated;
      if (user != null) {
        _loadUserProfile(user.uid);
      } else {
        _userProfile = null;
      }
      notifyListeners();
    });
  }

  AuthState get authState => _authState;
  User? get user => _user;
  UserProfile? get userProfile => _userProfile;
  String? get error => _error;
  bool get loading => _loading;
  bool get isAuthenticated => _authState == AuthState.authenticated;
  bool get isAdmin => _userProfile?.isAdmin ?? false;
  String? get uid => _user?.uid;

  Future<void> _loadUserProfile(String uid) async {
    try {
      _userProfile = await _authService.getUserProfile(uid);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    String fullName = '',
    String? phoneNumber,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.createUserWithEmailAndPassword(
          email, password, fullName, phoneNumber);
      _loading = false;
      notifyListeners();
      return true;
    } on FirebaseException catch (e) {
      _error = _mapAuthError(e.code);
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signInWithEmailAndPassword(email, password);
      _loading = false;
      notifyListeners();
      return true;
    } on FirebaseException catch (e) {
      _error = _mapAuthError(e.code);
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  /// Telegram OAuth / Mini App sign-in.
  /// Creates a synthetic email+password derived from the Telegram user ID,
  /// then creates or signs in the Firebase account, and upserts the Firestore profile.
  Future<bool> signInWithTelegram({
    required String telegramUserId,
    String? telegramUsername,
    String? fullName,
    bool isPremium = false,
    String? languageCode,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    final email = 'openess$telegramUserId@telegram.miniapp.local';
    final password = base64Encode(
      utf8.encode('openess_gov_${telegramUserId}_miniapp_auth_v1'),
    );

    debugPrint('TG Auth: userId=$telegramUserId email=$email');

    try {
      UserCredential userCredential;

      try {
        userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        debugPrint(
            'TG Auth: existing user signed in uid=${userCredential.user?.uid}');
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
          userCredential = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          debugPrint(
              'TG Auth: new account created uid=${userCredential.user?.uid}');
        } else {
          rethrow;
        }
      }

      final uid = userCredential.user?.uid;
      if (uid == null) {
        _error = 'Auth failed: no user ID returned';
        _loading = false;
        notifyListeners();
        return false;
      }

      // Update display name
      if (fullName != null &&
          fullName.isNotEmpty &&
          userCredential.user?.displayName != fullName) {
        await userCredential.user?.updateDisplayName(fullName);
      }

      // Upsert Firestore profile
      final docRef = _firestore.collection('users').doc(uid);
      final docSnap = await docRef.get();

      if (!docSnap.exists) {
        // New user — create profile
        await docRef.set({
          'email': email,
          'fullName': fullName ?? '',
          'phoneNumber': null,
          'isAdmin': false,
          'createdAt': DateTime.now().toIso8601String(),
          'telegramUserId': telegramUserId,
          'telegramUsername': telegramUsername ?? '',
          'isPremium': isPremium,
          'languageCode': languageCode ?? '',
          'authMethod': 'telegram',
        });
        debugPrint('TG Auth: Firestore profile created');
      } else {
        // Returning user — update Telegram info
        await docRef.update({
          'telegramUserId': telegramUserId,
          'telegramUsername': telegramUsername ?? '',
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
        debugPrint('TG Auth: Firestore profile updated');
      }

      _loading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('TG Auth error: ${e.code} - ${e.message}');
      _error = 'Auth Error [${e.code}]: ${e.message}';
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('TG Auth error: ${e.runtimeType}: $e');
      _error = '${e.runtimeType}: $e';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (_user == null) return;
    try {
      await _authService.updateUserProfile(_user!.uid, data);
      await _loadUserProfile(_user!.uid);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    _user = null;
    _userProfile = null;
    _error = null;
    _authState = AuthState.unauthenticated;
    notifyListeners();
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('signOut error: $e');
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'operation-not-allowed':
      case 'admin-restricted-operation':
        return 'Email/password sign-in is not enabled in Firebase Console.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return 'Authentication failed ($code).';
    }
  }
}
