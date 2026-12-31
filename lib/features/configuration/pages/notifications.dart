import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/event/widgets/notification_list.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class NotificationsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.blue,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: AppLocalizations.of(context)!.scheduledNotifications,
          color: Colors.blue,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: clearBottomInset(context, EdgeInsets.zero),
            child: Column(children: <Widget>[EventNotificationList()]),
          ),
        ),
      ),
    );
  }
}
