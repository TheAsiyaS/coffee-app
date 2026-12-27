import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a web page in the browser, and says so when that is not possible.
Future<void> openLink(BuildContext context, String address) =>
    _open(context, Uri.parse(address), 'This link could not be opened.');

/// Opens the user's mail app with a draft.
Future<void> openEmail(
  BuildContext context, {
  required String to,
  required String subject,
  String body = '',
}) => _open(
  context,
  Uri(
    scheme: 'mailto',
    path: to,
    // Uri's own query encoding writes spaces as +, which mail apps show.
    query:
        'subject=${Uri.encodeComponent(subject)}'
        '&body=${Uri.encodeComponent(body)}',
  ),
  'No mail app was found. Write to $to.',
);

Future<void> _open(BuildContext context, Uri uri, String failure) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    opened = false;
  }
  if (!opened) messenger.showSnackBar(SnackBar(content: Text(failure)));
}
