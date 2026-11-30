import 'dart:math';
import 'package:mtg_table/l10n/tt.dart';

/// Plan Planechase : nom + effet chaos (résumé FR pour la table).
class PlaneCard {
  const PlaneCard({
    required this.name,
    required this.chaos,
    this.phenomenon = false,
  });

  final String name;
  final String chaos;
  final bool phenomenon;
}

/// Schéma Archenemy.
class SchemeCard {
  const SchemeCard({required this.name, required this.effect});

  final String name;
  final String effect;
}

/// Carte Bounty (OTJ).
class BountyCard {
  BountyCard({required this.name, required this.reward});

  final String name;
  final String reward;
}

final officialPlanes = <PlaneCard>[
  PlaneCard(
    name: 'Aretopolis',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_tr_sor_c579d5'),
  ),
  PlaneCard(
    name: 'Astral Arena',
    chaos: tt('s_chaos_chaque_cr_ature_gagne_menace_jusqu_d21f55'),
  ),
  PlaneCard(
    name: 'Cliffside Market',
    chaos: tt('s_chaos_chaque_joueur_peut_changer_le_cont_028e24'),
  ),
  PlaneCard(
    name: 'Edge of Malacol',
    chaos: tt('s_chaos_chaque_joueur_sacrifie_un_permanen_20ef84'),
  ),
  PlaneCard(
    name: 'Eloren Wilds',
    chaos: tt('s_chaos_chaque_joueur_cherche_une_carte_cr_d6392c'),
  ),
  PlaneCard(
    name: 'Feeding Grounds',
    chaos: tt('s_chaos_chaque_joueur_gagne_1d20_points_de_4afb08'),
  ),
  PlaneCard(
    name: 'Fields of Summer',
    chaos: tt('s_chaos_chaque_joueur_gagne_10_points_de_v_101122'),
  ),
  PlaneCard(
    name: 'Glimmervoid Basin',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_artefa_ffa8d7'),
  ),
  PlaneCard(
    name: 'Grixis',
    chaos: tt('s_chaos_chaque_joueur_se_d_fausse_d_une_ca_508a50'),
  ),
  PlaneCard(
    name: 'Horizon Boughs',
    chaos: tt('s_chaos_chaque_joueur_peut_mettre_un_terra_d0954b'),
  ),
  PlaneCard(
    name: 'Immersturm',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_dragon_c92b7b'),
  ),
  PlaneCard(
    name: 'Iquatana',
    chaos: tt('s_chaos_chaque_joueur_pioche_une_carte_d340fc'),
  ),
  PlaneCard(
    name: 'Isle of Vesuva',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_qui_es_f18c48'),
  ),
  PlaneCard(
    name: 'Jund',
    chaos: tt('s_chaos_chaque_joueur_sacrifie_une_cr_atur_2f44ca'),
  ),
  PlaneCard(
    name: 'Kharasha Foothills',
    chaos: tt('s_chaos_chaque_joueur_cr_deux_jetons_guerr_a0da1c'),
  ),
  PlaneCard(
    name: 'Krosa',
    chaos: tt('s_chaos_les_cr_atures_gagnent_2_2_jusqu_la_c1654a'),
  ),
  PlaneCard(
    name: 'Llanowar',
    chaos: tt('s_chaos_chaque_joueur_cherche_une_carte_fo_f4ac67'),
  ),
  PlaneCard(
    name: 'Minamo',
    chaos: tt('s_chaos_chaque_joueur_pioche_deux_cartes_p_a11a5f'),
  ),
  PlaneCard(
    name: 'Mirrored Depths',
    chaos: tt('s_chaos_chaque_joueur_lance_un_d_20_faces__e58202'),
  ),
  PlaneCard(
    name: 'Mount Keralia',
    chaos: tt('s_chaos_mount_keralia_inflige_3_blessures__508d49'),
  ),
  PlaneCard(
    name: 'Murasa',
    chaos: tt('s_chaos_chaque_joueur_peut_mettre_un_terra_37df08'),
  ),
  PlaneCard(
    name: 'Naar Isle',
    chaos: tt('s_chaos_chaque_joueur_sacrifie_un_artefact_011570'),
  ),
  PlaneCard(
    name: 'Naya',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_b_te_3_e1cf90'),
  ),
  PlaneCard(
    name: 'Otaria',
    chaos: tt('s_chaos_chaque_joueur_peut_renvoyer_une_cr_2d59d4'),
  ),
  PlaneCard(
    name: 'Panopticon',
    chaos: tt('s_chaos_chaque_joueur_devient_monarque_jus_566b33'),
  ),
  PlaneCard(
    name: 'Pools of Becoming',
    chaos: tt('s_chaos_m_langez_les_cartes_exil_es_dans_l_a07cbe'),
  ),
  PlaneCard(
    name: 'Quicksilver Sea',
    chaos: tt('s_chaos_chaque_joueur_peut_lancer_un_sort__e32886'),
  ),
  PlaneCard(
    name: 'Raven’s Run',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_faerie_35afc4'),
  ),
  PlaneCard(
    name: 'Sanctum of Serra',
    chaos: tt('s_chaos_chaque_joueur_gagne_7_points_de_vi_b81839'),
  ),
  PlaneCard(
    name: 'Sea of Sand',
    chaos: tt('s_chaos_d_truisez_tous_les_terrains_non_ba_c1ee50'),
  ),
  PlaneCard(
    name: 'Shiv',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_dragon_cd1bae'),
  ),
  PlaneCard(
    name: 'Skybreen',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_g_ant__2daf22'),
  ),
  PlaneCard(
    name: 'Sokenzan',
    chaos: tt('s_chaos_chaque_joueur_cr_e_trois_jetons_go_0d5ea6'),
  ),
  PlaneCard(
    name: 'Stronghold Furnace',
    chaos: tt('s_chaos_stronghold_furnace_inflige_5_bless_46276e'),
  ),
  PlaneCard(
    name: 'Takenuma',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_spirit_fc5bbd'),
  ),
  PlaneCard(
    name: 'The Dark Barony',
    chaos: tt('s_chaos_chaque_joueur_perd_1_point_de_vie__001561'),
  ),
  PlaneCard(
    name: 'The Eon Fog',
    chaos: tt('s_chaos_sautez_la_prochaine_tape_de_combat_b9e61a'),
  ),
  PlaneCard(
    name: 'The Fourth Sphere',
    chaos: 'Chaos : chaque joueur sacrifice deux permanents.',
  ),
  PlaneCard(
    name: 'The Great Forest',
    chaos: tt('s_chaos_chaque_joueur_cherche_deux_cartes__4561c1'),
  ),
  PlaneCard(
    name: 'The Hippodrome',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_cheval_44b02b'),
  ),
  PlaneCard(
    name: 'The Maelstrom',
    chaos: tt('s_chaos_chaque_joueur_r_v_le_le_dessus_de__ba07b3'),
  ),
  PlaneCard(
    name: 'The Swath',
    chaos: tt('s_chaos_d_truisez_toutes_les_cr_atures_d47227'),
  ),
  PlaneCard(
    name: 'Turri Island',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_ape_3__dd7521'),
  ),
  PlaneCard(
    name: 'Undercity Reaches',
    chaos: tt('s_chaos_chaque_joueur_cr_e_un_jeton_assass_d5fa38'),
  ),
  PlaneCard(
    name: 'Velis Vel',
    chaos: tt('s_chaos_chaque_cr_ature_devient_un_shapesh_517b8e'),
  ),
  PlaneCard(
    name: 'Akoum',
    chaos: tt('s_chaos_la_terre_tremble_des_d_g_ts_et_des_f1d31a'),
  ),
  PlaneCard(
    name: 'Bant',
    chaos: tt('s_chaos_l_ordre_se_resserre_des_marqueurs__077be3'),
  ),
  PlaneCard(
    name: 'Esper',
    chaos: tt('s_chaos_l_artifice_gagne_du_terrain_37abe0'),
  ),
  PlaneCard(
    name: 'Ravnica',
    chaos: tt('s_chaos_les_guildes_r_clament_leur_d_cbaba1'),
  ),
  PlaneCard(
    name: 'Chaotic Aether',
    phenomenon: true,
    chaos: tt('s_ph_nom_ne_les_sorts_co_tent_moins_puis_o_1d5143'),
  ),
  PlaneCard(
    name: 'Interplanar Tunnel',
    phenomenon: true,
    chaos: tt('s_ph_nom_ne_on_peut_changer_de_plan_puis_o_76ee5e'),
  ),
  PlaneCard(
    name: 'Morphic Tide',
    phenomenon: true,
    chaos: tt('s_ph_nom_ne_les_permanents_se_recopient_pu_0783ea'),
  ),
  PlaneCard(
    name: 'Mutual Epiphany',
    phenomenon: true,
    chaos: tt('s_ph_nom_ne_chacun_pioche_puis_on_marche_e_e623df'),
  ),
  PlaneCard(
    name: 'Planewide Disaster',
    phenomenon: true,
    chaos: tt('s_ph_nom_ne_la_table_encaisse_puis_on_marc_7e8be7'),
  ),
  PlaneCard(
    name: 'Reality Shaping',
    phenomenon: true,
    chaos: tt('s_ph_nom_ne_chacun_peut_poser_un_permanent_f4928d'),
  ),
  PlaneCard(
    name: 'Spatial Merging',
    phenomenon: true,
    chaos: tt('s_ph_nom_ne_deux_plans_se_superposent_puis_07ee7e'),
  ),
];

final officialSchemes = <SchemeCard>[
  SchemeCard(
    name: 'All Shall Smolder in My Wake',
    effect: tt('s_d_truisez_tous_les_artefacts_et_enchante_ed6c84'),
  ),
  SchemeCard(
    name: 'Behold the Power of Destruction',
    effect: tt('s_d_truisez_tous_les_non_terrains_45875b'),
  ),
  SchemeCard(
    name: 'Choose Your Champion',
    effect: tt('s_un_adversaire_devient_votre_champion_jus_71189f'),
  ),
  SchemeCard(
    name: 'Dance, Pathetic Marionette',
    effect: tt('s_chaque_adversaire_sacrifie_une_cr_ature_e6b62e'),
  ),
  SchemeCard(
    name: 'Every Hope Shall Wither',
    effect: tt('s_chaque_adversaire_se_d_fausse_de_deux_ca_400027'),
  ),
  SchemeCard(
    name: 'I Call on the Ancient Magics',
    effect: tt('s_cherchez_deux_cartes_dans_votre_biblioth_708e8a'),
  ),
  SchemeCard(
    name: 'I Delight in Your Convulsions',
    effect: tt('s_chaque_adversaire_perd_3_pv_vous_gagnez__48ca23'),
  ),
  SchemeCard(
    name: 'Know Naught but Fire',
    effect: tt('s_chaque_adversaire_re_oit_x_blessures_x_c_d4d0ac'),
  ),
  SchemeCard(
    name: 'Look Skyward and Despair',
    effect: tt('s_cr_ez_un_jeton_dragon_5_5_rouge_avec_le__341eff'),
  ),
  SchemeCard(
    name: 'May Civilization Collapse',
    effect: tt('s_d_truisez_tous_les_terrains_8ee985'),
  ),
  SchemeCard(
    name: 'My Crushing Masterstroke',
    effect: tt('s_gagnez_le_contr_le_de_tous_les_permanent_b55dd2'),
  ),
  SchemeCard(
    name: 'No One Has Opposed Me and Lived',
    effect: tt('s_chaque_adversaire_sacrifie_une_cr_ature__018863'),
  ),
  SchemeCard(
    name: 'Only Blood Ends Your Nightmares',
    effect: tt('s_chaque_adversaire_sacrifie_une_cr_ature__db8b32'),
  ),
  SchemeCard(
    name: 'Realms Befitting My Majesty',
    effect: tt('s_cherchez_deux_terrains_basiques_et_mette_3c3bb8'),
  ),
  SchemeCard(
    name: 'Root Out the Evil Doers',
    effect: tt('s_d_truisez_jusqu_trois_cr_atures_cibl_es_17082f'),
  ),
  SchemeCard(
    name: 'The Dead Shall Serve',
    effect: tt('s_chaque_adversaire_cr_e_un_jeton_zombie_2_a7e603'),
  ),
  SchemeCard(
    name: 'The Fate of the Flammable',
    effect: tt('s_chaque_adversaire_re_oit_5_blessures_503ca9'),
  ),
  SchemeCard(
    name: 'The Flesh Is Weak',
    effect: tt('s_les_cr_atures_re_oivent_2_2_jusqu_la_fin_224b2c'),
  ),
  SchemeCard(
    name: 'Your Puny Minds Cannot Fathom',
    effect: tt('s_piochez_quatre_cartes_af2342'),
  ),
  SchemeCard(
    name: 'Your Will Is Not Your Own',
    effect: tt('s_gagnez_le_contr_le_d_une_cr_ature_cibl_e_1f7c30'),
  ),
  SchemeCard(
    name: 'All in Good Time',
    effect: tt('s_prenez_un_tour_suppl_mentaire_apr_s_celu_bc2826'),
  ),
  SchemeCard(
    name: 'Approach My Molten Realm',
    effect: tt('s_les_terres_deviennent_des_montagnes_pour_4c9fde'),
  ),
  SchemeCard(
    name: 'Behold My Power',
    effect: tt('s_une_grosse_cr_ature_arrive_sous_vos_ordr_f98940'),
  ),
  SchemeCard(
    name: 'Choose Your Demise',
    effect: tt('s_chaque_adversaire_choisit_comment_il_sou_4d140d'),
  ),
  SchemeCard(
    name: 'My Wish Is Your Command',
    effect: tt('s_un_adversaire_joue_un_sort_pour_vous_4ebc09'),
  ),
  SchemeCard(
    name: 'Nothing Can Stop Me Now',
    effect: tt('s_vos_permanents_sont_difficiles_arr_ter_c_7b1dbc'),
  ),
  SchemeCard(
    name: 'Surrender Your Thoughts',
    effect: 'Les adversaires meulent et vous en profitez.',
  ),
  SchemeCard(
    name: 'The Iron Guardian Stirs',
    effect: tt('s_un_gardien_artefact_se_dresse_vos_c_t_s_9c29dc'),
  ),
  SchemeCard(
    name: 'Tooth, Claw, and Tail',
    effect: tt('s_des_b_tes_arrivent_et_se_battent_pour_vo_fb902f'),
  ),
];

final officialBounties = <BountyCard>[
  BountyCard(
    name: 'Wanted: Dead or Alive',
    reward: tt('s_niveau_1_3_pv_ou_cr_ez_un_tr_sor_quand_u_3e7041'),
  ),
  BountyCard(
    name: 'Collect the Debt',
    reward: tt('s_niveau_2_piochez_une_carte_quand_vous_li_54f4d9'),
  ),
  BountyCard(
    name: 'Make an Example',
    reward: tt('s_niveau_3_2_2_et_menace_jusqu_la_fin_du_t_1a33f9'),
  ),
  BountyCard(
    name: 'Outlaw Country',
    reward: tt('s_chaque_joueur_commence_avec_une_prime_pe_a4f5d7'),
  ),
  BountyCard(
    name: 'Showdown',
    reward: tt('s_le_premier_21_d_g_ts_de_combat_gagne_un__4cc91b'),
  ),
  BountyCard(
    name: 'High Noon',
    reward: tt('s_les_sorts_co_tent_1_pendant_le_premier_t_d01394'),
  ),
  BountyCard(
    name: 'Wanted Poster',
    reward: tt('s_d_signez_un_most_wanted_5_pv_de_prime_a586c4'),
  ),
  BountyCard(
    name: 'Jailbreak',
    reward: tt('s_une_fois_renvoyez_une_cr_ature_du_cimeti_fefb3f'),
  ),
  BountyCard(
    name: 'Ambush',
    reward: tt('s_les_cr_atures_entrant_ont_la_c_l_rit_jus_f5008d'),
  ),
  BountyCard(
    name: 'Double Cross',
    reward: tt('s_changez_la_prime_avec_un_adversaire_d5d2f9'),
  ),
  BountyCard(
    name: 'Golden Opportunity',
    reward: tt('s_cr_ez_deux_jetons_tr_sor_3a47cb'),
  ),
  BountyCard(
    name: 'Last Call',
    reward: tt('s_si_vous_tes_le_dernier_gagnez_10_pv_a73977'),
  ),
];

List<String> shuffledPlaneNames([Random? random]) {
  final rng = random ?? Random();
  final names = [
    for (final plane in officialPlanes)
      if (!plane.phenomenon) plane.name,
  ]..shuffle(rng);
  final phenomena = [
    for (final plane in officialPlanes)
      if (plane.phenomenon) plane.name,
  ]..shuffle(rng);
  // Un phénomène toutes les six cartes de plan, jamais collés.
  var inserted = 0;
  for (final name in phenomena) {
    final at = (6 * (inserted + 1) + inserted).clamp(0, names.length);
    names.insert(at, name);
    inserted++;
  }
  return names;
}

enum PlanarFace { blank, chaos, planeswalk }

class PlanarRoll {
  const PlanarRoll(this.face, this.cost);

  final PlanarFace face;
  final int cost;
}

/// 0 : planeswalk, 1 : chaos, 2 à 5 : face vide.
PlanarFace planarFaceOf(int roll) {
  if (roll <= 0) return PlanarFace.planeswalk;
  if (roll == 1) return PlanarFace.chaos;
  return PlanarFace.blank;
}

String planarFaceLabel(PlanarFace face) => switch (face) {
  PlanarFace.blank => tt('face_blank'),
  PlanarFace.chaos => tt('btn_chaos'),
  PlanarFace.planeswalk => tt('face_planeswalk'),
};

bool isPhenomenon(String name) {
  for (final plane in officialPlanes) {
    if (plane.name == name) return plane.phenomenon;
  }
  return false;
}

List<String> shuffledSchemeNames([Random? random]) {
  final rng = random ?? Random();
  final names = [for (final s in officialSchemes) s.name]..shuffle(rng);
  return names;
}

String chaosForPlane(String name) {
  for (final plane in officialPlanes) {
    if (plane.name == name) return plane.chaos;
  }
  return tt('s_chaos_r_solvez_l_effet_chaos_du_plan_r_g_cc82e2');
}

String effectForScheme(String name) {
  for (final scheme in officialSchemes) {
    if (scheme.name == name) return scheme.effect;
  }
  return tt('s_r_solvez_le_stratag_me_selon_sa_carte_90d9af');
}

BountyCard bountyAtLevel(int level) {
  final index = level.clamp(0, officialBounties.length - 1);
  return officialBounties[index];
}
