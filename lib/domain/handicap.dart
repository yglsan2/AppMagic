import 'package:mtg_table/l10n/tt.dart';
/// Handicaps pour équilibrer des decks de niveaux différents.
///
/// Les paliers sont des raccourcis. La valeur réelle est toujours
/// [handicapLifeDelta] (PV), librement personnalisable.
/// Le seuil de commandant (21) reste inchangé.
enum DeckBracket {
  precon,
  budget,
  fair,
  strong,
  cedh,

  /// Valeur libre fixée par la table.
  custom,
}

extension DeckBracketX on DeckBracket {
  /// Points de handicap (−2 … +2) pour les paliers prédéfinis.
  int get handicapPoints => switch (this) {
    DeckBracket.precon => 2,
    DeckBracket.budget => 1,
    DeckBracket.fair => 0,
    DeckBracket.strong => -1,
    DeckBracket.cedh => -2,
    DeckBracket.custom => 0,
  };

  /// PV suggérés par le palier (hors personnalisé).
  int get suggestedLifeDelta =>
      this == DeckBracket.custom ? 0 : handicapPoints * lifePerHandicapPoint;

  String get label => switch (this) {
    DeckBracket.precon => tt('s_preconstruit_62e16b'),
    DeckBracket.budget => tt('s_petit_budget_ac2dd1'),
    DeckBracket.fair => tt('s_equilibre_009928'),
    DeckBracket.strong => tt('s_optimise_74ec3f'),
    DeckBracket.cedh => tt('s_competitif_cedh_c62169'),
    DeckBracket.custom => tt('format_custom_label'),
  };

  String get help => switch (this) {
    DeckBracket.precon =>
      tt('s_deck_pret_a_jouer_ou_tres_tranquille_10_poin_1f7936'),
    DeckBracket.budget =>
      tt('s_deck_modeste_5_points_de_vie_31cac4'),
    DeckBracket.fair =>
      tt('s_meme_niveau_que_la_table_aucun_bonus_ni_malu_35bb79'),
    DeckBracket.strong =>
      tt('s_deck_tres_optimise_5_points_de_vie_pour_reeq_ec57bc'),
    DeckBracket.cedh =>
      tt('s_deck_de_tournoi_souvent_tres_cher_10_points_6717d1'),
    DeckBracket.custom =>
      tt('s_valeur_libre_reglez_le_bonus_ou_malus_de_pv_7d71e6'),
  };

  String detailFor(int lifeDelta) {
    if (this == DeckBracket.custom) {
      return tt('d2_personnalise_formatlifedelta_lifedelta_p_693055', {'v0': formatLifeDelta(lifeDelta)});
    }
    return switch (this) {
      DeckBracket.precon => tt('s_2_pts_10_pv_preconstruit_3519cc'),
      DeckBracket.budget => tt('s_1_pt_5_pv_petit_budget_4e0c5c'),
      DeckBracket.fair => tt('s_0_table_au_meme_niveau_d98148'),
      DeckBracket.strong => tt('s_1_pt_5_pv_deck_optimise_25f660'),
      DeckBracket.cedh => tt('s_2_pts_10_pv_competitif_cedh_70a7cf'),
      DeckBracket.custom => tt('d2_personnalise_formatlifedelta_lifedelta_p_693055', {'v0': formatLifeDelta(lifeDelta)}),
    };
  }

  String chipLabel(int lifeDelta) {
    if (this == DeckBracket.custom) {
      return tt('d_perso_d8ce49', {'v0': formatLifeDelta(lifeDelta)});
    }
    return '$label ${formatLifeDelta(suggestedLifeDelta)}';
  }
}

/// 1 point de handicap = 5 PV sur les raccourcis.
const lifePerHandicapPoint = 5;

/// Plage libre de bonus / malus de PV.
const handicapLifeMin = -30;
const handicapLifeMax = 30;

DeckBracket deckBracketFromName(String? name) {
  return DeckBracket.values.firstWhere(
    (b) => b.name == name,
    orElse: () => DeckBracket.fair,
  );
}

int clampHandicapLife(int value) => value.clamp(handicapLifeMin, handicapLifeMax);

/// @Deprecated — alias de [clampHandicapLife] pour anciennes API.
int clampFineTune(int value) => clampHandicapLife(value);

String formatLifeDelta(int delta) {
  if (delta == 0) return '±0';
  if (delta > 0) return '+$delta';
  return '$delta';
}

/// Retrouve le palier qui correspond exactement à un delta, sinon [custom].
DeckBracket bracketMatchingLifeDelta(int lifeDelta) {
  for (final bracket in DeckBracket.values) {
    if (bracket == DeckBracket.custom) continue;
    if (bracket.suggestedLifeDelta == lifeDelta) return bracket;
  }
  return DeckBracket.custom;
}

/// Vie de départ effective pour un joueur.
int effectiveStartingLife({
  required int baseLife,
  required bool handicapsEnabled,
  required int lifeDelta,
}) {
  if (!handicapsEnabled) return baseLife;
  return (baseLife + clampHandicapLife(lifeDelta)).clamp(1, 200);
}
