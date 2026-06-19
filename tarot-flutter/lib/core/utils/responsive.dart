import 'package:flutter/widgets.dart';

/// Simple responsive breakpoints + helpers.
class Responsive {
  Responsive._();

  static const double mobile = 600;
  static const double tablet = 1024;

  static bool isMobile(BuildContext c) =>
      MediaQuery.sizeOf(c).width < mobile;
  static bool isTablet(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    return w >= mobile && w < tablet;
  }

  static bool isDesktop(BuildContext c) =>
      MediaQuery.sizeOf(c).width >= tablet;

  /// Caps content width on large screens so layouts stay readable.
  static double contentMaxWidth(BuildContext c) =>
      isDesktop(c) ? 720 : double.infinity;
}

/// Centers and width-constrains its child for large screens.
class ConstrainedBody extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const ConstrainedBody({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
