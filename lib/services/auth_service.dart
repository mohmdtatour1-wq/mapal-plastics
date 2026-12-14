import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  String? _username;
  String? _passwordHash;
  String? _salt;

  bool _loggedIn = false;

  bool get hasAccount => _username != null;
  bool get isLoggedIn => _loggedIn;
  String get username => _username ?? '';

  String hashPassword(String password, String salt) {
    return sha256.convert(
      utf8.encode('$salt:$password'),
    ).toString();
  }

  String? createAccount(String username, String password) {
    username = username.trim();

    if (hasAccount) {
      return 'An account already exists';
    }

    if (username.isEmpty) {
      return 'Enter a username';
    }

    if (password.length < 8) {
      return 'Password must contain at least 8 characters';
    }

    final random = Random.secure();

    _salt = base64UrlEncode(
      List.generate(16, (_) => random.nextInt(256)),
    );

    _username = username;
    _passwordHash = hashPassword(password, _salt!);
    _loggedIn = true;

    notifyListeners();
    return null;
  }

  String? login(String username, String password) {
    if (!hasAccount) {
      return 'Create an account first';
    }

    if (username.trim() != _username ||
        hashPassword(password, _salt!) != _passwordHash) {
      return 'Incorrect username or password';
    }

    _loggedIn = true;
    notifyListeners();

    return null;
  }

  void logout() {
    _loggedIn = false;
    notifyListeners();
  }
}