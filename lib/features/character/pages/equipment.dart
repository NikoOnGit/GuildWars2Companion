import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/models/equipment.dart';
import 'package:guildwars2_companion/features/character/widgets/details_builder.dart';
import 'package:guildwars2_companion/features/character/widgets/metadata_unavailable.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item/widgets/item_box.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class EquipmentPage extends StatelessWidget {
  final Character _character;
  final EquipmentTab _equipmentTab;
  final bool singular;

  EquipmentPage(this._character, this._equipmentTab, {this.singular = false});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: singular ? Colors.teal : _character.professionColor,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: singular
              ? strings.equipment
              : _equipmentTab.name.isNotEmpty
              ? _equipmentTab.name
              : strings.unnamedEquipmentBuild,
          color: singular ? Colors.teal : _character.professionColor,
        ),
        body: CharacterDetailsBuilder(
          characterName: _character.name,
          section: CharacterDetailsSection.items,
          builder: (context, character) {
            final equipmentTab = character.equipmentTabs
                .where((tab) => tab.tab == _equipmentTab.tab)
                .firstOrNull;
            if (equipmentTab == null) {
              return Center(
                child: CompanionError(
                  title: 'the equipment tab',
                  localizedMessage: strings.errorLoadingEquipmentTab,
                  onTryAgain: () => BlocProvider.of<CharacterBloc>(
                    context,
                  ).add(RefreshCharacterDetailsEvent()),
                ),
              );
            }

            return _EquipmentLayout(character, equipmentTab);
          },
        ),
      ),
    );
  }
}

class _EquipmentLayout extends StatelessWidget {
  final Character _character;
  final EquipmentTab _equipmentTab;

  const _EquipmentLayout(this._character, this._equipmentTab);

  @override
  Widget build(BuildContext context) => CompanionListView(
    children: [
      if (_equipmentTab.equipment.any((entry) => entry.metadataIncomplete) ||
          _character.equipment.any((entry) => entry.metadataIncomplete))
        const CharacterMetadataUnavailable(),
      Padding(
        padding: EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[_buildGear(), _buildAccessories()],
        ),
      ),
    ],
  );

  Widget _buildGear() {
    return Column(
      children: <Widget>[
        _EquipmentSlot(_getEquipmentPiece('Helm')),
        _EquipmentSlot(_getEquipmentPiece('Shoulders')),
        _EquipmentSlot(_getEquipmentPiece('Coat')),
        _EquipmentSlot(_getEquipmentPiece('Gloves')),
        _EquipmentSlot(_getEquipmentPiece('Leggings')),
        _EquipmentSlot(_getEquipmentPiece('Boots')),
        Container(height: 16.0),
        _EquipmentSlot(_getEquipmentPiece('WeaponA1')),
        _EquipmentSlot(_getEquipmentPiece('WeaponA2'), small: true),
        Container(height: 16.0),
        _EquipmentSlot(_getEquipmentPiece('WeaponB1')),
        _EquipmentSlot(_getEquipmentPiece('WeaponB2'), small: true),
      ],
    );
  }

  Widget _buildAccessories() {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            _EquipmentSlot(_getEquipmentPiece('Backpack')),
            _EquipmentSlot(_getEquipmentPiece('Accessory1')),
            _EquipmentSlot(_getEquipmentPiece('Accessory2')),
          ],
        ),
        Row(
          children: <Widget>[
            _EquipmentSlot(_getEquipmentPiece('Amulet')),
            _EquipmentSlot(_getEquipmentPiece('Ring1')),
            _EquipmentSlot(_getEquipmentPiece('Ring2')),
          ],
        ),
        Container(height: 16.0),
        Row(
          children: <Widget>[
            _EquipmentSlot(_getEquipmentPiece('Sickle')),
            _EquipmentSlot(_getEquipmentPiece('Axe')),
            _EquipmentSlot(_getEquipmentPiece('Pick')),
          ],
        ),
        Container(height: 16.0),
        Row(
          children: <Widget>[
            _EquipmentSlot(_getEquipmentPiece('HelmAquatic')),
            _EquipmentSlot(_getEquipmentPiece('WeaponAquaticA')),
            _EquipmentSlot(_getEquipmentPiece('WeaponAquaticB')),
          ],
        ),
      ],
    );
  }

  Equipment? _getEquipmentPiece(String name) {
    if (['Sickle', 'Axe', 'Pick'].contains(name)) {
      return _character.equipment.where((e) => e.slot == name).firstOrNull;
    }

    final equipment = _equipmentTab.equipment
        .where((e) => e.slot == name)
        .firstOrNull;
    if (equipment == null) return null;

    if (equipment.itemInfo != null &&
        equipment.itemInfo!.rarity != "Legendary") {
      // Due to current legendary equipmenttab bug.
      // Grab the correct index. Important when using two of the same weapon, like two identical daggers with different upgrades.
      final index = _equipmentTab.equipment
          .where((e) => e.id == equipment.id && e.skin == equipment.skin)
          .toList()
          .indexOf(equipment);

      List<Equipment> alternatives = _character.equipment
          .where(
            (e) =>
                e.id == equipment.id &&
                e.skin == equipment.skin &&
                e.tabs.contains(_equipmentTab.tab),
          )
          .toList();

      if (index >= 0 && alternatives.length >= index + 1) {
        Equipment alternative = alternatives[index];

        alternative.slot = name;

        return alternative;
      }
    }

    return equipment;
  }
}

class _EquipmentSlot extends StatelessWidget {
  final Equipment? _equipment;
  final bool small;

  _EquipmentSlot(this._equipment, {this.small = false});

  @override
  Widget build(BuildContext context) {
    final equipment = _equipment;
    if (equipment != null && equipment.itemInfo == null) {
      return Semantics(
        label: AppLocalizations.of(
          context,
        )!.itemDetailsUnavailable(equipment.id),
        child: Container(
          width: small ? 45 : 55,
          height: small ? 45 : 55,
          margin: const EdgeInsets.all(4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.grey.shade700,
            borderRadius: BorderRadius.circular(6),
          ),
          child: FittedBox(
            child: Text(
              'ID ${equipment.id}',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      );
    }
    return ItemBox(
      size: small ? 45.0 : 55.0,
      item: _equipment?.itemInfo,
      skin: _equipment?.skinInfo,
      displayEmpty: _equipment == null,
      hero: _equipment == null ? null : '${_equipment.slot}${_equipment.id}',
      upgradesInfo: _equipment?.upgradesInfo,
      infusionsInfo: _equipment?.infusionsInfo,
      includeMargin: true,
      enablePopup: equipment?.metadataIncomplete != true,
      section: ItemSection.EQUIPMENT,
    );
  }
}
