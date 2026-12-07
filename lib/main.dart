import 'package:flutter/material.dart';
import 'package:olahrasa_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import 'pages/home_shell_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const OlahRasaMobileApp());
}

class OlahRasaMobileApp extends StatelessWidget {
  const OlahRasaMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<CookieRequest>(
          create: (_) => CookieRequest(),
        ),
        ChangeNotifierProvider<AuthState>.value(
          value:  AuthState.instance,
        ),
      ],
      child: MaterialApp(
        title: 'OlahRasa Mobile',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const HomeShellPage(),
      ),
    );
  }
}
