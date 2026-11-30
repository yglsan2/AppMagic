import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mtg_table/domain/stats.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/ui/tools/curve_screen.dart';
import 'package:mtg_table/l10n/tt.dart';
import 'package:mtg_table/domain/models.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.ledger,
    required this.onClear,
  });

  final LocalLedger ledger;
  final Future<void> Function() onClear;

  @override
  Widget build(BuildContext context) {
    final records = ledger.playerRecords();
    final duels = ledger.headToHeads();
    return Scaffold(
      appBar: AppBar(
        title: Text(tt('s_parties_stats_bdf79f')),
        actions: [
          IconButton(
            tooltip: tt('s_analyse_de_deck_fff702'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CurveScreen(ledger: ledger),
                ),
              );
            },
            icon: Icon(Icons.bar_chart),
          ),
          if (ledger.games.isNotEmpty)
            IconButton(
              tooltip: tt('s_exporter_csv_5bd288'),
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: ledger.buildCsv()),
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(tt('copy_csv_done')),
                  ),
                );
              },
              icon: Icon(Icons.table_chart_outlined),
            ),
          if (ledger.games.isNotEmpty)
            TextButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(tt('s_effacer_l_historique_ae44f2')),
                    content: Text(
                      tt('s_supprime_les_parties_enregistrees_sur_cet_ap_b12548'),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(tt('bar_undo')),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Effacer'),
                      ),
                    ],
                  ),
                );
                if (ok == true) await onClear();
              },
              child: Text('Effacer'),
            ),
        ],
      ),
      body: ledger.games.isEmpty
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  tt('s_aucune_partie_enregistree_pour_l_instant_nqu_f7e688'),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  tt('s_stats_victoires'),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                if (ledger.averageDurationSec() != null) ...[
                  SizedBox(height: 4),
                  Text(
                    tt('d_avg_duration', {'duration': _formatDur(ledger.averageDurationSec()!)}),
                  ),
                ],
                SizedBox(height: 8),
                for (final record in records) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(displayPlayerName(record.name)),
                    subtitle: Text(
                      tt('d_victoire_s_partie_s_aabe83', {'v0': record.wins, 'v1': record.games}),
                    ),
                    trailing: Text(
                      '${(record.winRate * 100).round()} %',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: accent,
                      ),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: record.winRate,
                      minHeight: 4,
                      color: accent,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (ledger.commanderRecords().isNotEmpty) ...[
                  SizedBox(height: 8),
                  Text(
                    tt('s_stats_commandants'),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  for (final commander in ledger.commanderRecords().take(8))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(displayCommanderName(commander.commander)),
                      subtitle: Text(
                        tt('d_avec_12c98a', {'v0': commander.wins, 'v1': commander.games, 'v2': displayPlayerName(commander.owner)}),
                      ),
                      trailing: Text(
                        '${(commander.winRate * 100).round()} %',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
                if (duels.isNotEmpty) ...[
                  SizedBox(height: 12),
                  Text(
                    tt('s_face_a_face_a69bef'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final duel in duels)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tt('d_stats_vs', {'a': displayPlayerName(duel.a), 'b': displayPlayerName(duel.b)})),
                      trailing: Text(
                        '${duel.aWins} – ${duel.bWins}',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
                SizedBox(height: 12),
                Text(
                  tt('s_dernieres_parties_7d2cb3'),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 8),
                for (final game in ledger.games.take(20))
                  Card(
                    color: Color(0xFF12151C),
                    child: ListTile(
                      title: Text(
                        game.winner == null
                            ? tt('s_sans_vainqueur_clair_5eb50d'): tt('d_stats_winner_wins', {'winner': translateEmbeddedNames(game.winner!)}),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${translateEmbeddedNames(game.players.join(' · '))}\n'
                        '${_formatDay(game.endedAt)}'
                        '${game.planechase ? ' · ${tt('s_stats_planechase_tag')}' : ''}'
                        '${game.durationSec > 0 ? ' · ${_formatDur(game.durationSec)}' : ''}',
                      ),
                      isThreeLine: true,
                    ),
                  ),
              ],
            ),
    );
  }

  String _formatDay(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$d/$m/${date.year} · $h:$min';
  }

  String _formatDur(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (m >= 60) {
      final h = m ~/ 60;
      return '${h}h ${m % 60}min';
    }
    return '${m}min ${s.toString().padLeft(2, '0')}s';
  }
}
