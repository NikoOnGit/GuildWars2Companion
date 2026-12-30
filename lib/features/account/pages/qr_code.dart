import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/widgets/account_notice.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class QrCodePage extends StatefulWidget {
  @override
  _QrCodePageState createState() => _QrCodePageState();
}

class _QrCodePageState extends State<QrCodePage> {
  String? lastQrScanned;
  bool canScan = true;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: CompanionAppBar(title: strings.scanQrCode, color: Colors.red),
      body: BlocListener<AccountBloc, AccountState>(
        listenWhen: (previous, current) =>
            current is UnauthenticatedState || current is LoadingAccountState,
        listener: (context, state) {
          canScan = !(state is LoadingAccountState);

          if (state is UnauthenticatedState && state.tokenAdded) {
            Navigator.of(context).pop();
            return;
          }

          if (state is UnauthenticatedState && !state.tokenAdded) {
            final message = localizedAccountNotice(strings, state);
            if (message == null) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  message,
                  style:
                      Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: Colors.white,
                      ) ??
                      const TextStyle(color: Colors.white),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Stack(
          children: <Widget>[
            MobileScanner(
              key: const Key('AccountQrScanner'),
              onDetect: _onDetect,
              placeholderBuilder: (context) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      strings.cameraWaiting,
                      style: Theme.of(context).textTheme.displayMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              errorBuilder: (context, error) => Center(
                child: Text(
                  strings.cameraUnavailable,
                  style:
                      Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: Colors.white,
                      ) ??
                      const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            BlocBuilder<AccountBloc, AccountState>(
              builder: (context, state) {
                if (state is LoadingAccountState) {
                  return Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.black54,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        CircularProgressIndicator(),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            strings.checkingApiKey,
                            style:
                                Theme.of(context).textTheme.displayMedium
                                    ?.copyWith(color: Colors.white) ??
                                const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Container();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (!mounted ||
        !canScan ||
        BlocProvider.of<AccountBloc>(context).state is LoadingAccountState) {
      return;
    }

    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue;
      if (barcode.format != BarcodeFormat.qrCode ||
          code == null ||
          code.isEmpty ||
          code == lastQrScanned) {
        continue;
      }

      lastQrScanned = code;
      canScan = false;
      BlocProvider.of<AccountBloc>(context).add(AddTokenEvent(code));
      return;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
