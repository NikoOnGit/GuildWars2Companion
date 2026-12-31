import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';
import 'package:guildwars2_companion/features/bank/widgets/bank_item_box.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item_search/models/item_search.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ItemSearchPage extends StatefulWidget {
  const ItemSearchPage({super.key});

  @override
  State<ItemSearchPage> createState() => _ItemSearchPageState();
}

class _ItemSearchPageState extends State<ItemSearchPage> {
  String _query = '';

  List<String> get _permissions {
    final state = context.read<AccountBloc>().state;
    return state is AuthenticatedState ? state.tokenInfo.permissions : const [];
  }

  bool get _searchesCharacters =>
      _permissions.contains('characters') &&
      _permissions.contains('inventories');

  @override
  void initState() {
    super.initState();
    if (!_searchesCharacters) return;

    // Events run in order, so this also works while characters are loading.
    final bloc = context.read<CharacterBloc>();
    final state = bloc.state;
    if (state is LoadingCharactersState ||
        (state is LoadedCharactersState &&
            !state.itemsLoaded &&
            !state.detailsLoading)) {
      bloc.add(LoadCharacterDetailsEvent());
    }
  }

  void _reload() {
    context.read<BankBloc>().add(LoadBankEvent());
    if (_searchesCharacters) {
      context.read<CharacterBloc>().add(RefreshCharacterDetailsEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.indigo,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: strings.searchItems,
          color: Colors.indigo,
        ),
        body: BlocBuilder<BankBloc, BankState>(
          builder: (context, bankState) =>
              BlocBuilder<CharacterBloc, CharacterState>(
                builder: (context, characterState) => _body(
                  ItemSearchIndex.from(
                    bankState: bankState,
                    characterState: characterState,
                    permissions: _permissions,
                  ),
                ),
              ),
        ),
      ),
    );
  }

  Widget _body(ItemSearchIndex index) {
    final strings = AppLocalizations.of(context)!;
    final results = index.search(_query);
    final rows = <Widget>[
      ..._notices(index),
      if (_query.trim().isEmpty)
        _message(strings.itemSearchPrompt)
      else if (results.isEmpty)
        _message(
          index.incomplete
              ? strings.itemSearchNoMatchesIncomplete
              : strings.itemSearchNoMatches,
        ),
      for (final (position, location) in results.indexed) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            _locationName(location),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final entry in location.items)
          ListTile(
            leading: BankItemBox(
              id: entry.id,
              quantity: entry.quantity,
              item: entry.item,
              skin: entry.skin,
              upgradesInfo: entry.upgradesInfo,
              infusionsInfo: entry.infusionsInfo,
              hero: 'search $position ${entry.id}',
              section: ItemSection.ALL,
            ),
            title: Text(entry.item?.name ?? strings.unknownItem(entry.id)),
            subtitle: Text(strings.itemSearchQuantity(entry.quantity)),
          ),
      ],
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: strings.itemSearchHint,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: ListView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: clearBottomInset(
              context,
              const EdgeInsets.only(bottom: 16),
            ),
            itemCount: rows.length,
            itemBuilder: (context, index) => rows[index],
          ),
        ),
      ],
    );
  }

  List<Widget> _notices(ItemSearchIndex index) {
    final strings = AppLocalizations.of(context)!;
    String names(SearchSourceStatus status) => index.sources.entries
        .where((source) => source.value == status)
        .map(
          (source) => switch (source.key) {
            SearchSource.bank => strings.bank,
            SearchSource.sharedInventory => strings.sharedInventory,
            SearchSource.materials => strings.materials,
            SearchSource.characters => strings.characters,
          },
        )
        .join(', ');

    final loading = names(SearchSourceStatus.loading);
    final unavailable = names(SearchSourceStatus.unavailable);
    final noPermission = names(SearchSourceStatus.noPermission);

    return [
      if (loading.isNotEmpty) ...[
        const LinearProgressIndicator(),
        _message(strings.itemSearchLoading(loading)),
      ],
      if (unavailable.isNotEmpty) ...[
        _message(strings.itemSearchUnavailable(unavailable)),
        Center(
          child: OutlinedButton(
            onPressed: _reload,
            child: Text(strings.tryAgain),
          ),
        ),
      ],
      if (noPermission.isNotEmpty)
        _message(strings.itemSearchNoPermission(noPermission)),
      if (index.missingDetails) _message(strings.itemSearchMissingDetails),
    ];
  }

  String _locationName(SearchLocation location) {
    final strings = AppLocalizations.of(context)!;
    final character = location.character ?? '';
    return switch (location.type) {
      SearchLocationType.bank => strings.bank,
      SearchLocationType.sharedInventory => strings.sharedInventory,
      SearchLocationType.materials => strings.materials,
      SearchLocationType.characterInventory => strings.characterInventory(
        character,
      ),
      SearchLocationType.characterEquipment => strings.characterEquipment(
        character,
      ),
    };
  }

  Widget _message(String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Text(text, textAlign: TextAlign.center),
  );
}
