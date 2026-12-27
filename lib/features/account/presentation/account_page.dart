import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/content_width.dart';
import '../../auth/presentation/auth_bloc.dart';
import 'delete_account_dialog.dart';
import 'privacy_policy_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final username = context.select<AuthBloc, String>(
      (bloc) => bloc.state.username ?? '',
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ContentWidth(
          maxWidth: 480,
          child: Column(
            children: [
              Image.asset(
                'assets/images/logo.png',
                height: 160,
                excludeFromSemantics: true,
              ),
              Text(
                'COFFEE HOUSE',
                style: AppText.headline.copyWith(color: AppColors.gold),
              ),
              const SizedBox(height: 8),
              Text(
                'Hi $username, enjoy your coffee.',
                textAlign: TextAlign.center,
                style: AppText.muted,
              ),
              const SizedBox(height: 24),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy policy'),
                      onTap: () => PrivacyPolicyPage.open(context),
                    ),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('Licences'),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: 'Coffee House',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Sign out'),
                      onTap: () => context.read<AuthBloc>().add(
                        const SignOutRequested(),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.delete_outline),
                      title: const Text('Delete account'),
                      subtitle: Text('Removes $username and all saved data'),
                      onTap: () => DeleteAccountDialog.show(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
