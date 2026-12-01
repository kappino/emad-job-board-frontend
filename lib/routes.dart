import 'package:flutter/material.dart';

import 'providers/auth_provider.dart';
import 'screens/board_screen.dart';
import 'screens/company_home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

class Routes {
  static const board = '/';
  static const login = '/login';
  static const register = '/register';
  static const company = '/company';

  static MaterialPageRoute<dynamic> _page(RouteSettings s, Widget w) =>
      MaterialPageRoute(settings: s, builder: (_) => w);

  static Route<dynamic> generate(RouteSettings s, AuthProvider auth) {
    final name = s.name ?? board;

    // Route guard: area azienda accessibile solo se autenticati
    if (name == company && !auth.isLoggedIn) {
      return _page(const RouteSettings(name: login), const LoginScreen());
    }

    switch (name) {
      case login:
        return _page(s, const LoginScreen());
      case register:
        return _page(s, const RegisterScreen());
      case company:
        return _page(s, const CompanyHomeScreen());
      case board:
      default:
        return _page(const RouteSettings(name: board), const BoardScreen());
    }
  }
}
