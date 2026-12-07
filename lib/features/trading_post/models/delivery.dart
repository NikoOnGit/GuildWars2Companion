import 'package:guildwars2_companion/features/item/models/item.dart';

class TradingPostDelivery {
  int coins;
  List<DeliveryItem> items;

  TradingPostDelivery({required this.coins, required this.items});

  TradingPostDelivery.fromJson(Map<String, dynamic> json)
    : coins = json['coins'] as int,
      items = (json['items'] as List)
          .map((j) => DeliveryItem.fromJson(j))
          .toList();

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['coins'] = this.coins;
    data['items'] = this.items.map((v) => v.toJson()).toList();
    return data;
  }
}

class DeliveryItem {
  int id;
  Item? itemInfo;
  int count;

  DeliveryItem({required this.id, required this.count});

  DeliveryItem.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      count = json['count'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['count'] = this.count;
    return data;
  }
}
