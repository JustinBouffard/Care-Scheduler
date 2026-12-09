import 'package:flutter/material.dart';

import '../core/services/demo_auth_service.dart';
import '../models/account_role.dart';
import '../models/patient.dart';

class CreateAccountScreen extends StatefulWidget {
  final DemoAuthService authService;

  const CreateAccountScreen({super.key, required this.authService});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  static const Color primaryPurple = Color(0xFF7654B8);
  AccountRole _role = AccountRole.patient;
  bool _isCreating = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isCreating = true);
    try {
      final created = await widget.authService.createAccount(
        username: _usernameController.text,
        password: _passwordController.text,
        role: _role,
        patient: _role == AccountRole.patient
            ? PatientDraft(
                name: _nameController.text,
                age: int.parse(_ageController.text.trim()),
                detail: '',
              )
            : null,
      );
      if (!mounted) return;
      if (!created) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('That username is already in use.')),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created. Please sign in.')),
      );
      Navigator.pop(context);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to create account: $error')),
      );
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Back to Sign In'),
                  style: TextButton.styleFrom(foregroundColor: primaryPurple),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(
                            Icons.person_add_alt_1_rounded,
                            color: primaryPurple,
                            size: 64,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Create your account',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 20),
                          DropdownButtonFormField<AccountRole>(
                            initialValue: _role,
                            decoration: const InputDecoration(
                              labelText: 'Role',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: AccountRole.patient,
                                child: Text('Patient'),
                              ),
                              DropdownMenuItem(
                                value: AccountRole.doctor,
                                child: Text('Doctor'),
                              ),
                            ],
                            onChanged: _isCreating
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() => _role = value);
                                    }
                                  },
                          ),
                          if (_role == AccountRole.patient) ...[
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Full name',
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Please enter your name.'
                                  : null,
                            ),
                            TextFormField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Age',
                              ),
                              validator: (value) {
                                final age = int.tryParse(value?.trim() ?? '');
                                return age == null || age < 1 || age > 120
                                    ? 'Enter an age from 1 to 120.'
                                    : null;
                              },
                            ),
                          ],
                          TextFormField(
                            controller: _usernameController,
                            decoration: const InputDecoration(
                              labelText: 'Username',
                            ),
                            validator: (value) {
                              final username =
                                  value?.trim().toLowerCase() ?? '';
                              return RegExp(r'^[a-z0-9._-]{3,40}$')
                                      .hasMatch(username)
                                  ? null
                                  : 'Use 3-40 letters, numbers, dots, underscores or hyphens.';
                            },
                          ),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Password',
                            ),
                            validator: (value) =>
                                value == null || value.length < 8
                                ? 'Use at least 8 characters.'
                                : null,
                          ),
                          TextFormField(
                            controller: _confirmationController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Confirm password',
                            ),
                            validator: (value) =>
                                value != _passwordController.text
                                ? 'Passwords do not match.'
                                : null,
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _isCreating ? null : _createAccount,
                            child: Text(
                              _isCreating
                                  ? 'Creating account...'
                                  : 'Create account',
                            ),
                          ),
                        ],
                      ),
                    ),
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
