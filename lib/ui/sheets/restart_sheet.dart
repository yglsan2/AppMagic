import 'package:flutter/material.dart';
import 'package:mtg_table/domain/game_controller.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/ui/setup/first_player_draw.dart';
import 'package:mtg_table/l10n/tt.dart';
import 'package:mtg_table/domain/models.dart';

enum RestartKind { zero, rematch }

Future<void> showRestartSheet(
  BuildContext context, {
  required GameController controller,
  RestartKind initial = RestartKind.rematch,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        _RestartSheet(controller: controller, initial: initial),
  );
}

class _RestartSheet extends StatelessWidget {
  const _RestartSheet({required this.controller, required this.initial});

  final GameController controller;
  final RestartKind initial;

  Future<void> _afterWipe(BuildContext context) async {
    if (!context.mounted) return;
    final choice = await showModalBottomSheet<_StartChoice>(
      context: context,
      builder: (context) => const _WhoStartsSheet(),
    );
    if (!context.mounted || choice == null) return;
    switch (choice) {
      case _StartChoice.keep:
        break;
      case _StartChoice.shuffle:
        controller.shuffleSeats();
        if (!context.mounted) return;
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (context) => FirstPlayerDraw(
              players: controller.game.players,
              onPicked: (index) {
                controller.setActive(index);
                Navigator.of(context).pop();
              },
              onSkip: () => Navigator.of(context).pop(),
            ),
          ),
        );
      case _StartChoice.draw:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (context) => FirstPlayerDraw(
              players: controller.game.players,
              onPicked: (index) {
                controller.setActive(index);
                Navigator.of(context).pop();
              },
              onSkip: () => Navigator.of(context).pop(),
            ),
          ),
        );
      case _StartChoice.pick:
        final index = await showModalBottomSheet<int>(
          context: context,
          builder: (context) => _PickStarterSheet(controller: controller),
        );
        if (index != null) controller.setActive(index);
    }
  }

  Future<void> _run(BuildContext context, RestartKind kind) async {
    Navigator.of(context).pop();
    if (kind == RestartKind.zero) {
      controller.resetRound();
    } else {
      controller.rematch();
    }
    await _afterWipe(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              initial == RestartKind.rematch ? tt('banner_rematch') : tt('restart_zero'),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 6),
            Text(
              tt('restart_keep_names'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
            ),
            SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _run(context, RestartKind.rematch),
              icon: Icon(Icons.sports_esports_outlined),
              label: Text(tt('banner_rematch')),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(52),
                backgroundColor: Color(0xFF2F6B4F),
              ),
            ),
            SizedBox(height: 6),
            Text(
              tt('s_manche_suivante_sans_tirage_automatique_vous_4d38af'),
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.55),
              ),
            ),
            SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => _run(context, RestartKind.zero),
              icon: Icon(Icons.restart_alt),
              label: Text(tt('restart_zero')),
              style: OutlinedButton.styleFrom(
                minimumSize: Size.fromHeight(52),
              ),
            ),
            SizedBox(height: 6),
            Text(
              tt('s_tout_remettre_comme_au_debut_manche_1_96bbec'),
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.55),
              ),
            ),
            SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tt('bar_undo')),
            ),
          ],
        ),
      ),
    );
  }
}

enum _StartChoice { keep, draw, pick, shuffle }

class _WhoStartsSheet extends StatelessWidget {
  const _WhoStartsSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Qui commence ?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 6),
            Text(
              tt('restart_who_starts_hint'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
            ),
            SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(context, _StartChoice.keep),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(48),
              ),
              child: Text(tt('restart_keep_order')),
            ),
            SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: () => Navigator.pop(context, _StartChoice.pick),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(48),
              ),
              child: Text(tt('restart_pick_player')),
            ),
            SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, _StartChoice.draw),
              icon: Icon(Icons.casino_outlined),
              label: Text(tt('restart_draw')),
              style: OutlinedButton.styleFrom(
                minimumSize: Size.fromHeight(48),
              ),
            ),
            SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => Navigator.pop(context, _StartChoice.shuffle),
              icon: Icon(Icons.shuffle),
              label: Text(tt('s_melanger_les_places_puis_tirer_d36eb3')),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickStarterSheet extends StatelessWidget {
  const _PickStarterSheet({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final players = controller.game.players;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(8, 4, 8, 12),
            child: Text(
              tt('restart_first_player'),
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
          for (var i = 0; i < players.length; i++)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: playerColor(players[i].color),
                child: Text(
                  playerInitial(players[i].name),
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              title: Text(displayPlayerName(players[i].name)),
              onTap: () => Navigator.pop(context, i),
            ),
        ],
      ),
    );
  }
}
