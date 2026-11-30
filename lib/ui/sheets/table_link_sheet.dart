import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mtg_table/domain/game_controller.dart';
import 'package:mtg_table/domain/models.dart';
import 'package:mtg_table/domain/table_panels.dart';
import 'package:mtg_table/net/table_link.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/ui/widgets/option_glyphs.dart';
import 'package:mtg_table/ui/widgets/player_panel.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mtg_table/l10n/tt.dart';

Future<void> showTableLinkSheet(
  BuildContext context, {
  required TableLinkController link,
  required GameController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: _TableLinkSheet(link: link, controller: controller),
      );
    },
  );
}

class _TableLinkSheet extends StatelessWidget {
  const _TableLinkSheet({required this.link, required this.controller});

  final TableLinkController link;
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([link, controller]),
      builder: (context, _) {
        final game = controller.game;
        final mine = link.mySeat;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              tt('s_lifestack_entre_telephones_e19c13'),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              tt('s_un_seul_ecran_suffit_pour_brancher_plusieurs_a4d2d8'),
            ),
            const SizedBox(height: 6),
            Text(
              tt('s_a_2_3_ou_4_joueurs_aussi_deux_ou_trois_telep_babfc9'),
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text(
              tt('s_affichage_de_cet_ecran_aa5f6e'),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 4),
            Text(
              tt('s_mon_telephone_cet_ecran_est_un_siege_relie_a_d0e18c'),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => link.setCenter(false),
              icon: const Icon(Icons.phone_android),
              label: Text(
                !link.center && (link.linked || link.centerChosen)
                    ? tt('s_mon_telephone_lifestack_actuel_c695a6'): tt('s_mon_telephone_lifestack_222d42'),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => link.setCenter(true),
              icon: const Icon(Icons.table_restaurant),
              label: Text(
                link.center
                    ? tt('s_la_table_entiere_actuel_b3f6c4'): tt('bar_whole_table'),
              ),
            ),
            if (!link.center && !link.linked) ...[
              const SizedBox(height: 8),
              Text(
                tt('s_affichage_choisi_creez_ou_rejoignez_ci_desso_87c36b'),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ],
            if (link.linked) ...[
              const SizedBox(height: 8),
              Text(
                link.pathLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
            if (!link.linked) ...[
              const SizedBox(height: 16),
              Text(
                tt('s_meme_wi_fi_c6a7c1'),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 4),
              Text(
                tt('s_jusqu_a_12_joueurs_le_qr_contient_l_adresse_b35241'),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: link.searching
                    ? null
                    : () => link.hostTable(
                        controller.exportSession(),
                        maxPhones: game.phonePanels > 1
                            ? game.phonePanels
                            : null,
                      ),
                icon: const Icon(Icons.wifi),
                label: Text(tt('s_creer_la_table_bfaeae')),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: link.searching
                    ? null
                    : () async {
                        final code = await _askJoin(
                          context,
                          hint: tt('s_code_ou_192_168_1_12_port_500a0c'),
                        );
                        if (code == null || !context.mounted) return;
                        final ok = await link.joinTable(code);
                        if (!ok || !context.mounted) return;
                        final session = link.latestSession;
                        if (session != null) controller.adoptSession(session);
                      },
                icon: const Icon(Icons.login),
                label: Text(link.searching ? 'Recherche…' : tt('s_rejoindre_9480bb')),
              ),
              const SizedBox(height: 16),
              Text(
                tt('s_groupe_isole_5fdfde'),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 4),
              Text(
                tt('s_quatre_telephones_sans_le_wi_fi_du_lieu_les_f272db'),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: link.searching
                    ? null
                    : () => link.hostDirect(
                        controller.exportSession(),
                        maxPhones: game.phonePanels > 1
                            ? game.phonePanels
                            : null,
                      ),
                icon: const Icon(Icons.wifi_tethering),
                label: Text(tt('s_ouvrir_le_groupe_adc507')),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: link.searching ? null : () => link.seekDirect(),
                icon: const Icon(Icons.radar),
                label: Text(tt('s_chercher_un_groupe_bae567')),
              ),
              for (final peer in link.nearby)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(peer.name),
                  trailing: FilledButton(
                    onPressed: () async {
                      final ok = await link.joinDirect(peer.address);
                      if (!ok || !context.mounted) return;
                      final session = link.latestSession;
                      if (session != null) controller.adoptSession(session);
                    },
                    child: Text(tt('s_rejoindre_9480bb')),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                tt('s_salon_en_ligne_10d273'),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 4),
              Text(
                tt('s_jusqu_a_12_avec_internet_les_noms_et_les_sco_54a1a5'),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: link.searching
                    ? null
                    : () => link.hostOnline(controller.exportSession()),
                icon: const Icon(Icons.cloud_outlined),
                label: Text(tt('s_ouvrir_un_salon_a43072')),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: link.searching
                    ? null
                    : () async {
                        final code = await _askJoin(
                          context,
                          hint: tt('s_code_du_salon_3e2190'),
                        );
                        if (code == null || !context.mounted) return;
                        final ok = await link.joinOnline(code);
                        if (!ok || !context.mounted) return;
                        final session = link.latestSession;
                        if (session != null) controller.adoptSession(session);
                      },
                icon: const Icon(Icons.vpn_key_outlined),
                label: Text(tt('s_rejoindre_un_salon_5f9aa5')),
              ),
            ],
            if (link.code != null) ...[
              const SizedBox(height: 16),
              Text(
                _prettyCode(link.code!),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: link.code!.length > 4 ? 28 : 40,
                  fontWeight: FontWeight.w900,
                  letterSpacing: link.code!.length > 4 ? 2 : 6,
                ),
              ),
              if (_qrPayload(link) != null) ...[
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: QrImageView(
                      data: _qrPayload(link)!,
                      size: 160,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _qrPayload(link)!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: _qrPayload(link)!),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          link.path == TablePath.online
                              ? tt('s_code_copie_84269a'): tt('s_adresse_copiee_9f11eb'),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(
                    link.path == TablePath.online
                        ? tt('s_copier_le_code_4822d5'): 'Copier l’adresse',
                  ),
                ),
              ],
              Text(
                _hostHint(link),
                textAlign: TextAlign.center,
              ),
              if (link.phones > 1)
                Text(
                  tt('d_phones_table', {'phones': '${link.phones}'}),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
            ],
            if (link.status != null) ...[
              const SizedBox(height: 8),
              Text(
                link.status!,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ],
            // Connexion perdue mais table connue : on propose de réessayer.
            if (!link.linked && link.code != null && !link.searching) ...[
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () async {
                  final ok = await link.joinTable(link.code!);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tt('s_table_introuvable_pour_l_instant_fec1ef'))),
                    );
                  }
                },
                icon: const Icon(Icons.refresh),
                label: Text(tt('d_retry_join', {'code': _prettyCode(link.code!)}),),
              ),
            ],
            // Table assemblée : qui couvre quel siège (puzzle des téléphones).
            if (link.linked && link.seats.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                tt('d_seats_taken', {'names': link.seats.values.map((id) => game.playerById(id).name).join(', ')}),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ],
            const SizedBox(height: 12),
            for (final player in game.players)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: playerColor(player.color),
                  child: Text(
                    playerInitial(player.name),
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(player.name),
                subtitle: Text(_seatPlace(link, player.id, player.life)),
                trailing: link.linked && !link.center
                    ? TextButton(
                        onPressed: () => link.claim(
                          mine == player.id ? null : player.id,
                        ),
                        child: Text(mine == player.id ? tt('s_liberer_991ddb'): tt('s_c_est_moi_b1cbce')),
                      )
                    : null,
              ),
            if (link.linked)
              TextButton.icon(
                onPressed: link.stop,
                icon: const Icon(Icons.link_off),
                label: Text(tt('s_couper_la_liaison_e98f2e')),
              ),
          ],
        );
      },
    );
  }
}

/// Rejoint une table depuis le salon, avant d’avoir une partie locale.
Future<Map<String, dynamic>?> promptJoinTable(
  BuildContext context,
  TableLinkController link,
) async {
  final path = await showDialog<TablePath>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tt('s_rejoindre_9480bb')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tt('s_le_wi_fi_du_lieu_si_les_telephones_se_voient_544275'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, TablePath.lan),
            child: Text(tt('s_ce_wi_fi_9c9ce6')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, TablePath.direct),
            child: Text(tt('s_groupe_isole_5fdfde')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, TablePath.online),
            child: Text(tt('s_salon_en_ligne_10d273')),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    ),
  );
  if (path == null || !context.mounted) return null;
  switch (path) {
    case TablePath.lan:
      final code = await _askJoin(context, hint: tt('s_code_ou_192_168_1_12_port_500a0c'));
      if (code == null) return null;
      final ok = await link.joinTable(code);
      return ok ? link.latestSession : null;
    case TablePath.online:
      final code = await _askJoin(context, hint: tt('s_code_du_salon_3e2190'));
      if (code == null) return null;
      final ok = await link.joinOnline(code);
      return ok ? link.latestSession : null;
    case TablePath.direct:
      await link.seekDirect();
      if (!context.mounted) return null;
      final peer = await showDialog<DirectPeer>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tt('s_groupe_isole_5fdfde')),
          content: SizedBox(
            width: 280,
            child: ListenableBuilder(
              listenable: link,
              builder: (context, _) {
                if (link.nearby.isEmpty) {
                  return Text(link.status ?? tt('s_recherche_eac971'));
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final peer in link.nearby)
                      ListTile(
                        title: Text(peer.name),
                        onTap: () => Navigator.pop(context, peer),
                      ),
                  ],
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
      if (peer == null) return null;
      final ok = await link.joinDirect(peer.address);
      return ok ? link.latestSession : null;
  }
}

String _prettyCode(String code) {
  if (code.length <= 4) return code;
  final mid = code.length ~/ 2;
  return '${code.substring(0, mid)} ${code.substring(mid)}';
}

String? _qrPayload(TableLinkController link) {
  if (link.path == TablePath.online && link.code != null) {
    return 'LSNET:${link.code}';
  }
  return link.joinAddress;
}

String _hostHint(TableLinkController link) {
  if (!link.hosting) return tt('d_you_on_table', {'code': link.code ?? ''});
  return switch (link.path) {
    TablePath.lan =>
      tt('s_les_autres_saisissent_le_code_ou_collent_l_a_68d493'),
    TablePath.direct =>
      tt('s_quatre_telephones_au_plus_les_autres_groupe_aed086'),
    TablePath.online =>
      tt('s_les_autres_saisissent_ce_code_ou_le_collent_8eca1c'),
  };
}

String _seatPlace(TableLinkController link, String playerId, int life) {
  String? owner;
  for (final entry in link.seats.entries) {
    if (entry.value == playerId) owner = entry.key;
  }
  if (owner == null) {
    return link.linked ? tt('d_life_table', {'life': '$life'}) : '$life PV';
  }
  if (owner == link.deviceId) return tt('d2_life_pv_cet_appareil_68057e', {'life': life});
  return tt('d_life_other_phone', {'life': '$life'});
}

Future<String?> _askJoin(BuildContext context, {required String hint}) async {
  final field = TextEditingController();
  final code = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tt('s_rejoindre_9480bb')),
      content: TextField(
        controller: field,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          hintText: hint,
        ),
        onSubmitted: (value) => Navigator.pop(context, value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, field.text.trim()),
          child: Text(tt('s_rejoindre_9480bb')),
        ),
      ],
    ),
  );
  field.dispose();
  if (code == null || code.isEmpty) return null;
  return code;
}

/// Ce téléphone n’a pas encore de siège : on choisit, en plein écran.
class LinkedSeatPicker extends StatelessWidget {
  const LinkedSeatPicker({
    super.key,
    required this.controller,
    required this.link,
  });

  final GameController controller;
  final TableLinkController link;

  @override
  Widget build(BuildContext context) {
    final game = controller.game;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Text(
          tt('s_qui_joue_sur_ce_telephone_5c87c2'),
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          tt('s_ton_compteur_prend_l_ecran_les_autres_resten_42fdaa'),
          style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
        ),
        const SizedBox(height: 12),
        for (final player in game.players)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: playerColor(player.color),
              child: Text(
                playerInitial(player.name),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            title: Text(player.name),
            subtitle: Text('${player.life} PV'),
            trailing: FilledButton(
              onPressed: () => link.claim(player.id),
              child: Text(tt('s_c_est_moi_b1cbce')),
            ),
          ),
      ],
    );
  }
}

/// Grande table multi-téléphones : choisir le panneau A / B / C.
class LinkedPanelPicker extends StatelessWidget {
  const LinkedPanelPicker({
    super.key,
    required this.controller,
    required this.link,
    required this.panelCount,
  });

  final GameController controller;
  final TableLinkController link;
  final int panelCount;

  @override
  Widget build(BuildContext context) {
    final game = controller.game;
    final taken = <int>{};
    for (final entry in link.seats.entries) {
      if (entry.key == link.deviceId) continue;
      final idx = panelIndexFromSeat(entry.value);
      if (idx != null) taken.add(idx);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Text(
          tt('s_quel_cote_pour_ce_telephone_b63942'),
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          tt('s_posez_les_telephones_cote_a_cote_pour_former_eeb7ab'),
          style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < panelCount; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: playerColor(i),
              child: Text(
                panelLabel(i),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            title: Text(tt('d_side_label', {'side': panelLabel(i)})),
            subtitle: Text(
              tt('d2_panelseatindexes_players_game_players_le_973b1c', {'v0': panelSeatIndexes(players: game.players.length, panelIndex: i, panelCount: panelCount, shift: game.seatShift).length}),
            ),
            trailing: FilledButton(
              onPressed: taken.contains(i)
                  ? null
                  : () {
                      link.setCenter(false);
                      link.claim(panelSeatId(i));
                    },
              child: Text(taken.contains(i) ? tt('s_pris_62f536'): tt('s_ici_918d10')),
            ),
          ),
      ],
    );
  }
}

/// Mon siège prend l’espace. Les autres tiennent dans un bandeau.
class LinkedSeatView extends StatelessWidget {
  const LinkedSeatView({
    super.key,
    required this.controller,
    required this.mine,
    required this.haptic,
    required this.showTips,
  });

  final GameController controller;
  final String mine;
  final bool haptic;
  final bool showTips;

  @override
  Widget build(BuildContext context) {
    final others = [
      for (final player in controller.game.players)
        if (player.id != mine) player,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth >= constraints.maxHeight &&
            constraints.maxWidth >= 520;
        final minePanel = PlayerPanel(
          controller: controller,
          playerId: mine,
          haptic: haptic,
          showTips: showTips,
        );
        if (others.isEmpty) return minePanel;
        final rail = _OpponentRail(
          controller: controller,
          mine: mine,
          others: others,
          haptic: haptic,
          showTips: showTips,
          side: side,
        );
        if (side) {
          return Row(
            children: [
              Expanded(child: minePanel),
              const SizedBox(width: skyLane),
              Expanded(child: rail),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: minePanel),
            const SizedBox(height: skyLane),
            Expanded(child: rail),
          ],
        );
      },
    );
  }
}

class _OpponentRail extends StatelessWidget {
  const _OpponentRail({
    required this.controller,
    required this.mine,
    required this.others,
    required this.haptic,
    required this.showTips,
    required this.side,
  });

  final GameController controller;
  final String mine;
  final List<Player> others;
  final bool haptic;
  final bool showTips;
  final bool side;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final player in others)
        _OpponentCard(
          controller: controller,
          player: player,
          mine: mine,
          haptic: haptic,
          showTips: showTips,
          wide: side,
        ),
    ];
    if (side) {
      return SizedBox(
        width: 232,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          children: cards,
        ),
      );
    }
    return SizedBox(
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        children: cards,
      ),
    );
  }
}

class _OpponentCard extends StatelessWidget {
  const _OpponentCard({
    required this.controller,
    required this.player,
    required this.mine,
    required this.haptic,
    required this.showTips,
    required this.wide,
  });

  final GameController controller;
  final Player player;
  final String mine;
  final bool haptic;
  final bool showTips;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final game = controller.game;
    final active = game.players[game.activeIndex].id == player.id;
    final marks = [
      player.name,
      if (active) tt('s_tour_55c40a'),
      if (player.poison > 0) '· poison ${player.poison}',
      if (game.monarchId == player.id) tt('s_monarque_f7fd4c'),
    ].join(' ');
    return Padding(
      key: ValueKey('rail-${player.id}'),
      padding: EdgeInsets.only(right: wide ? 0 : 8, bottom: wide ? 8 : 0),
      child: SizedBox(
        width: wide ? null : 210,
        height: wide ? null : 88,
        child: Material(
          color: panelInk,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            excludeFromSemantics: true,
            borderRadius: BorderRadius.circular(14),
            onTap: () => _openLinkedSeat(
              context,
              controller: controller,
              playerId: player.id,
              haptic: haptic,
              showTips: showTips,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 2, 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    button: true,
                    label: 'Compteurs de ${player.name}',
                    excludeSemantics: true,
                    child: Row(
                    children: [
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: playerColor(player.color),
                        child: Text(
                          playerInitial(player.name),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          marks,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ),
                  Row(
                    children: [
                      _LifeStep(
                        tooltip: tt('d_remove_pv', {'name': player.name}),
                        icon: Icons.remove,
                        onPressed: () => controller.addLife(
                          player.id,
                          -1,
                          dealtBy: mine,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${player.life}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                      ),
                      _LifeStep(
                        tooltip: tt('d_add_pv', {'name': player.name}),
                        icon: Icons.add,
                        onPressed: () => controller.addLife(player.id, 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LifeStep extends StatelessWidget {
  const _LifeStep({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
    );
  }
}

void _openLinkedSeat(
  BuildContext context, {
  required GameController controller,
  required String playerId,
  required bool haptic,
  required bool showTips,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: surface,
    builder: (context) {
      final height = MediaQuery.sizeOf(context).height * 0.82;
      return ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return SizedBox(
            height: height,
            child: PlayerPanel(
              controller: controller,
              playerId: playerId,
              haptic: haptic,
              showTips: showTips,
            ),
          );
        },
      );
    },
  );
}
