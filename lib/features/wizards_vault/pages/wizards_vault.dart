import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/card.dart';
import 'package:guildwars2_companion/features/wizards_vault/models/objectives.dart';
import 'package:guildwars2_companion/features/wizards_vault/services/wizards_vault.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

const _vaultCardColor = Color(0xFF303035);
const _vaultGold = Color(0xFFF0D294);
const _vaultProgressColor = Color(0xFF84D5E1);

class WizardsVaultPage extends StatelessWidget {
  final WizardsVaultService service;
  final List<String> permissions;

  const WizardsVaultPage({
    super.key,
    required this.service,
    required this.permissions,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final hasPermission =
        permissions.contains('account') && permissions.contains('progression');
    return CompanionAccent(
      lightColor: Colors.indigo,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: CompanionAppBar(
            title: strings.wizardsVault,
            color: Colors.indigo,
            elevation: 0,
          ),
          body: hasPermission
              ? Column(
                  children: [
                    Material(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.indigo
                          : Theme.of(context).cardColor,
                      child: TabBar(
                        labelColor: Colors.white,
                        unselectedLabelColor: const Color(0xFFE0E0E0),
                        indicatorColor: _vaultGold,
                        tabs: [
                          Tab(text: strings.daily),
                          Tab(text: strings.weekly),
                          Tab(text: strings.special),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          for (final period in WizardsVaultPeriod.values)
                            _ObjectivesTab(service: service, period: period),
                        ],
                      ),
                    ),
                  ],
                )
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      strings.vaultPermission,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _ObjectivesTab extends StatefulWidget {
  final WizardsVaultService service;
  final WizardsVaultPeriod period;

  const _ObjectivesTab({required this.service, required this.period});

  @override
  State<_ObjectivesTab> createState() => _ObjectivesTabState();
}

class _ObjectivesTabState extends State<_ObjectivesTab> {
  late Future<_ObjectivesResult> _objectives;

  @override
  void initState() {
    super.initState();
    _objectives = _load();
  }

  Future<_ObjectivesResult> _load() {
    return Future.sync(() => widget.service.getObjectives(widget.period)).then(
      (data) => _ObjectivesResult(data: data),
      onError: (Object error, StackTrace stackTrace) =>
          _ObjectivesResult(error: error),
    );
  }

  void _reload() {
    setState(() {
      _objectives = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return FutureBuilder<_ObjectivesResult>(
      future: _objectives,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final result = snapshot.requireData;
        if (result.error != null) {
          final error = result.error;
          final status = error is DioException
              ? error.response?.statusCode
              : null;
          final message = switch (status) {
            401 => strings.apiKeyInvalid,
            403 => strings.apiPermissionsMissing,
            _ => strings.vaultLoadFailed,
          };
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  TextButton(onPressed: _reload, child: Text(strings.tryAgain)),
                ],
              ),
            ),
          );
        }

        final data = result.data!;
        return ListView(
          padding: MediaQuery.of(context).padding.copyWith(top: 6),
          children: [
            if (data.meta != null) _MetaCard(meta: data.meta!),
            if (data.objectives.isEmpty)
              CompanionCard(child: Text(strings.noObjectives)),
            for (final objective in data.objectives.where((o) => !o.claimed))
              _ObjectiveCard(objective: objective),
            for (final objective in data.objectives.where((o) => o.claimed))
              _ObjectiveCard(objective: objective),
            Center(
              child: TextButton.icon(
                onPressed: _reload,
                icon: const Icon(Icons.refresh),
                label: Text(strings.refresh),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ObjectivesResult {
  final WizardsVaultObjectives? data;
  final Object? error;

  _ObjectivesResult({this.data, this.error});
}

class _MetaCard extends StatelessWidget {
  final WizardsVaultMeta meta;

  const _MetaCard({required this.meta});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionCard(
      backgroundColor: _vaultCardColor,
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.overallProgress,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: _vaultGold),
            ),
            const SizedBox(height: 8),
            _Progress(
              current: meta.progressCurrent,
              complete: meta.progressComplete,
              claimed: meta.rewardClaimed,
            ),
            const SizedBox(height: 4),
            Text(strings.astralItem(meta.rewardAstral, meta.rewardItemId)),
          ],
        ),
      ),
    );
  }
}

class _ObjectiveCard extends StatelessWidget {
  final WizardsVaultObjective objective;

  const _ObjectiveCard({required this.objective});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionCard(
      backgroundColor: _vaultCardColor,
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              objective.title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: _vaultGold),
            ),
            const SizedBox(height: 4),
            Text(strings.astralTrack(objective.track, objective.acclaim)),
            const SizedBox(height: 8),
            _Progress(
              current: objective.progressCurrent,
              complete: objective.progressComplete,
              claimed: objective.claimed,
            ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  final int current;
  final int complete;
  final bool claimed;

  const _Progress({
    required this.current,
    required this.complete,
    required this.claimed,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final isComplete = complete > 0 && current >= complete;
    final status = claimed
        ? strings.claimed
        : isComplete
        ? strings.readyToClaim
        : strings.inProgress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$current / $complete - $status'),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: complete > 0 ? (current / complete).clamp(0.0, 1.0) : 0,
          color: _vaultProgressColor,
          backgroundColor: Colors.white24,
        ),
      ],
    );
  }
}
