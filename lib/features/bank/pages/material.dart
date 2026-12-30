import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';
import 'package:guildwars2_companion/features/bank/models/material_category.dart';
import 'package:guildwars2_companion/features/bank/widgets/bank_item_box.dart';
import 'package:guildwars2_companion/features/bank/widgets/metadata_unavailable.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class MaterialBankPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.deepOrange,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: strings.materials,
          color: Colors.deepOrange,
        ),
        body: BlocBuilder<BankBloc, BankState>(
          builder: (context, state) {
            if (state is ErrorBankState) {
              return Center(
                child: CompanionError(
                  title: 'the material storage',
                  localizedMessage: strings.errorLoadingMaterials,
                  onTryAgain: () =>
                      BlocProvider.of<BankBloc>(context).add(LoadBankEvent()),
                ),
              );
            }

            if (state is LoadedBankState) {
              final categories = state.materialCategories;
              if (categories == null) {
                return Center(
                  child: CompanionError(
                    title: 'the material storage',
                    localizedMessage: strings.errorLoadingMaterials,
                    onTryAgain: () =>
                        context.read<BankBloc>().add(LoadBankEvent()),
                  ),
                );
              }
              return RefreshIndicator(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                color: Theme.of(context).cardColor,
                onRefresh: () async {
                  BlocProvider.of<BankBloc>(context).add(LoadBankEvent());
                  await Future.delayed(Duration(milliseconds: 200), () {});
                },
                child: CompanionListView(
                  children: [
                    if (state.metadataIncomplete)
                      const BankMetadataUnavailable(),
                    ...categories.map(
                      (c) => _MaterialCategoryCard(category: c),
                    ),
                  ],
                ),
              );
            }

            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

class _MaterialCategoryCard extends StatelessWidget {
  final MaterialCategory category;

  _MaterialCategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              category.name,
              style: Theme.of(context).textTheme.displayMedium,
            ),
          ),
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(top: 8.0),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 4.0,
              runSpacing: 4.0,
              children: category.materials
                  .map(
                    (i) => BankItemBox(
                      id: i.id,
                      item: i.itemInfo,
                      quantity: i.count,
                      hero: '${i.id} ${category.materials.indexOf(i)}',
                      section: ItemSection.MATERIAL,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
