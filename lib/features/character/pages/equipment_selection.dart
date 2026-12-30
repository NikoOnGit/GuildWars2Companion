import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/widgets/details_builder.dart';
import 'package:guildwars2_companion/features/character/pages/equipment.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class EquipmentSelectionPage extends StatelessWidget {
  final Character _character;

  EquipmentSelectionPage(this._character);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.teal,
      child: Scaffold(
        appBar: CompanionAppBar(title: strings.equipment, color: Colors.teal),
        body: CharacterDetailsBuilder(
          characterName: _character.name,
          section: CharacterDetailsSection.items,
          builder: (context, character) {
            return RefreshIndicator(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              color: Theme.of(context).cardColor,
              onRefresh: () async {
                BlocProvider.of<CharacterBloc>(
                  context,
                ).add(RefreshCharacterDetailsEvent());
                await Future.delayed(Duration(milliseconds: 200), () {});
              },
              child: CompanionListView(
                children: character.equipmentTabs
                    .where((e) => e.equipment.length > 0)
                    .map(
                      (e) => CompanionButton(
                        color: character.professionColor,
                        title: e.name.isNotEmpty
                            ? e.name
                            : strings.unnamedEquipmentBuild,
                        height: 80,
                        subtitleWidgets: [
                          if (e.isActive)
                            Text(
                              strings.active,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                        leading: ColorFiltered(
                          child: CompanionCachedImage(
                            imageUrl: character.professionInfo?.iconBig,
                            height: 48,
                            color: Colors.white,
                            iconSize: 28,
                            fit: BoxFit.cover,
                          ),
                          colorFilter: ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcATop,
                          ),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => EquipmentPage(character, e),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}
