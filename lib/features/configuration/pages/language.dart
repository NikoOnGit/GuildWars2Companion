import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/item/repositories/item.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class LanguageConfigurationPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.blue,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: strings.languageSettings,
          color: Colors.blue,
        ),
        body: BlocBuilder<ConfigurationBloc, ConfigurationState>(
          builder: (context, state) {
            List<_Language> languages = [
              _Language('English', 'en'),
              _Language('Español', 'es'),
              _Language('Deutsch', 'de'),
              _Language('Français', 'fr'),
              _Language('中文', 'zh'),
            ];

            return ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(strings.appTranslationIncomplete),
                ),
                ...languages.map(
                  (language) => RadioListTile(
                    groupValue: state.configuration.language,
                    value: language.value,
                    title: Text(
                      language.name,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    onChanged: (lang) => lang == null
                        ? null
                        : _changeLanguageDialog(
                            context: context,
                            achievementRepository:
                                RepositoryProvider.of<AchievementRepository>(
                                  context,
                                ),
                            itemRepository:
                                RepositoryProvider.of<ItemRepository>(context),
                            buildRepository:
                                RepositoryProvider.of<BuildRepository>(context),
                            lang: lang,
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  _changeLanguageDialog({
    required BuildContext context,
    required AchievementRepository achievementRepository,
    required ItemRepository itemRepository,
    required BuildRepository buildRepository,
    required String lang,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final strings = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(strings.changeLanguage),
          content: Text(strings.changeLanguageConfirmation),
          actions: <Widget>[
            TextButton(
              child: Text(strings.cancel, style: TextStyle(fontSize: 18.0)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text(
                strings.changeLanguage,
                style: TextStyle(fontSize: 18.0),
              ),
              onPressed: () async {
                BlocProvider.of<ConfigurationBloc>(
                  context,
                ).add(ChangeLanguageEvent(language: lang));

                Navigator.of(context).pop();

                await achievementRepository.clearCache();
                await itemRepository.clearCache();
                await buildRepository.clearCache();
              },
            ),
          ],
        );
      },
    );
  }
}

class _Language {
  final String name;
  final String value;

  _Language(this.name, this.value);
}
