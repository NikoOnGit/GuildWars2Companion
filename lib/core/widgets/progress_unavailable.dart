import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/widgets/warning.dart';

class ProgressUnavailable extends StatelessWidget {
  final String period;
  final VoidCallback onRetry;

  const ProgressUnavailable({
    super.key,
    required this.period,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CompanionWarning(warning: '$period clears are temporarily unavailable.'),
      TextButton(onPressed: onRetry, child: const Text('Retry clears')),
    ],
  );
}
