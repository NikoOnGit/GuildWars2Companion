import 'package:guildwars2_companion/features/trading_post/models/listing_offer.dart';

class TradingPostListing {
  int id;
  List<ListingOffer> buys;
  List<ListingOffer> sells;

  TradingPostListing({
    required this.id,
    required this.buys,
    required this.sells,
  });

  TradingPostListing.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      buys = (json['buys'] as List)
          .map((j) => ListingOffer.fromJson(j))
          .toList(),
      sells = (json['sells'] as List)
          .map((j) => ListingOffer.fromJson(j))
          .toList();

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['buys'] = this.buys.map((v) => v.toJson()).toList();
    data['sells'] = this.sells.map((v) => v.toJson()).toList();
    return data;
  }
}
