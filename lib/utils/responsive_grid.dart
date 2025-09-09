
import 'package:flutter/material.dart';

/// Grid responsivo
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  const ResponsiveGrid({required this.children, super.key});

  int _colsForWidth(double w) {
    if (w >= 1500) return 4;
    if (w >= 1100) return 3;
    if (w >= 760) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = _colsForWidth(c.maxWidth);
      return GridView.count(
        crossAxisCount: cols,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 16 / 11,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: children,
      );
    });
  }
}


