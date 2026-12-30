// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get home => '主页';

  @override
  String get characters => '角色';

  @override
  String get bank => '银行';

  @override
  String get trading => '交易';

  @override
  String get progression => '进度';

  @override
  String get theme => '主题';

  @override
  String get scheduledNotifications => '已安排的通知';

  @override
  String get languageSettings => '应用、API 和维基语言';

  @override
  String get appTranslationIncomplete => '应用翻译正在进行中，部分文字仍为英文。';

  @override
  String get timeNotation => '时间格式';

  @override
  String get caching => '缓存';

  @override
  String get faq => '常见问题';

  @override
  String get changelog => '更新日志';

  @override
  String get viewProject => '在 GitHub 上查看项目';

  @override
  String get enjoyingApp => '喜欢这个应用吗？';

  @override
  String get reviewApp => '评价应用';

  @override
  String reviewOnStore(String store) {
    return '在 $store 评价应用！';
  }

  @override
  String get eventTimerThanks => '感谢激战2维基和 GW2.Ninja 提供事件计时信息。';

  @override
  String versionBuild(String version, String build) {
    return '版本 $version - 构建 $build';
  }

  @override
  String get changeLanguage => '更改语言';

  @override
  String get changeLanguageConfirmation => '更改应用、API 和维基语言？这将清除缓存数据。要更新 API 数据，需要重新启动应用。';

  @override
  String get cancel => '取消';

  @override
  String get lightTheme => '浅色';

  @override
  String get darkTheme => '深色';

  @override
  String get systemTheme => '使用系统主题';

  @override
  String get hours24 => '24 小时';

  @override
  String get hours12 => '12 小时';
}
