import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../core/services/firebase_service.dart';
import '../core/services/local_cache_service.dart';
import '../models/app_user.dart';

class AuthRepository {
  AuthRepository({
    required AppFirebaseService firebaseService,
    required LocalCacheService cacheService,
  })  : _firebaseService = firebaseService,
        _cacheService = cacheService;

  final AppFirebaseService _firebaseService;
  final LocalCacheService _cacheService;
  final _uuid = const Uuid();

  Future<AppUser?> currentUser() async {
  final firebaseUser =
      _firebaseService.isReady ? _firebaseService.auth.currentUser : null;

  if (firebaseUser != null) {
    final user = AppUser(
      id: firebaseUser.uid,
      name: firebaseUser.displayName ?? 'Student',
      email: firebaseUser.email ?? AppConstants.demoEmail,
      photoUrl: firebaseUser.photoURL,
    );

    await _cacheService.saveMap('current_user', user.toMap());

    return user;
  }

  final cached = _cacheService.readMap('current_user');

  if (cached != null) {
    return AppUser.fromMap(cached);
  }

  return null;
}

  Future<AppUser> signIn(String email, String password) async {
    if (_firebaseService.isReady) {
      try {
        final result = await _firebaseService.auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        return _fromFirebaseUser(result.user, email);
      } on firebase_auth.FirebaseAuthException catch (error) {
        if (error.code != 'network-request-failed') rethrow;
      } catch (_) {
        // Demo mode continues below.
      }
    }
    return _demoUser(email);
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_firebaseService.isReady) {
      try {
        final result = await _firebaseService.auth
            .createUserWithEmailAndPassword(email: email, password: password);
        await result.user?.updateDisplayName(name);
        final user = _fromFirebaseUser(result.user, email).copyWith(name: name);
        await _cacheService.saveMap('current_user', user.toMap());
        return user;
      } catch (_) {
        // Demo mode continues below.
      }
    }
    final user = AppUser(
      id: _uuid.v4(),
      name: name,
      email: email,
      xp: 120,
      streak: 3,
    );
    await _cacheService.saveMap('current_user', user.toMap());
    return user;
  }

  Future<AppUser> signInWithGoogle() async {
    if (_firebaseService.isReady) {
      try {
        final googleUser = await GoogleSignIn.instance.authenticate();
        final googleAuth = googleUser.authentication;
        final credential = firebase_auth.GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );
        final result = await _firebaseService.auth.signInWithCredential(
          credential,
        );
        return _fromFirebaseUser(result.user, googleUser.email);
      } catch (_) {
        // Demo mode continues below.
      }
    }

    final user = AppUser(
      id: _uuid.v4(),
      name: 'Google Student',
      email: 'google.student@studyhub.ai',
      xp: 300,
      streak: 8,
    );
    await _cacheService.saveMap('current_user', user.toMap());
    return user;
  }

  Future<void> resetPassword(String email) async {
    if (_firebaseService.isReady) {
      await _firebaseService.auth.sendPasswordResetEmail(email: email);
    }
  }

  Future<void> signOut() async {
    await _cacheService.clearSession();
    if (_firebaseService.isReady) {
      await _firebaseService.auth.signOut();
      await GoogleSignIn.instance.signOut();
    }
  }

  Future<void> updateProfile(AppUser user) async {
    await _cacheService.saveMap('current_user', user.toMap());
    if (_firebaseService.isReady) {
      await _firebaseService.syncDocument(
        collection: 'users',
        id: user.id,
        data: user.toMap(),
      );
    }
  }

  AppUser _fromFirebaseUser(
    firebase_auth.User? firebaseUser,
    String fallbackEmail,
  ) {
    final user = AppUser(
      id: firebaseUser?.uid ?? _uuid.v4(),
      name: firebaseUser?.displayName ?? 'Student',
      email: firebaseUser?.email ?? fallbackEmail,
      photoUrl: firebaseUser?.photoURL,
      xp: 180,
      streak: 4,
    );
    _cacheService.saveMap('current_user', user.toMap());
    return user;
  }

  AppUser _demoUser(String email) {
    final user = AppUser(
      id: 'demo-${email.hashCode.abs()}',
      name:
          email == AppConstants.demoEmail ? 'Aruzhan Student' : 'StudyHub User',
      email: email,
      level: 5,
      xp: 820,
      streak: 12,
    );
    _cacheService.saveMap('current_user', user.toMap());
    return user;
  }
  Stream<firebase_auth.User?> authStateChanges() {
  return _firebaseService.auth.authStateChanges();
}
}
