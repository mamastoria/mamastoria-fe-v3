import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

import 'package:mama_story_flutter/core/constants/environtments.dart';

class FirebaseAuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: kIsWeb ? null : Env.googleServerClientId,
  );

  /// Initialize Firebase (call this once in main.dart)
  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }

  /// Sign in with Google - uses native Firebase for web, google_sign_in for mobile
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // For web, use Firebase's native Google sign-in with popup
        return await _signInWithGoogleWeb();
      } else {
        // For mobile, use google_sign_in package
        return await _signInWithGoogleMobile();
      }
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Error during Google sign-in: $e');
      rethrow;
    }
  }

  /// Web implementation using Firebase directly
  static Future<UserCredential?> _signInWithGoogleWeb() async {
    try {
      print('🔵 Starting Firebase Web Google Sign-In...');

      final GoogleAuthProvider googleProvider = GoogleAuthProvider();

      // Add scopes if needed
      googleProvider.addScope('email');
      googleProvider.addScope('profile');

      print('🔵 Triggering popup...');
      final result = await _auth.signInWithPopup(googleProvider);

      print('🟢 Web Sign-In successful: ${result.user?.email}');
      return result;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user') {
        print('🔴 User closed the popup');
        return null;
      } else if (e.code == 'popup-blocked') {
        print('🔴 Popup was blocked by browser');
        throw Exception('Popup blocked. Please allow popups for this site.');
      } else if (e.code == 'cancelled-popup-request') {
        print('🔴 Popup request was cancelled');
        return null;
      }
      print('🔴 FirebaseAuthException (Web): ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('🔴 Error in web sign-in: $e');
      rethrow;
    }
  }

  /// Mobile implementation using google_sign_in package
  static Future<UserCredential?> _signInWithGoogleMobile() async {
    try {
      print('🔵 Starting Firebase Mobile Google Sign-In...');

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print('🔴 User cancelled sign-in');
        return null; // User cancelled
      }

      print('🟢 Google account selected: ${googleUser.email}');

      // Obtain the auth details from the user
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('🔵 Signing in to Firebase with credential...');
      // Once signed in, return the UserCredential
      final result = await _auth.signInWithCredential(credential);

      print('🟢 Mobile Sign-In successful: ${result.user?.email}');
      return result;
    } catch (e) {
      print('🔴 Error during mobile sign-in: $e');
      rethrow;
    }
  }

  /// Sign up with Google (same as sign-in, but for registration context)
  static Future<UserCredential?> signUpWithGoogle() async {
    return signInWithGoogle();
  }

  /// Get current user
  static User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Get ID token for backend communication
  static Future<String?> getIdToken() async {
    try {
      return await _auth.currentUser?.getIdToken();
    } catch (e) {
      print('Error getting ID token: $e');
      return null;
    }
  }

  /// Sign out
  static Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }
      await _auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  /// Check if user is signed in
  static bool isSignedIn() {
    return _auth.currentUser != null;
  }

  /// Get Firebase ID token and use it to authenticate with backend
  static Future<String?> getBackendToken() async {
    try {
      final idToken = await getIdToken();
      return idToken;
    } catch (e) {
      print('Error getting backend token: $e');
      return null;
    }
  }
}
