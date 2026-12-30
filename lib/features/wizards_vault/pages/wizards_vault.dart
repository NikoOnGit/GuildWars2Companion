import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/card.dart';
import 'package:guildwars2_companion/features/wizards_vault/models/objectives.dart';
import 'package:guildwars2_companion/features/wizards_vault/services/wizards_vault.dart';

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
    final hasPermission =
        permissions.contains('account') && permissions.contains('progression');
    return CompanionAccent(
      lightColor: Colors.indigo,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: CompanionAppBar(
            title: "Wizard's Vault",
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
                      child: const TabBar(
                        labelColor: Colors.white,
                        unselectedLabelColor: Color(0xFFE0E0E0),
                        indicatorColor: _vaultGold,
                        tabs: [
                          Tab(text: 'Daily'),
                          Tab(text: 'Weekly'),
                          Tab(text: 'Special'),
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
              : const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      "Wizard's Vault requires an API key with account and progression permissions.",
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
            401 => 'The API key is invalid or has expired.',
            403 => 'The API key does not have the required permissions.',
            _ => "Could not load Wizard's Vault objectives. Please try again.",
          };
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: _reload,
                    child: const Text('Try again'),
                  ),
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
              CompanionCard(
                child: const Text('No objectives are currently available.'),
              ),
            for (final objective in data.objectives.where((o) => !o.claimed))
              _ObjectiveCard(objective: objective),
            for (final objective in data.objectives.where((o) => o.claimed))
              _ObjectiveCard(objective: objective),
            Center(
              child: TextButton.icon(
                onPressed: _reload,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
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
    return CompanionCard(
      backgroundColor: _vaultCardColor,
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overall progress',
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
            Text(
              '${meta.rewardAstral} Astral Acclaim - Item ${meta.rewardItemId}',
            ),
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
            Text('${objective.track} - ${objective.acclaim} Astral Acclaim'),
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
    final isComplete = complete > 0 && current >= complete;
    final status = claimed
        ? 'Claimed'
        : isComplete
        ? 'Ready to claim'
        : 'In progress';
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
