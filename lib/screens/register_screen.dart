import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app_state.dart';
import '../app_theme.dart';
import '../widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agreed = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      showMessage(context, 'Please accept the Terms and Privacy Policy');
      return;
    }

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
      await userCredential.user!.updateDisplayName(_name.text.trim());
      if (!mounted) return;   
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } on FirebaseAuthException catch (e) {
     if (!mounted) return;

    switch (e.code) {
      case 'email-already-in-use':
        showMessage(context, 'This email is already registered');
        break;

      case 'weak-password':
        showMessage(context, 'Password is too weak');
        break;

      case 'invalid-email':
        showMessage(context, 'Invalid email address');
        break;

      default:
        showMessage(context, e.message ?? 'Registration failed');
    }
  } catch (e) {
    if (!mounted) return;
    showMessage(context, 'Something went wrong');
    debugPrint(e.toString());
  }
 
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create account', style: textTheme.headlineLarge),
                const SizedBox(height: 6),
                Text('Join to save books and track orders.',
                    style: textTheme.bodyMedium),
                const SizedBox(height: 22),
                LabeledField(
                  label: 'Full name',
                  hint: 'Your name',
                  controller: _name,
                  action: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter your name'
                      : null,
                ),
                const SizedBox(height: 14),
                LabeledField(
                  label: 'Email',
                  hint: 'you@example.com',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  action: TextInputAction.next,
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return 'Please enter your email';
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                LabeledField(
                  label: 'Password',
                  hint: 'At least 8 characters',
                  controller: _password,
                  obscure: true,
                  action: TextInputAction.next,
                  validator: (v) => (v == null || v.length < 8)
                      ? 'Password must be at least 8 characters'
                      : null,
                ),
                const SizedBox(height: 14),
                LabeledField(
                  label: 'Confirm password',
                  hint: 'Repeat password',
                  controller: _confirm,
                  obscure: true,
                  action: TextInputAction.done,
                  validator: (v) =>
                      v != _password.text ? 'Passwords do not match' : null,
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: _agreed,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                  activeColor: AppTheme.primaryColor,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('I agree to the Terms and Privacy Policy',
                      style: TextStyle(fontSize: 14)),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                    onPressed: _register, child: const Text('Create account')),
                const SizedBox(height: 12),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Already have an account? ',
                          style: textTheme.bodyMedium),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                            foregroundColor: AppTheme.primaryColor),
                        child: const Text('Log in'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
