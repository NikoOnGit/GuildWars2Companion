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

  @override
  String get wizardsVault => '巫师宝库';

  @override
  String get daily => '每日';

  @override
  String get weekly => '每周';

  @override
  String get special => '特别';

  @override
  String get vaultPermission => '巫师宝库需要具有账户和进度权限的 API 密钥。';

  @override
  String get apiKeyInvalid => 'API 密钥无效或已过期。';

  @override
  String get apiPermissionsMissing => 'API 密钥缺少所需权限。';

  @override
  String get vaultLoadFailed => '无法加载巫师宝库目标，请重试。';

  @override
  String get tryAgain => '重试';

  @override
  String get noObjectives => '目前没有可用目标。';

  @override
  String get refresh => '刷新';

  @override
  String get overallProgress => '总体进度';

  @override
  String astralItem(int amount, int item) {
    return '$amount 星界赞誉 - 物品 $item';
  }

  @override
  String astralTrack(String track, int amount) {
    return '$track - $amount 星界赞誉';
  }

  @override
  String get claimed => '已领取';

  @override
  String get readyToClaim => '可领取';

  @override
  String get inProgress => '进行中';

  @override
  String get welcome => '欢迎 ';

  @override
  String get playtime => '游戏时间';

  @override
  String get masteryLevel => '专精等级';

  @override
  String get achievements => '成就';

  @override
  String get wallet => '钱包';

  @override
  String get worldBosses => '世界首领';

  @override
  String get metaEvents => '地图事件';

  @override
  String get raids => '团队副本';

  @override
  String get dungeons => '地下城';

  @override
  String get birthdayUnavailable => '生日信息不可用';

  @override
  String get nextBirthday => '下次生日';

  @override
  String birthdayNumber(String number) {
    return '第 $number 个生日';
  }

  @override
  String get today => '今天';

  @override
  String get tomorrow => '明天';

  @override
  String inDays(int days) {
    return '$days 天后';
  }

  @override
  String characterSummary(int level, String race, String profession) {
    return '$level 级 $race $profession';
  }

  @override
  String characterPlaytime(int hours) {
    return '游戏时长 $hours 小时';
  }

  @override
  String get characterMetadataUnavailable => '部分角色称号或职业详情不可用。';

  @override
  String get retryCharacterDetails => '重试角色详情';

  @override
  String get characterUnavailable => '角色不可用';

  @override
  String characterTitleUnavailable(String id) {
    return '称号 $id 不可用';
  }

  @override
  String get level => '等级';

  @override
  String get deaths => '死亡次数';

  @override
  String get craftingDisciplines => '制作';

  @override
  String get equipment => '装备';

  @override
  String get builds => '构筑';

  @override
  String get inventory => '物品栏';

  @override
  String get unnamedEquipmentBuild => '未命名的装备模板';

  @override
  String get unnamedBuild => '未命名的构筑';

  @override
  String get active => '已启用';

  @override
  String get buildUnavailable => '构筑不可用';

  @override
  String numberedBuildUnavailable(int number) {
    return '构筑 $number 不可用';
  }

  @override
  String get someDetailsUnavailable => '部分详情不可用';

  @override
  String get someItemDetailsUnavailable => '部分物品详情不可用。';

  @override
  String get bagUnavailable => '背包不可用';

  @override
  String itemDetailsUnavailable(int id) {
    return '物品 $id，详情不可用';
  }

  @override
  String get errorLoadingCharacter => '加载角色时出错';

  @override
  String get errorLoadingCharacters => '加载角色列表时出错';

  @override
  String get errorLoadingCharacterDetails => '加载角色详情时出错';

  @override
  String get errorLoadingEquipmentTab => '加载装备模板时出错';

  @override
  String get errorLoadingBuild => '加载构筑时出错';

  @override
  String get checkInternetConnection => '请检查网络连接';

  @override
  String get clickToRetry => '点击此处重试';

  @override
  String get materials => '材料';

  @override
  String get sharedInventory => '共享物品栏';

  @override
  String get buildStorage => '构筑储存';

  @override
  String bankSlots(int used, int total) {
    return '$used / $total 个格子';
  }

  @override
  String get bankMetadataUnavailable => '部分银行物品或分类详情不可用。';

  @override
  String get retryBank => '重新加载银行';

  @override
  String get buildDetailsUnavailable => '部分构筑详情不可用。';

  @override
  String get retryBuildDetails => '重试构筑详情';

  @override
  String get detailsUnavailable => '详情不可用';

  @override
  String get errorLoadingBank => '加载银行时出错';

  @override
  String get errorLoadingSharedInventory => '加载共享物品栏时出错';

  @override
  String get errorLoadingMaterials => '加载材料仓库时出错';

  @override
  String get errorLoadingBuildStorage => '加载构筑储存时出错';

  @override
  String get faqProgressQuestion => '为什么我的成就点数或专精等级不正确？';

  @override
  String get faqProgressAnswer => 'GW2 Companion 的所有数据均来自激战2官方 API。\n部分成就和专精目前未包含在 API 中，因此总数可能与游戏内不同。\nArenaNet 将缺失的成就和专精加入 API 后，它们应会自动显示在应用中。';

  @override
  String get noScheduledNotifications => '没有计划的通知';

  @override
  String get noEventNotifications => '此事件没有计划的通知';

  @override
  String notificationBefore(int minutes, String when) {
    return '$when 前 $minutes 分钟';
  }

  @override
  String notificationAt(String when) {
    return '$when 出现时';
  }

  @override
  String get removeScheduledNotification => '移除计划的通知';

  @override
  String get removeScheduledNotificationConfirmation => '确定要移除此计划的通知吗？';

  @override
  String get remove => '移除';

  @override
  String get cachedAchievements => '已缓存的成就';

  @override
  String get cachedItems => '已缓存的物品';

  @override
  String get cachedSkins => '已缓存的外观';

  @override
  String get cachedMinis => '已缓存的迷你';

  @override
  String get cachedSkills => '已缓存的技能';

  @override
  String get cachedTraits => '已缓存的特性';

  @override
  String get clearCache => '清除缓存';

  @override
  String get clearingCache => '正在清除缓存...';

  @override
  String get confirmClearCache => '确定要清除缓存吗？';

  @override
  String get loading => '正在加载...';

  @override
  String get error => '错误';

  @override
  String get cacheExplanation => '缓存可加快 GW2 Companion 的加载速度，节省流量并减少连接失败的可能性。\n只有成就和物品等较少变化的数据会被缓存，进度不会被缓存。\n如果缓存数据出现问题，例如信息过时，可以尝试清除缓存。';

  @override
  String get tradingPost => '交易行';

  @override
  String get buying => '购买中';

  @override
  String get selling => '出售中';

  @override
  String get bought => '已购买';

  @override
  String get sold => '已出售';

  @override
  String get deliveryUnavailable => '交付信息不可用。';

  @override
  String get transactionsUnavailable => '交易信息不可用。';

  @override
  String get noItemsFound => '未找到物品';

  @override
  String get retry => '重试';

  @override
  String itemUnavailable(int id) {
    return '物品 $id（详情不可用）';
  }

  @override
  String get errorLoadingTradingPost => '加载交易行时出错';

  @override
  String get deliveryItems => '物品：';

  @override
  String get deliveryFunds => '资金：';

  @override
  String deliveryItemUnavailable(int id, int count) {
    return '物品 $id\n数量：$count\n详情不可用';
  }

  @override
  String get buyers => '买家';

  @override
  String get sellers => '卖家';

  @override
  String get noOrdersFound => '未找到订单';

  @override
  String quantityOrdered(String quantity) {
    return '求购 $quantity';
  }

  @override
  String quantityAvailable(String quantity) {
    return '在售 $quantity';
  }

  @override
  String get errorLoadingListings => '加载交易报价时出错';

  @override
  String get storedKeyMissing => '找不到已保存的 API 密钥';

  @override
  String accountApiError(String message) {
    return 'API 错误：$message';
  }

  @override
  String get networkError => '网络错误';

  @override
  String get apiKeyAdded => '已添加 API 密钥';

  @override
  String get apiKeyRemoved => '已移除 API 密钥';

  @override
  String get errorLoadingSavedAccounts => '加载已保存的账户时出错';

  @override
  String get masteries => '专精';

  @override
  String get favoriteAchievements => '收藏的成就';

  @override
  String get masteriesUnavailable => '无法获取专精。';

  @override
  String get achievementsUnavailable => '无法获取成就。';

  @override
  String get errorLoadingProgression => '加载进度时出错';

  @override
  String get masteryProgressUnavailable => '专精进度不可用。';

  @override
  String get retryMasteries => '重新加载专精';

  @override
  String get masteryNoLongerAvailable => '此专精已不可用。';

  @override
  String get masteryLevelNoLongerAvailable => '此专精等级已不可用。';

  @override
  String get errorLoadingMasteries => '加载专精时出错';

  @override
  String get completed => '已完成';

  @override
  String get description => '描述';

  @override
  String get region => '区域';

  @override
  String get masteryPoints => '专精点数';

  @override
  String get experience => '经验';

  @override
  String get enterKeyQr => '通过二维码输入 API 密钥';

  @override
  String get enterKeyText => '以文本形式输入 API 密钥';

  @override
  String get getApiKey => '如何获取 API 密钥？';

  @override
  String get settings => '设置';

  @override
  String get addApiKeyTitle => '添加激战2 API 密钥';

  @override
  String get apiKey => 'API 密钥';

  @override
  String get add => '添加';

  @override
  String get noApiKeys => '未找到 API 密钥';

  @override
  String get addKeyHint => '使用右下角的按钮添加密钥。';

  @override
  String get scanQrCode => '扫描二维码';

  @override
  String get cameraWaiting => '等待时间过长？应用可能没有使用相机的权限。';

  @override
  String get cameraUnavailable => '相机不可用。请检查相机权限后重试。';

  @override
  String get checkingApiKey => '正在检查 API 密钥...';

  @override
  String get dateUnavailable => '日期不可用';

  @override
  String dateAdded(String date) {
    return '添加日期：$date';
  }

  @override
  String get keyInstructionsIntro => '使用激战2伴侣应用需要在 ArenaNet 网站上创建个人 API 密钥：';

  @override
  String get instructions => '操作说明';

  @override
  String get keyInstructionsCreate => '打开上方网站，点击“新建密钥”以创建密钥。';

  @override
  String get keyInstructionsPermissions => '在下一页输入密钥名称，并选择允许应用访问的信息。';

  @override
  String get keyInstructionsRecommendation => '为获得最佳体验，建议选择所有选项。';

  @override
  String get keyInstructionsPrivacy => '应用只能读取所选信息，无法修改你的账户。获取的信息会保留在手机上，不会被分享。';

  @override
  String get keyInstructionsFinish => '创建 API 密钥后，将其复制并粘贴到应用中，或扫描二维码。';

  @override
  String get searchItems => '搜索物品';

  @override
  String get itemSearchHint => '物品名称或 ID';

  @override
  String get itemSearchPrompt => '输入物品名称或 ID，在银行、材料和角色中搜索。';

  @override
  String get itemSearchNoMatches => '未找到匹配的物品。';

  @override
  String get itemSearchNoMatchesIncomplete => '目前已搜索的物品中没有匹配项。搜索结果不完整。';

  @override
  String itemSearchLoading(String locations) {
    return '仍在加载：$locations';
  }

  @override
  String itemSearchUnavailable(String locations) {
    return '无法加载：$locations';
  }

  @override
  String itemSearchNoPermission(String locations) {
    return '未搜索（API 密钥缺少权限）：$locations';
  }

  @override
  String get itemSearchMissingDetails => '部分物品详情不可用。请按 ID 搜索这些物品。';

  @override
  String itemSearchQuantity(int count) {
    return '数量：$count';
  }

  @override
  String unknownItem(int id) {
    return '物品 $id';
  }

  @override
  String characterInventory(String name) {
    return '$name：背包';
  }

  @override
  String characterEquipment(String name) {
    return '$name：装备';
  }

  @override
  String get farmTracking => '刷取记录';

  @override
  String get farmIntro => '显示两次快照之间银行、材料库、角色物品和钱包货币的净变化。购买、消耗以及移动到其他位置也会计入。交易所收入在领取后才会计入。游戏 API 的数据可能比游戏内延迟几分钟。本次记录会保存在此设备上，直到开始新的记录。';

  @override
  String get farmStart => '开始记录';

  @override
  String get farmCompare => '立即比较';

  @override
  String get farmNewSession => '新记录';

  @override
  String get farmDiscardConfirm => '要放弃当前的刷取记录吗？';

  @override
  String farmStartedAt(String time) {
    return '开始于 $time';
  }

  @override
  String farmComparedAt(String time) {
    return '比较于 $time';
  }

  @override
  String get farmNoChanges => '未发现变化。';

  @override
  String farmNotCompared(String locations) {
    return '未比较：$locations';
  }

  @override
  String get farmReadFailed => '无法读取你的物品和货币，请重试。';

  @override
  String get farmNoPermission => '刷取记录需要 API 密钥具有 inventories 权限。';

  @override
  String get farmCurrencies => '货币';

  @override
  String get farmItems => '物品';

  @override
  String farmUnknownCurrency(int id) {
    return '货币 $id';
  }

  @override
  String get legendaryArmory => '传说军械库';

  @override
  String legendaryArmoryUnlocked(int unlocked, int total) {
    return '已解锁 $unlocked/$total';
  }

  @override
  String get legendaryArmoryHint => '只有放入军械库的传说物品才算作已解锁。';

  @override
  String get legendaryArmoryNoPermission => '传说军械库需要 API 密钥具有 inventories 和 unlocks 权限。';

  @override
  String get errorLoadingLegendaryArmory => '加载传说军械库时出错';

  @override
  String get legendaryArmoryMissingDetails => '部分物品详情不可用。';

  @override
  String get legendaryUnlocked => '已解锁';

  @override
  String get legendaryMissing => '未解锁';

  @override
  String get legendaryWeapons => '武器';

  @override
  String get legendaryHeavyArmor => '重型护甲';

  @override
  String get legendaryMediumArmor => '中型护甲';

  @override
  String get legendaryLightArmor => '轻型护甲';

  @override
  String get legendaryBackItems => '背部物品';

  @override
  String get legendaryTrinkets => '饰品';

  @override
  String get legendaryUpgrades => '符文、法印和圣物';

  @override
  String get legendaryOther => '其他';

  @override
  String get legendarySourceWvw => '世界之战';

  @override
  String get legendarySourcePvp => 'PvP';

  @override
  String get legendarySourceOpenWorld => '开放世界';

  @override
  String get legendarySourceFractals => '碎层';
}
