import 'package:guildwars2_companion/features/account/models/account.dart';
import 'package:guildwars2_companion/features/account/models/token_entry.dart';
import 'package:guildwars2_companion/features/account/models/token_info.dart';
import 'package:guildwars2_companion/features/account/services/account.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';

class AccountRepository {
  final AccountService accountService;
  final TokenService tokenService;

  AccountRepository({required this.accountService, required this.tokenService});

  Future<List<TokenEntry>> getTokens() {
    return accountService.getTokens();
  }

  Future<void> addToken(TokenEntry token) {
    return accountService.addToken(token);
  }

  Future<void> removeToken(int tokenId) {
    return accountService.removeToken(tokenId);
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
