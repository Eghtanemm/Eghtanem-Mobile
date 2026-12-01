import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:egtanem_application/core/constants/google_auth_config.dart';
import 'package:egtanem_application/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

enum SocialProvider {
  google(1),
  apple(2);

  const SocialProvider(this.apiCode);

  /// Value the backend expects in `provider` for `/api/auth/social`.
  final int apiCode;
}

class SocialSignInResult {
  const SocialSignInResult({
    required this.idToken,
    required this.provider,
    this.name,
  });

  final String idToken;
  final String provider;
  final String? name;
}

class SocialSignInCancelled implements Exception {}

class FirebaseSocialAuth {
  bool _ready = false;

  Future<void> initialize() async {
    if (_ready) return;
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    if (!kIsWeb) {
      final iosClientId = defaultTargetPlatform == TargetPlatform.iOS
          ? DefaultFirebaseOptions.ios.iosClientId
          : null;
      final serverClientId = GoogleAuthConfig.serverClientId.trim();
      await GoogleSignIn.instance.initialize(
        clientId: iosClientId,
        serverClientId: serverClientId.isEmpty ? null : serverClientId,
      );
    }
    _ready = true;
  }

  Future<SocialSignInResult> signInWithGoogle() async {
    await initialize();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final googleIdToken = account.authentication.idToken;
      if (googleIdToken == null || googleIdToken.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-id-token',
          message: 'Google did not return an ID token.',
        );
      }
      final credential = GoogleAuthProvider.credential(idToken: googleIdToken);
      return _firebaseResult(
        credential: credential,
        provider: 'google',
        fallbackName: account.displayName,
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw SocialSignInCancelled();
      }
      rethrow;
    }
  }

  Future<SocialSignInResult> signInWithApple() async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      throw FirebaseAuthException(
        code: 'operation-not-supported',
        message: 'Apple sign-in is only available on iOS.',
      );
    }

    final rawNonce = _randomNonce();
    try {
      final apple = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: _sha256(rawNonce),
      );
      final appleIdToken = apple.identityToken;
      if (appleIdToken == null || appleIdToken.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-id-token',
          message: 'Apple did not return an identity token.',
        );
      }
      final credential = OAuthProvider('apple.com').credential(
        idToken: appleIdToken,
        rawNonce: rawNonce,
      );
      final name = [
        apple.givenName,
        apple.familyName,
      ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');
      return _firebaseResult(
        credential: credential,
        provider: 'apple',
        fallbackName: name,
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        throw SocialSignInCancelled();
      }
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
  }

  Future<SocialSignInResult> _firebaseResult({
    required AuthCredential credential,
    required String provider,
    String? fallbackName,
  }) async {
    final userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);
    final idToken = await userCredential.user?.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Firebase did not return an ID token.',
      );
    }
    final name = (fallbackName ?? userCredential.user?.displayName)?.trim();
    return SocialSignInResult(
      idToken: idToken,
      provider: provider,
      name: name == null || name.isEmpty ? null : name,
    );
  }

  String _randomNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _sha256(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }
}
