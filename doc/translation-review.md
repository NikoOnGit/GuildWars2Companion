# Translation review

App localization is being added incrementally. Translations are independent of API-provided game names, which remain controlled by the existing API language setting. Untranslated app text remains English.

## Implementation steps

- [x] Add locale infrastructure and translate navigation, the settings menu, language selection, theme and time settings.
- [ ] Translate account onboarding, home and shared messages.
- [ ] Translate character, inventory, bank and trading-post screens.
- [ ] Translate achievements, masteries and Wizard's Vault.
- [ ] Translate timers, reminders, world bosses, raids, dungeons and PvP.
- [ ] Translate remaining settings, help, changelog and other user-visible app text; check pluralization and long text.
- [ ] Review translated layouts on Android and obtain native-speaker review.

## Decisions for review

- Use the existing language selection for the app, API and wiki: English, German, Spanish, French and Chinese. Keep the existing saved preference; changing it still clears the existing public-data caches and requires an app restart for API data.
- Use Simplified Chinese for the existing `zh` option. Confirm whether Traditional Chinese should be supported separately.
- Show language names in their native forms. Keep product names, store names and the existing legal notice unchanged.
- Translate incrementally and show a notice that app translations are incomplete.

## Wording to review

| English | Proposed translation | Review |
| --- | --- | --- |
| Progression | German: Fortschritt; Spanish: Progreso; French: Progression; Chinese: 进度 | Confirm these fit the navigation tab rather than a single achievement's progress. |
| Trading | German: Handel; Spanish: Comercio; French: Commerce; Chinese: 交易 | Confirm the wording for the trading-post navigation tab. |
| Caching | German: Zwischenspeicher; Spanish: Caché; French: Cache; Chinese: 缓存 | Confirm the settings term is understandable. |
| Event timers | German: Event-Timer; Spanish: temporizadores de eventos; French: horaires des événements; Chinese: 事件计时信息 | Confirm the preferred game-community terminology. |
| Wizard's Vault | Chinese: 巫师宝库 | Draft translation; confirm the official Chinese in-game name. German, Spanish and French names follow the [English wiki's language links](https://wiki.guildwars2.com/wiki/Wizard%27s_Vault). |
| Claimed / Ready to claim | German: Abgeholt / Bereit zum Abholen; Spanish: Recogido / Listo para recoger; French: Récupéré / Prêt à récupérer; Chinese: 已领取 / 可领取 | Confirm these match the in-game reward-state terminology. |
| Mastery level | German: Beherrschung | Shortened to fit the existing statistics card; confirm that the label remains clear. |
| Meta Events | Spanish: Metaeventos; French: Méta-événements; Chinese: 地图事件 | Confirm the terms match each language's Guild Wars 2 community usage. |
| Next birthday / numbered birthday | Spanish: Próximo cumpleaños / Cumpleaños n.º {number}; French: Prochain anniversaire / Anniversaire n° {number}; Chinese: 下次生日 / 第 {number} 个生日 | Confirm wording and numbering are natural in the character context. |
| Create a new API key | German: Neuer Schlüssel; Spanish: Nueva clave; French: Nouvelle clé; Chinese: 新建密钥 | Confirm the actual button wording on each localized ArenaNet account website. |
| Builds | German: Builds; Spanish: Configuraciones; French: Configurations; Chinese: 构筑 | Confirm the preferred in-game terms for character build templates, distinct from equipment templates. |
| Trading Post | German: Handelsposten; Spanish: Bazar; French: Comptoir; Chinese: 交易行 | Confirm the official localized game terminology and the shortened tab labels. |
| Masteries / mastery points | German: Beherrschungen / Beherrschungspunkte; Spanish: dominios / puntos de dominio; French: maîtrises / points de maîtrise; Chinese: 专精 / 专精点数 | Confirm game terminology and natural usage. Expansion product names retain their existing spelling. |

The item search strings (keys `searchItems`, `itemSearch*`, `unknownItem`, `characterInventory` and `characterEquipment`) are new drafts. Check the terms for bank, material storage, shared inventory and equipment.

The farm tracking strings (keys `farm*`) are new drafts. Check the wording for "farming session" and "net change" (German title: Farm-Verfolgung). The currency additions include wording for wallet and Trading Post earnings (German "Geldbörse" and "Handelsposten", Spanish "bazar", French "comptoir", Chinese "钱包" and "交易所"); check these against the in-game terms.

The legendary armory strings (keys `legendary*` and `errorLoadingLegendaryArmory`) are new drafts. Check the armory name (German "Legendäre Rüstkammer", Spanish "Armería legendaria", French "Arsenal légendaire", Chinese "传说军械库") and the terms for weight classes, trinkets, sigils and relics against the in-game wording.

Armor source headings (`legendarySource*`) need the same check, especially WvW and PvP (French and Spanish "McM" and "JcJ", Chinese "世界之战") and Chinese "碎层" for fractals.

All non-English translations are draft translations and need native-speaker review, including grammar, game-specific terminology and text length.

The localized Astral Acclaim names were checked against public currency 63 in the GW2 API on 2026-12-30. This does not verify the surrounding translated wording.
