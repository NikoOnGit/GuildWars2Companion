import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class FaqPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.blue,
      child: Scaffold(
        appBar: CompanionAppBar(title: strings.faq, color: Colors.blue),
        body: ListView(
          padding: clearBottomInset(context, const EdgeInsets.all(8.0)),
          children: <Widget>[
            Text(
              strings.faqProgressQuestion,
              style: Theme.of(context).textTheme.displayMedium,
            ),
            Text(
              strings.faqProgressAnswer,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
