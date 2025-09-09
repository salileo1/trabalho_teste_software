import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:redline_motors/screens/app_shell.dart';
import 'package:redline_motors/screens/login_page.dart';

class RedlineApp extends StatelessWidget {
  const RedlineApp({super.key});

  static const Color brandRed = Color.fromARGB(255, 229, 35, 41);
  static const Color brandBlack = Color(0xFF0E0E10);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Redline Motors',
      theme: ThemeData(useMaterial3: true),
      home: FirebaseAuth.instance.currentUser != null
          ? const AppShell()
          : const TransparentGate(),
    );
  }
}

class TransparentGate extends StatefulWidget {
  const TransparentGate({super.key});
  @override
  State<TransparentGate> createState() => _TransparentGateState();
}

class _TransparentGateState extends State<TransparentGate> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          opaque: false,
          pageBuilder: (_, __, ___) => const LoginPage(),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: SizedBox.shrink(),
    );
  }
}
