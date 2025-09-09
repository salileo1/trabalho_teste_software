import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:redline_motors/screens/app_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.authChanges,
    this.loginImpl,
    this.signupImpl,
  });

  final Stream<User?>? authChanges;
  final Future<void> Function(String email, String password)? loginImpl;
  final Future<void> Function(String email, String password)? signupImpl;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String? _err;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _withBusy(Future<void> Function() fn) async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await fn();
    } catch (e) {
      setState(() {
        _err = _friendly(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  String _friendly(Object e) {
    final code = (e is FirebaseAuthException) ? e.code : '';
    switch (code) {
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'user-disabled':
        return 'Usuário desativado.';
      case 'user-not-found':
        return 'Usuário não encontrado.';
      case 'wrong-password':
        return 'Senha incorreta.';
      case 'email-already-in-use':
        return 'E-mail já cadastrado.';
      case 'weak-password':
        return 'Senha muito fraca.';
      default:
        return 'Erro de autenticação.';
    }
  }

  Future<void> _loginEmail() async {
    final e = _email.text.trim(), p = _pass.text;
    if (e.isEmpty || p.isEmpty) {
      setState(() => _err = 'Informe e-mail e senha');
      return;
    }
    await _withBusy(() async {
      if (widget.loginImpl != null) {
        await widget.loginImpl!(e, p);
      } else {
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: e, password: p);
      }
    });
  }

  Future<void> _signupEmail() async {
    final e = _email.text.trim(), p = _pass.text;
    if (p.length < 6) {
      setState(() => _err = 'Senha >= 6 caracteres');
      return;
    }
    await _withBusy(() async {
      if (widget.signupImpl != null) {
        await widget.signupImpl!(e, p);
      } else {
        await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: e, password: p);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: widget.authChanges ?? FirebaseAuth.instance.authStateChanges(),
      builder: (_, snap) {
        if (snap.data != null) {
          Future.microtask(() {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const AppShell()),
            );
          });
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                color: Colors.white.withOpacity(0.96),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Entrar',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                            labelText: 'E-mail', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _pass,
                        obscureText: true,
                        decoration: const InputDecoration(
                            labelText: 'Senha', border: OutlineInputBorder()),
                      ),
                      if (_err != null) ...[
                        const SizedBox(height: 10),
                        Text(_err!, style: const TextStyle(color: Colors.red)),
                      ],
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: _busy ? null : _loginEmail,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red[700],
                            ),
                            child: _busy
                                ? const SizedBox(
                                    height: 16,
                                    width: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ))
                                : const Text('Entrar'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _busy ? null : _signupEmail,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red[700],
                              side: BorderSide(color: Colors.red[700]!),
                            ),
                            child: const Text('Criar conta'),
                          ),
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
