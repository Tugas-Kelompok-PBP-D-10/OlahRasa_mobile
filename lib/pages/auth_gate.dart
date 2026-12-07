import 'package:flutter/material.dart';

import '../services/auth_state.dart';
import '../theme/app_theme.dart';
import 'landing_page.dart';
import 'authentication_page.dart';
import 'home_shell_page.dart';

enum _OnboardingScreen {
  landing,
  login,
  register,
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthState _auth = AuthState.instance;

  _OnboardingScreen _screen =
      _OnboardingScreen.landing;

  @override
  void initState() {
    super.initState();

    _auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);

    super.dispose();
  }

  void _onAuthChanged() {
    if (!mounted) return;

    setState(() {
      if (!_auth.isLoggedIn) {
        _screen = _OnboardingScreen.landing;
      }
    });
  }

  void _showLanding() {
    setState(() {
      _screen = _OnboardingScreen.landing;
    });
  }

  void _showLogin() {
    setState(() {
      _screen = _OnboardingScreen.login;
    });
  }

  void _showRegister() {
    setState(() {
      _screen = _OnboardingScreen.register;
    });
  }

  @override
  Widget build(BuildContext context) {
    // SUDAH LOGIN
    if (_auth.isLoggedIn) {
      return const HomeShellPage();
    }

    // LANDING PAGE
    if (_screen == _OnboardingScreen.landing) {
      return LandingPage(
        onLogin: _showLogin,
        onRegister: _showRegister,
      );
    }

    // LOGIN DAN REGISTER
    return Scaffold(
      backgroundColor: AppColors.onboardingGreen,
      appBar: AppBar(
        backgroundColor: AppColors.onboardingGreen,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _showLanding,
        ),
      ),
      body: SafeArea(
        child: AuthenticationPage(
          key: ValueKey(_screen),
          initialRegister:
              _screen == _OnboardingScreen.register,
        ),
      ),
    );
  }
}
