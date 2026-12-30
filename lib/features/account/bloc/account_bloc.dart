import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:guildwars2_companion/features/account/exceptions/api.dart';
import 'package:guildwars2_companion/features/account/models/account.dart';
import 'package:guildwars2_companion/features/account/models/token_entry.dart';
import 'package:guildwars2_companion/features/account/models/token_info.dart';
import 'package:guildwars2_companion/features/account/repositories/account.dart';

part 'account_event.dart';
part 'account_state.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final AccountRepository accountRepository;

  AccountBloc({required this.accountRepository})
    : super(LoadingAccountState()) {
    on<AccountEvent>(
      _onEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
    add(SetupAccountEvent());
  }

  Future<void> _onEvent(AccountEvent event, Emitter<AccountState> emit) async {
    try {
      if (event is AuthenticateEvent) {
        await _authenticate(event.token, emit);
      } else if (event is SetupAccountEvent) {
        await _setupAccount(emit);
      } else if (event is AddTokenEvent) {
        await _addToken(event.token, emit);
      } else if (event is RemoveTokenEvent) {
        await _removeToken(event.tokenId, emit);
      } else if (event is UnauthenticateEvent) {
        await _unauthenticate(emit);
      }
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorAccountState(event));
    }
  }

  Future<void> _setupAccount(Emitter<AccountState> emit) async {
    emit(LoadingAccountState());
    if (await accountRepository.tokenPresent()) {
      final token = await accountRepository.getCurrentToken();
      if (token == null) {
        emit(await _getUnauthenticated(AccountNotice.missingKey));
        return;
      }
      await _authenticate(token, emit);
      return;
    }
    emit(await _getUnauthenticated(null));
  }

  Future<void> _authenticate(String token, Emitter<AccountState> emit) async {
    emit(LoadingAccountState());
    late final TokenInfo tokenInfo;
    late final Account account;
    try {
      tokenInfo = await accountRepository.getTokenInfo(token);
      account = await accountRepository.getAccount(token);
    } catch (exception, stackTrace) {
      addError(exception, stackTrace);
      await accountRepository.removeCurrentToken();
      emit(
        await _getUnauthenticated(
          exception is ApiException
              ? AccountNotice.apiError
              : AccountNotice.networkError,
          message: exception is ApiException ? exception.apiMessage : null,
        ),
      );
      return;
    }
    try {
      await accountRepository.setCurrentToken(token);
    } catch (_) {
      await accountRepository.removeCurrentToken();
      rethrow;
    }
    emit(AuthenticatedState(account, tokenInfo));
  }

  Future<void> _addToken(String token, Emitter<AccountState> emit) async {
    emit(LoadingAccountState());
    try {
      final account = await accountRepository.getAccount(token);
      await accountRepository.addToken(
        TokenEntry(
          name: account.name,
          date: DateTime.now().toIso8601String(),
          token: token,
        ),
      );
      emit(await _getUnauthenticated(AccountNotice.keyAdded, tokenAdded: true));
    } catch (exception, stackTrace) {
      addError(exception, stackTrace);
      emit(
        await _getUnauthenticated(
          exception is ApiException
              ? AccountNotice.apiError
              : AccountNotice.networkError,
          message: exception is ApiException ? exception.apiMessage : null,
        ),
      );
    }
  }

  Future<void> _removeToken(int tokenId, Emitter<AccountState> emit) async {
    emit(LoadingAccountState());
    await accountRepository.removeToken(tokenId);
    emit(
      await _getUnauthenticated(AccountNotice.keyRemoved, tokenRemoved: true),
    );
  }

  Future<void> _unauthenticate(Emitter<AccountState> emit) async {
    emit(LoadingAccountState());
    await accountRepository.removeCurrentToken();
    emit(await _getUnauthenticated(null));
  }

  Future<UnauthenticatedState> _getUnauthenticated(
    AccountNotice? notice, {
    String? message,
    bool tokenAdded = false,
    bool tokenRemoved = false,
  }) async {
    return UnauthenticatedState(
      tokens: await accountRepository.getTokens(),
      message: message,
      notice: notice,
      tokenAdded: tokenAdded,
      tokenRemoved: tokenRemoved,
    );
  }
}
