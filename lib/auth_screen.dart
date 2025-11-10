import 'package:flutter/material.dart';
import 'auth_service.dart';

class AuthScreen extends StatefulWidget {
  final AuthService auth;
  const AuthScreen({super.key, required this.auth});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _loginKey= GlobalKey<FormState>();
  final _registerKey = GlobalKey<FormState>();
  final _loginEmail= TextEditingController();
  final _loginPass= TextEditingController();
  final _regEmail = TextEditingController();
  final _regPass = TextEditingController();

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPass.dispose();
    _regEmail.dispose();
    _regPass.dispose();
    super.dispose();
  }

  String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email required';
    final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email like test@gsu.com';
  }

  String? _passwordValidator(String? v) {
    if (v== null || v.length < 6) return 'Password must be ≥ 6 characters';
    return null;
  }

  Future<void> _login() async {
    if (!_loginKey.currentState!.validate()) return;
    try {
      await widget.auth.signIn(_loginEmail.text.trim(), _loginPass.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signed in ✅')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign in failed: $e')),
        );
      }
    }
  }

  Future<void> _register() async {
    if (!_registerKey.currentState!.validate()) return;
    try {
      await widget.auth.register(_regEmail.text.trim(), _regPass.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registered 🎉 — you are signed in')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = const SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(title: const Text('Firebase Auth Demo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _loginKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Sign In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      spacing,
                      TextFormField(
                        controller: _loginEmail,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: _emailValidator,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      spacing,
                      TextFormField(
                        controller: _loginPass,
                        decoration: const InputDecoration(labelText: 'Password'),
                        obscureText: true,
                        validator: _passwordValidator,
                      ),
                      spacing,
                      ElevatedButton(onPressed: _login, child: const Text('Sign In')),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _registerKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Register', style:TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      spacing,
                      TextFormField(
                        controller: _regEmail,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: _emailValidator,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      spacing,
                      TextFormField(
                        controller: _regPass,
                        decoration: const InputDecoration(labelText: 'Password (≥ 6)'),
                        obscureText: true,
                        validator: _passwordValidator,
                      ),
                      spacing,
                      ElevatedButton(onPressed: _register, child: const Text('Create Account')),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
