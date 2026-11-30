import 'package:flutter/material.dart';
import 'package:mtg_table/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:mtg_table/domain/night_session.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/l10n/tt.dart';
import 'package:mtg_table/domain/models.dart';

Future<void> showNightStatsSheet(BuildContext context, NightSession night) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.85,
        child: NightStatsSheet(night: night),
      );
    },
  );
}

class NightStatsSheet extends StatelessWidget {
  const NightStatsSheet({super.key, required this.night});

  final NightSession night;

  Future<void> _copy(BuildContext context, String text, String ok) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok)));
  }

  @override
  Widget build(BuildContext context) {
    final board = night.standings();
    final duels = night.headToHeads();
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tt('s_stats_de_la_soiree_e47070'),
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: context.t('close_tooltip'),
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close),
              ),
            ],
          ),
          Text(
            tt('d_partie_s_7e50b3', {'v0': night.title, 'v1': night.code, 'v2': night.games.length}),
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
          ),
          SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => _copy(
                  context,
                  night.buildCsv(),
                  tt('s_csv_copie_collez_dans_excel_sheets_bd0844'),
                ),
                icon: Icon(Icons.table_chart_outlined, size: 18),
                label: Text(context.t('copy_csv')),
              ),
              OutlinedButton.icon(
                onPressed: () => _copy(
                  context,
                  night.buildRecap(),
                  tt('s_recap_texte_copie_b69ac2'),
                ),
                icon: Icon(Icons.copy_all, size: 18),
                label: Text(context.t('copy_text')),
              ),
            ],
          ),
          SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                Text(
                  tt('s_classement_8bf7f9'),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 4),
                Text(
                  tt('s_3_pts_victoire_2_equipe_1_presence_b4b61d'),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
                SizedBox(height: 8),
                if (board.isEmpty)
                  Text(
                    tt('s_aucune_partie_archivee_pour_l_instant_0aebba'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  )
                else
                  for (var i = 0; i < board.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: i == 0
                            ? accentGold
                            : Colors.white.withValues(alpha: 0.12),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: i == 0 ? Colors.black : Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      title: Text(
                        displayPlayerName(board[i].name),
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        tt('d_board_line', {
                          'wins': '${board[i].wins}',
                          'solo': '${board[i].soloWins}',
                          'team': '${board[i].teamWins}',
                          'games': '${board[i].games}',
                          'extra': board[i].avgDurationSec > 0
                              ? ' · ~${(board[i].avgDurationSec / 60).round()} min'
                              : '',
                        }),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            tt('d_pts_731a12', {'v0': board[i].points}),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${(board[i].winRate * 100).round()} %',
                            style: TextStyle(
                              color: accent.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                if (duels.isNotEmpty) ...[
                  SizedBox(height: 12),
                  Text(
                    tt('s_face_a_face_a69bef'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  for (final d in duels)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${d.a}  vs  ${d.b}'),
                      trailing: Text(
                        '${d.aWins} – ${d.bWins}',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
                if (night.games.isNotEmpty) ...[
                  SizedBox(height: 12),
                  Text(
                    tt('s_parties_c6f1eb'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 8),
                  for (final game in night.games.take(24))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        game.winner == null
                            ? tt('s_sans_vainqueur_clair_5eb50d'): tt('d_victoire_6e60c4', {'v0': translateEmbeddedNames(game.winner!)}),
                      ),
                      subtitle: Text(
                        [
                          archivedFormatLabel(game.format),
                          if (game.podId != null)
                            night.podById(game.podId!)?.label ?? tt('settings_view_table'),
                          '${(game.durationSec / 60).ceil()} min',
                          if (game.commanders.isNotEmpty)
                            translateEmbeddedNames(game.commanders.take(2).join(' · ')),
                        ].join(' · '),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
