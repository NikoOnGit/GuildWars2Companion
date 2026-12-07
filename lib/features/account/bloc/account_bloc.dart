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
    on<AuthenticateEvent>((event, emit) => _authenticate(event.token, emit));
    on<SetupAccountEvent>((event, emit) => _setupAccount(emit));
    on<AddTokenEvent>((event, emit) => _addToken(event.token, emit));
    on<RemoveTokenEvent>((event, emit) => _removeToken(event.tokenId, emit));
    on<UnauthenticateEvent>((event, emit) => _unauthenticate(emit));
    add(SetupAccountEvent());
  }

  Future<void> _setupAccount(Emitter<AccountState> emit) async {
    emit(LoadingAccountState());
    if (await accountRepository.tokenPresent()) {
      final token = await accountRepository.getCurrentToken();
      if (token == null) {
        emit(await _getUnauthenticated('Stored API key is missing'));
        return;
      }
      await _authenticate(token, emit);
      return;
    }
    emit(await _getUnauthenticated(null));
  }

  Future<void> _authenticate(String token, Emitter<AccountState> emit) async {
    emit(LoadingAccountState());
    try {
      final tokenInfo = await accountRepository.getTokenInfo(token);
      emit(
        AuthenticatedState(
          await accountRepository.getAccount(token),
          tokenInfo,
        ),
      );
    } catch (exception) {
      final message = exception is ApiException
          ? 'Api error: ${exception.apiMessage}'
          : 'Network error';
      emit(await _getUnauthenticated(message));
    }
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
      emit(await _getUnauthenticated('Api Key added', tokenAdded: true));
    } catch (exception) {
      final message = exception is ApiException
          ? 'Api error: ${exception.apiMessage}'
          : 'Network error';
      emit(await _getUnauthenticated(message));
    }
  }

  Future<void> _removeToken(int tokenId, Emitter<AccountState> emit) async {
    emit(LoadingAccountState());
    await accountRepository.removeToken(tokenId);
    emit(await _getUnauthenticated('Api Key removed', tokenRemoved: true));
  }

  Future<void> _unauthenticate(Emitter<AccountState> emit) async {
    await accountRepository.removeCurrentToken();
    emit(await _getUnauthenticated(null));
  }

  Future<UnauthenticatedState> _getUnauthenticated(
    String? message, {
    bool tokenAdded = false,
    bool tokenRemoved = false,
  }) async {
    return UnauthenticatedState(
      tokens: await accountRepository.getTokens(),
      message: message,
      tokenAdded: tokenAdded,
      tokenRemoved: tokenRemoved,
    );
  }
}
