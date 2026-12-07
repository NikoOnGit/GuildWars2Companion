import 'package:guildwars2_companion/features/item/models/item.dart';

import 'listing.dart';

class TradingPostTransaction {
  int id;
  int itemId;
  int price;
  int quantity;
  String created;
  String? purchased;
  Item? itemInfo;
  TradingPostListing? listing;
  bool loading = false;

  TradingPostTransaction({
    required this.id,
    required this.itemId,
    required this.price,
    required this.quantity,
    required this.created,
    this.purchased,
  });

  TradingPostTransaction.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      itemId = json['item_id'] as int,
      price = json['price'] as int,
      quantity = json['quantity'] as int,
      created = json['created'] as String,
      purchased = json['purchased'] as String?;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['item_id'] = this.itemId;
    data['price'] = this.price;
    data['quantity'] = this.quantity;
    data['created'] = this.created;
    data['purchased'] = this.purchased;
    return data;
  }
}
