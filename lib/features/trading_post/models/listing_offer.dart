class ListingOffer {
  int? listings;
  int unitPrice;
  int quantity;

  ListingOffer({
    this.listings,
    required this.unitPrice,
    required this.quantity,
  });

  ListingOffer.fromJson(Map<String, dynamic> json)
    : listings = json['listings'] as int?,
      unitPrice = json['unit_price'] as int,
      quantity = json['quantity'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['listings'] = this.listings;
    data['unit_price'] = this.unitPrice;
    data['quantity'] = this.quantity;
    return data;
  }
}
