import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Scaffold with the mystical background gradient and a transparent app bar.
class GradientScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showAppBar;
  final Widget? floatingActionButton;

  const GradientScaffold({
    super.key,
    this.title,
    required this.body,
    this.actions,
    this.leading,
    this.showAppBar = true,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.bgGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        floatingActionButton: floatingActionButton,
        appBar: showAppBar
            ? AppBar(
                title: title != null ? Text(title!) : null,
                actions: actions,
                leading: leading,
              )
            : null,
        body: SafeArea(child: body),
      ),
    );
  }
}
