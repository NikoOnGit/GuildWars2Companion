import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

({int number, DateTime date, int days})? nextCharacterBirthday(
  String created,
  DateTime now,
) {
  final creation = DateTime.tryParse(created)?.toUtc();
  final current = now.toUtc();
  if (creation == null || creation.isAfter(current)) return null;

  const birthdayInterval = Duration(days: 365);
  final elapsed = current.difference(creation);
  var number = elapsed.inMicroseconds ~/ birthdayInterval.inMicroseconds;
  final lastBirthday = creation.add(birthdayInterval * number).toLocal();
  final localNow = now.toLocal();
  if (number == 0 || !DateUtils.isSameDay(lastBirthday, localNow)) {
    number++;
  }
  final date = creation.add(birthdayInterval * number).toLocal();
  final days = DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(localNow.year, localNow.month, localNow.day))
      .inDays;
  return (number: number, date: date, days: days);
}

String _ordinal(int number) {
  final suffix = switch (number % 100) {
    11 || 12 || 13 => 'th',
    _ => switch (number % 10) {
      1 => 'st',
      2 => 'nd',
      3 => 'rd',
      _ => 'th',
    },
  };
  return '$number$suffix';
}

class CharacterBirthdayCard extends StatefulWidget {
  final String created;

  const CharacterBirthdayCard({super.key, required this.created});

  @override
  State<CharacterBirthdayCard> createState() => _CharacterBirthdayCardState();
}

class _CharacterBirthdayCardState extends State<CharacterBirthdayCard>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleRefresh();
  }

  void _scheduleRefresh() {
    _timer?.cancel();
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    _timer = Timer(midnight.difference(now), () {
      setState(() {});
      _scheduleRefresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      _scheduleRefresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final birthday = nextCharacterBirthday(widget.created, DateTime.now());
    Widget line(List<Widget> children) {
      if (MediaQuery.textScalerOf(context).scale(12) > 12) {
        return Wrap(
          spacing: 8,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: children,
        );
      }
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [children.first, const SizedBox(width: 8), children.last],
        ),
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white, fontSize: 12),
        child: birthday == null
            ? const Text('Birthday unavailable')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  line([
                    const Text(
                      'Next birthday',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      DateFormat.yMMMd().format(birthday.date),
                      key: const ValueKey('birthday-date'),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  line([
                    Text(
                      '${_ordinal(birthday.number)} birthday',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(switch (birthday.days) {
                      0 => 'Today',
                      1 => 'Tomorrow',
                      _ => 'In ${birthday.days} days',
                    }, key: const ValueKey('birthday-countdown')),
                  ]),
                ],
              ),
      ),
    );
  }
}
