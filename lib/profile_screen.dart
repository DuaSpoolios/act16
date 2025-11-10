import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AuthService auth;
  const ProfileScreen({super.key, required this.auth});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _pwKey= GlobalKey<FormState>();
  final _newPass= TextEditingController();

  @override
  void dispose() {
    _newPass.dispose();
    super.dispose();
  }

  String? _passwordValidator(String? v) {
    if (v == null || v.length < 6) return 'Password must be ≥ 6 characters';
    return null;
  }

  Future<void> _updatePassword() async {
    if (!_pwKey.currentState!.validate()) return;
    try {
      await widget.auth.changePassword(_newPass.text);
      if (mounted) {
        _newPass.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password updated ✅')),
        );
      }
    } catch (e) {
      final message= e.toString().contains('requires-recent-login')
          ? 'Password change requires recent login. Please sign out and sign back in, then try again.'
          : 'Password update failed: $e';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  Future<void> _logout() async {
    await widget.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => AuthScreen(auth: widget.auth)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.auth.currentUser;
    final email= user?.email ?? '(no email)';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout), tooltip: 'Logout'),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Signed in as:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(email, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),
            const Text('Change Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Form(
              key: _pwKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _newPass,
                      obscureText: true,
                      validator: _passwordValidator,
                      decoration: const InputDecoration(
                        labelText: 'New password (≥ 6)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(onPressed: _updatePassword, child: const Text('Update')),
                ],
              ),
            ),
            const Spacer(),
            Center(
              child: TextButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
