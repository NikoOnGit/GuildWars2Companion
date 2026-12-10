import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/widgets/item_box.dart';

class BankItemBox extends StatelessWidget {
  final int id;
  final int quantity;
  final int? charges;
  final Item? item;
  final Skin? skin;
  final List<Item>? upgradesInfo;
  final List<Item>? infusionsInfo;
  final bool incomplete;
  final String hero;
  final ItemSection section;

  const BankItemBox({
    super.key,
    required this.id,
    required this.quantity,
    required this.item,
    required this.hero,
    required this.section,
    this.skin,
    this.charges,
    this.upgradesInfo,
    this.infusionsInfo,
    this.incomplete = false,
  });

  @override
  Widget build(BuildContext context) {
    if (item == null) {
      return Semantics(
        label:
            'Item $id, quantity $quantity'
            '${charges == null ? '' : ', charges $charges'}, details unavailable',
        child: Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: Colors.grey.shade700,
            borderRadius: BorderRadius.circular(6),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ID $id',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
                Text('$quantity', style: const TextStyle(color: Colors.white)),
                if (charges != null)
                  Text(
                    'Charges: $charges',
                    style: const TextStyle(color: Colors.white, fontSize: 9),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    final box = ItemBox(
      item: item,
      skin: skin,
      hero: hero,
      upgradesInfo: upgradesInfo,
      infusionsInfo: infusionsInfo,
      quantity: charges ?? quantity,
      includeMargin: false,
      enablePopup: !incomplete,
      section: section,
    );
    return incomplete
        ? Tooltip(message: 'Some item details are unavailable', child: box)
        : box;
  }
}
