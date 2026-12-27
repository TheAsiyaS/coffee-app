import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_bloc.dart';

/// Asks for the password before the account is deleted. It closes when the
/// user is signed out, because the app then closes every open page.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const DeleteAccountDialog(),
  );

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _delete() =>
      context.read<AuthBloc>().add(AccountDeletionSubmitted(_password.text));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    return AlertDialog(
      title: const Text('Delete your account?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This removes your account, cart, orders, favourites, ratings '
              'and diary from this device. You cannot undo it.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _password,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _delete(),
              decoration: InputDecoration(
                labelText: 'Your password',
                errorText: state.errorMessage,
                errorMaxLines: 3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: state.isBusy ? null : _delete,
          child: Text(state.isBusy ? 'Deleting…' : 'Delete'),
        ),
      ],
    );
  }
}
