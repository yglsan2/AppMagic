import 'package:mtg_table/domain/models.dart';
import 'package:mtg_table/l10n/tt.dart';

/// Textes des bulles d’aide. Affichés seulement si l’aide débutant est allumée.
class OptionTip {
  OptionTip(this.title, this.message);

  final String title;
  final String message;
}

OptionTip tipPoison(int threshold) => OptionTip(
  tt('label_poison'),
  tt('d_poison_tip', {'threshold': '$threshold'}),
);

OptionTip get tipMonarch => OptionTip(
  tt('label_monarch'),
  tt('s_la_couronne_c_est_le_monarque_personne_ne_l_cb23ea'),
);

OptionTip get tipTax => OptionTip(
  tt('setup_commander_tax'),
  tt('s_la_bourse_marquee_d_un_dollar_avec_le_triden_9da579'),
);

OptionTip get tipInitiative => OptionTip(
  tt('label_initiative'),
  tt('s_le_donjon_perce_d_une_fleche_vers_le_bas_c_e_c2d34d'),
);

OptionTip get tipBlessing => OptionTip(
  tt('label_citys_blessing'),
  tt('s_la_cite_avec_la_fleche_qui_monte_c_est_la_be_2cf422'),
);

OptionTip get tipTreasure => OptionTip(
  tt('s_tresors_eec8ee'),
  tt('s_le_coffre_c_est_le_jeton_tresor_on_en_sacrif_f63921'),
);

OptionTip get tipEnergy => OptionTip(
  tt('s_energie_c4debb'),
  tt('s_marqueurs_energie_on_les_gagne_et_on_les_dep_2233cc'),
);

OptionTip get tipExperience => OptionTip(
  tt('s_experience_f21843'),
  tt('s_marqueurs_experience_ils_restent_sur_vous_so_ddb243'),
);

OptionTip get tipStorm => OptionTip(
  tt('s_tempete_83afa8'),
  tt('s_la_tempete_copie_le_sort_pour_chaque_sort_de_48bf87'),
);

OptionTip get tipMana => OptionTip(
  tt('s_mana_flottant_64a054'),
  tt('s_mana_encore_en_reserve_w_blanc_u_bleu_b_noir_91732b'),
);

OptionTip get tipRing => OptionTip(
  tt('s_l_anneau_vous_tente_8cd091'),
  tt('s_l_anneau_est_d_abord_un_filigrane_en_qua_43ec9f'),
);

OptionTip get tipRad => OptionTip(
  tt('s_radiation_bff9b6'),
  tt('s_le_trefle_c_est_la_radiation_au_debut_de_vot_700ebf'),
);

OptionTip get tipSpeed => OptionTip(
  tt('s_vitesse_7e7527'),
  tt('s_de_0_a_4_elle_monte_de_1_une_seule_fois_par_53201e'),
);

OptionTip get tipSignature => OptionTip(
  tt('s_sort_signature_b13c73'),
  tt('s_format_briseur_de_serment_le_sort_choisi_ave_80788b'),
);

OptionTip get tipCustom => OptionTip(
  tt('s_suivi_libre_f8ea01'),
  tt('s_pour_un_marqueur_sans_case_prevue_les_jetons_31b21c'),
);

OptionTip get tipEndTurn => OptionTip(
  tt('end_turn'),
  tt('s_passe_la_main_au_joueur_suivant_si_vous_etes_58eb30'),
);

OptionTip get tipGear => OptionTip(
  tt('options_tooltip'),
  tt('s_chaque_option_est_un_symbole_il_reste_sombre_ed1d79'),
);

OptionTip tipForStat(Stat stat, Player player) => switch (stat) {
  Stat.poison => tipPoison(10),
  Stat.energy => tipEnergy,
  Stat.experience => tipExperience,
  Stat.rad => tipRad,
  Stat.speed => tipSpeed,
  Stat.treasure => tipTreasure,
  Stat.storm => tipStorm,
  Stat.clue => tipClue,
  Stat.food => tipFood,
  Stat.blood => tipBlood,
  Stat.trail => tipTrail,
  Stat.gold => tipGold,
  Stat.powerstone => tipPowerstone,
  Stat.signature => OptionTip(player.signatureLabel, tipSignature.message),
};

OptionTip get tipClue => OptionTip(tt('s_indice_c1beb4'), tt('s_jeton_indice_on_le_sacrifie_en_general_pour_bad6f6'));
OptionTip get tipFood => OptionTip(tt('s_nourriture_21b8ee'), tt('s_jeton_nourriture_on_le_sacrifie_en_general_p_a78f67'));
OptionTip get tipBlood => OptionTip(tt('s_sang_f1d0f1'), tt('s_jeton_sang_on_le_sacrifie_en_general_pour_pi_078259'));
OptionTip get tipTrail => OptionTip(tt('s_carte_a2ce94'), tt('s_jeton_carte_celui_de_l_exploration_on_le_f54b4b'));
OptionTip get tipGold => OptionTip(tt('s_or_3a2d5f'), tt('s_jeton_or_il_se_sacrifie_pour_un_mana_de_n_im_4e8e74'));
OptionTip get tipPowerstone => OptionTip(
  tt('s_pierre_de_puissance_a7c9eb'),
  tt('s_jeton_pierre_de_puissance_il_se_tape_pour_un_031e96'),
);

OptionTip get tipDayNight => OptionTip(
  tt('tip_day_night_title'),
  tt('s_le_soleil_allume_c_est_le_jour_la_lune_allum_4b948f'),
);

OptionTip get tipPlane => OptionTip(
  tt('s_course_planaire_dc323d'),
  tt('s_le_de_a_quatre_faces_vides_une_planeswalk_et_3988d9'),
);

OptionTip get tipScheme => OptionTip(
  tt('s_archennemi_0b6491'),
  tt('s_un_joueur_est_l_archennemi_et_joue_des_strat_757ae5'),
);

OptionTip get tipBounty => OptionTip(
  tt('s_chasse_a_la_prime_d90a39'),
  tt('s_chaque_joueur_a_son_contrat_reclamer_passe_a_6adf8b'),
);

OptionTip get tipUndo => OptionTip(
  tt('bar_undo'),
  tt('s_revient_d_un_cran_points_de_vie_commandant_p_17a479'),
);

OptionTip get tipRedo => OptionTip(
  tt('bar_redo'),
  tt('s_refait_l_action_que_vous_venez_d_annuler_fc47e5'),
);

OptionTip get tipHistory => OptionTip(
  tt('bar_history'),
  tt('s_la_liste_de_ce_qui_a_ete_compte_dans_cette_p_526f49'),
);

OptionTip get tipDice => OptionTip(
  tt('bar_dice'),
  tt('s_des_classiques_de_planaire_course_planaire_e_9df946'),
);

OptionTip get tipSalon => OptionTip(
  tt('bar_salon'),
  tt('s_quitte_la_table_et_revient_a_l_ecran_de_depa_ee9a15'),
);

OptionTip get tipShare => OptionTip(
  tt('s_partage_entre_telephones_7ea84a'),
  tt('s_les_deux_mains_qui_se_serrent_c_est_le_parta_d96ef7'),
);

OptionTip get tipMenu => OptionTip(
  tt('bar_menu'),
  tt('s_joueurs_tirage_du_premier_soleil_et_lune_rec_d5a8ce'),
);

OptionTip get tipLayout => OptionTip(
  tt('s_disposition_d914d2'),
  tt('s_le_soleil_et_la_lune_sont_au_centre_entre_le_93b3b6'),
);

OptionTip get tipAbandon => OptionTip(
  tt('s_abandonner_cb5a9c'),
  tt('s_le_drapeau_blanc_fait_abandonner_ce_joueur_i_582fff'),
);
