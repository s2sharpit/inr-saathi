import 'dart:async';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';

class AppwriteService {
  static final AppwriteService _instance = AppwriteService._internal();
  factory AppwriteService() => _instance;
  AppwriteService._internal();

  late Client _client;
  late Account _account;
  late Databases _databases;
  
  // Auth state stream
  final StreamController<User?> _authStateController = StreamController<User?>.broadcast();
  User? _currentUser;
  
  // Stream getter for auth state changes
  Stream<User?> get authStateChanges => _authStateController.stream;
  
  // Current user getter
  User? get currentUser => _currentUser;

  // Appwrite configuration
  static const String _endpoint = "https://fra.cloud.appwrite.io/v1";
  static const String _projectId = "68cfd77e0006d890ae35";
  static const String _databaseId = "heartsafe_db";
  static const String _userProfilesCollectionId = "user_profiles";

  void init() {
    _client = Client()
        .setEndpoint(_endpoint)
        .setProject(_projectId);
    
    _account = Account(_client);
    _databases = Databases(_client);
    
    // Initialize auth state
    _checkInitialAuthState();
  }
  
  // Check initial authentication state and start monitoring
  Future<void> _checkInitialAuthState() async {
    try {
      final user = await _account.get();
      _currentUser = user;
      _authStateController.add(user);
    } catch (e) {
      _currentUser = null;
      _authStateController.add(null);
    }
  }

  // Authentication methods
  
  // Email authentication methods
  Future<User> signUpWithEmail(String email, String password, String name) async {
    try {
      final user = await _account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: name,
      );
      
      // Create email session after signup
      await _account.createEmailPasswordSession(
        email: email,
        password: password,
      );
      
      // Update auth state
      _currentUser = user;
      _authStateController.add(user);
      
      return user;
    } catch (e) {
      print('Error signing up with email: $e');
      rethrow;
    }
  }

  Future<Session> signInWithEmail(String email, String password) async {
    try {
      final session = await _account.createEmailPasswordSession(
        email: email,
        password: password,
      );
      
      // Get user info and update auth state
      final user = await _account.get();
      _currentUser = user;
      _authStateController.add(user);
      
      return session;
    } catch (e) {
      print('Error signing in with email: $e');
      rethrow;
    }
  }

  // Phone authentication methods (existing)
  Future<Token> createPhoneSession(String phone) async {
    try {
      final token = await _account.createPhoneToken(
        userId: ID.unique(),
        phone: phone,
      );
      return token;
    } catch (e) {
      print('Error creating phone session: $e');
      rethrow;
    }
  }

  Future<Session> verifyPhoneOTP(String userId, String otp) async {
    try {
      final session = await _account.createSession(
        userId: userId,
        secret: otp,
      );
      return session;
    } catch (e) {
      print('Error verifying OTP: $e');
      rethrow;
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      return await _account.get();
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  Future<Session?> getCurrentSession() async {
    try {
      return await _account.getSession(sessionId: 'current');
    } catch (e) {
      print('Error getting current session: $e');
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _account.deleteSession(sessionId: 'current');
      
      // Update auth state to null
      _currentUser = null;
      _authStateController.add(null);
    } catch (e) {
      print('Error logging out: $e');
      rethrow;
    }
  }

  Future<void> logoutFromAllDevices() async {
    try {
      await _account.deleteSessions();
      
      // Update auth state to null
      _currentUser = null;
      _authStateController.add(null);
    } catch (e) {
      print('Error logging out from all devices: $e');
      rethrow;
    }
  }

  // User profile methods
  Future<Document> createUserProfile({
    required String userId,
    required String name,
    required String phone,
    String? medication,
    String? doctor,
    String? medicineTime,
    double? inrMin,
    double? inrMax,
  }) async {
    try {
      return await _databases.createDocument(
        databaseId: _databaseId,
        collectionId: _userProfilesCollectionId,
        documentId: userId,
        data: {
          'user_id': userId,
          'name': name,
          'phone': phone,
          'medication': medication ?? 'Warfarin',
          'doctor': doctor ?? '',
          'medicine_time': medicineTime ?? '18:00',
          'inr_min': inrMin ?? 2.5,
          'inr_max': inrMax ?? 3.5,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      print('Error creating user profile: $e');
      rethrow;
    }
  }

  Future<Document> getUserProfile(String userId) async {
    try {
      return await _databases.getDocument(
        databaseId: _databaseId,
        collectionId: _userProfilesCollectionId,
        documentId: userId,
      );
    } catch (e) {
      print('Error getting user profile: $e');
      rethrow;
    }
  }

  Future<Document> updateUserProfile({
    required String userId,
    String? name,
    String? phone,
    String? medication,
    String? doctor,
    String? medicineTime,
    double? inrMin,
    double? inrMax,
  }) async {
    try {
      Map<String, dynamic> data = {
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (name != null) data['name'] = name;
      if (phone != null) data['phone'] = phone;
      if (medication != null) data['medication'] = medication;
      if (doctor != null) data['doctor'] = doctor;
      if (medicineTime != null) data['medicine_time'] = medicineTime;
      if (inrMin != null) data['inr_min'] = inrMin;
      if (inrMax != null) data['inr_max'] = inrMax;

      return await _databases.updateDocument(
        databaseId: _databaseId,
        collectionId: _userProfilesCollectionId,
        documentId: userId,
        data: data,
      );
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  Future<bool> checkUserProfileExists(String userId) async {
    try {
      await getUserProfile(userId);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Utility methods
  Future<bool> isLoggedIn() async {
    try {
      await _account.get();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<String?> getUserId() async {
    try {
      final user = await _account.get();
      return user.$id;
    } catch (e) {
      return null;
    }
  }

  Future<String?> getUserName() async {
    try {
      final user = await _account.get();
      return user.name;
    } catch (e) {
      return null;
    }
  }

  Future<String?> getUserEmail() async {
    try {
      final user = await _account.get();
      return user.email;
    } catch (e) {
      return null;
    }
  }
  
  // Dispose method to clean up resources
  void dispose() {
    _authStateController.close();
  }
}