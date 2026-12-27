import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/data_view.dart';

/// Shown when the database cannot open, instead of a blank screen.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const Scaffold(
        body: MessageView(
          icon: Icons.error_outline,
          message:
              'Coffee House could not open its storage.\n'
              'Close the app and open it again.',
        ),
      ),
    );
  }
}
