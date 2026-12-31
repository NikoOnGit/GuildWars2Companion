import 'package:material_ui/material_ui.dart';

/// [padding] with enough room at the bottom to clear the system navigation,
/// for scroll views that set their own padding.
EdgeInsets clearBottomInset(BuildContext context, EdgeInsets padding) {
  final inset = MediaQuery.paddingOf(context).bottom;
  return inset > padding.bottom ? padding.copyWith(bottom: inset) : padding;
}

class CompanionListView extends StatelessWidget {
  final List<Widget> children;

  CompanionListView({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    EdgeInsets defaultPadding = MediaQuery
      .of(context)
      .padding;

    return ListView(
      padding: defaultPadding
        .copyWith(
          top: 6.0,
          left: 0.0,
          right: 0.0,
          bottom: defaultPadding.bottom > 6.0 ? defaultPadding.bottom : 6.0
        ),
      children: children,
    );
  }
}