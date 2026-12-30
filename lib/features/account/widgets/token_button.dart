import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/models/token_entry.dart';
import 'package:guildwars2_companion/features/account/widgets/dismissible_button.dart';
import 'package:intl/intl.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class AccountTokenButton extends StatelessWidget {
  final TokenEntry token;

  AccountTokenButton({required this.token});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final added = DateTime.tryParse(token.date);
    final id = token.id;
    if (id == null) throw StateError('Saved API key has no database ID');

    return DismissibleButton(
      key: ValueKey(id),
      onDismissed: () =>
          BlocProvider.of<AccountBloc>(context).add(RemoveTokenEvent(id)),
      color: Colors.blue,
      leading: FaIcon(FontAwesomeIcons.key, color: Colors.white),
      title: token.name,
      subtitles: [
        added == null
            ? strings.dateUnavailable
            : strings.dateAdded(DateFormat('yyyy-MM-dd').format(added)),
      ],
      onTap: () => BlocProvider.of<AccountBloc>(
        context,
      ).add(AuthenticateEvent(token.token)),
    );
  }
}
