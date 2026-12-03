import 'package:flutter/material.dart';
import 'package:pry004_noti_local/models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  UserModel? user;
  String error = '';

  bool login(String username, String password) {
    if (username == 'admin' && password == 'admin') {
      user = UserModel(username: username);
      error = '';
      notifyListeners();
      return true;
    }

    user = null;
    error = 'Usuario o contraseña incorrectos.';
    notifyListeners();
    return false;
  }

  void logout() {
    user = null;
    error = '';
    notifyListeners();
  }
}

