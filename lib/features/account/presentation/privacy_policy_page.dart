import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/env.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/content_width.dart';

/// Shows the policy that is bundled with the app, so it opens offline.
class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  static const asset = 'assets/legal/privacy_policy.txt';

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyPage()));

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  final _text = rootBundle.loadString(PrivacyPolicyPage.asset);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy policy')),
      body: FutureBuilder(
        future: _text,
        builder: (_, snapshot) {
          // The first line is the title, which the bar already shows.
          final lines = (snapshot.data ?? '').split('\n').skip(1);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in lines)
                    if (line.isNotEmpty) _line(line),
                  if (Env.supportEmail.isNotEmpty) ...[
                    _line('Contact'),
                    _line('Write to ${Env.supportEmail}.'),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Lines without a full stop are headings.
  static Widget _line(String line) {
    final isHeading = !line.endsWith('.') && !line.startsWith('Last updated');
    return Padding(
      padding: EdgeInsets.only(top: isHeading ? 20 : 4),
      child: Text(line, style: isHeading ? AppText.title : null),
    );
  }
}
