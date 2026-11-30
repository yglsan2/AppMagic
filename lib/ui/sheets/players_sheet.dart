import 'package:flutter/material.dart';
import 'package:mtg_table/domain/game_controller.dart';
import 'package:mtg_table/domain/models.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/ui/widgets/name_dialog.dart';
import 'package:mtg_table/l10n/tt.dart';

Future<void> showPlayersSheet(BuildContext context, GameController controller) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: PlayersSheet(controller: controller),
      );
    },
  );
}

class PlayersSheet extends StatelessWidget {
  const PlayersSheet({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final game = controller.game;
        final count = game.players.length;
        final minPlayers = game.sharedLife ? 2 : 1;
        return ListView(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              tt('s_joueurs_a_table_55402c'),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 8),
            Text(
              game.sharedLife
                  ? tt('s_vie_partagee_le_nombre_reste_pair_3e64c0'): tt('s_changez_le_nombre_sans_quitter_la_partie_bae054'),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var n = minPlayers; n <= maxTablePlayers; n++)
                  if (!game.sharedLife || n.isEven)
                    ChoiceChip(
                      label: Text('$n'),
                      selected: count == n,
                      onSelected: (_) => controller.setPlayerCount(n),
                    ),
              ],
            ),
            const SizedBox(height: 16),
            for (final player in game.players)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: playerColor(player.color),
                  child: Text(
                    playerTag(player.name),
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(displayPlayerName(player.name)),
                subtitle: Text('${player.life} PV'),
                trailing: IconButton(
                  tooltip: 'Retirer',
                  onPressed: count <= minPlayers
                      ? null
                      : () => controller.removePlayer(player.id),
                  icon: Icon(Icons.remove_circle_outline),
                ),
                onTap: () async {
                  final name = await askName(
                    context,
                    title: tt('s_nom_du_joueur_169a0c'),
                    initial: playerTag(player.name),
                  );
                  if (name == null) return;
                  controller.renamePlayer(player.id, name);
                },
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: count >= maxTablePlayers
                    ? null
                    : () => controller.addPlayer(),
                icon: Icon(Icons.person_add_alt_1),
                label: Text(tt('s_ajouter_un_joueur_0e870f')),
              ),
            ),
          ],
        );
      },
    );
  }
}
