import 'package:mtg_table/domain/models.dart';
import 'package:mtg_table/l10n/tt.dart';

/// Rappels du tour, seulement pour ce qui est vraiment en jeu.
/// Une option éteinte ou encore à zéro ne fait pas de bruit.
List<String> turnReminders(Game game, Player me) {
  final lines = <String>[];

  if (game.initiativeId == me.id) {
    lines.add(tt('s_initiative_en_entretien_enfoncez_vous_dans_l_43b744'));
  }
  if (game.monarchId == me.id) {
    lines.add(tt('s_monarque_une_carte_au_debut_de_l_etape_de_fi_263201'));
  }
  if (me.rad > 0) {
    lines.add(
      tt('d2_radiation_me_rad_en_phase_principale_meu_1b41a8', {'v0': me.rad, 'v1': me.rad}),
    );
  }
  if (game.trackCommanderTax) {
    final tax = me.commanders.fold<int>(0, (sum, commander) => sum + commander.tax);
    if (tax > 0) {
      lines.add(tt('d2_taxe_tax_pour_relancer_un_commandant_dep_76a145', {'tax': tax}));
    }
  }
  if (game.format == MatchFormat.oathbreaker || me.signatureCasts > 0) {
    final name = me.signatureName.trim().isEmpty ? tt('s_sort_signature_b13c73') : me.signatureName.trim();
    final extra = me.signatureCasts * 2;
    lines.add(
      extra > 0
          ? tt('d2_name_extra_pour_le_relancer_depuis_la_zo_3973af', {'name': name, 'extra': extra}): tt('d2_name_premier_lancement_sans_surcout_a20543', {'name': name}),
    );
  }
  if (me.speed > 0 && me.speed < 4) {
    lines.add(tt('d2_vitesse_me_speed_4_une_seule_fois_ce_tou_a253ff', {'v0': me.speed}));
  }
  if (me.ring > 0 && me.ring < 4) {
    lines.add(tt('d_anneau_4_12417c', {'v0': me.ring}));
  }
  if (me.blessing) {
    lines.add(tt('s_faveur_de_la_cite_acquise_pour_le_reste_de_l_9e211c'));
  }
  if (me.poison > 0) {
    lines.add(tt('d2_poison_me_poison_game_poisonthreshold_aa231f', {'v0': me.poison, 'v1': game.poisonThreshold}));
  }
  if (me.treasure > 0) lines.add(tt('d2_tresors_me_treasure_5b8f06', {'v0': me.treasure}));
  if (me.energy > 0) lines.add(tt('d2_energie_me_energy_9d6af0', {'v0': me.energy}));
  if (me.experience > 0) lines.add(tt('d2_experience_me_experience_9beb3f', {'v0': me.experience}));
  if (me.storm > 0) {
    lines.add(
      game.resetStormOnTurn
          ? tt('d2_tempete_me_storm_elle_repart_a_zero_en_f_89fd17', {'v0': me.storm}): tt('d2_tempete_me_storm_55d662', {'v0': me.storm}),
    );
  }
  if (game.resetManaOnTurn && me.mana.values.any((amount) => amount > 0)) {
    lines.add(tt('s_du_mana_flotte_encore_il_se_vide_en_fin_de_t_9f863d'));
  }
  for (final counter in me.custom) {
    if (counter.value != 0) lines.add('${counter.name} : ${counter.value}.');
  }
  if (game.trackCommanderDamage) {
    for (final entry in me.damageTaken.entries) {
      final taken = entry.value;
      if (taken <= 0 || taken + 5 < game.commanderThreshold) continue;
      final name = _commanderName(game, entry.key) ?? tt('s_un_commandant_fbb5a7');
      lines.add(tt('d2_name_taken_game_commanderthreshold_degat_ada135', {'name': name, 'taken': taken, 'v0': game.commanderThreshold}));
    }
  }
  if (game.planechase) {
    lines.add('Planechase : ${game.currentPlane}.');
  }
  if (game.bounty) {
    lines.add(tt('d2_prime_game_currentbounty_name_3431c6', {'v0': game.currentBounty.name}));
  }
  if (game.archenemy && game.archenemyId == me.id) {
    lines.add(tt('d2_vous_etes_l_archenemy_stratageme_game_cu_e700ed', {'v0': game.currentScheme}));
  }
  return lines;
}

String? _commanderName(Game game, String commanderId) {
  for (final player in game.players) {
    for (final commander in player.commanders) {
      if (commander.id == commanderId) return commander.name;
    }
  }
  return null;
}
