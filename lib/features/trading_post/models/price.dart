import 'listing_offer.dart';

class TradingPostPrice {
  int id;
  bool whitelisted;
  ListingOffer? buys;
  ListingOffer? sells;

  TradingPostPrice({
    required this.id,
    required this.whitelisted,
    this.buys,
    this.sells,
  });

  TradingPostPrice.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      whitelisted = json['whitelisted'] as bool,
      buys = json['buys'] != null ? ListingOffer.fromJson(json['buys']) : null,
      sells = json['sells'] != null
          ? ListingOffer.fromJson(json['sells'])
          : null;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['whitelisted'] = this.whitelisted;
    data['buys'] = this.buys?.toJson();
    data['sells'] = this.sells?.toJson();
    return data;
  }
}
