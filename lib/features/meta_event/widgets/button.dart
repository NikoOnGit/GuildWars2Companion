import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/features/meta_event/bloc/event_bloc.dart';
import 'package:guildwars2_companion/features/meta_event/pages/meta_events.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class MetaEventButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CompanionButton(
      color: Colors.green,
      title: AppLocalizations.of(context)!.metaEvents,
      onTap: () {
        BlocProvider.of<MetaEventBloc>(context).add(LoadMetaEventsEvent());
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => MetaEventsPage()
        ));
      },
      leading: Image.asset(Assets.buttonHeaderEvents),
    );
  }
}