class Changelog {
  String version;
  int build;
  bool newFeatures;
  List<String> changes;

  Changelog({
    required this.version,
    this.newFeatures = false,
    required this.build,
    required this.changes,
  });

  Changelog.fromJson(Map<String, dynamic> json)
    : version = json['version'] as String,
      build = json['build'] as int,
      newFeatures = json['newFeatures'] as bool? ?? false,
      changes = (json['changes'] as List<dynamic>).cast<String>();
}

class ChangelogData {
  List<Changelog> changelog;
  List<String> allChanges;

  ChangelogData({required this.changelog, required this.allChanges});
}
