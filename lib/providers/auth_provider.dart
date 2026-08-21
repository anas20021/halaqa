import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:halaqa/models/app_user.dart';
import 'package:halaqa/utils/app_features.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const String _localAdminId = 'admin_local';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AppUser? _currentUser;
  bool _isLoading = false;
  bool _isInitializing = true;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    _isInitializing = true;
    notifyListeners();
    
    try {
      // 1. Check Firebase Auth first
      final user = _auth.currentUser;
      if (user != null) {
        await _fetchUserData(user.uid);
      } 
      // 2. If no Firebase Auth user, check local storage for custom username session
      else {
        final prefs = await SharedPreferences.getInstance();
        final savedUsername = prefs.getString('saved_username');
        final savedPassword = prefs.getString('saved_password');
        
        if (savedUsername != null && savedPassword != null) {
          try {
            // Call login but don't let it trigger the global isLoading if we are initializing
            await login(savedUsername, savedPassword, persist: false);
          } catch (e) {
            debugPrint('Silent login failed: $e');
            // If silent login fails, clear it to avoid stuck state
            await _clearSession();
          }
        }
      }
    } catch (e) {
      debugPrint('Check current user error: $e');
    } finally {
      _isInitializing = false;
      _isLoading = false; // Ensure both are false
      notifyListeners();
    }
  }

  Future<void> _fetchUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      _currentUser = AppUser.fromMap(doc.data()!, doc.id);
    }
  }

  Future<bool> login(String username, String password, {bool persist = true}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. محاولة البحث في Firestore عن المستخدم
      QuerySnapshot<Map<String, dynamic>>? query;
      bool firestoreAvailable = true;

      try {
        query = await _db
            .collection('users')
            .where('username', isEqualTo: username)
            .limit(1)
            .get()
            .timeout(const Duration(seconds: 8));
      } catch (firestoreError) {
        // Firestore غير متاح (timeout أو permission denied) — نحاول الـ fallback
        firestoreAvailable = false;
        debugPrint('Firestore unavailable during login: $firestoreError');
      }

      // 2. إذا Firestore غير متاح، نتحقق من بيانات الـ admin محلياً
      if (!firestoreAvailable || query == null) {
        if (username == 'admin' && password == 'admin123') {
          _currentUser = AppUser(
            id: _localAdminId,
            name: 'المدير',
            username: 'admin',
            role: UserRole.admin,
          );
          if (persist) await _saveSession(username, password);
          return true;
        }
        throw 'تعذر الاتصال بقاعدة البيانات. تحقق من الإنترنت وأذونات Firebase.';
      }

      // 3. Firestore متاح — منطق تسجيل الدخول العادي
      if (query.docs.isEmpty) {
        if (username == 'admin' && password == 'admin123') {
          final result = await _createInitialAdmin();
          if (result && persist) {
            await _saveSession(username, password);
          }
          return result;
        }
        throw 'اسم المستخدم غير موجود';
      }

      final userData = query.docs.first.data();
      final userId = query.docs.first.id;

      // محاولة تسجيل الدخول عبر Firebase Auth
      final email = userData['email'] ?? '$username@halaqa.com';
      final firestorePassword = userData['password'];

      try {
        final userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        if (userCredential.user != null) {
          _currentUser = AppUser.fromMap(userData, userId);
          if (persist) {
            await _saveSession(username, password);
          }
          return true;
        }
      } on FirebaseAuthException catch (authEx) {
        // التحقق من صحة كلمة السر عبر قاعدة البيانات كحل بديل (Fallback)
        if (firestorePassword != null && firestorePassword == password) {
          debugPrint('FirebaseAuth login failed ($authEx). Falling back to Firestore password verification.');
          
          // محاولة مزامنة الحساب في الخلفية مع FirebaseAuth لكي يعمل بشكل طبيعي في المرة القادمة
          try {
            final FirebaseApp secondaryApp = await Firebase.initializeApp(
              name: 'SecondaryApp_Sync_${DateTime.now().millisecondsSinceEpoch}',
              options: Firebase.app().options,
            );
            final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
            await secondaryAuth.createUserWithEmailAndPassword(
              email: email,
              password: password,
            );
            await secondaryApp.delete();
          } catch (syncEx) {
            debugPrint('Failed to sync credentials to Auth on the fly: $syncEx');
          }

          _currentUser = AppUser.fromMap(userData, userId);
          if (persist) {
            await _saveSession(username, password);
          }
          return true;
        }
        rethrow;
      }
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<void> _saveSession(String username, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_username', username);
      await prefs.setString('saved_password', password);
    } catch (e) {
      debugPrint('Save session error: $e');
    }
  }

  Future<void> _clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('saved_username');
      await prefs.remove('saved_password');
    } catch (e) {
      debugPrint('Clear session error: $e');
    }
  }

  Future<bool> _createInitialAdmin() async {
    try {
      final adminData = {
        'name': 'محمد سليج',
        'username': 'admin',
        'password': 'admin123',
        'role': 'admin',
        'email': 'admin@halaqa.com',
        'accessibleFeatures': AppFeatures.defaultAdminFeatures,
      };
      final docRef = await _db.collection('users').add(adminData);
      _currentUser = AppUser.fromMap(adminData, docRef.id);
      return true;
    } catch (e) {
      debugPrint('Create admin error: $e');
      return false;
    }
  }

  Future<void> updateProfile({required String name}) async {
    final user = _currentUser;
    if (user == null) throw 'لا يوجد مستخدم مسجل الدخول';
    if (user.id == _localAdminId) throw 'لا يمكن تعديل حساب المدير المحلي المؤقت';

    await _db.collection('users').doc(user.id).update({'name': name});
    _currentUser = user.copyWith(name: name);
    notifyListeners();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _currentUser;
    if (user == null) throw 'لا يوجد مستخدم مسجل الدخول';
    if (user.id == _localAdminId) throw 'لا يمكن تغيير كلمة مرور المدير المحلي المؤقت';

    final doc = await _db.collection('users').doc(user.id).get();
    final storedPassword = doc.data()?['password'];

    final authUser = _auth.currentUser;
    if (authUser != null && authUser.email != null) {
      try {
        await authUser.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: authUser.email!, password: currentPassword),
        );
        await authUser.updatePassword(newPassword);
      } on FirebaseAuthException catch (e) {
        // الحساب قد لا يكون مزامناً مع Auth، نتحقق من كلمة المرور المخزنة كحل بديل
        debugPrint('Auth password change failed: $e');
        if (storedPassword != currentPassword) throw 'كلمة المرور الحالية غير صحيحة';
      }
    } else if (storedPassword != currentPassword) {
      throw 'كلمة المرور الحالية غير صحيحة';
    }

    await _db.collection('users').doc(user.id).update({'password': newPassword});

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('saved_username') != null) {
      await _saveSession(user.username, newPassword);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    await _clearSession();
    _currentUser = null;
    notifyListeners();
  }

  // Add a new teacher user
  Future<void> createTeacherAccount({
    required String username,
    required String password,
    required String name,
    required String teacherId,
  }) async {
    final email = '$username@halaqa.com';
    
    try {
      final FirebaseApp secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );
      
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      await secondaryApp.delete();
    } catch (e) {
      debugPrint('Error creating Auth user for teacher: $e');
    }

    final userData = {
      'name': name,
      'username': username,
      'password': password, // حفظ كلمة المرور في قاعدة البيانات لتسهيل الدخول والعرض
      'role': 'teacher',
      'teacherId': teacherId,
      'email': email,
      'accessibleFeatures': AppFeatures.defaultTeacherFeatures,
      'createdAt': FieldValue.serverTimestamp(),
    };
    
    await _db.collection('users').doc(teacherId).set(userData);
  }

  // Add a generic user to Firestore & Firebase Auth
  Future<void> createUserAccount({
    required String username,
    required String password,
    required String name,
    required String role,
    List<String>? accessibleFeatures,
  }) async {
    final email = '$username@halaqa.com';
    
    try {
      final FirebaseApp secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp_Create_${DateTime.now().millisecondsSinceEpoch}',
        options: Firebase.app().options,
      );
      
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      await secondaryApp.delete();
    } catch (e) {
      debugPrint('Error creating Auth user: $e');
    }

    final userData = {
      'name': name,
      'username': username,
      'password': password,
      'role': role,
      'email': email,
      'accessibleFeatures': accessibleFeatures ?? (role == 'admin' ? AppFeatures.defaultAdminFeatures : AppFeatures.defaultTeacherFeatures),
      'createdAt': FieldValue.serverTimestamp(),
    };
    
    await _db.collection('users').add(userData);
  }

  // Update a user in Firestore
  Future<void> updateUserAccount(String userId, Map<String, dynamic> data) async {
    // إذا كان هناك تحديث لكلمة المرور في الـ Auth، يمكننا محاولة التحديث أيضاً
    if (data.containsKey('username') && data.containsKey('password')) {
      final email = '${data['username']}@halaqa.com';
      // تحديث حساب الـ Auth تلقائياً عند أول عملية تسجيل دخول ناجحة بفضل الـ fallback
    }
    await _db.collection('users').doc(userId).update(data);
  }

  // Delete a user from Firestore
  Future<void> deleteUserAccount(String userId) async {
    await _db.collection('users').doc(userId).delete();
  }
}
