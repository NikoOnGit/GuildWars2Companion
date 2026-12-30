import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/themes/dark.dart';
import 'package:guildwars2_companion/core/themes/light.dart';
import 'package:guildwars2_companion/factory.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/error/pages/error.dart';
import 'package:guildwars2_companion/features/tabs/pages/tab.dart';
import 'package:guildwars2_companion/features/account/pages/token.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

Future main() async {
  WidgetsFlutterBinding.ensureInitialized();

  CompanionFactory companionFactory = CompanionFactory();

  try {
    await companionFactory.initializeServices();

    runApp(GuildWars2Companion(companionFactory: companionFactory));
  } catch (exception, stackTrace) {
    runApp(
      MaterialApp(
        theme: lightTheme,
        home: ErrorPage(exception: '$exception\n$stackTrace'),
      ),
    );
  }
}

class GuildWars2Companion extends StatelessWidget {
  final CompanionFactory companionFactory;

  const GuildWars2Companion({required this.companionFactory});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    return CompanionFactoryProvider(
      companionFactory: companionFactory,
      child: BlocBuilder<ConfigurationBloc, ConfigurationState>(
        builder: (context, state) {
          return BlocBuilder<AccountBloc, AccountState>(
            buildWhen: (previous, current) =>
                previous is AuthenticatedState || current is AuthenticatedState,
            builder: (context, accountState) => AccountSessionProviders(
              key: ObjectKey(accountState),
              child: MaterialApp(
                title: 'Guild Wars 2 Companion',
                theme: lightTheme,
                darkTheme: darkTheme,
                themeMode: state.configuration.themeMode,
                locale:
                    AppLocalizations.supportedLocales.any(
                      (locale) =>
                          locale.languageCode == state.configuration.language,
                    )
                    ? Locale(state.configuration.language)
                    : const Locale('en'),
                localizationsDelegates: [
                  ...GlobalMaterialLocalizations.delegates,
                  ...AppLocalizations.localizationsDelegates,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: accountState is AuthenticatedState
                    ? TabPage()
                    : TokenPage(),
              ),
            ),
          );
        },
      ),
    );
  }
}
