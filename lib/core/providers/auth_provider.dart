import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    _checkSession();
  }

  Future<void> _checkSession() async {
    try {
      final p = await SharedPreferences.getInstance();
      final id = p.getString('userId');
      if (id != null) {
        _currentUser = UserModel(
          id: id,
          name: p.getString('userName') ?? 'Usuário',
          email: p.getString('userEmail') ?? '',
          phone: p.getString('userPhone') ?? '',
          age: p.getInt('userAge') ?? 0,
          disability: p.getString('userDisability') ?? '',
          isAnonymous: p.getBool('userIsAnonymous') ?? false,
        );
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
    } finally {
      notifyListeners();
    }
  }

  /// Garante que o estado nunca fique preso em "loading".
  void _resetLoading() {
    if (_status == AuthStatus.loading) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (email.isNotEmpty && password.length >= 6) {
        _currentUser = UserModel(
          id: 'user_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Usuário Inclusa Vision',
          email: email,
          phone: '(11) 99999-0000',
          age: 30,
          disability: 'Visão Subnormal',
        );
        await _saveSession(_currentUser!);
        _status = AuthStatus.authenticated;
        return true;
      } else {
        _errorMessage = 'E-mail ou senha inválidos. Senha mínima de 6 caracteres.';
        _status = AuthStatus.unauthenticated;
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      rethrow;
    } finally {
      _resetLoading();
    }
  }

  Future<bool> signInAnonymously() async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      _currentUser = UserModel.anonymous();
      await _saveSession(_currentUser!);
      _status = AuthStatus.authenticated;
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      rethrow;
    } finally {
      _resetLoading();
    }
  }

  Future<bool> register({
    required String name, required String email, required String password,
    required String phone, required int age, required String disability,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (name.isNotEmpty && email.isNotEmpty && password.length >= 6) {
        _currentUser = UserModel(
          id: 'user_${DateTime.now().millisecondsSinceEpoch}',
          name: name, email: email, phone: phone, age: age, disability: disability,
        );
        await _saveSession(_currentUser!);
        _status = AuthStatus.authenticated;
        return true;
      } else {
        _errorMessage = 'Preencha todos os campos corretamente.';
        _status = AuthStatus.unauthenticated;
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      rethrow;
    } finally {
      _resetLoading();
    }
  }

  Future<void> updateProfile(UserModel updated) async {
    _currentUser = updated;
    await _saveSession(updated);
    notifyListeners();
  }

  Future<void> signOut() async {
    (await SharedPreferences.getInstance()).clear();
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> _saveSession(UserModel u) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('userId', u.id);
    await p.setString('userName', u.name);
    await p.setString('userEmail', u.email);
    await p.setString('userPhone', u.phone);
    await p.setInt('userAge', u.age);
    await p.setString('userDisability', u.disability);
    await p.setBool('userIsAnonymous', u.isAnonymous);
  }
}
