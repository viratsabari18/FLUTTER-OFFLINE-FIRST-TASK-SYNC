
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  var user = Rxn<User>();
  
  @override
  void onInit() {
    super.onInit();
    // Bind the stream properly
    user.bindStream(_auth.authStateChanges());
    
    // Also set the current user if already logged in
    if (_auth.currentUser != null) {
      user.value = _auth.currentUser;
    }
  }
  
  Future<User?> getCurrentUser() async {
    return _auth.currentUser;
  }
  
  Future<void> signUp(String email, String password, String name) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      // Update user profile with name
      await userCredential.user?.updateDisplayName(name);
      await userCredential.user?.reload();
      
      // Manually update the user observable
      user.value = _auth.currentUser;
      
      Get.snackbar(
        'Success',
        'Account created successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } on FirebaseAuthException catch (e) {
      String message = '';
      if (e.code == 'weak-password') {
        message = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        message = 'An account already exists with that email.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else {
        message = e.message ?? 'Authentication failed';
      }
      Get.snackbar(
        'Sign Up Failed',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      rethrow;
    }
  }
  
  Future<void> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      // Manually update the user observable
      user.value = result.user;
      
      Get.snackbar(
        'Success',
        'Welcome back!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } on FirebaseAuthException catch (e) {
      String message = '';
      if (e.code == 'user-not-found') {
        message = 'No user found with this email.';
      } else if (e.code == 'wrong-password') {
        message = 'Wrong password provided.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else {
        message = e.message ?? 'Authentication failed';
      }
      Get.snackbar(
        'Sign In Failed',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      rethrow;
    }
  }
  
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      user.value = null;
      Get.snackbar(
        'Signed Out',
        'You have been signed out successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      print('Error signing out: $e');
    }
  }
  
  bool isLoggedIn() {
    return _auth.currentUser != null;
  }
  
  String getUserId() {
    return _auth.currentUser?.uid ?? '';
  }
  
  String getUserName() {
    return _auth.currentUser?.displayName ?? 'User';
  }
  
  String getUserEmail() {
    return _auth.currentUser?.email ?? '';
  }
}