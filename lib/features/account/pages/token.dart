import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/widgets/layout.dart';
import 'package:guildwars2_companion/features/account/widgets/token_button.dart';
import 'package:guildwars2_companion/features/account/widgets/account_notice.dart';
import 'package:guildwars2_companion/features/configuration/pages/configuration.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/features/account/pages/how_to.dart';
import 'package:guildwars2_companion/features/account/pages/qr_code.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class TokenPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: BlocConsumer<AccountBloc, AccountState>(
        listenWhen: (previous, current) => current is UnauthenticatedState,
        listener: (BuildContext context, state) {
          if (state is UnauthenticatedState) {
            final message = localizedAccountNotice(strings, state);
            if (message != null) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                  message,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white)
                ),
                backgroundColor: state.tokenAdded || state.tokenRemoved ? Colors.green : Colors.red,
              ));
            }

          }
        },
        builder: (BuildContext context, state) {
          if (state is ErrorAccountState) {
            return TokenLayout(
              child: Center(
                child: CompanionError(
                  title: 'saved accounts',
                  localizedMessage: strings.errorLoadingSavedAccounts,
                  onTryAgain: () =>
                    context.read<AccountBloc>().add(state.retryEvent),
                ),
              ),
            );
          }
          if (state is UnauthenticatedState) {
            return TokenLayout(
              child: state.tokens.isEmpty
                ? _NoTokenWarning()
                : ListView(
                  padding: clearBottomInset(
                    context,
                    Theme.of(context).brightness == Brightness.light ? EdgeInsets.zero : EdgeInsets.only(top: 6.0),
                  ),
                  children: state.tokens
                    .map((t) => AccountTokenButton(token: t))
                    .toList(),
                ),
            );
          }

          return TokenLayout(
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        },
      ),
      floatingActionButton: BlocBuilder<AccountBloc, AccountState>(
        builder: (BuildContext context, state) {
          if (state is UnauthenticatedState) {
            Color backgroundColor = Theme.of(context).brightness == Brightness.light ? Colors.blue : Color(0xFF323232);
            Color backgroundColorAccent = Theme.of(context).brightness == Brightness.light ? Colors.deepOrange : Color(0xFF323232);

            return SpeedDial(
              animatedIcon: AnimatedIcons.menu_close,
              animatedIconTheme: IconThemeData(size: 26.0),
              overlayColor: Colors.black,
              overlayOpacity: .6,
              backgroundColor: backgroundColor,
              foregroundColor: Colors.white,
              elevation: Theme.of(context).brightness == Brightness.light ? 6.0 : 0.0,
              children: [
                SpeedDialChild(
                  child: FaIcon(
                    FontAwesomeIcons.qrcode,
                    color: Colors.white,
                    size: 18.0,
                  ),
                  backgroundColor: backgroundColor,
                  labelWidget: _SpeedDailLabel(label: strings.enterKeyQr),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => QrCodePage()
                  )),
                ),
                SpeedDialChild(
                  child: FaIcon(
                    FontAwesomeIcons.solidEdit,
                    color: Colors.white,
                    size: 18.0,
                  ),
                  backgroundColor: backgroundColor,
                  labelWidget: _SpeedDailLabel(label: strings.enterKeyText),
                  onTap: () => _addTokenByText(context),
                ),
                SpeedDialChild(
                  child: FaIcon(
                    FontAwesomeIcons.question,
                    color: Colors.white,
                    size: 18.0,
                  ),
                  backgroundColor: backgroundColorAccent,
                  labelWidget: _SpeedDailLabel(label: strings.getApiKey),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => HowToTokenPage()
                  )),
                ),
                SpeedDialChild(
                  child: FaIcon(
                    FontAwesomeIcons.cog,
                    color: Colors.white,
                    size: 18.0,
                  ),
                  backgroundColor: backgroundColorAccent,
                  labelWidget: _SpeedDailLabel(label: strings.settings),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => ConfigurationPage()
                  )),
                ),
              ],
            );
          }

          return Container();
        },
      )
    );
  }

  Future<void> _addTokenByText(BuildContext context) async {
    TextEditingController tokenFieldController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final strings = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(strings.addApiKeyTitle),
          content: TextField(
            controller: tokenFieldController,
            decoration: InputDecoration(
              hintText: strings.apiKey,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                strings.cancel,
                style: TextStyle(
                  fontSize: 18.0
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(
                strings.add,
                style: TextStyle(
                  fontSize: 18.0
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                
                BlocProvider.of<AccountBloc>(context).add(AddTokenEvent(tokenFieldController.text));
              },
            ),
          ],
        );
      },
    );
  }
}

class _NoTokenWarning extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          Column(
            children: <Widget>[
              Text(
                strings.noApiKeys,
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.w500
                ),
              ),
              Text(
                strings.addKeyHint,
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w300
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          
        ],
      ),
    );
  }
}

class _SpeedDailLabel extends StatelessWidget {
  final String label;

  const _SpeedDailLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: (MediaQuery.sizeOf(context).width - 112).clamp(0.0, double.infinity),
      ),
      child: Material(
        borderRadius: BorderRadius.circular(7.0),
        elevation: 2.0,
        child: Container(
          padding: EdgeInsets.all(6.0),
          margin: EdgeInsets.only(right: 16.0),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(6.0)
          ),
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500
            ),
          ),
        ),
      ),
    );
  }
}