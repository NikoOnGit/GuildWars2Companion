import 'package:guildwars2_companion/features/account/models/account.dart';
import 'package:guildwars2_companion/features/account/models/token_entry.dart';
import 'package:guildwars2_companion/features/account/models/token_info.dart';
import 'package:guildwars2_companion/features/account/services/account.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';
import 'package:guildwars2_companion/features/farm_tracking/services/farm_session.dart';

class AccountRepository {
  final AccountService accountService;
  final TokenService tokenService;
  final FarmSessionService farmSessions;

  AccountRepository({
    required this.accountService,
    required this.tokenService,
    this.farmSessions = const FarmSessionService(),
  });

  Future<List<TokenEntry>> getTokens() {
    return accountService.getTokens();
  }

  Future<void> addToken(TokenEntry token) {
    return accountService.addToken(token);
  }

  /// Also deletes the data saved for the key's account, unless another saved key
  /// belongs to the same account. The key is kept if that deletion fails.
  Future<void> removeToken(int tokenId) async {
    final tokens = await accountService.getTokens();
    final name = tokens.where((t) => t.id == tokenId).firstOrNull?.name;
    if (name != null && !tokens.any((t) => t.id != tokenId && t.name == name)) {
      await farmSessions.deleteForAccount(name);
    }
    await accountService.removeToken(tokenId);
  }

  Future<TokenInfo> getTokenInfo(String token) =>
      accountService.getTokenInfo(token);

  Future<void> setCurrentToken(String token) async {
    if (!await tokenService.setToken(token)) {
      throw StateError('Unable to save the selected API key');
    }
  }

  Future<Account> getAccount(String token) {
    return accountService.getAccount(token);
  }

  Future<bool> tokenPresent() {
    return tokenService.tokenPresent();
  }

  Future<String?> getCurrentToken() {
    return tokenService.getToken();
  }

  Future<bool> removeCurrentToken() async {
    if (!await tokenService.removeToken()) {
      throw StateError('Unable to clear the selected API key');
    }
    return true;
  }
}
