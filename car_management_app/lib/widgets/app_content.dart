import 'package:flutter/material.dart';

class AppContent extends StatelessWidget {
  const AppContent({required this.child, this.maxWidth = 960, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
