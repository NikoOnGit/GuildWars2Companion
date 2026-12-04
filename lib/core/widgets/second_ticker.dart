// @dart=2.12

import 'dart:async';

import 'package:flutter/widgets.dart';

class SecondTicker extends StatefulWidget {
  final WidgetBuilder builder;

  const SecondTicker({Key? key, required this.builder}) : super(key: key);

  @override
  _SecondTickerState createState() => _SecondTickerState();
}

class _SecondTickerState extends State<SecondTicker> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _scheduleTick();
  }

  void _scheduleTick() {
    // Keep countdown updates aligned with wall-clock second boundaries.
    final remaining = Duration.microsecondsPerSecond -
        DateTime.now().microsecondsSinceEpoch % Duration.microsecondsPerSecond;
    _timer = Timer(Duration(microseconds: remaining), () {
      setState(() {});
      _scheduleTick();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
