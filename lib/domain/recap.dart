import 'package:mtg_table/domain/game_controller.dart';
import 'package:mtg_table/domain/models.dart';
import 'package:mtg_table/domain/stats.dart';
import 'package:mtg_table/l10n/tt.dart';

/// Texte de récap partageable en fin de partie.
String buildGameRecap({
  required Game game,
  required Duration duration,
  List<String> lifeFeed = const [],
}) {
  final standing = game.alive;
  final winner = game.winnerLabel();
  final buf = StringBuffer();
  buf.writeln(tt('s_recap_lifestack_50e3e5'));
  buf.writeln(formatInfo(game.format).label);
  buf.writeln(
    tt('d2_duree_formatduration_duration_manche_gam_a0c7ee', {'v0': _formatDuration(duration), 'v1': game.roundNumber}),
  );
  if (winner != null) {
    buf.writeln(tt('d2_vainqueur_winner_c57a38', {'winner': winner}));
  } else {
    final names = standing.map((p) => displayPlayerName(p.name)).join(', ');
    buf.writeln(tt('s_recap_fin', {'names': names.isEmpty ? '—' : names}));
  }
  buf.writeln('');
  buf.writeln(tt('s_table_099661'));
  for (final player in game.players) {
    final cmds = player.commanders.map((c) => displayCommanderName(c.name)).join(' / ');
    final defeated = game.isDefeated(player);
    final status = defeated ? tt('s_elimine_cc0878'): '${player.life} PV';
    final cmdBit = cmds.isEmpty ? '' : ' ($cmds)';
    final poisonBit = player.poison > 0 ? tt('d_poison_c3330f', {'v0': player.poison}) : '';
    final lethal = defeated ? game.lethalBanner(player) : null;
    final reasonBit = lethal == null ? '' : ' · $lethal';
    final timeBit = player.timeSpentMs <= 0
        ? ''
        : tt('d_recap_de_tour', {'v0': _formatDuration(Duration(milliseconds: player.timeSpentMs))});
    buf.writeln('• ${displayPlayerName(player.name)}$cmdBit · $status$poisonBit$reasonBit$timeBit');
  }
  if (game.planechase) {
    buf.writeln('');
    buf.writeln(tt('d_recap_plan', {'v0': game.currentPlane}));
  }
  if (game.archenemy) {
    buf.writeln(tt('d2_stratageme_game_currentscheme_445f31', {'v0': game.currentScheme}));
  }
  if (game.bounty) {
    buf.writeln(tt('d2_prime_game_currentbounty_name_7e34c6', {'v0': game.currentBounty.name}));
  }
  if (lifeFeed.isNotEmpty) {
    buf.writeln('');
    buf.writeln(tt('d_recap_derniers_coups'));
    for (final line in lifeFeed.take(8)) {
      buf.writeln('· $line');
    }
  }
  buf.writeln('');
  buf.writeln(tt('s_lifestack_sans_pub_local_fa7b92'));
  return buf.toString();
}

String buildArchivedRecap(ArchivedGame game) {
  final buf = StringBuffer();
  buf.writeln(tt('s_recap_lifestack_50e3e5'));
  buf.writeln(game.format);
  buf.writeln(
    tt('d2_duree_formatduration_duration_seconds_ga_42ff26', {'v0': _formatDuration(Duration(seconds: game.durationSec))}),
  );
  if (game.winner != null) {
    buf.writeln(tt('d2_vainqueur_game_winner_8b286f', {'v0': displayPlayerName(game.winner!)}));
  }
  buf.writeln(tt('d_recap_players', {'v0': game.players.map(displayPlayerName).join(', ')}));
  if (game.commanders.isNotEmpty) {
    buf.writeln(tt('d_recap_commandants', {'v0': translateEmbeddedNames(game.commanders.join(' · '))}));
  }
  return buf.toString();
}

String buildControllerRecap(GameController controller) {
  return buildGameRecap(
    game: controller.game,
    duration: controller.matchElapsed,
    lifeFeed: controller.lifeFeed,
  );
}

/// Export texte du journal + fil PV (presse-papiers).
String buildJournalExport(GameController controller) {
  final game = controller.game;
  final buf = StringBuffer();
  buf.writeln(tt('s_journal_lifestack_dbe541'));
  buf.writeln(formatInfo(game.format).label);
  buf.writeln(
    tt('d2_manche_game_roundnumber_tour_game_turnco_7bcf70', {'v0': game.roundNumber, 'v1': game.turnCount, 'v2': _formatDuration(controller.matchElapsed)}),
  );
  buf.writeln('');
  if (controller.journal.isNotEmpty) {
    buf.writeln(tt('s_journal_de_cartes_3d7cab'));
    for (final event in controller.journal) {
      final at = event.createdAt;
      final clock =
          '${at.hour.toString().padLeft(2, '0')}:'
          '${at.minute.toString().padLeft(2, '0')}';
      buf.writeln('· $clock · ${event.label}');
    }
    buf.writeln('');
  }
  if (controller.lifeFeed.isNotEmpty) {
    buf.writeln(tt('s_fil_pv_3c4817'));
    for (final line in controller.lifeFeed) {
      buf.writeln('· $line');
    }
    buf.writeln('');
  }
  if (controller.historyLength > 0) {
    buf.writeln(tt('s_actions_recentes_anciennes_5d79db'));
    for (var i = controller.historyLength - 1; i >= 0; i--) {
      buf.writeln('· ${controller.historyLabel(i)}');
    }
  }
  buf.writeln('');
  buf.writeln('— LifeStack · local');
  return buf.toString();
}

String _formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}m';
  return '${m}m ${s.toString().padLeft(2, '0')}s';
}
