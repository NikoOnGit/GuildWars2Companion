# Future feature plans

Incremental plans for new features. Item search and farm tracking have first implementations that have not been reviewed on a device. Decisions below are defaults for review.

## Item search

**Goal:** find an item across accessible account storage and character inventories without changing existing items or settings.

- [x] Inventory the existing bank, shared inventory, materials and character data, permissions, caching and account-switch behavior. Identify precisely which locations are available and whether equipped items can be searched reliably.
- [x] Define a normalized, in-memory search result containing the item ID, name when available, quantity and location. Preserve distinct locations and handle incomplete metadata without inventing names or totals.
- [x] Implement case-insensitive name and item-ID search over the currently selected account's accessible locations. Load locations independently and clearly identify unavailable, unsearched or permission-restricted locations.
- [x] Show results grouped by location, retaining quantities and available existing item details. Distinguish no matches from incomplete results; support retry without clearing data.
- [ ] Test partial failures, missing metadata, empty inventories, account changes, duplicate items and large inventories. Review narrow and enlarged-text layouts on Android.
  - Automated tests cover grouping, duplicates, source statuses, loading, and retry at 320px with enlarged French text.
  - User report (2026-12-30): search works fine; it still needs review with other users.
  - Not tested: account switching, large inventories.

**Decisions made during implementation (please review):**

- Entry point is a "Search items" button on the Bank page, shown with the `inventories` permission.
- Character inventories and equipment need both `characters` and `inventories`.
- Matching is a case-insensitive name substring or an exact item ID. Skin names are not searched. There is no search history.
- Locations are bank, shared inventory, material storage (count above zero), and each character's inventory and equipment.
- Stacks with the same item ID are merged per location; the first stack's skin and upgrades are shown.
- Equipment lists overlap between tabs, so an equipped item counts as the highest number found in any single list, not the sum.

**Decisions for review:** Search is read-only and account-scoped. It searches only locations actually fetched and permitted; no background collection or persistent search history is assumed. Start with current data, not trading-post prices or automatically moving items. Include equipped items only if investigation confirms a reliable source and a clear location label.

## Farm tracking

**Goal:** help a player compare item quantities over a chosen farming session while making incomplete data explicit.

- [ ] Investigate available account inventories, material storage and relevant permissions, including API update delays and account switching. Establish what can and cannot be measured reliably.
  - Sources, permissions and account scoping were checked in the code. The real API update delay was not measured.
- [x] Define a user-started session with a baseline snapshot and an explicit later refresh or end snapshot. Specify treatment of transfers between tracked locations, missing data and negative changes.
- [x] Implement a minimal read-only session showing per-item quantity differences across the same successfully observed locations. Mark incomplete comparisons and changed permissions; never describe unavailable locations as empty.
- [x] Add persistent sessions only after deciding storage, schema migration, account isolation and deletion behavior. Do not store API keys or personal account data in documentation or fixtures.
- [ ] Test account changes, item transfers, gains and losses, unavailable locations, stale API data and interrupted sessions. Review usability on Android.
  - Automated tests cover transfers, gains, losses, unreadable locations, repeated requests, restoring a saved session per account, unreadable saved data, and a session at 320px with enlarged French text.
  - Not tested: account switching, stale API data, real account data, on-device layout.

**Decisions made during implementation (please review):**

- Entry point is a "Farm tracking" button on the Bank page, shown with the `inventories` permission.
- Snapshots are manual: "Start session", then "Compare now" as often as wanted. Each comparison is against the start. "New session" asks before discarding.
- Tracked: bank, shared inventory, material storage, character bags and equipment. Characters also need the `characters` permission.
- Currencies: wallet balances are compared when the key has the `wallet` permission, and are listed in their own section. Otherwise "Wallet" is shown as not compared. Sessions saved before this was added have no wallet data until a new session is started.
- Not tracked: Trading Post delivery and listings, prices. Coins and items from the Trading Post only count once collected.
- Only locations read in both snapshots are compared; the others are listed as not compared. A location missed at the start stays excluded until a new session. If nothing can be read, the previous result is kept.
- Quantities are totalled across locations, so moving items between tracked places cancels out. Equipment uses the same counting rule as item search.
- The session is saved in the app's shared preferences (not the existing database), one per account ID, as item and currency IDs, amounts, times and the account name. It is restored when that account opens the page again. The stored format has a version number; unreadable or unknown data is ignored and overwritten by the next session.
- "New session" deletes the saved data. There is no expiry.
- Removing an API key deletes the saved data of its account (decided by the user). If another saved key belongs to the same account, the data is kept until the last one is removed. Saved data without a readable account name (from earlier test builds) is deleted on any key removal. If deletion fails, the key is kept and an error with retry is shown.
- Tracking has no background process. A key can only be removed after logging out, which closes the tracking state; a snapshot still loading at that point is discarded.
- Event reminders, favourite achievements and cached game data are app-wide, not tied to a key, and are not deleted.

**Decisions for review:** Begin with manual snapshots, not continuous tracking, event identification or automatic profit estimates. Quantity changes are net changes between snapshots, not proof of farm drops: purchases, spending and transfers can affect them. Trading-post pricing and currency valuation are separate future decisions. Prefer an in-memory first version until persistence is designed.

## Fractal view

**Goal:** make the Fractals today/tomorrow view reachable again. It still works with a current endpoint, but hiding the old Daily achievements menu entry also hid it.

- [ ] Add a menu entry that opens the existing Fractals view without the retired daily categories.
- [ ] Remove the two retired daily achievement requests that are still sent when achievements load.
- [ ] Compare today's and tomorrow's rotation with the game on a device, including a UTC reset. Completion stays hidden until it is validated.

## Next big feature: shared components for more apps

**Goal:** make parts of this app reusable for separate apps, for example a WvW app and a legendary armor tracking app. Start after the open feature branches are tested.

One repository with several apps and shared local packages (a [pub workspace](https://dart.dev/tools/pub/workspaces)). Proposed packages: API requests and models, accounts and permissions, UI widgets and theme, game data (items, wallet, inventory).

- [ ] Make `lib/core` independent of all features.
- [ ] Extract the API package.
- [ ] Extract accounts and UI. Each app registers its own cleanup for removed keys (accounts currently depend on farm tracking).
- [ ] Split the translations.
- [ ] Extract items, inventory and wallet. Item code currently depends on Trading Post.

The existing app must work the same after each step, with saved data untouched.

**Considerations:** separate apps have separate storage, so users add their API key in each one. The project is GPL v3, so apps reusing this code must be GPL v3 with their source available. Extract further packages only once a second app is decided.

## Legendary armory

Implemented on `feature/legendary-armory`; not yet checked on a device or with a real account. Opened from a button in the Bank tab. It shows every item in `/v2/legendaryarmory`, with the account's counts from `/v2/account/legendaryarmory`.

Decisions to review:

- Groups: weapons, heavy, medium and light armor, back items, trinkets, runes/sigils/relics, and "other" for items without details. Armor is ordered head to toe; other groups by type, then name.
- Missing items are greyed out and faded but still open the item detail page. Items that can be owned more than once show "owned/maximum".
- The key needs the `inventories` and `unlocks` permissions; the page explains this when they are missing.
- Only items added to the armory are counted, so an unused legendary elsewhere on the account appears as missing.
- Data loads when the page opens and on pull to refresh; it is not part of the account-wide loading.

Armor source grouping (`feature/legendary-armor-sets`):

- Inside each weight class, armor is grouped by where it is earned, with its own count: raids (Envoy, 6 per weight), WvW (Triumphant tiers, 12), PvP (Glorious tiers, 18), open world (Obsidian and the Selachimorpha aquatic helm, 7), fractals (Eikasia, 1). Within a source the order is tier, then head to toe.
- The API has no source field, so the mapping is a hardcoded list of item IDs in `armor_source.dart`. All 132 armory armor IDs were matched to API names on 2026-12-31; the sources themselves are from the wiki. Armor added later shows under "Other" until listed.
- Weapons, back items and trinkets are not grouped by source.

## Suggestions (not planned)

Data the API offers and the app does not use (checked 2026-12-31). Nothing here is approved for implementation.

| Suggestion | Endpoints |
|---|---|
| Daily crafting done today | `account/dailycrafting` |
| Meta-event Hero's Chests opened today | `account/mapchests` |
| Wizard's Vault shop | `account/wizardsvault/listings` |
| Gold and gem exchange rate | `commerce/exchange` |
| Legendary armory and account luck | `account/legendaryarmory`, `account/luck` |
| Collections (skins, dyes, minis, mounts and more) | `account/skins`, `account/dyes`, `account/minis`, `account/mounts/*` |
| Crafting with material costs | `recipes`, `account/recipes`, `commerce/prices` |
| WvW | `wvw/*`, `account/wvw` |
| Guild | `guild/:id/*` |
| Home instance and homestead | `account/home/*`, `account/homestead/*` |
| PvP leaderboards, story progress, account progression | `pvp/seasons/:id/leaderboards`, `stories`, `account/progression` |

**Idea, undecided:** split some of these features into a separate, new app instead of adding them here.

## Order and dependencies

Item search and farm tracking may share a verified inventory collection layer, but neither should depend on the other's UI. Investigate existing data and failure handling before extracting shared code. Both were implemented under the autonomous-work authorization without a review against a live account; that review is still open.
