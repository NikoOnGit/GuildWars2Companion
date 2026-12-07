// @dart=2.12

import 'package:flutter/widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class TabEntry {
  final Widget widget;
  final String title;
  final IconData? icon;
  final FaIconData? faIcon;
  final double iconSize;
  final Color color;

  TabEntry(this.widget, this.title, IconData icon, this.iconSize, this.color)
      : icon = icon,
        faIcon = null;

  TabEntry.fa(
      this.widget, this.title, FaIconData icon, this.iconSize, this.color)
      : faIcon = icon,
        icon = null;
}
