import 'package:flutter/material.dart';
import 'package:mtg_table/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:mtg_table/domain/journal_event.dart';
import 'package:mtg_table/domain/models.dart';
import 'package:mtg_table/domain/night_session.dart';
import 'package:mtg_table/domain/play_structure.dart';
import 'package:mtg_table/domain/night_transfer.dart';
import 'package:mtg_table/domain/player_profile.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/ui/night/night_stats_sheet.dart';
import 'package:mtg_table/ui/widgets/structure_notes.dart';
import 'package:mtg_table/ui/widgets/name_dialog.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mtg_table/l10n/tt.dart';

/// Hub central de la soirée multi-tables.
class NightHubScreen extends StatefulWidget {
  const NightHubScreen({
    super.key,
    required this.night,
    required this.profiles,
    required this.settings,
    required this.onChanged,
    required this.onStartPod,
    required this.onResumePod,
    required this.onEndNight,
    required this.onClearNight,
    required this.onImportNight,
  });

  final NightSession night;
  final List<PlayerProfile> profiles;
  final AppSettings settings;
  final Future<void> Function(void Function(NightSession n) edit) onChanged;
  final Future<void> Function(String podId, Game game) onStartPod;
  final Future<void> Function(String podId) onResumePod;
  final Future<void> Function() onEndNight;
  final Future<void> Function() onClearNight;
  final Future<bool> Function(NightSession night) onImportNight;

  @override
  State<NightHubScreen> createState() => _NightHubScreenState();
}

class _NightHubScreenState extends State<NightHubScreen> {
  NightSession get night => widget.night;

  Future<void> _share() async {
    final text = night.buildRecap();
    final code = encodeNightTransfer(night);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tt('s_partager_la_soiree_e8a597'),
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 8),
                Text(
                  tt('d_night_code', {'code': night.code}),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
                ),
                const SizedBox(height: 14),
                if (code != null && nightTransferFitsQr(code))
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: QrImageView(
                      data: code,
                      size: 200,
                      backgroundColor: Colors.white,
                    ),
                  ),
                SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () async {
                    final payload = code ?? text;
                    await Clipboard.setData(ClipboardData(text: payload));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.t('copy_code_recap'))),
                    );
                  },
                  icon: Icon(Icons.copy),
                  label: Text(context.t('copy_code_mtgn1')),
                ),
                TextButton(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: text));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.t('copy_text_recap_done'))),
                    );
                  },
                  child: Text(context.t('copy_text_recap')),
                ),
                TextButton(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: night.buildCsv()),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.t('copy_csv_done')),
                      ),
                    );
                  },
                  child: Text(context.t('copy_csv_standings')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addPlayer() async {
    final name = await askName(
      context,
      title: context.t('night_player_of'),
      hint: context.t('night_first_name'),
    );
    if (name == null) return;
    await widget.onChanged((n) => n.addPlayer(name));
  }

  Future<void> _configurePod(NightPod pod) async {
    final selected = {...pod.playerNames};
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
                bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    pod.label,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    tt('d_seats_up_to', {'max': '$maxTablePlayers'}),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final player in night.roster)
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: selected.contains(player.name),
                            title: Text(displayPlayerName(player.name)),
                            onChanged: (v) {
                              setModal(() {
                                if (v == true) {
                                  if (selected.length < maxTablePlayers) {
                                    selected.add(player.name);
                                  }
                                } else {
                                  selected.remove(player.name);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      await widget.onChanged(
                        (n) => n.setPodPlayers(pod.id, selected.toList()),
                      );
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: Text(context.t('night_save_table')),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _launchPod(NightPod pod) async {
    if (pod.session != null) {
      await widget.onResumePod(pod.id);
      return;
    }
    if (pod.playerNames.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('night_assign_players'))),
      );
      await _configurePod(pod);
      return;
    }
    final info = formatInfo(MatchFormat.commander);
    final colors = <int>[];
    final commanderNames = <List<String>>[];
    for (final name in pod.playerNames) {
      NightPlayer? fromRoster;
      for (final p in night.roster) {
        if (p.name == name) {
          fromRoster = p;
          break;
        }
      }
      PlayerProfile? fromProfile;
      for (final p in widget.profiles) {
        if (p.name.toLowerCase() == name.toLowerCase()) {
          fromProfile = p;
          break;
        }
      }
      colors.add(fromRoster?.color ?? fromProfile?.color ?? colors.length);
      commanderNames.add(
        fromProfile == null || fromProfile.commanders.isEmpty
            ? [tt('setup_default_commander')]
            : fromProfile.commanders,
      );
    }
    final n = pod.playerNames.length;
    final game = Game.start(
      format: MatchFormat.commander,
      playerCount: n,
      names: pod.playerNames,
      colors: colors,
      commanderNames: commanderNames,
      trackCommanderDamage: info.commanderDamage,
      trackCommanderTax: info.commanderTax,
      startingLife: info.startingLife,
      turnAlertSeconds: widget.settings.turnAlertSeconds,
      timerMode: widget.settings.timerMode,
      timersEnabled: widget.settings.timersEnabled,
      tournament: widget.settings.tournament,
      chessBankSeconds: widget.settings.chessBankSeconds,
      chessBonusSeconds: widget.settings.chessBonusSeconds,
      handicapsEnabled: widget.settings.handicapsEnabled,
      resetManaOnTurn: widget.settings.resetManaOnTurn,
      resetStormOnTurn: widget.settings.resetStormOnTurn,
      commanderThreshold: widget.settings.commanderThreshold,
      poisonThreshold: widget.settings.poisonThreshold,
      phonePanels: n >= 9 ? 3 : 1,
    );
    await widget.onStartPod(pod.id, game);
  }

  @override
  Widget build(BuildContext context) {
    final board = night.standings();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          night.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: context.t('night_stats_export'),
            visualDensity: VisualDensity.compact,
            onPressed: () => showNightStatsSheet(context, night),
            icon: Icon(Icons.bar_chart),
          ),
          IconButton(
            tooltip: context.t('night_share'),
            visualDensity: VisualDensity.compact,
            onPressed: _share,
            icon: const Icon(Icons.ios_share),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'end':
                  await widget.onEndNight();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.t('night_closed'))),
                    );
                  }
                case 'clear':
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(context.t('night_clear_title')),
                      content: Text(
                        tt('s_supprime_le_hub_local_l_historique_global_re_763f96'),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(context.t('common_cancel')),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(context.t('privacy_wipe')),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await widget.onClearNight();
                    if (context.mounted) Navigator.pop(context);
                  }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'end', child: Text(context.t('night_end'))),
              PopupMenuItem(value: 'clear', child: Text(context.t('night_clear_hub'))),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.22),
                  surface,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: accent.withValues(alpha: 0.28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  night.code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  night.isOpen
                      ? tt('d_night_open', {'games': '${night.games.length}', 's': night.games.length > 1 ? 's' : ''})
                      : tt('d_night_closed', {'games': '${night.games.length}'}),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  tt('s_classement_8bf7f9'),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: () => showNightStatsSheet(context, night),
                child: Text(context.t('night_detail')),
              ),
            ],
          ),
          Text(
            tt('s_3_pts_victoire_2_equipe_1_presence_b4b61d'),
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
          SizedBox(height: 8),
          if (board.isEmpty)
            Text(
              tt('s_aucune_partie_encore_lancez_une_table_ci_des_0239d1'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            )
          else
            for (var i = 0; i < board.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => showNightStatsSheet(context, night),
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
                  '${board[i].wins}V · ${board[i].games} parties · '
                  '${(board[i].winRate * 100).round()} %',
                ),
                trailing: Text(
                  tt('d_pts_731a12', {'v0': board[i].points}),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tables',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              if (night.pods.length < 6 && night.isOpen)
                TextButton.icon(
                  onPressed: () => widget.onChanged((n) => n.addPod()),
                  icon: Icon(Icons.add),
                  label: Text(context.t('night_table')),
                ),
            ],
          ),
          for (final pod in night.pods)
            Card(
              color: const Color(0xFF141A24),
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            pod.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        _PodBadge(status: pod.status),
                        if (night.isOpen)
                          IconButton(
                            tooltip: context.t('night_players'),
                            onPressed: () => _configurePod(pod),
                            icon: Icon(Icons.group_outlined),
                          ),
                        if (night.isOpen && night.pods.length > 1)
                          IconButton(
                            tooltip: context.t('night_remove'),
                            onPressed: () =>
                                widget.onChanged((n) => n.removePod(pod.id)),
                            icon: Icon(Icons.close),
                          ),
                      ],
                    ),
                    Text(
                      pod.playerNames.isEmpty
                          ? tt('s_aucun_joueur_assigne_5d4b85'): pod.playerNames.join(' · '),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                    if (pod.gamesPlayed > 0)
                      Text(
                        tt('d_partie_s_ce_soir_0db17a', {'v0': pod.gamesPlayed}),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                    SizedBox(height: 8),
                    if (night.isOpen)
                      FilledButton.tonal(
                        onPressed: () => _launchPod(pod),
                        child: Text(
                          pod.session != null
                              ? tt('s_reprendre_la_table_abb5a8'): pod.status == PodStatus.playing
                              ? tt('return_to_table'): tt('s_lancer_la_table_255ac5'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  tt('s_joueurs_de_la_soiree_a305ec'),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              if (night.isOpen)
                TextButton.icon(
                  onPressed: _addPlayer,
                  icon: Icon(Icons.person_add_alt_1),
                  label: Text(context.t('night_player')),
                ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final player in night.roster)
                InputChip(
                  avatar: CircleAvatar(
                    backgroundColor: playerColor(player.color),
                    radius: 10,
                  ),
                  label: Text(displayPlayerName(player.name)),
                  onDeleted: night.isOpen
                      ? () => widget.onChanged(
                          (n) => n.removePlayer(player.id),
                        )
                      : null,
                ),
              if (night.roster.isEmpty)
                Text(
                  tt('s_ajoutez_les_joueurs_de_la_soiree_puis_assign_132c05'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
            ],
          ),
          if (_nightSeats(night).isNotEmpty) ...[
            SizedBox(height: 20),
            StructureNotes(seats: _nightSeats(night)),
          ],
          if (night.games.isNotEmpty) ...[
            SizedBox(height: 20),
            Text(
              tt('s_parties_de_la_soiree_0e00a0'),
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 8),
            for (final game in night.games.take(15))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(game.winner == null ? context.t('night_no_winner') : displayPlayerName(game.winner!)),
                subtitle: Text(
                  '${archivedFormatLabel(game.format)} · ${game.players.map(displayPlayerName).join(', ')}',
                ),
              ),
          ],
        ],
      ),
    );
  }
}

List<SeatStructure> _nightSeats(NightSession night) {
  final seats = <SeatStructure>[];
  for (final pod in night.pods) {
    final session = pod.session;
    if (session == null) continue;
    final rawGame = session['game'];
    final rawJournal = session['journal'];
    if (rawGame is! Map || rawJournal is! List) continue;
    final game = Game.fromJson(Map<String, dynamic>.from(rawGame));
    final events = [
      for (final item in rawJournal)
        if (item is Map) JournalEvent.fromJson(Map<String, dynamic>.from(item)),
    ];
    seats.addAll(journalStructure(game, events));
  }
  return seats;
}

class _PodBadge extends StatelessWidget {
  const _PodBadge({required this.status});

  final PodStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      PodStatus.idle => (tt('s_libre_4e47fc'), Colors.white54),
      PodStatus.playing => ('En cours', accent),
      PodStatus.paused => (tt('s_en_pause_e1a1b2'), accentGold),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
