import 'package:material_ui/material_ui.dart';

/// Centres [child] and stops it from getting too wide on tablets and the web.
class ContentWidth extends StatelessWidget {
  const ContentWidth({required this.child, super.key, this.maxWidth = 760});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
