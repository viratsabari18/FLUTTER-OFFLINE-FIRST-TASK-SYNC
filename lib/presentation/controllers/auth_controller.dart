
import 'package:fieldforce_offline_first_app/data/local_db/hive_service.dart';
import 'package:fieldforce_offline_first_app/sync/services/auth_service.dart';

import 'package:fieldforce_offline_first_app/sync/services/queue_service.dart';
import 'package:fieldforce_offline_first_app/sync/services/sync_manager.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Add this import
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  final SyncManager _syncManager = SyncManager();
// Instead, use:
final HiveService _hiveService = HiveService();
final QueueService _queueService = QueueService();

  
  var isLoading = false.obs;
  var isInitialized = false.obs;
  
  @override
  void onInit() {
    super.onInit();
    // Listen to auth state changes
    ever(_authService.user, _handleAuthStateChange);
    
    // Check if user is already logged in
    if (_authService.isLoggedIn()) {
      print('User already logged in, initializing...');
      _initializeAndNavigate(_authService.getUserId());
    }
  }
  
  void _handleAuthStateChange(User? user) async {
    print('Auth state changed: ${user?.email}');
    if (user != null) {
      await _initializeAndNavigate(user.uid);
    } else {
      await _cleanupUserData();
      if (Get.currentRoute != '/login' && Get.currentRoute != '/signup') {
        Get.offAllNamed('/login');
      }
    }
  }
  
  Future<void> _initializeAndNavigate(String userId) async {
    try {
      isLoading.value = true;
      print('Initializing user data for: $userId');
      
      // Initialize user-specific Hive boxes
      await _hiveService.initBox(userId);
      await _queueService.initBox(userId);
      
      // Start sync manager
      _syncManager.start(userId);
      
      // Sync from cloud
      await _syncManager.fullSyncFromCloud();
      
      // Mark as initialized BEFORE navigation
      isInitialized.value = true;
      print('Initialization complete, isInitialized = ${isInitialized.value}');
      
      // Small delay to ensure UI updates
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Navigate to home
      print('Navigation to home...');
      Get.offAllNamed('/home');
    } catch (e) {
      print('Error initializing user data: $e');
      isInitialized.value = false;
      Get.snackbar(
        'Error',
        'Failed to initialize user data: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> _cleanupUserData() async {
    try {
      _syncManager.stop();
      await _hiveService.closeBox();
      await _queueService.closeBox();
      isInitialized.value = false;
    } catch (e) {
      print('Error cleaning up user data: $e');
    }
  }
  
  Future<void> signUp(String email, String password, String name) async {
    if (isLoading.value) return;
    
    isLoading.value = true;
    try {
      await _authService.signUp(email, password, name);
      // Navigation will be handled by _handleAuthStateChange
    } catch (e) {
      // Error already handled in AuthService
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> signIn(String email, String password) async {
    if (isLoading.value) return;
    
    isLoading.value = true;
    try {
      await _authService.signIn(email, password);
      // Navigation will be handled by _handleAuthStateChange
    } catch (e) {
      // Error already handled in AuthService
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> signOut() async {
    if (isLoading.value) return;
    
    isLoading.value = true;
    try {
      await _cleanupUserData();
      await _authService.signOut();
      // Navigation will be handled by _handleAuthStateChange
    } finally {
      isLoading.value = false;
    }
  }
  
  bool isLoggedIn() {
    return _authService.isLoggedIn();
  }
  
  String getUserId() {
    return _authService.getUserId();
  }
  
  String getUserName() {
    return _authService.getUserName();
  }
  
  String getUserEmail() {
    return _authService.getUserEmail();
  }
}