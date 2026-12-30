# Future feature plans

These are proposed incremental plans, not implemented features. Decisions below are defaults for review and may change after investigation.

## Item search

**Goal:** find an item across accessible account storage and character inventories without changing existing items or settings.

- [ ] Inventory the existing bank, shared inventory, materials and character data, permissions, caching and account-switch behavior. Identify precisely which locations are available and whether equipped items can be searched reliably.
- [ ] Define a normalized, in-memory search result containing the item ID, name when available, quantity and location. Preserve distinct locations and handle incomplete metadata without inventing names or totals.
- [ ] Implement case-insensitive name and item-ID search over the currently selected account's accessible locations. Load locations independently and clearly identify unavailable, unsearched or permission-restricted locations.
- [ ] Show results grouped by location, retaining quantities and available existing item details. Distinguish no matches from incomplete results; support retry without clearing data.
- [ ] Test partial failures, missing metadata, empty inventories, account changes, duplicate items and large inventories. Review narrow and enlarged-text layouts on Android.

**Decisions for review:** Search is read-only and account-scoped. It searches only locations actually fetched and permitted; no background collection or persistent search history is assumed. Start with current data, not trading-post prices or automatically moving items. Include equipped items only if investigation confirms a reliable source and a clear location label.

## Farm tracking

**Goal:** help a player compare item quantities over a chosen farming session while making incomplete data explicit.

- [ ] Investigate available account inventories, material storage and relevant permissions, including API update delays and account switching. Establish what can and cannot be measured reliably.
- [ ] Define a user-started session with a baseline snapshot and an explicit later refresh or end snapshot. Specify treatment of transfers between tracked locations, missing data and negative changes.
- [ ] Implement a minimal read-only session showing per-item quantity differences across the same successfully observed locations. Mark incomplete comparisons and changed permissions; never describe unavailable locations as empty.
- [ ] Add persistent sessions only after deciding storage, schema migration, account isolation and deletion behavior. Do not store API keys or personal account data in documentation or fixtures.
- [ ] Test account changes, item transfers, gains and losses, unavailable locations, stale API data and interrupted sessions. Review usability on Android.

**Decisions for review:** Begin with manual snapshots, not continuous tracking, event identification or automatic profit estimates. Quantity changes are net changes between snapshots, not proof of farm drops: purchases, spending and transfers can affect them. Trading-post pricing and currency valuation are separate future decisions. Prefer an in-memory first version until persistence is designed.

## Order and dependencies

Item search and farm tracking may share a verified inventory collection layer, but neither should depend on the other's UI. Investigate existing data and failure handling before extracting shared code. Do not implement either feature until its scope is reviewed against the live API and existing application behavior.
