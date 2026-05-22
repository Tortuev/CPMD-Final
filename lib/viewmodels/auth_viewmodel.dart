import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  bool _isBusy = false;
  String? _error;

  AppUser? get user => _user;
  bool get isBusy => _isBusy;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> loadSession() async {
    _setBusy(true);
    _user = await _repository.currentUser();
    _setBusy(false);
  }

  Future<bool> signIn(String email, String password) async {
    return _run(() async {
      _user = await _repository.signIn(email, password);
    });
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _run(() async {
      _user = await _repository.register(
        name: name,
        email: email,
        password: password,
      );
    });
  }

  Future<bool> signInWithGoogle() {
    return _run(() async {
      _user = await _repository.signInWithGoogle();
    });
  }

  Future<void> resetPassword(String email) async {
    await _run(() => _repository.resetPassword(email));
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    final current = _user;
    if (current == null) return;
    _user = current.copyWith(name: name, email: email);
    await _repository.updateProfile(_user!);
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _setBusy(true);
    _error = null;
    try {
      await action();
      _setBusy(false);
      return true;
    } catch (error) {
      _error = error.toString();
      _setBusy(false);
      return false;
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
  void listenAuthState() {
  _repository.authStateChanges().listen((firebaseUser) async {
    if (firebaseUser != null) {
      _user = AppUser(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'Student',
        email: firebaseUser.email ?? '',
        photoUrl: firebaseUser.photoURL,
      );
    } else {
      _user = null;
    }

    notifyListeners();
  });
}
}
