import 'package:material_ui/material_ui.dart';

class ShadowUtil {
  static BoxShadow getMaterialShadow() => BoxShadow(
    color: Colors.black26,
    spreadRadius: -0.25,
    offset: Offset(0, 1.75),
    blurRadius: 2.0,
  );
}