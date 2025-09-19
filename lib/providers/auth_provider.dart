import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? user;
  bool isLoading = true;
  String? error;
  String? role;

  AuthProvider() {
    _auth.authStateChanges().listen((u) async {
      user = u;
      if (u != null) {
        final doc = await _db.collection('users').doc(u.uid).get();
        role = doc.data()?['role'];
      } else {
        role = null;
      }
      isLoading = false;
      notifyListeners();
    });
  }

  Future<void> signup(String name, String email, String password, String role) async {
    isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      user = cred.user;
      await _db.collection('users').doc(user!.uid).set({
        'name': name,
        'email': email,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      });
      this.role = role;
      error = null;
    } on FirebaseAuthException catch (e) {
      error = e.message;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      user = cred.user;
      final doc = await _db.collection('users').doc(user!.uid).get();
      role = doc.data()?['role'];
      error = null;
    } on FirebaseAuthException catch (e) {
      error = e.message;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout(BuildContext context) async {
    await _auth.signOut();
    user = null;
    role = null;
    notifyListeners();
    // Redirect to login page
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }
}
