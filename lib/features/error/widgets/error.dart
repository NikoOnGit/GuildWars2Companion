import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/widgets/simple_button.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class CompanionError extends StatelessWidget {
  final String title;
  final String? localizedMessage;
  final VoidCallback onTryAgain;

  CompanionError({
    required this.title,
    this.localizedMessage,
    required this.onTryAgain,
  });

  @override
  Widget build(BuildContext context) {
    final strings = localizedMessage == null
        ? null
        : AppLocalizations.of(context)!;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FaIcon(FontAwesomeIcons.frown, size: 64.0),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            localizedMessage ?? "Something went wrong while loading $title",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayMedium,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            strings?.checkInternetConnection ??
                "Please check your internet connection",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: CompanionSimpleButton(
            text: strings?.clickToRetry ?? 'Click here to try again',
            onPressed: () => onTryAgain(),
          ),
        ),
      ],
    );
    return localizedMessage == null
        ? content
        : SingleChildScrollView(child: content);
  }
}
