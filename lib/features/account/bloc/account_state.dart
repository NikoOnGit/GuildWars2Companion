part of 'account_bloc.dart';

@immutable
abstract class AccountState {}

enum AccountNotice { missingKey, apiError, networkError, keyAdded, keyRemoved }

class UnauthenticatedState extends AccountState {
  final String? message;
  final AccountNotice? notice;
  final List<TokenEntry> tokens;
  final bool tokenAdded;
  final bool tokenRemoved;

  UnauthenticatedState({
    required this.tokens,
    required this.message,
    required this.notice,
    required this.tokenAdded,
    required this.tokenRemoved,
  });
}

class LoadingAccountState extends AccountState {}

class ErrorAccountState extends AccountState {
  final AccountEvent retryEvent;

  ErrorAccountState(this.retryEvent);
}

class AuthenticatedState extends AccountState {
  final Account account;
  final TokenInfo tokenInfo;

  AuthenticatedState(this.account, this.tokenInfo);
}
