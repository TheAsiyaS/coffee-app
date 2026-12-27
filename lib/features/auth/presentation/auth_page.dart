import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../domain/credential_rules.dart';
import 'auth_bloc.dart';

/// Sign in and sign up, on one card over a photo.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _isSignUp = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _changeForm(int index) {
    // Messages from the other form would be confusing here.
    _formKey.currentState?.reset();
    setState(() => _isSignUp = index == 1);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      _isSignUp
          ? SignUpSubmitted(_username.text, _password.text)
          : SignInSubmitted(_username.text, _password.text),
    );
  }

  Future<void> _explainForgottenPassword() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Forgot your password?'),
      content: const Text(
        'Your account exists only on this device, so nobody can send you a '
        'new password. You can create a new account with another username.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/sign_in.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 170,
                      semanticLabel: 'Coffee House logo',
                    ),
                    const Text(
                      'COFFEE HOUSE',
                      style: TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: 25,
                        color: AppColors.goldLight,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _card(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card() {
    final isBusy = context.select<AuthBloc, bool>((bloc) => bloc.state.isBusy);
    return Card(
      color: AppColors.surface.withValues(alpha: 0.85),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                DefaultTabController(
                  length: 2,
                  child: TabBar(
                    onTap: _changeForm,
                    tabs: const [
                      Tab(text: 'Sign In'),
                      Tab(text: 'Sign Up'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _username,
                  autofillHints: [
                    if (_isSignUp)
                      AutofillHints.newUsername
                    else
                      AutofillHints.username,
                  ],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: _isSignUp
                      ? CredentialRules.username
                      : CredentialRules.required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: !_showPassword,
                  autofillHints: [
                    if (_isSignUp)
                      AutofillHints.newPassword
                    else
                      AutofillHints.password,
                  ],
                  textInputAction: _isSignUp
                      ? TextInputAction.next
                      : TextInputAction.done,
                  onFieldSubmitted: _isSignUp ? null : (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      tooltip: _showPassword
                          ? 'Hide password'
                          : 'Show password',
                      onPressed: () =>
                          setState(() => _showPassword = !_showPassword),
                      icon: Icon(
                        _showPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                    ),
                  ),
                  validator: _isSignUp
                      ? CredentialRules.password
                      : CredentialRules.required,
                ),
                if (_isSignUp) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    obscureText: !_showPassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'Confirm password',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (value) => value == _password.text
                        ? null
                        : 'The passwords do not match.',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Your account and everything you save stay on this '
                    'device.',
                    style: AppText.muted,
                  ),
                ] else
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _explainForgottenPassword,
                      child: const Text('Forgot password?'),
                    ),
                  ),
                const SizedBox(height: 12),
                BusyButton(
                  label: _isSignUp ? 'Create account' : 'Sign in',
                  isBusy: isBusy,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
