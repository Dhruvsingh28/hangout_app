import 'package:flutter/material.dart';
import 'package:hangout_project/core/utils/helper_functions/responsive.dart';

/// Scrolling feed layout: one column on phones, two on tablets and landscape
/// phones, three on wide screens. Cards in a row share the tallest one's
/// height, so nothing depends on a fixed aspect ratio or the text scale.
class HangoutsFeedGrid extends StatelessWidget {
  static const double _gap = 12;

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final Widget? header;
  final ScrollPhysics? physics;

  const HangoutsFeedGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.header,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = Responsive.columnsFor(constraints.maxWidth);
        final side = Responsive.sidePadding(constraints.maxWidth);
        final rowCount = (itemCount / columns).ceil();
        final leading = header == null ? 0 : 1;

        return ListView.builder(
          physics: physics,
          // Bottom padding clears the floating "Start a hangout" button.
          padding: EdgeInsets.fromLTRB(side, 20, side, 104),
          itemCount: rowCount + leading,
          itemBuilder: (context, index) {
            if (index < leading) return header;

            final first = (index - leading) * columns;
            return Padding(
              padding: const EdgeInsets.only(bottom: _gap),
              child: columns == 1
                  ? itemBuilder(context, first)
                  : _buildRow(context, first, columns),
            );
          },
        );
      },
    );
  }

  Widget _buildRow(BuildContext context, int first, int columns) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var column = 0; column < columns; column++) ...[
            if (column > 0) const SizedBox(width: _gap),
            Expanded(
              child: first + column < itemCount
                  ? itemBuilder(context, first + column)
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }
}
