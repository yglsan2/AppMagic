import 'package:mtg_table/build_flags.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mtg_table/l10n/l10n.dart';
import 'package:mtg_table/data/safe_image.dart';
import 'package:mtg_table/domain/game_controller.dart';
import 'package:mtg_table/domain/handicap.dart';
import 'package:mtg_table/domain/models.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/ui/sheets/amount_sheet.dart';
import 'package:mtg_table/ui/sheets/counters_sheet.dart';
import 'package:mtg_table/ui/sheets/life_log_sheet.dart';
import 'package:mtg_table/ui/sheets/my_commander_sheet.dart';
import 'package:mtg_table/ui/sheets/player_sheet.dart';
import 'package:mtg_table/domain/vfx_cast.dart';
import 'package:mtg_table/ui/widgets/danger_life.dart';
import 'package:mtg_table/ui/widgets/finale_fx.dart';
import 'package:mtg_table/ui/widgets/table_audio.dart';
import 'package:mtg_table/ui/widgets/vfx_film.dart';
import 'package:mtg_table/ui/help/option_help.dart';
import 'package:mtg_table/ui/widgets/help_tip.dart';
import 'package:mtg_table/ui/widgets/option_glyphs.dart';
import 'package:mtg_table/ui/widgets/repeat_tap.dart';
import 'package:mtg_table/l10n/tt.dart';
/// Fin de tour. Si le joueur actif est monarque, on lui demande d’abord
/// s’il a pioché la carte de son étape de fin.
Future<void> endPlayerTurn(
  BuildContext context,
  GameController controller,
) async {
  final game = controller.game;
  if (game.players.isEmpty) return;
  final active = game.players[game.activeIndex];
  if (game.monarchId == active.id) {
    final drew = await showSeatDialog<bool>(
      context,
      builder: (context) => AlertDialog(
        title: Text(context.t('monarch_end_step_title')),
        content: Text(
          tt('d_monarch_step', {'name': displayPlayerName(active.name)}),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tt('s_pas_encore_70d57b')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.t('monarch_drew_card')),
          ),
        ],
      ),
    );
    if (drew != true) return;
  }
  controller.nextTurn();
}
/// Le gros chiffre reste sous le soleil et la lune, au milieu d’une liste droite.
class LifeBelowCenter extends InheritedWidget {
  const LifeBelowCenter({super.key, required super.child});
  static bool of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<LifeBelowCenter>() !=
        null;
  }
  @override
  bool updateShouldNotify(LifeBelowCenter oldWidget) => false;
}
/// Affichage choisi pour chaque siège de la partie en cours.
class SeatPanes extends InheritedWidget {
  const SeatPanes({
    super.key,
    required this.byId,
    required this.onChoose,
    required this.onSave,
    required super.child,
  });
  final Map<String, ScorePane> byId;
  final void Function(String playerId, ScorePane pane) onChoose;
  final void Function(String playerId) onSave;
  static ScorePane paneOf(BuildContext context, String playerId) {
    final panes = context.dependOnInheritedWidgetOfExactType<SeatPanes>();
    return panes?.byId[playerId] ?? ScorePane.own;
  }
  static SeatPanes? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SeatPanes>();
  @override
  bool updateShouldNotify(SeatPanes oldWidget) {
    if (oldWidget.byId.length != byId.length) return true;
    for (final entry in byId.entries) {
      if (oldWidget.byId[entry.key] != entry.value) return true;
    }
    return false;
  }
}
/// + et +5 partagent une famille. Le saut est plus sombre, comme − et −5.
/// La couleur du joueur reste sur son badge.
const _gainStep = Color(0xFF157A52);
const _gainJump = Color(0xFF0E5A38);
const _gainInk = Color(0xFFE8FFF2);
/// Réduit le panneau entier quand le rectangle est trop bas pour le garder tel quel.
Widget _fitSeat({
  required double width,
  required double height,
  required Widget child,
}) {
  const designH = 260.0;
  if (!height.isFinite || height >= designH) return child;
  final boxW = width.isFinite && width >= 320 ? width : 320.0;
  return FittedBox(
    fit: BoxFit.contain,
    alignment: Alignment.center,
    child: SizedBox(width: boxW, height: designH, child: child),
  );
}
/// Panneau qui ne se rebuild que quand SON siège change (voir
/// [GameController.seatVersion]) : un tap chez un joueur ne rebuild pas
/// les panneaux des autres.
class SeatPanel extends StatelessWidget {
  const SeatPanel({
    super.key,
    required this.controller,
    required this.playerId,
    required this.haptic,
    this.lifeTargetId,
    this.showTips = true,
    this.band = false,
    this.minimal = false,
  });
  final GameController controller;
  final String playerId;
  final bool haptic;
  final String? lifeTargetId;
  final bool showTips;
  final bool band;
  final bool minimal;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller.seatVersion(playerId),
    builder: (context, _) => PlayerPanel(
      controller: controller,
      playerId: playerId,
      haptic: haptic,
      lifeTargetId: lifeTargetId,
      showTips: showTips,
      band: band,
      minimal: minimal,
    ),
  );
}
class PlayerPanel extends StatelessWidget {
  const PlayerPanel({
    super.key,
    required this.controller,
    required this.playerId,
    required this.haptic,
    /// Sur table à deux : le pad retire les PV de l’adversaire en face.
    /// Les PV de [playerId] restent les siens, affichés en grand.
    this.lifeTargetId,
    this.showTips = true,
    /// Partie à 3 ou 4 : bandeau horizontal, sans pastilles, avec ciblage.
    this.band = false,
    /// 6–8 sur un téléphone : PV + commandants seulement.
    this.minimal = false,
  });
  final GameController controller;
  final String playerId;
  final bool haptic;
  final String? lifeTargetId;
  final bool showTips;
  final bool band;
  final bool minimal;
  @override
  Widget build(BuildContext context) {
    final game = controller.game;
    final player = game.playerById(playerId);
    final targetId = lifeTargetId ?? playerId;
    final target = game.playerById(targetId);
    final color = playerColor(player.color);
    final targetColor = playerColor(target.color);
    final active = game.players[game.activeIndex].id == player.id;
    final defeated = game.isDefeated(player);
    final reason = game.lethalBanner(player);
    final startLife = player.startingLifeFor(game);
    final targetStart = target.startingLifeFor(game);
    final threat = lifeBand(life: player.life, startingLife: startLife);
    final multi = band;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height =
            constraints.hasBoundedHeight && constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 360.0;
        // Cdt toujours visible si le format le suit (sinon le zoom « disparaît »).
        final pane = SeatPanes.paneOf(context, playerId);
        final showCmd = game.trackCommanderDamage && !multi;
        final opponentPad = !multi && target.id != player.id;
        // Poison, monarque et taxe seulement s’il reste de la place pour le pad.
        final showQuick = !multi && height >= 340;
        final showFive = height >= 210;
        final ownSize = height < 360 ? 48.0 : 60.0;
        final opponentSize = height < 360 ? 34.0 : 44.0;
        final endTurn = !controller.noEndTurn && active && !defeated
            ? HelpTip(
                enabled: showTips,
                title: tipEndTurn.title,
                message: tipEndTurn.message,
                child: _EndTurnButton(
                  seatId: player.id,
                  onPressed: () {
                    endPlayerTurn(context, controller);
                    buzz(haptic);
                    TableAudio.playTouch();
                  },
                ),
              )
            : null;
        final artUrl = player.displayArtUrl;
        final strikeId = latestStrike(controller.lifeLog, player.id);
        Player? striker;
        if (strikeId != null) {
          for (final other in game.players) {
            if (other.id == strikeId) {
              striker = other;
              break;
            }
          }
        }
        final intro = SkyIntro.maybeOf(context);
        final victorious = game.winningPlayers().any(
          (winner) => winner.id == player.id,
        );
        final winEpitaph = victorious
            ? FinaleScope.epitaphVictory(
                context,
                name: displayPlayerName(player.name),
                winner: game.winnerLabel() ?? displayPlayerName(player.name),
              )
            : null;
        final winQuote = victorious && winEpitaph == null
            ? victoryVerse(player.id)
            : null;
        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              ThreatPanelShell(
            band: threat,
            life: player.life,
            startingLife: player.startingLifeFor(game),
            playerTint: color,
            active: active,
            defeated: defeated,
            wound: woundTally(controller.lifeLog, player.id),
            inks: player.inks,
            cast: player.cast,
            seatColor: player.color,
            strikeKnown: striker != null,
            strikeInks: striker?.inks ?? const [],
            strikeSeat: striker?.color ?? 0,
            victorious: victorious,
            dimmed: FinaleScope.styleOf(context) == FinaleStyle.lotus &&
                game.players.any(game.isDefeated) &&
                !defeated,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (artUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Opacity(
                      opacity: 0.22,
                      child: SafeNetworkImage(url: artUrl, fit: BoxFit.cover),
                    ),
                  ),
                multi
                    ? _BandSeat(
                        controller: controller,
                        player: player,
                        color: color,
                        active: active,
                        haptic: haptic,
                        startLife: startLife,
                        showTips: showTips,
                        endTurn: endTurn,
                        minimal: minimal,
                      )
                    : _fitSeat(
                        width: width,
                        height: height,
                        child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    children: [
                      _SeatOptions(
                        controller: controller,
                        player: player,
                        color: color,
                        haptic: haptic,
                        showTips: showTips,
                        full: pane != ScorePane.foes || showQuick,
                      ),
                      _TopBar(
                        controller: controller,
                        player: player,
                        color: color,
                        active: active,
                        band: threat,
                        showTips: showTips,
                      ),
                      if (opponentPad && pane == ScorePane.foes)
                        _OwnLifeRow(
                          controller: controller,
                          player: player,
                          haptic: haptic,
                          startLife: startLife,
                          fontSize: ownSize,
                        ),
                      if (pane != ScorePane.foes)
                        pane == ScorePane.own
                            ? Expanded(
                                child: _OwnLosses(
                                  controller: controller,
                                  player: player,
                                  color: color,
                                  haptic: haptic,
                                  startLife: startLife,
                                  showTips: showTips,
                                  expand: true,
                                  endTurn: endTurn,
                                ),
                              )
                            : _OwnLosses(
                                controller: controller,
                                player: player,
                                color: color,
                                haptic: haptic,
                                startLife: startLife,
                                showTips: showTips,
                                expand: false,
                              ),
                      if (pane != ScorePane.own)
                      Expanded(
                        child: _LifePad(
                          controller: controller,
                          seatPlayer: player,
                          target: target,
                          color: targetColor,
                          haptic: haptic,
                          compact: height < 260 || opponentPad,
                          showFive: showFive,
                          startingLife: targetStart,
                          numberSize: opponentPad ? opponentSize : null,
                          showTips: showTips,
                        ),
                      ),
                      if (opponentPad && pane == ScorePane.foes)
                        _ReceivedCommanders(
                          controller: controller,
                          player: player,
                        ),
                      if (showCmd && pane != ScorePane.own)
                        _CommanderStrip(
                          controller: controller,
                          attacker: player,
                          defender: target,
                          haptic: haptic,
                          panelWidth: width - 20,
                          compact: height < 340 || opponentPad,
                          endTurn: endTurn,
                        )
                      else if (endTurn != null && pane != ScorePane.own)
                        Align(
                          alignment: Alignment.centerRight,
                          child: endTurn,
                        ),
                    ],
                  ),
                ),
                      ),
                if (showTips)
                  _CrownMood(controller: controller, playerId: player.id),
                if (defeated)
                  Positioned.fill(
                    child: _DefeatOverlay(
                      playerId: player.id,
                      playerName: displayPlayerName(player.name),
                      inks: player.inks,
                      seatColor: player.color,
                      life: player.life,
                      cause: finaleCause(
                        conceded: player.conceded,
                        commander: game.commanderLethal(player),
                        poison: game.poisonLethal(player),
                      ),
                      winner: game.winnerLabel() ?? '',
                      loss: _recentLoss(controller, player.id),
                      title: game.defeatTitle(player),
                      reason: reason ?? tt('out_of_game'),
                      onRevive: () => controller.revivePlayer(player.id),
                      onRevenge: game.victoryBanner() != null &&
                              controller.lastFallenId == player.id
                          ? () async {
                              await FinaleScope.archiveOf(context)?.call();
                              controller.revenge();
                            }
                          : null,
                    ),
                  ),
              ],
            ),
          ),
              if (intro != null && intro.playerId == player.id)
                Positioned(
                  left: 10,
                  right: 10,
                  top: 8,
                  child: Material(
                    color: const Color(0xF01C2430),
                    elevation: 6,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            intro.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            intro.message,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: intro.onDismiss,
                              child: const Text('Compris'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (victorious && !kLiteMode)
                Positioned.fill(
                  child: IgnorePointer(
                    child: GloryBlason(
                      inks: player.inks,
                      fallback: color,
                      animate:
                          FinaleScope.styleOf(context) != FinaleStyle.still,
                    ),
                  ),
                ),
              if (winEpitaph != null || winQuote != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Material(
                              color: const Color(0xE61A1408),
                              elevation: 8,
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  12,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      tt('victory'),
                                      textAlign: TextAlign.center,
                                      style: defeatHeadlineStyle(
                                        FinaleScope.styleOf(context),
                                      ).copyWith(fontSize: 28),
                                    ),
                                    const SizedBox(height: 6),
                                    if (winEpitaph != null)
                                      Text(
                                        winEpitaph,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFFFF6EA),
                                          fontSize: 16,
                                          height: 1.3,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      )
                                    else if (winQuote != null)
                                      CitedLineView(
                                        verse: winQuote,
                                        color: const Color(0xFFFFF6EA),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
/// Tête triste ou sourire, quelques secondes, seulement avec l’aide débutant.
class _CrownMood extends StatelessWidget {
  const _CrownMood({required this.controller, required this.playerId});
  final GameController controller;
  final String playerId;
  @override
  Widget build(BuildContext context) {
    final shift = controller.crownChange;
    final at = controller.crownAt;
    if (shift == null || at == null) return const SizedBox.shrink();
    if (DateTime.now().difference(at) >= const Duration(seconds: 5)) {
      return const SizedBox.shrink();
    }
    final lost = shift.lostId == playerId;
    final gained = shift.gainedId == playerId;
    if (!lost && !gained) return const SizedBox.shrink();
    final icon = gained
        ? Icons.sentiment_very_satisfied
        : Icons.sentiment_dissatisfied;
    final color = gained ? const Color(0xFFE8FFF2) : const Color(0xFFFFE4E8);
    final fill = gained ? const Color(0xFF157A52) : const Color(0xFF5C2432);
    return Positioned(
      top: 8,
      right: 8,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Icon(icon, color: color, size: 22),
          ),
        ),
      ),
    );
  }
}
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.controller,
    required this.player,
    required this.color,
    required this.active,
    required this.band,
    required this.showTips,
  });
  final GameController controller;
  final Player player;
  final Color color;
  final bool active;
  final LifeBand band;
  final bool showTips;
  @override
  Widget build(BuildContext context) {
    final game = controller.game;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 48,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: active ? color : color.withValues(alpha: 0.45),
                child: Text(
                  playerTag(player.name),
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: active ? 1 : 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: InkWell(
                  onTap: () => showPlayerSheet(
                  context,
                  controller,
                  player.id,
                  tips: showTips,
                ),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          seatTitle(controller.game, player),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            height: 1.1,
                            color: active
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.38),
                            shadows: active
                                ? [
                                    Shadow(
                                      color: color.withValues(alpha: 0.85),
                                      blurRadius: 12,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                      if (player.treacheryRevealed) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.masks_outlined,
                          size: 15,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ],
                      if (band != LifeBand.safe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          band == LifeBand.critical
                              ? Icons.warning_amber_rounded
                              : Icons.priority_high_rounded,
                          size: 15,
                          color: lifeBandColor(band),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (game.handicapsEnabled && player.handicapDelta(true) != 0)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: SeatNote(
                    message: player.deckBracket.detailFor(
                      player.handicapLifeDelta,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        formatLifeDelta(player.handicapLifeDelta),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              MyCommanderButton(
                controller: controller,
                player: player,
                showTips: showTips,
              ),
              _CastButton(
                controller: controller,
                player: player,
                showTips: showTips,
              ),
              HelpTip(
                enabled: showTips,
                longPress: false,
                title: tipGear.title,
                message: tipGear.message,
                child: _CmdIconButton(
                  tooltip: showTips ? '' : tt('options_tooltip'),
                  background: Colors.white.withValues(alpha: 0.08),
                  foreground: Colors.white,
                  icon: Icons.settings,
                  onPressed: () => showCountersSheet(
                    context,
                    controller,
                    player.id,
                    tips: showTips,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
class _CastButton extends StatelessWidget {
  const _CastButton({
    required this.controller,
    required this.player,
    required this.showTips,
    this.size = 44,
  });
  final GameController controller;
  final Player player;
  final bool showTips;
  final double size;
  @override
  Widget build(BuildContext context) {
    final tone = player.cast;
    final tint = _castTint(tone);
    final icon = SizedBox(
      key: ValueKey('cast-${player.id}'),
      width: size,
      height: size,
      child: Center(
        child: CinemaCameraIcon(
          color: tint,
          size: size < 36 ? 18 : 22,
        ),
      ),
    );
    return HelpTip(
      enabled: showTips,
      longPress: false,
      title: tt('settings_animations'),
      message:
          tt('s_ce_que_ce_joueur_montre_quand_on_le_touche_s_bac682'),
      child: InkWell(
        onTap: () => _choose(context),
        child: showTips
            ? icon
            : SeatNote(message: tt('d_animations_de_421160', {'v0': displayPlayerName(player.name)}), child: icon),
      ),
    );
  }
  Future<void> _choose(BuildContext context) async {
    final tone = await showSeatDialog<CastTone>(
      context,
      builder: (context) => AlertDialog(
        title: Text(tt('d_animations_de_421160', {'v0': displayPlayerName(player.name)})),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final choice in CastTone.values)
              ListTile(
                leading: _castLeading(choice),
                title: Text(
                  player.cast == choice
                      ? tt('d_actuel_e6d41a', {'v0': castToneLabel(choice)})
                      : castToneLabel(choice),
                ),
                subtitle: Text(castToneHint(choice)),
                onTap: () => Navigator.pop(context, choice),
              ),
          ],
            ),
          ),
        ),
      ),
    );
    if (tone == null) return;
    controller.setCast(player.id, tone);
  }
}
Color _castTint(CastTone tone) => switch (tone) {
  CastTone.aucune => const Color(0xFF8E98A3),
  CastTone.blanc => manaPalette['W']!,
  CastTone.bleu => manaPalette['U']!,
  CastTone.noir => manaPalette['B']!,
  CastTone.rouge => manaPalette['R']!,
  CastTone.vert => manaPalette['G']!,
  CastTone.standard => const Color(0xFFC5CCD4),
  CastTone.faille => const Color(0xFF7A5C96),
  CastTone.sceau => const Color(0xFFD2D6DC),
  CastTone.pilier => const Color(0xFFB7C0C8),
  CastTone.nova => const Color(0xFFD6F25A),
  CastTone.teinte => accentGold,
};
bool _castUsesCamera(CastTone tone) => switch (tone) {
  CastTone.aucune ||
  CastTone.faille ||
  CastTone.sceau ||
  CastTone.nova ||
  CastTone.pilier => false,
  _ => true,
};
Widget _castLeading(CastTone tone) {
  final tint = _castTint(tone);
  if (_castUsesCamera(tone)) {
    return CinemaCameraIcon(color: tint, size: 24);
  }
  return Icon(_castMotifIcon(tone), color: tint);
}
IconData _castMotifIcon(CastTone tone) => switch (tone) {
  CastTone.aucune => Icons.block,
  CastTone.faille => Icons.flash_on,
  CastTone.sceau => Icons.radio_button_checked,
  CastTone.nova => Icons.lens,
  CastTone.pilier => Icons.view_column,
  _ => Icons.flash_on,
};
class CinemaCameraIcon extends StatelessWidget {
  const CinemaCameraIcon({
    super.key,
    required this.color,
    this.size = 22,
  });
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CinemaCameraPainter(color),
    );
  }
}
class _CinemaCameraPainter extends CustomPainter {
  const _CinemaCameraPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s);
    final fill = Paint()..color = color;
    final reels = Path()..fillType = PathFillType.evenOdd;
    void reel(double x, double y) {
      reels.addOval(Rect.fromCircle(center: Offset(x, y), radius: 3.15));
      reels.addOval(Rect.fromCircle(center: Offset(x, y), radius: 1.15));
    }
    reel(6.2, 5.5);
    reel(13.4, 5.5);
    canvas.drawPath(reels, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2.4, 8.6, 14.2, 11.2),
        const Radius.circular(1.8),
      ),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(15.4, 11.2, 3.4, 6.2),
        const Radius.circular(1.1),
      ),
      fill,
    );
    final glass = Path()..fillType = PathFillType.evenOdd;
    glass.addOval(
      Rect.fromCircle(center: const Offset(20.6, 14.3), radius: 2.15),
    );
    glass.addOval(
      Rect.fromCircle(center: const Offset(20.6, 14.3), radius: 0.85),
    );
    canvas.drawPath(glass, fill);
  }
  @override
  bool shouldRepaint(covariant _CinemaCameraPainter oldDelegate) =>
      oldDelegate.color != color;
}
class _CmdIconButton extends StatelessWidget {
  const _CmdIconButton({
    required this.tooltip,
    required this.background,
    required this.foreground,
    required this.icon,
    required this.onPressed,
  });
  final String tooltip;
  final Color background;
  final Color foreground;
  final IconData icon;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: SeatNote(
        message: tooltip,
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 22, color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}
/// Hauteur d’une seule rangée d’options, côté centre. 0 si rien n’est à montrer.
/// [full] : poison, monarque et taxe restent affichés même à zéro.
double seatOptionsExtent(
  Game game,
  Player player, {
  required bool full,
  bool names = false,
}) {
  // Le bouton Abandonner est toujours présent : la rangée est toujours visible.
  return names ? 48 : 36;
}
/// Compteurs ouverts depuis la roue crantée, avec leur valeur.
class _SeatOptions extends StatelessWidget {
  const _SeatOptions({
    required this.controller,
    required this.player,
    required this.color,
    required this.haptic,
    required this.showTips,
    required this.full,
  });
  final GameController controller;
  final Player player;
  final Color color;
  final bool haptic;
  final bool showTips;
  /// Poison, monarque et taxe visibles même à zéro.
  final bool full;
  @override
  Widget build(BuildContext context) {
    final game = controller.game;
    final names = OptionCaption.of(context);
    if (seatOptionsExtent(game, player, full: full, names: names) == 0) {
      return const SizedBox.shrink();
    }
    final poisonMax = game.poisonThreshold;
    final poisonTip = tipPoison(poisonMax);
    Widget explain(OptionTip tip, Widget child, {bool longPress = true}) {
      return HelpTip(
        enabled: showTips,
        title: tip.title,
        message: tip.message,
        longPress: longPress,
        child: child,
      );
    }
    String shortCmd(String name) {
      final trimmed = name.trim();
      if (trimmed.length <= 10) return trimmed;
      return '${trimmed.substring(0, 9)}…';
    }
    Widget counter({
      required OptionTip tip,
      required OptionMarkKind kind,
      required String label,
      required int value,
      bool danger = false,
      int? level,
      String? letter,
      Color? glow,
      required VoidCallback onMinus,
      required VoidCallback onPlus,
    }) {
      return explain(
        tip,
        LitMark(
          kind: kind,
          lit: value != 0,
          danger: danger,
          label: label,
          value: value,
          level: level,
          letter: letter,
          glow: glow,
          disc: names ? 26 : 28,
          showCaption: names,
          onMinus: onMinus,
          onPlus: onPlus,
        ),
      );
    }
    Widget toggle({
      required OptionTip tip,
      required OptionMarkKind kind,
      required String label,
      required bool active,
      required VoidCallback onTap,
      bool danger = false,
    }) {
      return explain(
        tip,
        LitMark(
          kind: kind,
          lit: active,
          danger: danger,
          label: label,
          disc: names ? 26 : 28,
          showCaption: names,
          onTap: onTap,
        ),
      );
    }
    final core = <Widget>[
      if (full || player.poison != 0)
        counter(
          tip: poisonTip,
          kind: OptionMarkKind.poison,
          label: tt('d2_poison_player_poison_bcebdf', {'v0': player.poison}),
          value: player.poison,
          danger: player.poison >= poisonMax - 1 && player.poison > 0,
          onMinus: () {
            controller.bumpStat(player.id, Stat.poison, -1);
            buzz(haptic);
          },
          onPlus: () {
            controller.bumpStat(player.id, Stat.poison, 1);
            buzz(haptic);
          },
        ),
      toggle(
          tip: tipMonarch,
          kind: OptionMarkKind.crown,
          label: tt('label_monarch'),
          active: game.monarchId == player.id,
          onTap: () {
            controller.toggleMonarch(player.id);
            buzz(haptic);
          },
        ),
      toggle(
          tip: tipInitiative,
          kind: OptionMarkKind.initiative,
          label: tt('label_initiative'),
          active: game.initiativeId == player.id,
          onTap: () {
            controller.toggleInitiative(player.id);
            buzz(haptic);
          },
        ),
      if (game.trackCommanderTax)
        for (final commander in player.commanders)
          if (full || commander.tax > 0)
            counter(
              tip: tipTax,
              kind: OptionMarkKind.tax,
              label: player.commanders.length == 1
                  ? tt('d2_taxe_commander_tax_31e43a', {'v0': commander.tax}): tt('d2_taxe_shortcmd_commander_name_commander_t_bdb13f', {'v0': shortCmd(displayCommanderName(commander.name)), 'v1': commander.tax}),
              value: commander.tax,
              glow: color,
              onMinus: () {
                controller.castCommander(commander.id, -1);
                buzz(haptic);
              },
              onPlus: () {
                controller.castCommander(commander.id, 1);
                buzz(haptic);
              },
            ),
      toggle(
          tip: tipBlessing,
          kind: OptionMarkKind.blessing,
          label: tt('label_citys_blessing'),
          active: player.blessing,
          onTap: () {
            controller.toggleBlessing(player.id);
            buzz(haptic);
          },
        ),
    ];
    // L’abandon n’est pas une option de jeu : on le rend à part, après un
    // séparateur, avec une confirmation pour éviter les faux clics.
    final abandon = toggle(
            tip: tipAbandon,
            kind: OptionMarkKind.abandon,
            label: tt('s_abandonner_cb5a9c'),
            active: player.conceded,
            danger: true,
            onTap: () => confirmAbandon(context, controller, player, haptic),
          );
    final parameters = <Widget>[
      for (final stat in statPlayOrder)
        if (stat != Stat.poison &&
            stat != Stat.rad &&
            stat != Stat.speed &&
            stat != Stat.signature &&
            player.readStat(stat) != 0)
          counter(
            tip: tipForStat(stat, player),
            kind: kindForStat(stat),
            label: '${_statShort(stat, player)} ${player.readStat(stat)}',
            value: player.readStat(stat),
            onMinus: () {
              controller.bumpStat(player.id, stat, -1);
              buzz(haptic);
            },
            onPlus: () {
              controller.bumpStat(player.id, stat, 1);
              buzz(haptic);
            },
          ),
      for (final key in manaKeys)
        if ((player.mana[key] ?? 0) != 0)
          counter(
            tip: tipMana,
            kind: OptionMarkKind.letter,
            label: '${manaSpoken(key)} ${player.mana[key]}',
            value: player.mana[key] ?? 0,
            letter: key,
            glow: manaPalette[key],
            onMinus: () {
              controller.bumpMana(player.id, key, -1);
              buzz(haptic);
            },
            onPlus: () {
              controller.bumpMana(player.id, key, 1);
              buzz(haptic);
            },
          ),
      if (player.ring != 0)
        counter(
          tip: tipRing,
          kind: OptionMarkKind.ring,
          label: tt('d_anneau_f41cb4', {'v0': player.ring}),
          value: player.ring,
          level: player.ring,
          onMinus: () {
            controller.setRing(player.id, player.ring - 1);
            buzz(haptic);
          },
          onPlus: () {
            controller.setRing(player.id, player.ring + 1);
            buzz(haptic);
          },
        ),
      for (final stat in [Stat.rad, Stat.speed, Stat.signature])
        if ((stat != Stat.signature ||
                game.format == MatchFormat.oathbreaker) &&
            player.readStat(stat) != 0)
          counter(
            tip: tipForStat(stat, player),
            kind: kindForStat(stat),
            label: '${_statShort(stat, player)} ${player.readStat(stat)}',
            value: player.readStat(stat),
            level: stat == Stat.speed ? player.readStat(stat) : null,
            onMinus: () {
              controller.bumpStat(player.id, stat, -1);
              buzz(haptic);
            },
            onPlus: () {
              controller.bumpStat(player.id, stat, 1);
              buzz(haptic);
            },
          ),
      for (final custom in player.custom)
        counter(
          tip: OptionTip(custom.name, tipCustom.message),
          kind: OptionMarkKind.letter,
          label: '${custom.name} ${custom.value}',
          value: custom.value,
          letter: custom.name.trim().isEmpty
              ? '?'
              : custom.name.trim().substring(0, 1).toUpperCase(),
          onMinus: () {
            controller.bumpCustom(player.id, custom.id, -1);
            buzz(haptic);
          },
          onPlus: () {
            controller.bumpCustom(player.id, custom.id, 1);
            buzz(haptic);
          },
        ),
    ];
    final marks = [...core, ...parameters];
    return SizedBox(
      height: names ? 48 : 36,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < marks.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    marks[i],
                  ],
                  ...[
                    const SizedBox(width: 10),
                    Container(
                      width: 1,
                      height: 24,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                    const SizedBox(width: 8),
                    abandon,
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  /// Garde-fou : une bulle demande confirmation avant d’abandonner.
  /// Revenir en partie, lui, reste direct (pas de confirmation).
  static Future<void> confirmAbandon(
    BuildContext context,
    GameController controller,
    Player player,
    bool haptic,
  ) async {
    if (player.conceded) {
      controller.setConceded(player.id, false);
      buzz(haptic);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tt('s_abandonner_cace60')),
        content: Text(
          tt('d_concede', {'name': displayPlayerName(player.name)}),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tt('bar_undo')),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Color(0xFFC62828),
            ),
            child: Text(tt('s_abandonner_cb5a9c')),
          ),
        ],
      ),
    );
    if (ok == true) {
      controller.setConceded(player.id, true);
      buzz(haptic);
    }
  }
}
String _statShort(Stat stat, Player player) => switch (stat) {
  Stat.poison => tt('label_poison'),
  Stat.energy => tt('s_energie_c4debb'),
  Stat.experience => 'XP',
  Stat.rad => 'Rad',
  Stat.speed => tt('s_vitesse_7e7527'),
  Stat.treasure => tt('s_tresors_eec8ee'),
  Stat.storm => tt('s_tempete_83afa8'),
  Stat.clue => tt('s_indice_c1beb4'),
  Stat.food => tt('s_nourriture_21b8ee'),
  Stat.blood => tt('s_sang_f1d0f1'),
  Stat.trail => tt('s_carte_a2ce94'),
  Stat.gold => tt('s_or_3a2d5f'),
  Stat.powerstone => 'Pierre',
  Stat.signature => player.signatureLabel,
};
class _LifePad extends StatelessWidget {
  const _LifePad({
    required this.controller,
    required this.seatPlayer,
    required this.target,
    required this.color,
    required this.haptic,
    required this.compact,
    required this.showFive,
    required this.startingLife,
    this.numberSize,
    this.showHistory = true,
    this.showTips = false,
  });
  final GameController controller;
  /// Joueur du siège (son nom / badge).
  final Player seatPlayer;
  /// Joueur dont le gros pad change les PV (souvent l’adversaire en face).
  final Player target;
  final Color color;
  final bool haptic;
  final bool compact;
  final bool showFive;
  final int startingLife;
  final bool showTips;
  /// Chiffre de l’adversaire, plus petit que les PV perso.
  final double? numberSize;
  /// Lignes d’historique au-dessus du gros chiffre.
  final bool showHistory;
  void _delta(int value) {
    controller.addLife(
      target.id,
      value,
      dealtBy: target.id == seatPlayer.id ? null : seatPlayer.id,
    );
    buzz(haptic);
  }
  Widget _big({
    required String big,
    required Color fill,
    required Color textColor,
    required int step,
    String? semantics,
  }) {
    final button = Semantics(
      button: true,
      label: semantics,
      child: RepeatTap(
      onTick: () => _delta(step),
      child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                big,
                textHeightBehavior: const TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
                style: TextStyle(
                  // Plus petit que le chiffre central et que les −/+ commandant :
                  // les gros −/+ restent les plus gros, mais bien proportionnés.
                  fontSize: 48,
                  height: 1,
                  leadingDistribution: TextLeadingDistribution.even,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return button;
  }
  /// Le −5 / +5, posé sur le côté intérieur du gros bouton (vers le chiffre) :
  /// moins exposé aux doigts qui dérapent.
  Widget _five({
    required String label,
    required Color fill,
    required Color textColor,
    required int jump,
  }) {
    // Sans hauteur fixe : dans un Row en stretch, le −5/+5 fait la même
    // hauteur que le gros bouton à côté.
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () {
            TableAudio.playTouch();
            _delta(jump);
          },
          onLongPress: () {
            TableAudio.playTouch();
            _delta(jump * 2);
          },
          // Même effet pâle au clic que les gros −/+ (RepeatTap).
          highlightColor: Colors.white.withValues(alpha: 0.22),
          splashColor: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                height: 1,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final opponent = target.id != seatPlayer.id;
        final caption = opponent ? tt('d2_vie_de_target_name_138e4d', {'v0': displayPlayerName(target.name)}): 'Mes PV';
        final room = constraints.maxHeight;
        final histLines = room >= 220
            ? 3
            : room >= 150
            ? 2
            : room >= 108
            ? 1
            : 0;
        final pad = Row(
          children: [
            Expanded(
              // Côtés plus larges : les −/+ occupent bien l’encart, même à 4.
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _big(
                        big: '−',
                        fill: Color(0xFF5C2432).withValues(alpha: 0.92),
                        textColor: Color(0xFFFFE4E8),
                        step: -1,
                        semantics: opponent
                            ? tt('d_remove_point', {'name': displayPlayerName(target.name)})
                            : tt('s_retirer_un_point_de_ma_vie_789bea'),
                      ),
                    ),
                    // −5 sur le bord intérieur (côté chiffre) : on ne le vise
                    // pas par inadvertance.
                    if (showFive) ...[
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 1,
                        child: _five(
                          label: '−5',
                          fill: const Color(0xFF421824),
                          textColor: const Color(0xFFFFE4E8),
                          jump: -5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Stack(
                alignment: LifeBelowCenter.of(context)
                    ? Alignment.bottomCenter
                    : Alignment.center,
                children: [
                  Padding(
                    padding: LifeBelowCenter.of(context)
                        ? const EdgeInsets.only(bottom: 28)
                        : EdgeInsets.only(top: compact ? 18 : 24),
                    child: DangerLifeDisplay(
                      life: target.life,
                      startingLife: startingLife,
                      compact: compact,
                      fontSize: numberSize,
                      tight: numberSize != null,
                      steelLine: FinaleScope.styleOf(context) ==
                              FinaleStyle.carbon &&
                          controller.game.winningPlayers().any(
                            (winner) => winner.id == target.id,
                          ),
                      lifeKey: ValueKey(
                        'life-pad-${seatPlayer.id}-${target.id}',
                      ),
                      onTap: () => showAmountSheet(
                        context,
                        title: tt('d2_pv_de_target_name_f3ba8d', {'v0': displayPlayerName(target.name)}),
                        subtitle: target.id == seatPlayer.id
                            ? tt('my_life_help'): tt('s_vie_de_l_adversaire_enleve_rend_0c2199'),
                        listenable: controller,
                        current: () => controller.playerById(target.id).life,
                        onDelta: (delta) => controller.addLife(
                          target.id,
                          delta,
                          dealtBy: target.id == seatPlayer.id
                              ? null
                              : seatPlayer.id,
                        ),
                        onSet: (value) => controller.setLife(target.id, value),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    left: 2,
                    right: 2,
                    child: Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: compact ? 10 : 12,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: color.withValues(alpha: 0.95),
                        shadows: const [
                          Shadow(color: Colors.black87, blurRadius: 6),
                        ],
                      ),
                    ),
                  ),
                  // Lifetap-style : un seul ± qui reste puis s’efface.
                  Positioned(
                    right: 0,
                    top: compact ? 28 : 36,
                    child: _LingeringDelta(
                      controller: controller,
                      playerId: target.id,
                      compact: compact,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              // Côtés plus larges : les −/+ occupent bien l’encart, même à 4.
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // +5 sur le bord intérieur (côté chiffre).
                    if (showFive) ...[
                      Expanded(
                        flex: 1,
                        child: _five(
                          label: '+5',
                          fill: _gainJump,
                          textColor: _gainInk,
                          jump: 5,
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Expanded(
                      flex: 2,
                      child: _big(
                        big: '+',
                        fill: _gainStep,
                        textColor: _gainInk,
                        step: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
        return Column(
          children: [
            if (showHistory && histLines > 0)
              _CountHistory(
                controller: controller,
                playerId: target.id,
                threshold: controller.game.commanderThreshold,
                lines: histLines,
                trackCommander: controller.game.trackCommanderDamage,
              ),
            Expanded(child: pad),
          ],
        );
      },
    );
  }
}
/// Derniers décomptes du siège, du plus récent au plus ancien.
class _CountHistory extends StatelessWidget {
  const _CountHistory({
    required this.controller,
    required this.playerId,
    required this.threshold,
    required this.lines,
    required this.trackCommander,
  });
  final GameController controller;
  final String playerId;
  final int threshold;
  final int lines;
  final bool trackCommander;
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final rows = _rows();
        final style = TextStyle(
          fontSize: 11,
          height: 1.15,
          fontWeight: FontWeight.w700,
          color: Colors.white.withValues(alpha: 0.78),
        );
        if (rows.isEmpty) {
          return Text(
            tt('s_enleve_un_point_le_rend_fa2340'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: style,
          );
        }
        return Column(
          children: [
            for (final row in rows.take(lines))
              Text(
                row,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: style,
              ),
          ],
        );
      },
    );
  }
  List<String> _rows() {
    final stamped = <({int at, String text})>[];
    for (final change in controller.recentLifeChangesFor(playerId, limit: 12)) {
      if (change.reason != null) continue;
      stamped.add((
        at: change.atMs ?? 0,
        text: tt('d2_vie_change_deltalabel_change_from_change_2b7226', {'v0': change.deltaLabel, 'v1': change.from, 'v2': change.to}),
      ));
    }
    if (trackCommander) {
      for (final change in controller.cmdDamageLog) {
        if (change.defenderId != playerId || change.delta == 0) continue;
        final signed = -change.delta;
        final mark = signed > 0 ? '+$signed' : '$signed';
        final life =
            change.lifeFrom != null &&
                change.lifeTo != null &&
                change.lifeFrom != change.lifeTo
            ? tt('d_vie_0dfa6b', {'v0': change.lifeFrom, 'v1': change.lifeTo})
            : '';
        final who = change.commanderLabel.replaceFirst(RegExp(r'^Cdt '), '');
        stamped.add((
          at: change.atMs ?? 0,
          text: '$who $mark · ${change.toTaken}/$threshold$life',
        ));
      }
    }
    stamped.sort((a, b) => b.at.compareTo(a.at));
    return [for (final row in stamped) row.text];
  }
}
/// Un seul ± PV à côté du total (style Lifetap) : reste ~3,5 s puis disparaît.
class _LingeringDelta extends StatefulWidget {
  const _LingeringDelta({
    required this.controller,
    required this.playerId,
    required this.compact,
  });
  final GameController controller;
  final String playerId;
  final bool compact;
  @override
  State<_LingeringDelta> createState() => _LingeringDeltaState();
}
class _LingeringDeltaState extends State<_LingeringDelta> {
  static const _hold = Duration(milliseconds: 3500);
  Timer? _hide;
  int? _delta;
  int _stamp = 0;
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
    _sync();
  }
  @override
  void didUpdateWidget(covariant _LingeringDelta oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.playerId != widget.playerId) {
      oldWidget.controller.removeListener(_onChange);
      widget.controller.addListener(_onChange);
      _sync();
    }
  }
  @override
  void dispose() {
    _hide?.cancel();
    widget.controller.removeListener(_onChange);
    super.dispose();
  }
  void _onChange() {
    if (!mounted) return;
    _sync();
  }
  void _sync() {
    final stack = widget.controller.recentLifeChangesFor(
      widget.playerId,
      limit: 1,
    );
    if (stack.isEmpty) {
      if (_delta != null) {
        setState(() => _delta = null);
      }
      return;
    }
    final hit = stack.first;
    final stamp = (hit.atMs ?? 0) ^ hit.delta ^ hit.to ^ hit.from;
    // Même coup déjà vu (affiché ou déjà effacé) → ne pas le ressusciter.
    if (stamp == _stamp) return;
    _stamp = stamp;
    _hide?.cancel();
    setState(() => _delta = hit.delta);
    _hide = Timer(_hold, () {
      if (!mounted) return;
      setState(() => _delta = null);
    });
  }
  @override
  Widget build(BuildContext context) {
    final delta = _delta;
    return AnimatedOpacity(
      opacity: delta == null ? 0 : 1,
      duration: const Duration(milliseconds: 280),
      child: delta == null
          ? const SizedBox.shrink()
          : GestureDetector(
              onTap: () => showLifeLogSheet(
                context,
                widget.controller,
                playerId: widget.playerId,
              ),
              child: Text(
                delta > 0 ? '+$delta' : '$delta',
                style: TextStyle(
                  fontSize: widget.compact ? 22 : 28,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: delta < 0
                      ? const Color(0xFFFF8A9A)
                      : const Color(0xFF7DFFB2),
                  shadows: const [Shadow(color: Colors.black87, blurRadius: 8)],
                ),
              ),
            ),
    );
  }
}
class _Incoming {
  const _Incoming(this.owner, this.commander, this.remaining, this.taken);
  final Player owner;
  final Commander commander;
  final int remaining;
  final int taken;
}
class _CommanderStrip extends StatelessWidget {
  const _CommanderStrip({
    required this.controller,
    required this.attacker,
    required this.defender,
    required this.haptic,
    required this.panelWidth,
    this.compact = false,
    this.endTurn,
  });
  final GameController controller;
  /// Siège : propriétaire des Cdt affichés.
  final Player attacker;
  /// Gros pad : qui subit les Cdt (adversaire en face).
  final Player defender;
  final bool haptic;
  final double panelWidth;
  final bool compact;
  final Widget? endTurn;
  /// Table en face : mes Cdt → adversaire.
  /// Liste (pad = soi) : Cdt adverses reçus (repli).
  List<_Incoming> _hits() {
    final hits = <_Incoming>[];
    final outgoing = attacker.id != defender.id;
    if (outgoing) {
      for (final commander in attacker.commanders) {
        final taken = defender.damageTaken[commander.id] ?? 0;
        hits.add(
          _Incoming(
            attacker,
            commander,
            controller.game.commanderRemaining(defender, commander.id),
            taken,
          ),
        );
      }
      return hits;
    }
    final players = controller.game.players;
    final start = controller.game.indexOf(defender.id);
    for (var step = 1; step < players.length; step++) {
      final owner = players[(start + step) % players.length];
      for (final commander in owner.commanders) {
        final taken = defender.damageTaken[commander.id] ?? 0;
        hits.add(
          _Incoming(
            owner,
            commander,
            controller.game.commanderRemaining(defender, commander.id),
            taken,
          ),
        );
      }
    }
    return hits;
  }
  @override
  Widget build(BuildContext context) {
    final hits = _hits();
    final threshold = controller.game.commanderThreshold;
    final outgoing = attacker.id != defender.id;
    if (hits.isEmpty && !outgoing) {
      return _placeEndTurn(
        turn: endTurn,
        counters: Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            tt('s_touchez_le_nom_du_joueur_pour_ajouter_un_com_da0bbf'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 12,
            ),
          ),
        ),
      );
    }
    const gap = 8.0;
    const maxW = 240.0;
    final count = hits.isEmpty ? 1 : hits.length;
    final available = panelWidth.clamp(0.0, maxW);
    final share = count <= 1
        ? available
        : (panelWidth - gap * (count - 1)) / count;
    final fitted = share >= 132 && share <= maxW
        ? share
        : (available < 132 ? available : 148.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 4, left: 2),
          child: Text(
            outgoing
                ? tt('s_commandant_enleve_1_vie_rend_295479'): tt('s_commandant_recu_enleve_rend_3c60f1'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 0.3,
              fontWeight: FontWeight.w800,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
        ),
        if (hits.isNotEmpty)
          _placeEndTurn(
            turn: endTurn,
            counters: SizedBox(
              height: compact ? 56 : 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: hits.length,
                separatorBuilder: (_, _) => const SizedBox(width: gap),
                itemBuilder: (_, index) {
                  return _CmdChip(
                    hit: hits[index],
                    threshold: threshold,
                    haptic: haptic,
                    defender: defender,
                    controller: controller,
                    width: fitted,
                    dense: compact,
                  );
                },
              ),
            ),
          )
        else if (endTurn != null)
          Align(alignment: Alignment.centerRight, child: endTurn),
      ],
    );
  }
}
class _CmdChip extends StatefulWidget {
  const _CmdChip({
    required this.hit,
    required this.threshold,
    required this.haptic,
    required this.defender,
    required this.controller,
    required this.width,
    this.dense = false,
  });
  final _Incoming hit;
  final int threshold;
  final bool haptic;
  final Player defender;
  final GameController controller;
  final double width;
  final bool dense;
  String get defenderId => defender.id;
  @override
  State<_CmdChip> createState() => _CmdChipState();
}
class _CmdChipState extends State<_CmdChip> {
  String get _label =>
      commanderChipLabel(widget.hit.owner, widget.hit.commander);
  void _hit(int delta) {
    widget.controller.addCommanderDamage(
      defenderId: widget.defenderId,
      commanderId: widget.hit.commander.id,
      delta: delta,
    );
    buzz(widget.haptic);
  }
  Future<void> _openZoom() async {
    final label = _label;
    final color = playerColor(widget.hit.owner.color);
    final threshold = widget.threshold;
    final defenderId = widget.defenderId;
    final commanderId = widget.hit.commander.id;
    final owner = widget.hit.owner;
    final controller = widget.controller;
    await showSeatDialog<void>(
      context,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (dialogContext) {
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final defender = controller.playerById(defenderId);
            final remaining = controller.game.commanderRemaining(
              defender,
              commanderId,
            );
            final lethal = remaining <= 0;
            final warn = !lethal && remaining <= 6;
            final numberColor = lethal
                ? const Color(0xFFFFB4BC)
                : warn
                ? const Color(0xFFFFC46B)
                : Colors.white;
            final progress = (remaining / threshold).clamp(0.0, 1.0);
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: lethal
                          ? const [Color(0xFF4A1824), Color(0xFF2A1018)]
                          : [
                              Color.alphaBlend(
                                color.withValues(alpha: 0.22),
                                const Color(0xFF1A2030),
                              ),
                              const Color(0xFF10141C),
                            ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: lethal ? const Color(0xFFFF6B7A) : color,
                      width: 2.5,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: color,
                              child: Text(
                                playerTag(owner.name),
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton.filledTonal(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.1,
                            ),
                            color: lethal
                                ? Color(0xFFFF6B7A)
                                : warn
                                ? Color(0xFFFFC46B)
                                : color,
                          ),
                        ),
                        SizedBox(height: 14),
                        // − enlève 1 point (vie comprise). + rend le point.
                        _CmdSideButton(
                          key: ValueKey('chip-minus-$defenderId-$commanderId'),
                          icon: Icons.remove_rounded,
                          label: tt('s_enlever_1_a8037c'),
                          tooltip: tt('s_enleve_1_point_de_commandant_et_1_vie_59c157'),
                          foreground: const Color(0xFFFFF0F2),
                          background: const Color(0xFFB03A4A),
                          wide: true,
                          height: 72,
                          onTick: () => _hit(1),
                        ),
                        SizedBox(height: 12),
                        InkWell(
                          key: ValueKey(
                            'chip-open-zoom-$defenderId-$commanderId',
                          ),
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.of(dialogContext).pop();
                            showAmountSheet(
                              this.context,
                              title: label,
                              subtitle: tt('d2_points_restants_sur_threshold_c10c23', {'threshold': threshold}),
                              listenable: controller,
                              current: () => controller.game.commanderRemaining(
                                controller.playerById(defenderId),
                                commanderId,
                              ),
                              lethalAt: 0,
                              onDelta: (delta) => _hit(-delta),
                              onSet: (value) => controller.setCommanderDamage(
                                defenderId: defenderId,
                                commanderId: commanderId,
                                value: (threshold - value).clamp(0, threshold),
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              Text(
                                '$remaining',
                                style: lifeStyle(64, numberColor),
                              ),
                              Text(
                                tt('d_reste_toucher_pour_un_montant_b52605', {'v0': threshold}),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.58),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),
                        _CmdSideButton(
                          key: ValueKey('chip-plus-$defenderId-$commanderId'),
                          icon: Icons.add_rounded,
                          label: tt('s_rendre_1_b84377'),
                          tooltip: tt('s_rend_1_point_de_commandant_et_1_vie_4529ce'),
                          foreground: Color(0xFFE8FFF2),
                          background: Color(0xFF1F8A58),
                          wide: true,
                          height: 72,
                          onTick: () => _hit(-1),
                        ),
                        SizedBox(height: 10),
                        Text(
                          tt('s_maintenez_pour_enchainer_dehors_fermer_ee3fdf'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.48),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    final color = playerColor(widget.hit.owner.color);
    final lethal = widget.hit.remaining <= 0;
    final label = _label;
    final side = widget.width < 170 ? 44.0 : 48.0;
    final edge = (lethal ? dangerCrit : color).withValues(alpha: 0.55);
    return SizedBox(
      width: widget.width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: lethal ? const Color(0xFF3A1822) : panelInk,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: lethal ? dangerCrit : color.withValues(alpha: 0.7),
            width: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.5),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                // − gauche = enlever un point (vie comprise).
                SizedBox(
                  width: side,
                  child: Column(
                    children: [
                      Expanded(
                        child: _sideBtn(
                          key: ValueKey(
                            'chip-minus-${widget.defenderId}-${widget.hit.commander.id}',
                          ),
                          text: '−',
                          fontSize: 22,
                          fill: Color(0xFF6A2A38),
                          textColor: Color(0xFFFFE4E8),
                          border: edge,
                          onTick: () => _hit(1),
                          semantics: tt('s_enlever_un_point_de_commandant_4b7cc1'),
                        ),
                      ),
                      SizedBox(height: 3),
                      Expanded(
                        child: _sideBtn(
                          text: '−5',
                          fontSize: 13,
                          fill: Color(0xFF421824),
                          textColor: Color(0xFFFFE4E8),
                          border: edge,
                          onTick: () => _hit(5),
                          semantics: tt('s_enlever_cinq_points_de_commandant_ce54f4'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 3),
                // Centre bien délimité : bords gauche/droite nets, haut/bas
                // donnés par le conteneur externe.
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.045),
                      border: Border(
                        left: BorderSide(color: edge, width: 1.5),
                        right: BorderSide(color: edge, width: 1.5),
                      ),
                    ),
                    child: InkWell(
                      key: ValueKey(
                        'chip-open-${widget.defenderId}-${widget.hit.commander.id}',
                      ),
                      onTap: _openZoom,
                      onLongPress: () => showLifeLogSheet(
                        context,
                        widget.controller,
                        playerId: widget.defenderId,
                        initialTab: LifeLogTab.commander,
                        commanderId: widget.hit.commander.id,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ListenableBuilder(
                          listenable: widget.controller,
                          builder: (context, _) {
                            final taken =
                                widget.controller
                                    .playerById(widget.defenderId)
                                    .damageTaken[widget.hit.commander.id] ??
                                0;
                            final remaining = (widget.threshold - taken).clamp(
                              0,
                              widget.threshold,
                            );
                            final ko = remaining <= 0;
                            final liveColor = ko
                                ? const Color(0xFFFFB4BC)
                                : remaining <= 6
                                ? const Color(0xFFFFC46B)
                                : Colors.white;
                            final dense = widget.dense;
                            return FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: dense ? 7 : 8,
                                        backgroundColor: color,
                                        child: Text(
                                          playerInitial(widget.hit.owner.name),
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: dense ? 8 : 9,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: dense ? 9 : 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '$remaining',
                                    style: lifeStyle(dense ? 18 : 22, liveColor),
                                  ),
                                  Text(
                                    ko ? 'KO' : '$taken / ${widget.threshold}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: dense ? 9 : 10,
                                      fontWeight: FontWeight.w800,
                                      color: liveColor.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                // + droite = rendre le point.
                SizedBox(
                  width: side,
                  child: Column(
                    children: [
                      Expanded(
                        child: _sideBtn(
                          key: ValueKey(
                            'chip-plus-${widget.defenderId}-${widget.hit.commander.id}',
                          ),
                          text: '+',
                          fontSize: 22,
                          fill: _gainStep,
                          textColor: Color(0xFFE8FFF2),
                          border: edge,
                          onTick: () => _hit(-1),
                          semantics: tt('s_rendre_un_point_de_commandant_cfcb6f'),
                        ),
                      ),
                      SizedBox(height: 3),
                      Expanded(
                        child: _sideBtn(
                          text: '+5',
                          fontSize: 13,
                          fill: _gainJump,
                          textColor: Color(0xFFE8FFF2),
                          border: edge,
                          onTick: () => _hit(-5),
                          semantics: tt('s_rendre_cinq_points_de_commandant_796feb'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bouton latéral encadré (même langage visuel que les gros −/+ de vie) :
  /// fond plein, bord fin, coins arrondis, centré.
  Widget _sideBtn({
    Key? key,
    required String text,
    required double fontSize,
    required Color fill,
    required Color textColor,
    required Color border,
    required VoidCallback onTick,
    required String semantics,
  }) {
    return Semantics(
      button: true,
      label: semantics,
      child: RepeatTap(
        onTick: onTick,
        child: DecoratedBox(
          key: key,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: 1),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: fontSize > 16 ? FontWeight.w500 : FontWeight.w800,
                color: textColor,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }

}
class _CmdSideButton extends StatelessWidget {
  const _CmdSideButton({
    super.key,
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.foreground,
    required this.background,
    required this.onTick,
    this.wide = false,
    this.height,
  });
  static const double _size = 64;
  final IconData icon;
  final String label;
  final String tooltip;
  final Color foreground;
  final Color background;
  final VoidCallback onTick;
  final bool wide;
  final double? height;
  @override
  Widget build(BuildContext context) {
    final h = height ?? _size;
    return SeatNote(
      message: tooltip,
      child: RepeatTap(
        onTick: onTick,
        child: SizedBox(
          width: wide ? double.infinity : _size,
          height: h,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(wide ? 22 : 20),
              boxShadow: [
                BoxShadow(
                  color: background.withValues(alpha: 0.5),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: wide
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 34, color: foreground),
                          const SizedBox(width: 10),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                              color: foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: _size * 0.38, color: foreground),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: foreground.withValues(alpha: 0.95),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
class _OwnLifeRow extends StatelessWidget {
  const _OwnLifeRow({
    required this.controller,
    required this.player,
    required this.haptic,
    required this.startLife,
    required this.fontSize,
  });
  final GameController controller;
  final Player player;
  final bool haptic;
  final int startLife;
  final double fontSize;
  @override
  Widget build(BuildContext context) {
    final tint = playerColor(player.color);
    return Padding(
      padding: EdgeInsets.only(top: 2, bottom: 2),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            _StepKey(
              label: '−',
              semantics: tt('s_enlever_un_point_de_vie_personnel_ead1bf'),
              fill: const Color(0xFF5C2432),
              foreground: const Color(0xFFFFE4E8),
              onStep: () {
                controller.addLife(player.id, -1);
                buzz(haptic);
              },
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.t('my_life'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: tint.withValues(alpha: 0.95),
                        height: 1,
                      ),
                    ),
                    DangerLifeDisplay(
                      life: player.life,
                      startingLife: startLife,
                      compact: true,
                      fontSize: fontSize,
                      tight: true,
                      onTap: () => showAmountSheet(
                        context,
                        title: 'Mes PV',
                        subtitle: tt('my_life_help'),
                        listenable: controller,
                        current: () => controller.playerById(player.id).life,
                        onDelta: (delta) => controller.addLife(player.id, delta),
                        onSet: (value) => controller.setLife(player.id, value),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _StepKey(
              label: '+',
              semantics: tt('s_ajouter_un_point_de_vie_personnel_94ced4'),
              fill: _gainStep,
              foreground: _gainInk,
              onStep: () {
                controller.addLife(player.id, 1);
                buzz(haptic);
              },
            ),
          ],
        ),
      ),
    );
  }
}
/// Partie haute : ma vie, et les commandants adverses déjà reçus.
class _OwnLosses extends StatelessWidget {
  const _OwnLosses({
    required this.controller,
    required this.player,
    required this.color,
    required this.haptic,
    required this.startLife,
    required this.showTips,
    required this.expand,
    this.endTurn,
  });
  final GameController controller;
  final Player player;
  final Color color;
  final bool haptic;
  final int startLife;
  final bool showTips;
  final bool expand;
  final Widget? endTurn;
  @override
  Widget build(BuildContext context) {
    final life = _LifePad(
      controller: controller,
      seatPlayer: player,
      target: player,
      color: color,
      haptic: haptic,
      compact: !expand,
      showFive: true,
      startingLife: startLife,
      showHistory: false,
      showTips: showTips,
    );
    final strip = controller.game.trackCommanderDamage
        ? _BandCmdStrip(
            controller: controller,
            seat: player,
            haptic: haptic,
            dealing: false,
            showTips: showTips,
            endTurn: endTurn,
          )
        : endTurn == null
        ? null
        : Align(alignment: Alignment.centerRight, child: endTurn);
    if (!expand) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 112, child: life),
          // Petit espace entre le gros pad PV et les boutons commandant.
          if (strip != null) const SizedBox(height: 6),
          ?strip,
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final stripWidget = strip;
        final showStrip = stripWidget != null && h >= 96;
        if (h < 72) {
          return FittedBox(
            fit: BoxFit.contain,
            alignment: Alignment.center,
            child: SizedBox(
              width: constraints.maxWidth.clamp(80.0, 420.0),
              height: 140,
              child: Column(
                children: [
                  Expanded(child: life),
                  if (stripWidget != null) const SizedBox(height: 6),
                  ?stripWidget,
                ],
              ),
            ),
          );
        }
        return Column(
          children: [
            Expanded(child: life),
            if (showStrip) ...[
              const SizedBox(height: 6),
              stripWidget,
            ],
          ],
        );
      },
    );
  }
}
class _StepKey extends StatelessWidget {
  const _StepKey({
    required this.label,
    required this.semantics,
    required this.fill,
    required this.foreground,
    required this.onStep,
    this.width = 66,
    this.height = 66,
    this.fontSize = 38,
  });
  final String label;
  final String semantics;
  final Color fill;
  final Color foreground;
  final VoidCallback onStep;
  final double width;
  final double height;
  final double fontSize;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semantics,
      child: RepeatTap(
        onTick: onStep,
        child: SizedBox(
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  height: 1,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
/// Dégâts de commandant déjà subis, avec la couleur du propriétaire.
class _ReceivedCommanders extends StatelessWidget {
  const _ReceivedCommanders({required this.controller, required this.player});
  final GameController controller;
  final Player player;
  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    for (final owner in controller.game.players) {
      if (owner.id == player.id) continue;
      for (final commander in owner.commanders) {
        final taken = player.damageTaken[commander.id] ?? 0;
        if (taken <= 0) continue;
        final color = playerColor(owner.color);
        final name = isGenericCommanderName(commander.name)
            ? 'Cdt'
            : commander.name;
        chips.add(
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 9,
                  backgroundColor: color,
                  child: Text(
                    playerTag(owner.name),
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '$name $taken',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
    if (chips.isEmpty) return SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: 2, bottom: 2),
      child: SizedBox(
        height: 32,
        child: Row(
          children: [
            Text(
              tt('s_recu_354864'),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white.withValues(alpha: 0.55),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: chips.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (_, index) => chips[index],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
/// Compteurs de commandant d’une bande à 3 ou 4.
/// À ton tour : tes commandants frappent les cibles choisies.
/// Toujours : les commandants reçus, avec la couleur de leur propriétaire.
class _BandCmdStrip extends StatelessWidget {
  const _BandCmdStrip({
    required this.controller,
    required this.seat,
    required this.haptic,
    required this.dealing,
    this.showTips = false,
    this.selected = const {},
    this.zone = false,
    this.received = true,
    this.endTurn,
  });
  final GameController controller;
  final Player seat;
  final bool haptic;
  final bool dealing;
  final bool showTips;
  final Set<String> selected;
  final bool zone;
  /// Vrai : commandants adverses reçus. Faux : mes commandants infligés.
  final bool received;
  final Widget? endTurn;
  @override
  Widget build(BuildContext context) {
    final game = controller.game;
    if (!game.trackCommanderDamage) {
      if (endTurn == null) return const SizedBox.shrink();
      return Align(alignment: Alignment.centerRight, child: endTurn!);
    }
    final opponents = [
      for (final player in game.players)
        if (player.id != seat.id) player,
    ];
    final mine = dealing ? seat.commanders : const <Commander>[];
    final incoming = [
      for (final owner in opponents)
        for (final commander in owner.commanders) (owner: owner, commander: commander),
    ];
    if (received && incoming.isEmpty || !received && mine.isEmpty) {
      if (endTurn == null) return const SizedBox.shrink();
      return Align(alignment: Alignment.centerRight, child: endTurn!);
    }
    final targets = zone
        ? [for (final player in opponents) player.id]
        : [
            for (final id in selected)
              if (opponents.any((player) => player.id == id)) id,
          ];
    Player? only;
    if (targets.length == 1) {
      only = controller.playerById(targets.first);
    }
    final counters = SizedBox(
      height: 66,
      child: Row(
        children: [
          if (!received)
            HelpTip(
              enabled: showTips,
              title: tt('s_commandant_inflige_f6b5d2'),
              message:
                  tt('s_tes_commandants_sur_les_profils_choisis_plus_f8afae'),
              child: Text(
                tt('s_inflige_4dc762'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white.withValues(alpha: 0.55),
                ),
              ),
            ),
          if (!received) const SizedBox(width: 6),
          Expanded(
            child: received && incoming.isNotEmpty
                ? _ReceivedPick(
                    controller: controller,
                    haptic: haptic,
                    seat: seat,
                    incoming: incoming,
                  )
                : ListView(
              scrollDirection: Axis.horizontal,
              children: [
                if (received)
                for (final hit in incoming)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _CmdTick(
                      key: ValueKey('cmd-tick-${seat.id}-${hit.commander.id}'),
                      controller: controller,
                      haptic: haptic,
                      owner: hit.owner,
                      commander: hit.commander,
                      defender: seat,
                      label: hit.owner.commanders.length > 1
                          ? commanderChipLabel(hit.owner, hit.commander)
                          : context.t('cmd_abbrev'),
                      onChoose: () => showCommanderPicker(
                            context,
                            controller: controller,
                            seat: seat,
                            incoming: incoming,
                          ),
                      taken: seat.damageTaken[hit.commander.id] ?? 0,
                      remaining: game.commanderRemaining(
                        seat,
                        hit.commander.id,
                      ),
                      onDelta: (delta) {
                        controller.addCommanderDamage(
                          defenderId: seat.id,
                          commanderId: hit.commander.id,
                          delta: delta,
                        );
                        buzz(haptic);
                      },
                    ),
                  ),
                if (!received)
                  for (final commander in mine)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _CmdTick(
                        controller: controller,
                        haptic: haptic,
                        owner: seat,
                        commander: commander,
                        defender: only,
                        taken: only == null
                            ? null
                            : (only.damageTaken[commander.id] ?? 0),
                        remaining: only == null
                            ? null
                            : game.commanderRemaining(only, commander.id),
                        hint: targets.isEmpty
                            ? 'cible'
                            : targets.length == 1
                            ? null
                            : '×${targets.length}',
                        label: isGenericCommanderName(commander.name)
                            ? context.t('cmd_abbrev')
                            : displayCommanderName(commander.name),
                        onDelta: (delta) {
                          if (targets.isEmpty) {
                            controller.flash(
                              tt('s_choisis_qui_subit_le_commandant_5de99c'),
                            );
                            return;
                          }
                          controller.addCommanderDamageMany(
                            defenderIds: targets,
                            commanderId: commander.id,
                            delta: delta,
                          );
                          buzz(haptic);
                        },
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
    // Compteurs pleine largeur ; le bouton de fin de tour passe en dessous
    // pour garder de grosses zones tactiles sur téléphone.
    if (endTurn == null) return counters;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        counters,
        const SizedBox(height: 4),
        Align(alignment: Alignment.centerRight, child: endTurn),
      ],
    );
  }
}
/// Dialogue de choix d'un commandant adverse : libellé + compteur de dégâts.
Future<void> showCommanderPicker(
  BuildContext context, {
  required GameController controller,
  required Player seat,
  required List<({Player owner, Commander commander})> incoming,
}) async {
  final game = controller.game;
  await showSeatDialog<String>(
    context,
    builder: (dialogContext) => AlertDialog(
      title: Text(tt('setup_default_commander')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final hit in incoming)
            ListTile(
              dense: true,
              title: Text(commanderChipLabel(hit.owner, hit.commander)),
              trailing: Text(
                '${seat.damageTaken[hit.commander.id] ?? 0}/${game.commanderThreshold}',
              ),
              onTap: () => Navigator.pop(dialogContext, hit.commander.id),
            ),
        ],
      ),
    ),
  );
}

/// Un commandant adverse à la fois. Le nom ouvre la liste des autres.
class _ReceivedPick extends StatefulWidget {
  const _ReceivedPick({
    required this.controller,
    required this.haptic,
    required this.seat,
    required this.incoming,
  });
  final GameController controller;
  final bool haptic;
  final Player seat;
  final List<({Player owner, Commander commander})> incoming;
  @override
  State<_ReceivedPick> createState() => _ReceivedPickState();
}
class _ReceivedPickState extends State<_ReceivedPick> {
  String? _id;
  ({Player owner, Commander commander})? get _chosen {
    for (final hit in widget.incoming) {
      if (hit.commander.id == _id) return hit;
    }
    return null;
  }
  Future<void> _choose(BuildContext context) async {
    final current = _chosen?.commander.id;
    final seat = widget.seat;
    final game = widget.controller.game;
    final picked = await showSeatDialog<String>(
      context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tt('setup_default_commander')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final hit in widget.incoming)
              ListTile(
                dense: true,
                selected: hit.commander.id == current,
                title: Text(commanderChipLabel(hit.owner, hit.commander)),
                trailing: Text(
                  '${seat.damageTaken[hit.commander.id] ?? 0}/${game.commanderThreshold}',
                ),
                onTap: () => Navigator.pop(dialogContext, hit.commander.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _id = picked);
  }
  @override
  Widget build(BuildContext context) {
    final chosen = _chosen;
    final several = widget.incoming.length > 1;
    final hit = chosen ?? widget.incoming.first;
    final game = widget.controller.game;
    final seat = widget.seat;
    final taken = seat.damageTaken[hit.commander.id] ?? 0;
    final remaining = game.commanderRemaining(seat, hit.commander.id);
    final waiting = several && chosen == null;
    return _CmdTick(
      key: ValueKey('cmd-tick-${seat.id}-${hit.commander.id}'),
      controller: widget.controller,
      haptic: widget.haptic,
      owner: hit.owner,
      commander: hit.commander,
      defender: seat,
      taken: waiting ? null : taken,
      remaining: waiting ? null : remaining,
      expand: true,
      label: context.t('cmd_abbrev'),
      note: waiting
          ? context.t('cmd_pick')
          : several
          ? tt('d_reste_c1a415', {'v0': commanderChipLabel(hit.owner, hit.commander), 'v1': remaining})
          : null,
      onChoose: () => _choose(context),
      onDelta: (delta) {
        if (waiting) {
          _choose(context);
          return;
        }
        widget.controller.addCommanderDamage(
          defenderId: seat.id,
          commanderId: hit.commander.id,
          delta: delta,
        );
        buzz(widget.haptic);
      },
    );
  }
}
class _CmdTick extends StatelessWidget {
  const _CmdTick({
    super.key,
    required this.controller,
    required this.haptic,
    required this.owner,
    required this.commander,
    required this.onDelta,
    this.defender,
    this.taken,
    this.remaining,
    this.hint,
    this.label,
    this.note,
    this.onChoose,
    this.expand = false,
  });
  final GameController controller;
  final bool haptic;
  final Player owner;
  final Commander commander;
  final Player? defender;
  final int? taken;
  final int? remaining;
  final String? hint;
  final String? label;
  final String? note;
  final VoidCallback? onChoose;
  final void Function(int delta) onDelta;
  /// Remplit la largeur du bandeau (4 joueurs téléphone).
  final bool expand;
  void _openMemory(BuildContext context) {
    final who = defender;
    if (!controller.rememberCommanderLog || who == null) return;
    showLifeLogSheet(
      context,
      controller,
      playerId: who.id,
      initialTab: LifeLogTab.commander,
      commanderId: commander.id,
    );
  }
  @override
  Widget build(BuildContext context) {
    final color = playerColor(owner.color);
    final name = label ??
        (isGenericCommanderName(commander.name)
            ? displayPlayerName(owner.name)
            : displayCommanderName(commander.name));
    final number = hint ?? (taken == null ? '—' : '$taken');
    final detail = hint != null || remaining == null
        ? null
        : tt('d_reste_55a1e8', {'v0': remaining});
    final warn = remaining != null && remaining! <= 6 && hint == null;
    final lethal = remaining != null && remaining! <= 0 && hint == null;
    final line = note ?? (detail == null ? number : '$number · $detail');
    final labelBlock = LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth.isFinite ? box.maxWidth : 120.0;
        final showMarks = room >= 52;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  if (showMarks) ...[
                    CircleAvatar(
                      radius: 7,
                      backgroundColor: color,
                      child: Text(
                        playerTag(owner.name),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 3),
                  ],
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (onChoose != null && showMarks)
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: Colors.white70,
                    ),
                ],
              ),
              Text(
                line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: lifeStyle(
                  13,
                  lethal
                      ? const Color(0xFFFFB4BC)
                      : warn
                      ? const Color(0xFFFFC46B)
                      : Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
    final middle = GestureDetector(
      onTap: onChoose ?? () => _openMemory(context),
      onLongPress: () => _openMemory(context),
      child: expand
          ? labelBlock
          : ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
              child: labelBlock,
            ),
    );
    Widget row(double usedStep, {bool showJumps = true}) {
      double w(double fallback) => expand ? usedStep : fallback;
      return DecoratedBox(
        decoration: BoxDecoration(
          color: lethal ? const Color(0xFF3A1822) : panelInk,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: lethal ? dangerCrit : color, width: 1.4),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: expand ? double.infinity : null,
            height: 44,
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              children: [
                RepeatTap(
                  onTick: () => onDelta(1),
                  child: SizedBox(
                    key: defender == null
                        ? null
                        : ValueKey('chip-minus-${defender!.id}-${commander.id}'),
                    width: w(36),
                    height: 44,
                    child: const ColoredBox(
                      color: Color(0xFF6A2A38),
                      child: Center(
                        child: Text(
                          '−',
                          style: TextStyle(
                            fontSize: 22,
                            height: 1,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFFFE4E8),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (showJumps)
                  RepeatTap(
                    onTick: () => onDelta(5),
                    child: SizedBox(
                      width: w(34),
                      height: 44,
                      child: ColoredBox(
                        color: Color(0xFF421824),
                        child: Center(
                          child: Text(
                            '−5',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFFE4E8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                expand ? Expanded(child: middle) : middle,
                if (showJumps)
                  RepeatTap(
                    onTick: () => onDelta(-5),
                    child: SizedBox(
                      width: w(34),
                      height: 44,
                      child: ColoredBox(
                        color: _gainJump,
                        child: Center(
                          child: Text(
                            '+5',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFE8FFF2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                RepeatTap(
                  onTick: () => onDelta(-1),
                  child: SizedBox(
                    width: w(36),
                    height: 44,
                    child: ColoredBox(
                      color: _gainStep,
                      child: Center(
                        child: Text(
                          '+',
                          style: TextStyle(
                            fontSize: 22,
                            height: 1,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFE8FFF2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (!expand) return row(0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        // Si l'espace est très restreint (< 130px), masquer les boutons ±5
        // pour éviter tout overflow et garder − / libellé / + confortables.
        final showJumps = maxW >= 130;
        final buttonsCount = showJumps ? 4 : 2;
        final step = ((maxW - 44) / buttonsCount).clamp(20.0, 44.0).toDouble();
        return row(step, showJumps: showJumps);
      },
    );
  }
}class _BandSeat extends StatelessWidget {
  const _BandSeat({
    required this.controller,
    required this.player,
    required this.color,
    required this.active,
    required this.haptic,
    required this.startLife,
    required this.showTips,
    this.endTurn,
    this.minimal = false,
  });
  final GameController controller;
  final Player player;
  final Color color;
  final bool active;
  final bool haptic;
  final int startLife;
  final bool showTips;
  final Widget? endTurn;
  final bool minimal;
  Widget _body({required bool showStrip, required ScorePane pane}) {
    final own = pane != ScorePane.foes;
    final foes = pane != ScorePane.own;
    return Padding(
      padding: EdgeInsets.fromLTRB(6, 2, 6, 2),
      child: Stack(
        children: [
          Column(
        children: [
          if (!minimal)
            _SeatOptions(
              controller: controller,
              player: player,
              color: color,
              haptic: haptic,
              showTips: showTips,
              full: pane != ScorePane.foes,
            ),
          SizedBox(
            height: minimal ? 36 : 48,
            child: _BandHeader(
              controller: controller,
              player: player,
              color: color,
              active: active,
              haptic: haptic,
              startLife: startLife,
              showTips: showTips,
              ownLife: !own,
              minimal: minimal,
            ),
          ),
          if (own && foes)
            _OwnLosses(
              controller: controller,
              player: player,
              color: color,
              haptic: haptic,
              startLife: startLife,
              showTips: showTips,
              expand: false,
            ),
          if (own && !foes)
            Expanded(
              child: _OwnLosses(
                controller: controller,
                player: player,
                color: color,
                haptic: haptic,
                startLife: startLife,
                showTips: showTips,
                expand: true,
                endTurn: endTurn,
              ),
            ),
          if (foes)
            Expanded(
              child: _TurnConsole(
                controller: controller,
                seat: player,
                color: color,
                haptic: haptic,
                showStrip: showStrip,
                showTips: showTips,
                endTurn: endTurn,
              ),
            ),
        ],
          ),
          // Mode minimal : mini-bouton Abandonner en overlay, sans prendre
          // de hauteur sur le contenu (PV + commandants restent visibles).
          if (minimal)
            Positioned(
              top: 2,
              right: 2,
              child: _MiniAbandon(
                controller: controller,
                player: player,
                haptic: haptic,
              ),
            ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final showStrip = controller.game.trackCommanderDamage;
        final pane = SeatPanes.paneOf(context, player.id);
        Widget body() => _body(showStrip: showStrip, pane: pane);
        // Bandeau très bas (empilé 5–8 en paysage) : on dessine à taille
        // lisible puis on réduit, sans overflow Flutter.
        if (height.isFinite && height > 0 && height < 100) {
          return FittedBox(
            fit: BoxFit.contain,
            alignment: Alignment.center,
            child: SizedBox(
              width: width.isFinite && width > 200 ? width : 320,
              height: 160,
              child: body(),
            ),
          );
        }
        // Mes pertes : le pad et les commandants remplissent le rectangle.
        // Sur téléphone en 4 quarts, un FittedBox centrifié laissait un
        // bloc rikiki au milieu de chaque espace.
        if (pane == ScorePane.own) {
          return body();
        }
        final options = minimal
            ? 0.0
            : seatOptionsExtent(
                controller.game,
                player,
                full: pane != ScorePane.foes,
                names: OptionCaption.of(context),
              );
        // Anciens modes (Les deux / Adversaires) : zoom si trop étroit.
        // Siège large (paysage) : on remplit la largeur, même si la hauteur
        // est juste — le console s’adapte.
        const designW = 300.0;
        final designH = (pane == ScorePane.both ? 380.0 : 210.0) + options;
        final tight = !width.isFinite ||
            !height.isFinite ||
            (width < designW && height < designH);
        if (!tight) return body();
        final boxW = width.isFinite && width > designW ? width : designW;
        final boxH = height.isFinite && height > designH ? height : designH;
        return FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.center,
          child: SizedBox(
            width: boxW,
            height: boxH,
            child: body(),
          ),
        );
      },
    );
  }
}
/// Bouton Abandonner compact pour le mode minimal (6–8 joueurs, 1 téléphone).
class _MiniAbandon extends StatelessWidget {
  const _MiniAbandon({
    required this.controller,
    required this.player,
    required this.haptic,
  });
  final GameController controller;
  final Player player;
  final bool haptic;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tt('s_abandonner_cb5a9c'),
      selected: player.conceded,
      child: InkWell(
        onTap: () =>
            _SeatOptions.confirmAbandon(context, controller, player, haptic),
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: EdgeInsets.all(4),
          child: OptionMark(
            kind: OptionMarkKind.abandon,
            lit: player.conceded,
            danger: true,
            size: 22,
          ),
        ),
      ),
    );
  }
}
class _BandHeader extends StatelessWidget {
  const _BandHeader({
    required this.controller,
    required this.player,
    required this.color,
    required this.active,
    required this.haptic,
    required this.startLife,
    required this.showTips,
    this.ownLife = true,
    this.minimal = false,
  });
  final GameController controller;
  final Player player;
  final Color color;
  final bool active;
  final bool haptic;
  final int startLife;
  final bool showTips;
  final bool ownLife;
  final bool minimal;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final button = width < 210
            ? 28.0
            : width < 280
            ? 36.0
            : 44.0;
        // Cercle 5–8 / mode compact : pas la place pour Cdt + cast + roue.
        final compact = minimal || width < 280;
        return Row(
          children: [
            CircleAvatar(
              radius: compact ? 10 : 12,
              backgroundColor: active ? color : color.withValues(alpha: 0.45),
              child: Text(
                playerTag(player.name),
                style: TextStyle(
                  color: Colors.black,
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            SizedBox(width: 4),
            Expanded(
              flex: 3,
              child: InkWell(
                onTap: () => showPlayerSheet(
                  context,
                  controller,
                  player.id,
                  tips: showTips,
                ),
                child: Text(
                  seatTitle(controller.game, player),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: compact ? 12 : 14,
                    color: active
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ),
            if (ownLife && compact)
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(left: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.t('my_life'),
                          style: TextStyle(
                            fontSize: 8,
                            height: 1,
                            fontWeight: FontWeight.w800,
                            color: color.withValues(alpha: 0.9),
                          ),
                        ),
                        DangerLifeDisplay(
                          life: player.life,
                          startingLife: startLife,
                          compact: true,
                          tight: true,
                          fontSize: 22,
                          lifeKey:
                              ValueKey('life-pad-${player.id}-${player.id}'),
                          onTap: () => showAmountSheet(
                            context,
                            title: 'Mes PV',
                            subtitle: tt('my_life_help'),
                            listenable: controller,
                            current: () =>
                                controller.playerById(player.id).life,
                            onDelta: (delta) =>
                                controller.addLife(player.id, delta),
                            onSet: (value) =>
                                controller.setLife(player.id, value),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (!compact && ownLife) ...[
              Flexible(
                flex: 2,
                child: HelpTip(
                  enabled: showTips,
                  title: 'Mes PV',
                  message:
                      tt('s_ta_vie_rien_que_la_tienne_enleve_un_point_en_923df7'),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.t('my_life'),
                          style: TextStyle(
                            fontSize: 9,
                            height: 1,
                            fontWeight: FontWeight.w800,
                            color: color.withValues(alpha: 0.9),
                          ),
                        ),
                        DangerLifeDisplay(
                          life: player.life,
                          startingLife: startLife,
                          compact: true,
                          tight: true,
                          fontSize: 32,
                          lifeKey:
                              ValueKey('life-pad-${player.id}-${player.id}'),
                          onTap: () => showAmountSheet(
                            context,
                            title: 'Mes PV',
                            subtitle: tt('my_life_help'),
                            listenable: controller,
                            current: () =>
                                controller.playerById(player.id).life,
                            onDelta: (delta) =>
                                controller.addLife(player.id, delta),
                            onSet: (value) =>
                                controller.setLife(player.id, value),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _StepKey(
                label: '−',
                semantics: tt('s_enlever_un_point_de_vie_personnel_ead1bf'),
                fill: Color(0xFF5C2432),
                foreground: Color(0xFFFFE4E8),
                width: button,
                height: button,
                onStep: () {
                  controller.addLife(player.id, -1);
                  buzz(haptic);
                },
              ),
              _StepKey(
                label: '+',
                semantics: tt('s_ajouter_un_point_de_vie_personnel_94ced4'),
                fill: _gainStep,
                foreground: _gainInk,
                width: button,
                height: button,
                onStep: () {
                  controller.addLife(player.id, 1);
                  buzz(haptic);
                },
              ),
            ],
            if (!compact) ...[
              MyCommanderButton(
                controller: controller,
                player: player,
                showTips: showTips,
                size: button,
              ),
              _CastButton(
                controller: controller,
                player: player,
                showTips: showTips,
                size: button,
              ),
              HelpTip(
                enabled: showTips,
                longPress: false,
                title: tipGear.title,
                message: tipGear.message,
                child: SeatNote(
                  message: showTips ? '' : tt('options_tooltip'),
                  child: RepeatTap(
                    repeat: false,
                    onTick: () => showCountersSheet(
                      context,
                      controller,
                      player.id,
                      tips: showTips,
                    ),
                    child: SizedBox(
                      width: button,
                      height: button,
                      child: Icon(Icons.settings, size: 22),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
class _TurnConsole extends StatefulWidget {
  const _TurnConsole({
    required this.controller,
    required this.seat,
    required this.color,
    required this.haptic,
    required this.showStrip,
    required this.showTips,
    this.endTurn,
  });
  final GameController controller;
  final Player seat;
  final Color color;
  final bool haptic;
  final bool showStrip;
  final bool showTips;
  final Widget? endTurn;
  @override
  State<_TurnConsole> createState() => _TurnConsoleState();
}
class _TurnConsoleState extends State<_TurnConsole> {
  final Set<String> _selected = {};
  bool _zone = false;
  void _togglePlayer(String id) {
    setState(() {
      _zone = false;
      if (!_selected.add(id)) _selected.remove(id);
    });
  }
  void _allOpponents(List<Player> opponents) {
    setState(() {
      _zone = false;
      _selected
        ..clear()
        ..addAll(opponents.map((player) => player.id));
    });
  }
  void _toggleZone() {
    setState(() {
      _zone = !_zone;
      if (_zone) _selected.clear();
    });
  }
  void _apply(int delta) {
    final game = widget.controller.game;
    final opponents = [
      for (final player in game.players)
        if (player.id != widget.seat.id) player,
    ];
    final selected = _selected
        .where((id) => opponents.any((player) => player.id == id))
        .toList();
    final targets = _zone
        ? [for (final player in game.players) player.id]
        : selected;
    if (targets.isEmpty) {
      widget.controller.flash(tt('s_choisis_une_cible_21071f'));
      return;
    }
    widget.controller.addLifeMany(
      targets,
      delta,
      dealtBy: widget.seat.id,
    );
    buzz(widget.haptic);
  }
  @override
  Widget build(BuildContext context) {
    final game = widget.controller.game;
    final opponents = [
      for (final player in game.players)
        if (player.id != widget.seat.id) player,
    ];
    final selected = _selected
        .where((id) => opponents.any((player) => player.id == id))
        .toSet();
    final allOn =
        !_zone &&
        opponents.isNotEmpty &&
        selected.length == opponents.length;
    final chosen = _zone
        ? game.players
        : [for (final player in opponents) if (selected.contains(player.id)) player];
    final lifeSemantics = tt('s_enlever_un_point_au_profil_choisi_aade48');
    final lifeJumpSemantics = tt('s_enlever_cinq_points_au_profil_choisi_5204a2');
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        // Priorité aux Cdt (− / +) : les cibles passent après si la place manque.
        final showTargets = h >= 150;
        final showCmd = widget.showStrip && h >= 52;
        return Column(
          children: [
            if (showTargets)
              SizedBox(
                height: 44,
                child: Row(
                  children: [
                    Expanded(
                      child: HelpTip(
                        enabled: widget.showTips,
                  longPress: false,
                  title: 'Adversaires',
                  message:
                      tt('s_choisis_un_ou_plusieurs_joueurs_le_compteur_fdb238'),
                  child: NotificationListener<ScrollStartNotification>(
                  onNotification: (notice) {
                    if (notice.dragDetails != null) TableAudio.playSlide();
                    return false;
                  },
                  child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _ModePill(
                      label: tt('s_tous_adv_a08762'),
                      selected: allOn,
                      onTap: () => _allOpponents(opponents),
                    ),
                    SizedBox(width: 6),
                    _ModePill(
                      label: tt('s_tous_3dd16e'),
                      selected: _zone,
                      onTap: _toggleZone,
                    ),
                    const SizedBox(width: 6),
                    for (final player in opponents)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _TargetPill(
                          label: displayPlayerName(player.name),
                          initial: playerTag(player.name),
                          color: playerColor(player.color),
                          selected: _zone || selected.contains(player.id),
                          onTap: () => _togglePlayer(player.id),
                        ),
                      ),
                  ],
                  ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final stack =
                  box.maxWidth < 340 || box.maxHeight < 120;
              return Row(
            children: [
              HelpTip(
                enabled: widget.showTips,
                longPress: false,
                title: tt('s_points_du_profil_choisi_529350'),
                message:
                    tt('s_retire_1_5_retire_5_sur_le_compteur_de_chaqu_cba828'),
                child: _JumpPair(
                  stepLabel: '−',
                  jumpLabel: '−5',
                  stepSemantics: lifeSemantics,
                  jumpSemantics: lifeJumpSemantics,
                  fill: const Color(0xFF5C2432),
                  jumpFill: const Color(0xFF421824),
                  foreground: const Color(0xFFFFE4E8),
                  onStep: () => _apply(-1),
                  onJump: () => _apply(-5),
                  stack: stack,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (chosen.isEmpty)
                      Padding(
                        padding: EdgeInsets.fromLTRB(10, 6, 10, 0),
                        child: Text(
                          tt('s_choisis_un_joueur_61289e'),
                          maxLines: 2,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    Expanded(
                      child: chosen.isEmpty
                          ? const SizedBox.shrink()
                          : _ChosenLife(
                              controller: widget.controller,
                              seatId: widget.seat.id,
                              chosen: chosen,
                            ),
                    ),
                  ],
                ),
              ),
              HelpTip(
                enabled: widget.showTips,
                longPress: false,
                title: tt('s_points_du_profil_choisi_529350'),
                message:
                    tt('s_rend_1_5_rend_5_sur_le_compteur_de_chaque_jo_986774'),
                child: _JumpPair(
                  stepLabel: '+',
                  jumpLabel: '+5',
                  stepSemantics: tt('s_ajouter_un_point_au_profil_choisi_80491b'),
                  jumpSemantics: tt('s_ajouter_cinq_points_au_profil_choisi_b72924'),
                  fill: _gainStep,
                  jumpFill: _gainJump,
                  foreground: _gainInk,
                  onStep: () => _apply(1),
                  onJump: () => _apply(5),
                  stack: stack,
                ),
              ),
            ],
              );
            },
          ),
        ),
        if (showCmd) ...[
          // Même espace qu’à deux joueurs entre le pad et les boutons commandant.
          const SizedBox(height: 6),
          _BandCmdStrip(
            controller: widget.controller,
            seat: widget.seat,
            haptic: widget.haptic,
            dealing: true,
            received: false,
            selected: selected,
            zone: _zone,
            showTips: widget.showTips,
            endTurn: widget.endTurn,
          ),
        ]
        else if (widget.endTurn != null)
          Align(
            alignment: Alignment.centerRight,
            child: widget.endTurn,
          ),
        ],
        );
      },
    );
  }
}
class _ChosenLife extends StatelessWidget {
  const _ChosenLife({
    required this.controller,
    required this.seatId,
    required this.chosen,
  });
  final GameController controller;
  final String seatId;
  final List<Player> chosen;
  @override
  Widget build(BuildContext context) {
    if (chosen.isEmpty) return const SizedBox.shrink();
    if (chosen.length > 1) {
      return ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final player in chosen)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: _OneLife(
                controller: controller,
                seatId: seatId,
                player: player,
                fontSize: 28,
              ),
            ),
        ],
      );
    }
    return _OneLife(
      controller: controller,
      seatId: seatId,
      player: chosen.first,
      fontSize: 42,
    );
  }
}
class _OneLife extends StatelessWidget {
  const _OneLife({
    required this.controller,
    required this.seatId,
    required this.player,
    required this.fontSize,
  });
  final GameController controller;
  final String seatId;
  final Player player;
  final double fontSize;
  @override
  Widget build(BuildContext context) {
    final color = playerColor(player.color);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 8,
                backgroundColor: color,
                child: Text(
                  playerTag(player.name),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                displayPlayerName(player.name),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          DangerLifeDisplay(
            life: player.life,
            startingLife: player.startingLifeFor(controller.game),
            compact: true,
            tight: true,
            fontSize: fontSize,
            lifeKey: ValueKey('life-pad-$seatId-${player.id}'),
            onTap: () => showAmountSheet(
              context,
              title: displayPlayerName(player.name),
              subtitle: player.id == seatId
                  ? tt('s_tes_points_enleve_rend_92e774'): tt('s_points_de_ce_joueur_enleve_rend_ae1c25'),
              listenable: controller,
              current: () => controller.playerById(player.id).life,
              onDelta: (delta) => controller.addLife(player.id, delta),
              onSet: (value) => controller.setLife(player.id, value),
            ),
          ),
        ],
      ),
    );
  }
}
/// À droite des compteurs. En dessous, à droite, quand la rangée est trop étroite.
Widget _placeEndTurn({required Widget counters, Widget? turn}) {
  final button = turn;
  if (button == null) return counters;
  return LayoutBuilder(
    builder: (context, box) {
      final beside = !box.maxWidth.isFinite || box.maxWidth >= 200;
      if (!beside) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            counters,
            const SizedBox(height: 4),
            Align(alignment: Alignment.centerRight, child: button),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: counters),
          const SizedBox(width: 8),
          button,
        ],
      );
    },
  );
}
class _EndTurnButton extends StatelessWidget {
  const _EndTurnButton({
    required this.seatId,
    required this.onPressed,
  });
  final String seatId;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: ValueKey('fin-de-tour-$seatId'),
      style: FilledButton.styleFrom(
        backgroundColor: Color(0xFFFFC14D),
        foregroundColor: Color(0xFF1C1406),
        minimumSize: Size(108, 36),
        maximumSize: Size(168, 40),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
      ),
      onPressed: onPressed,
      child: Text(
        tt('end_turn'),
        maxLines: 1,
        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
      ),
    );
  }
}
class _TargetPill extends StatelessWidget {
  const _TargetPill({
    required this.label,
    required this.initial,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String initial;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return RepeatTap(
      repeat: false,
      onTick: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? color : Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color, width: selected ? 0 : 1.4),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: selected ? Colors.black.withValues(alpha: 0.25) : color,
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.black,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 84),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      color: selected ? Colors.black : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return RepeatTap(
      repeat: false,
      onTick: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 44),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.85)
                : Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? accent : Colors.white.withValues(alpha: 0.2),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class _JumpPair extends StatelessWidget {
  const _JumpPair({
    required this.stepLabel,
    required this.jumpLabel,
    required this.stepSemantics,
    required this.jumpSemantics,
    required this.fill,
    required this.jumpFill,
    required this.foreground,
    required this.onStep,
    required this.onJump,
    this.stack = false,
  });
  final String stepLabel;
  final String jumpLabel;
  final String stepSemantics;
  final String jumpSemantics;
  final Color fill;
  final Color jumpFill;
  final Color foreground;
  final VoidCallback onStep;
  final VoidCallback onJump;
  final bool stack;
  @override
  Widget build(BuildContext context) {
    final step = _StepKey(
      label: stepLabel,
      semantics: stepSemantics,
      fill: fill,
      foreground: foreground,
      width: stack ? 46 : 44,
      height: double.infinity,
      fontSize: stack ? 26 : 32,
      onStep: onStep,
    );
    final jump = _StepKey(
      label: jumpLabel,
      semantics: jumpSemantics,
      fill: jumpFill,
      foreground: foreground,
      width: stack ? 46 : 40,
      height: stack ? 32 : double.infinity,
      fontSize: 15,
      onStep: onJump,
    );
    if (stack) {
      return SizedBox(
        width: 46,
        child: Column(
          children: [
            Expanded(child: step),
            const SizedBox(height: 4),
            jump,
          ],
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        step,
        const SizedBox(width: 4),
        jump,
      ],
    );
  }
}
String _recentLoss(GameController controller, String playerId) {
  for (final event in controller.lifeLog) {
    if (event.retracted || event.playerId != playerId || event.delta >= 0) {
      continue;
    }
    return '${-event.delta}';
  }
  return '';
}
class _DefeatOverlay extends StatefulWidget {
  const _DefeatOverlay({
    required this.playerId,
    required this.playerName,
    this.inks = const [],
    this.seatColor = 0,
    required this.life,
    required this.cause,
    required this.winner,
    required this.loss,
    required this.title,
    required this.reason,
    required this.onRevive,
    this.onRevenge,
  });
  final String playerId;
  final String playerName;
  final List<String> inks;
  final int seatColor;
  final int life;
  final FinaleCause cause;
  final String winner;
  final String loss;
  final String title;
  final String reason;
  final VoidCallback onRevive;
  final Future<void> Function()? onRevenge;
  @override
  State<_DefeatOverlay> createState() => _DefeatOverlayState();
}
class _DefeatOverlayState extends State<_DefeatOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;
  var _style = FinaleStyle.mythic;
  var _bound = false;
  var _closing = false;
  var _sounded = false;
  var _askRevenge = true;
  String? get _fallClip => pickClip(
    castPool(
      style: _style,
      role: VfxRole.fall,
      inks: widget.inks,
      seatColor: widget.seatColor,
      salt: widget.playerName.codeUnits.fold<int>(0, (sum, unit) => sum + unit),
    ),
    null,
    widget.playerName.codeUnits.fold<int>(0, (sum, unit) => sum + unit),
  );
  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 640),
    );
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = FinaleScope.styleOf(context);
    if (_bound && next == _style) return;
    _style = next;
    _bound = true;
    if (!_sounded && next != FinaleStyle.still) {
      _sounded = true;
      TableAudio.play('fall');
    }
    _enter.duration = switch (next) {
      FinaleStyle.still => Duration.zero,
      FinaleStyle.lean => const Duration(milliseconds: 160),
      FinaleStyle.lotus => const Duration(milliseconds: 480),
      FinaleStyle.carbon => const Duration(milliseconds: 520),
      FinaleStyle.arena => const Duration(milliseconds: 380),
      FinaleStyle.seal => const Duration(milliseconds: 700),
      FinaleStyle.mythic ||
      FinaleStyle.blanc ||
      FinaleStyle.noir ||
      FinaleStyle.bleu ||
      FinaleStyle.vert ||
      FinaleStyle.rouge ||
      FinaleStyle.teinte => const Duration(milliseconds: 640),
    };
    if (next == FinaleStyle.still) {
      _enter.value = 1;
    } else if (!_enter.isCompleted) {
      _enter.forward();
    }
  }
  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }
  void _revive() {
    if (_closing) return;
    if (_style != FinaleStyle.lotus) {
      widget.onRevive();
      return;
    }
    setState(() => _closing = true);
    _enter.reverse().whenComplete(() {
      if (mounted) widget.onRevive();
    });
  }
  @override
  Widget build(BuildContext context) {
    final salt = FinaleScope.epitaphFor(
      context,
      cause: widget.cause,
      playerId: widget.playerId,
      name: widget.playerName,
      winner: widget.winner,
      loss: widget.loss,
      reason: widget.reason,
    );
    final headline = salt ?? widget.title;
    final detail = salt == null ? widget.reason : '${widget.title} · ${widget.reason}';
    final verse = salt == null
        ? defeatVerse(widget.cause, widget.playerId)
        : null;
    return AnimatedBuilder(
      animation: _enter,
      builder: (context, child) {
        final raw = _style == FinaleStyle.still ? 1.0 : _enter.value;
        final veil = _style == FinaleStyle.lotus
            ? Curves.easeInOutCubic.transform(raw)
            : _style == FinaleStyle.lean
            ? Curves.easeOut.transform(raw)
            : Curves.easeOutCubic.transform((raw / 0.42).clamp(0.0, 1.0));
        final flash = _style == FinaleStyle.mythic && raw < 0.34
            ? 1 - raw / 0.34
            : 0.0;
        final travel = (raw / 0.48).clamp(0.0, 1.0);
        final slash = _style == FinaleStyle.mythic &&
                widget.cause == FinaleCause.life
            ? (0.42 + 0.58 * travel).clamp(0.0, 1.0)
            : travel;
        final stamp = _style == FinaleStyle.mythic
            ? Curves.easeOutBack.transform(raw.clamp(0.0, 1.0))
            : Curves.easeOut.transform(raw.clamp(0.0, 1.0));
        final textIn = switch (_style) {
          FinaleStyle.lotus => Curves.easeOut.transform(
            ((raw - 0.42) / 0.58).clamp(0.0, 1.0),
          ),
          FinaleStyle.carbon => Curves.easeOut.transform(
            ((raw - 0.18) / 0.82).clamp(0.0, 1.0),
          ),
          FinaleStyle.mythic => stamp.clamp(0.0, 1.0),
          FinaleStyle.still => 1.0,
          _ => raw.clamp(0.0, 1.0),
        };
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: _style == FinaleStyle.mythic
                  ? CustomPaint(
                      painter: DefeatVeilPainter(
                        veil: veil,
                        flash: widget.cause == FinaleCause.life ? flash : 0,
                        slash: slash,
                        cause: widget.cause,
                      ),
                      child: const SizedBox.expand(),
                    )
                  : _style == FinaleStyle.carbon
                  ? CustomPaint(
                      painter: ChiselPainter(progress: raw, plain: true),
                      child: const SizedBox.expand(),
                    )
                  : _style == FinaleStyle.lotus
                  ? CustomPaint(
                      painter: EpitaphVeilPainter(progress: raw),
                      child: const SizedBox.expand(),
                    )
                  : _style == FinaleStyle.seal
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(
                          color: Colors.black.withValues(alpha: 0.62 * raw),
                        ),
                        CustomPaint(painter: SealPainter(progress: raw)),
                      ],
                    )
                  : _style == FinaleStyle.arena
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(
                          color: Colors.black.withValues(alpha: 0.5 * raw),
                        ),
                        CustomPaint(painter: ArenaStrikePainter(progress: raw)),
                      ],
                    )
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFF12141A).withValues(
                          alpha: (_style == FinaleStyle.still ? 0.78 : 0.84) * veil,
                        ),
                      ),
                      child: const SizedBox.expand(),
                    ),
            ),
            if (_fallClip case final fall?)
              IgnorePointer(
                child: VfxFilm(clipId: fall, scale: 1.08),
              ),
            if (!kLiteMode)
              IgnorePointer(
                child: SwordFall(
                  animate: _style != FinaleStyle.still,
                ),
              ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: LayoutBuilder(
                  builder: (context, box) {
                    if (!box.hasBoundedWidth ||
                        !box.hasBoundedHeight ||
                        box.maxWidth < 8 ||
                        box.maxHeight < 8) {
                      return const SizedBox.shrink();
                    }
                    final numberH = (box.maxHeight * 0.32).clamp(28.0, 64.0);
                    final ruleW = box.maxWidth * 0.36 > 88
                        ? 88.0
                        : box.maxWidth * 0.36;
                    final band =
                        box.maxWidth < 240 || box.maxHeight < 320;
                    final ask = widget.onRevenge != null && _askRevenge;
                    return Column(
                      children: [
                        Expanded(
                          child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: box.maxWidth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_style == FinaleStyle.carbon &&
                                widget.cause != FinaleCause.leave)
                              SizedBox(
                                height: numberH,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: CutNumberPainter(
                                    life: widget.life,
                                    cause: widget.cause,
                                    open: raw,
                                  ),
                                ),
                              ),
                            Opacity(
                              opacity: textIn,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Transform.scale(
                                    scale: _style == FinaleStyle.mythic
                                        ? 1 + (1 - stamp) * 0.16
                                        : _style == FinaleStyle.arena
                                        ? 1 + (1 - raw).clamp(0.0, 1.0) * 0.08
                                        : 1,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        headline,
                                        textAlign: TextAlign.center,
                                        softWrap: false,
                                        style: defeatHeadlineStyle(_style),
                                      ),
                                    ),
                                  ),
                                  if (_style == FinaleStyle.carbon &&
                                      widget.cause == FinaleCause.leave)
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      height: 1,
                                      width: ruleW,
                                      color: chiselEdge,
                                    ),
                                  if (verse != null) ...[
                                    const SizedBox(height: 6),
                                    CitedLineView(
                                      verse: verse,
                                      color: defeatDetailStyle(_style).color!,
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Text(
                                    detail,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: defeatDetailStyle(_style),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            child!,
                          ],
                        ),
                      ),
                          ),
                        ),
                        if (ask)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: _RevengeAsk(
                              banner: band,
                              onYes: widget.onRevenge!,
                              onNo: () => setState(() => _askRevenge = false),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.tonal(
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            minimumSize: Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: _revive,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(context.t('return_to_table')),
          ),
        ),
      ),
    );
  }
}
class _RevengeAsk extends StatelessWidget {
  const _RevengeAsk({
    required this.banner,
    required this.onYes,
    required this.onNo,
  });
  final bool banner;
  final Future<void> Function() onYes;
  final VoidCallback onNo;
  @override
  Widget build(BuildContext context) {
    final question = Text(
      tt('rematch_ask'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Color(0xFFFFF6EA),
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );
    final yes = TextButton(
      style: TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        minimumSize: Size(40, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: Color(0xFFE7C98A),
      ),
      onPressed: () {
        onYes();
      },
      child: Text(context.t('common_yes')),
    );
    final no = TextButton(
      style: TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        minimumSize: Size(40, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: onNo,
      child: Text(context.t('common_no')),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xF21A1408),
        borderRadius: BorderRadius.circular(banner ? 8 : 16),
        border: Border.all(color: const Color(0x66E4B15C)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          banner ? 8 : 12,
          banner ? 0 : 8,
          4,
          banner ? 0 : 4,
        ),
        child: banner
            ? Row(
                children: [
                  Expanded(child: question),
                  yes,
                  no,
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  question,
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [yes, no],
                  ),
                ],
              ),
      ),
    );
  }
}
