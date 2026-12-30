import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

String? localizedAccountNotice(
  AppLocalizations strings,
  UnauthenticatedState state,
) => switch (state.notice) {
  AccountNotice.missingKey => strings.storedKeyMissing,
  AccountNotice.apiError => strings.accountApiError(state.message!),
  AccountNotice.networkError => strings.networkError,
  AccountNotice.keyAdded => strings.apiKeyAdded,
  AccountNotice.keyRemoved => strings.apiKeyRemoved,
  null => null,
};
