// @dart=2.12

import 'package:flutter/widgets.dart';

class TabEntry {
  final Widget widget;
  final String title;
  final IconData icon;
  final double iconSize;
  final Color color;

  TabEntry(this.widget, this.title, this.icon, this.iconSize, this.color);
}
