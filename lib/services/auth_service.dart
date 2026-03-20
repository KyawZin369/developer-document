import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User, UserCredential, FirebaseAuthException, GithubAuthProvider;
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;

import 'storage_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final StorageService _storage = StorageService();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential?> signUpWithEmail(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        await _storage.saveUserEmail(credential.user!.uid, email);
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> connectGitHub({
    required String clientId,
    required String clientSecret,
  }) async {
    const callbackScheme = 'developerdocument';
    final redirectUri = '$callbackScheme://auth-callback';

    final authUrl = Uri.https('github.com', '/login/oauth/authorize', {
      'client_id': clientId,
      'redirect_uri': redirectUri,
      'scope': 'repo,read:user',
      'response_type': 'code',
    });

    final result = await FlutterWebAuth2.authenticate(
      url: authUrl.toString(),
      callbackUrlScheme: callbackScheme,
    );

    final code = Uri.parse(result).queryParameters['code'];
    if (code == null) throw Exception('No authorization code received');

    final tokenResponse = await http.post(
      Uri.parse('https://github.com/login/oauth/access_token'),
      headers: {'Accept': 'application/json'},
      body: {
        'client_id': clientId,
        'client_secret': clientSecret,
        'code': code,
        'redirect_uri': redirectUri,
      },
    );

    final tokenData = jsonDecode(tokenResponse.body) as Map<String, dynamic>;
    final accessToken = tokenData['access_token'] as String?;
    if (accessToken == null) throw Exception('Failed to get access token');

    await _storage.saveGitHubToken(accessToken);
  }

  Future<UserCredential?> signInWithGitHub({
    required String clientId,
    required String clientSecret,
  }) async {
    try {
      await connectGitHub(clientId: clientId, clientSecret: clientSecret);
      final token = _storage.getGitHubToken();
      if (token == null) return null;
      final credential = GithubAuthProvider.credential(token);
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      if (e.toString().contains('Canceled')) {
        return null;
      }
      rethrow;
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password is too weak.';
      default:
        return e.message ?? 'An error occurred.';
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _storage.clearAll();
  }

  String? getStoredGitHubToken() => _storage.getGitHubToken();
}
