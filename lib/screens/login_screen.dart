import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cubits/auth_cubit.dart';
import '../theme/season_palette.dart';
import '../utils/validators.dart';
import '../widgets/responsive_center.dart';
import 'notes_screen.dart';

/// LW12: login screen that uses BlocConsumer with the AuthCubit.
///
///   listener -> things that happen ONCE: SnackBar, save the name, go back
///   builder  -> what is drawn for the current state (the button/spinner)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    // The form shows the red messages under the fields...
    if (!_formKey.currentState!.validate()) return;
    // ...and the cubit repeats the check, then runs the (fake) login.
    context.read<AuthCubit>().login(
          _emailController.text,
          _passwordController.text,
        );
  }

  void _fillDemo() {
    _emailController.text = AuthCubit.demoEmail;
    _passwordController.text = AuthCubit.demoPassword;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: const Text('Log in')),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 480,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) async {
                if (state is AuthError) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(state.message)));
                } else if (state is AuthSuccess) {
                  // Same key as the Notes screen: Profile and Home show this name.
                  await widget.prefs
                      .setString(NotesScreen.nameKey, state.username);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Welcome, ${state.username}!')),
                  );
                  Navigator.of(context).pop();
                }
              },
              builder: (context, state) {
                final isLoading = state is AuthLoading;
                return Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Welcome back',
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        enabled: !isLoading,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        enabled: !isLoading,
                        obscureText: _hidePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _hidePassword ? 'Show password' : 'Hide password',
                            icon: Icon(_hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                            onPressed: () =>
                                setState(() => _hidePassword = !_hidePassword),
                          ),
                        ),
                        validator: Validators.password,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: isLoading ? null : _submit,
                        child: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Log in'),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: p.creamLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.beige),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Demo account',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(
                              '${AuthCubit.demoEmail}\n${AuthCubit.demoPassword}\n\n'
                              'University demonstration only: nothing is sent to '
                              'a server and this is not real security.',
                              style: TextStyle(color: p.coffee, fontSize: 12),
                            ),
                            TextButton(
                              onPressed: isLoading ? null : _fillDemo,
                              child: const Text('Fill demo credentials'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
