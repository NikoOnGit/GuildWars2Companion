import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class TimeConfigurationPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.blue,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: strings.timeNotation,
          color: Colors.blue,
        ),
        body: BlocBuilder<ConfigurationBloc, ConfigurationState>(
          builder: (context, state) {
            List<_TimeNotation> notations = [
              _TimeNotation(strings.hours24, true),
              _TimeNotation(strings.hours12, false),
            ];

            return ListView(
              children: notations
                  .map(
                    (notation) => RadioListTile(
                      groupValue: state.configuration.timeNotation24Hours,
                      value: notation.notation24Hour,
                      title: Text(
                        notation.name,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      onChanged: (bool? notation) {
                        if (notation != null) {
                          BlocProvider.of<ConfigurationBloc>(context).add(
                            ChangeTimeNotationEvent(notation24Hours: notation),
                          );
                        }
                      },
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ),
    );
  }
}

class _TimeNotation {
  final String name;
  final bool notation24Hour;

  _TimeNotation(this.name, this.notation24Hour);
}
