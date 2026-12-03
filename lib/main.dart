import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import 'pages/home_shell_page.dart';

void main() {
  runApp(const OlahRasaMobileApp());
}

class OlahRasaMobileApp extends StatelessWidget {
  const OlahRasaMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider<CookieRequest>(
      create: (_) => CookieRequest(),
      child: MaterialApp(
        title: 'OlahRasa Mobile',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.green,
          ),
          useMaterial3: true,
        ),
        home: const HomeShellPage(),
      ),
    );
  }
}
