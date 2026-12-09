import 'package:guildwars2_companion/features/wallet/models/currency.dart';

class WalletData {
  final List<Currency> currencies;
  final bool metadataIncomplete;

  WalletData({required this.currencies, required this.metadataIncomplete});
}

class WalletEntry {
  int id;
  int value;

  WalletEntry({required this.id, required this.value});

  WalletEntry.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      value = json['value'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['value'] = this.value;
    return data;
  }
}
