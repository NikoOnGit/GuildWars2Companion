import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/core/widgets/simple_button.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class HowToTokenPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: CompanionAppBar(
        title: strings.getApiKey,
        color: Colors.red,
      ),
      body: ListView(
        padding: clearBottomInset(context, const EdgeInsets.all(8.0)),
        children: <Widget>[
          Text(
            strings.keyInstructionsIntro,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Center(
            child: CompanionSimpleButton(
              text: 'account.arena.net/applications',
              onPressed: () => Urls.launchUrl('https://account.arena.net/applications'),
            ),
          ),
          Text(
            strings.instructions,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          Text(
            strings.keyInstructionsCreate,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Container(height: 16.0,),
          Text(
            strings.keyInstructionsPermissions,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Text(
            strings.keyInstructionsRecommendation,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Text(
            strings.keyInstructionsPrivacy,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Container(height: 16.0,),
          Text(
            strings.keyInstructionsFinish,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}