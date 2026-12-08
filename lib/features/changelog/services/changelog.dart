import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/features/changelog/models/changelog.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChangelogService {
  late List<Changelog> changelog;
  int lastLaunchBuildNumber = 0;
  int currentBuildNumber = 0;

  Future<void> loadChangelogData() async {
    try {
      List changelogData = await Assets.loadDataAsset(Assets.changelog);
      changelog = changelogData.map((c) => Changelog.fromJson(c)).toList();
    } catch (_) {
      changelog = [];
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    lastLaunchBuildNumber = prefs.getInt("lastlaunch_buildnumber") ?? 0;

    PackageInfo platformInfo = await PackageInfo.fromPlatform();
    currentBuildNumber = int.tryParse(platformInfo.buildNumber) ?? 0;
  }

  Future<void> saveNewFeaturesSeen() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt("lastlaunch_buildnumber", currentBuildNumber);
    lastLaunchBuildNumber = currentBuildNumber;
  }

  Changelog? get _latestUnseenFeatures {
    if (currentBuildNumber <= lastLaunchBuildNumber) return null;
    Changelog? latest;
    for (final release in changelog) {
      if (release.newFeatures &&
          release.build > lastLaunchBuildNumber &&
          release.build <= currentBuildNumber &&
          (latest == null || release.build > latest.build)) {
        latest = release;
      }
    }
    return latest;
  }

  bool anyNewChanges() => _latestUnseenFeatures != null;

  List<String> getNewFeatures() {
    return _latestUnseenFeatures?.changes.take(4).toList() ?? [];
  }
}
