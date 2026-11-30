import 'package:mtg_table/data/scryfall_card.dart';
import 'package:mtg_table/domain/journal_event.dart';
import 'package:mtg_table/l10n/tt.dart';

/// Moteur léger : modèles connus + reconnaissance assistée du texte simple.
/// Les interactions complexes restent à confirmer par la table.
class CardEffectEngine {
  const CardEffectEngine();

  /// Suggestions à partir d’une carte Scryfall (templates puis parseur).
  List<EffectSuggestion> suggest(ScryfallCard card) {
    final keyed = _templateFor(card.name);
    if (keyed.isNotEmpty) return keyed;

    final fromText = parseOracleEffects(card.effectText);
    if (fromText.isNotEmpty) return fromText;

    if (card.isLand) {
      return [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_terrain_jou_pas_d_effet_de_vie_d_tect_09d542'),
          confidence: 1,
        ),
      ];
    }

    return [
      EffectSuggestion(
        kind: EffectKind.noteOnly,
        amount: 0,
        scope: EffectScope.none,
        label: tt('s_effet_complexe_saisir_confirmer_manuelle_92dc4c'),
        confidence: 0.2,
      ),
    ];
  }

  /// Parseur assisté EN/FR pour pertes/gains de vie et blessures simples.
  List<EffectSuggestion> parseOracleEffects(String text) {
    if (text.trim().isEmpty) return const [];
    final normalized = text
        .replaceAll('\n', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final lower = normalized.toLowerCase();
    final out = <EffectSuggestion>[];

    void add(EffectSuggestion s) {
      // Évite les doublons grossiers.
      if (out.any((e) => e.label == s.label && e.amount == s.amount)) return;
      out.add(s);
    }

    // --- Gains de vie ---
    for (final m in RegExp(
      r'(?:you |vous )?(?:gain|gagnez?|gagne)\s+(\d+|x)\s+(?:life|points?\s+de\s+vie)',
      caseSensitive: false,
    ).allMatches(lower)) {
      final amount = _parseAmount(m.group(1)!);
      add(
        EffectSuggestion(
          kind: EffectKind.life,
          amount: amount ?? 0,
          scope: EffectScope.controller,
          label: amount == null
              ? tt('s_le_lanceur_gagne_x_pv_00a472')
              : tt('d_le_lanceur_gagne_pv_c391bc', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.85,
        ),
      );
    }

    for (final m in RegExp(
      r'(?:target player|le joueur ciblé|un joueur ciblé)\s+(?:gains?|gagne)\s+(\d+|x)\s+(?:life|points?\s+de\s+vie)',
      caseSensitive: false,
    ).allMatches(lower)) {
      final amount = _parseAmount(m.group(1)!);
      add(
        EffectSuggestion(
          kind: EffectKind.life,
          amount: amount ?? 0,
          scope: EffectScope.target,
          label: amount == null
              ? tt('s_un_joueur_gagne_x_pv_a99272')
              : tt('d_un_joueur_gagne_pv_980b48', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.8,
        ),
      );
    }

    // --- Pertes de vie ---
    for (final m in RegExp(
      r'each opponent (?:loses?|lose)\s+(\d+|x)\s+life',
      caseSensitive: false,
    ).allMatches(lower)) {
      final amount = _parseAmount(m.group(1)!);
      add(
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -(amount ?? 0),
          scope: EffectScope.opponents,
          label: amount == null
              ? tt('s_chaque_adversaire_perd_x_pv_ad59c9')
              : tt('d_chaque_adversaire_perd_pv_3621b8', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.9,
        ),
      );
    }
    for (final m in RegExp(
      r'chaque adversaire (?:perd|perdez?)\s+(\d+|x)\s+points?\s+de\s+vie',
      caseSensitive: false,
    ).allMatches(lower)) {
      final amount = _parseAmount(m.group(1)!);
      add(
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -(amount ?? 0),
          scope: EffectScope.opponents,
          label: amount == null
              ? tt('s_chaque_adversaire_perd_x_pv_ad59c9')
              : tt('d_chaque_adversaire_perd_pv_3621b8', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.9,
        ),
      );
    }

    for (final m in RegExp(
      r'each player (?:loses?|lose)\s+(\d+|x)\s+life',
      caseSensitive: false,
    ).allMatches(lower)) {
      final amount = _parseAmount(m.group(1)!);
      add(
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -(amount ?? 0),
          scope: EffectScope.eachPlayer,
          label: amount == null
              ? tt('s_chaque_joueur_perd_x_pv_4cc0b2')
              : tt('d_chaque_joueur_perd_pv_6a7897', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.85,
        ),
      );
    }
    for (final m in RegExp(
      r'chaque joueur (?:perd|perdez?)\s+(\d+|x)\s+points?\s+de\s+vie',
      caseSensitive: false,
    ).allMatches(lower)) {
      final amount = _parseAmount(m.group(1)!);
      add(
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -(amount ?? 0),
          scope: EffectScope.eachPlayer,
          label: amount == null
              ? tt('s_chaque_joueur_perd_x_pv_4cc0b2')
              : tt('d_chaque_joueur_perd_pv_6a7897', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.85,
        ),
      );
    }

    for (final m in RegExp(
      r'(?:target (?:player|opponent)|le joueur ciblé|un adversaire ciblé|target creature or player|any target)\s+(?:loses?|lose|perd)\s+(\d+|x)\s+(?:life|points?\s+de\s+vie)',
      caseSensitive: false,
    ).allMatches(lower)) {
      final amount = _parseAmount(m.group(1)!);
      add(
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -(amount ?? 0),
          scope: EffectScope.target,
          label: amount == null
              ? tt('s_la_cible_perd_x_pv_97d324')
              : tt('d_la_cible_perd_pv_9bfc88', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.8,
        ),
      );
    }

    for (final m in RegExp(
      r'(?:you |vous )?(?:lose|loses|perdez?|perd)\s+(\d+|x)\s+(?:life|points?\s+de\s+vie)',
      caseSensitive: false,
    ).allMatches(lower)) {
      // Ignore si déjà couvert par "each opponent/player".
      if (lower.contains('each opponent') ||
          lower.contains('chaque adversaire') ||
          lower.contains('each player') ||
          lower.contains('chaque joueur') ||
          lower.contains('target player') ||
          lower.contains('joueur ciblé')) {
        continue;
      }
      final amount = _parseAmount(m.group(1)!);
      add(
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -(amount ?? 0),
          scope: EffectScope.controller,
          label: amount == null
              ? tt('s_le_lanceur_perd_x_pv_1bde37')
              : tt('d_le_lanceur_perd_pv_c023d2', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.75,
        ),
      );
    }

    // --- Blessures / damage ---
    for (final m in RegExp(
      r'(?:deals?|deal|inflige|infligent)\s+(\d+|x)\s+(?:damage|blessures?)',
      caseSensitive: false,
    ).allMatches(lower)) {
      final amount = _parseAmount(m.group(1)!);
      final toOpponents =
          lower.contains('each opponent') || lower.contains('chaque adversaire');
      final toEach =
          lower.contains('each player') || lower.contains('chaque joueur');
      add(
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -(amount ?? 0),
          scope: toOpponents
              ? EffectScope.opponents
              : toEach
              ? EffectScope.eachPlayer
              : EffectScope.target,
          label: amount == null
              ? tt('s_inflige_x_blessures_e9377e')
              : tt('d_inflige_blessures_pv_dc7f77', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.7,
        ),
      );
    }

    // Poison
    for (final m in RegExp(
      r'(\d+|x)\s+poison\s+(?:counter|marqueurs?)',
      caseSensitive: false,
    ).allMatches(lower)) {
      final amount = _parseAmount(m.group(1)!);
      add(
        EffectSuggestion(
          kind: EffectKind.poison,
          amount: amount ?? 0,
          scope: EffectScope.target,
          label: amount == null
              ? tt('s_x_marqueurs_poison_121010')
              : tt('d_marqueur_s_poison_a43e14', {'v0': amount}),
          needsAmount: amount == null,
          confidence: 0.75,
        ),
      );
    }

    return out;
  }

  /// Résout les suggestions en deltas concrets (après choix des cibles / montants).
  List<AppliedDelta> resolveDeltas({
    required EffectSuggestion suggestion,
    required String controllerId,
    required List<String> allPlayerIds,
    required List<String> targetIds,
    required int resolvedAmount,
    String? commanderId,
    bool asCommanderDamage = false,
  }) {
    if (suggestion.kind == EffectKind.noteOnly) return const [];

    List<String> recipients;
    switch (suggestion.scope) {
      case EffectScope.controller:
        recipients = [controllerId];
      case EffectScope.opponents:
        recipients = [
          for (final id in allPlayerIds)
            if (id != controllerId) id,
        ];
      case EffectScope.eachPlayer:
        recipients = [...allPlayerIds];
      case EffectScope.target:
        recipients = [...targetIds];
      case EffectScope.none:
        return const [];
    }
    if (recipients.isEmpty) return const [];

    if (suggestion.kind == EffectKind.poison) {
      final n = suggestion.needsAmount
          ? resolvedAmount.abs()
          : (suggestion.amount == 0
                ? resolvedAmount.abs()
                : suggestion.amount.abs());
      return [
        for (final id in recipients)
          AppliedDelta(playerId: id, lifeDelta: 0, poisonDelta: n),
      ];
    }

    final signed = _signedLife(suggestion, resolvedAmount);

    if (asCommanderDamage &&
        commanderId != null &&
        signed < 0) {
      return [
        for (final id in recipients)
          AppliedDelta(
            playerId: id,
            lifeDelta: 0,
            commanderId: commanderId,
            commanderDamageDelta: -signed,
          ),
      ];
    }

    return [
      for (final id in recipients)
        AppliedDelta(playerId: id, lifeDelta: signed),
    ];
  }

  static const _gainWords = ['gagne', 'gain', 'iegūst', 'uzvar'];
  static const _lossWords = ['perd', 'lose', 'zaudē', 'blessure', 'damage', 'bojāj', 'inflige', 'deals', 'nodara'];

  int _signedLife(EffectSuggestion suggestion, int resolvedAmount) {
    final label = suggestion.label.toLowerCase();
    final mag = suggestion.needsAmount || suggestion.amount == 0
        ? resolvedAmount.abs()
        : suggestion.amount.abs();
    if (suggestion.amount < 0) return -mag;
    if (suggestion.amount > 0) return mag;
    if (_gainWords.any(label.contains)) return mag;
    if (_lossWords.any(label.contains)) {
      return -mag;
    }
    return -mag;
  }

  int? _parseAmount(String raw) {
    final t = raw.trim().toLowerCase();
    if (t == 'x') return null;
    return int.tryParse(t);
  }

  List<EffectSuggestion> _templateFor(String name) {
    final key = name.toLowerCase().trim();
    final templates = <String, List<EffectSuggestion>>{
      'lightning bolt': [
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -3,
          scope: EffectScope.target,
          label: tt('s_inflige_3_blessures_une_cible_90ef4a'),
          confidence: 1,
        ),
      ],
      'shock': [
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -2,
          scope: EffectScope.target,
          label: tt('s_inflige_2_blessures_une_cible_34b63c'),
          confidence: 1,
        ),
      ],
      'lava spike': [
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -3,
          scope: EffectScope.target,
          label: tt('s_inflige_3_blessures_un_joueur_4e1969'),
          confidence: 1,
        ),
      ],
      'gray merchant of asphodel': [
        EffectSuggestion(
          kind: EffectKind.life,
          amount: 0,
          scope: EffectScope.opponents,
          label: tt('s_chaque_adversaire_perd_x_pv_d_votion_au__9e1200'),
          needsAmount: true,
          confidence: 0.95,
        ),
        EffectSuggestion(
          kind: EffectKind.life,
          amount: 0,
          scope: EffectScope.controller,
          label: tt('s_lanceur_gagne_autant'),
          needsAmount: true,
          confidence: 0.95,
        ),
      ],
      'exsanguinate': [
        EffectSuggestion(
          kind: EffectKind.life,
          amount: 0,
          scope: EffectScope.opponents,
          label: tt('s_chaque_adversaire_perd_x_pv_ad59c9'),
          needsAmount: true,
          confidence: 1,
        ),
        EffectSuggestion(
          kind: EffectKind.life,
          amount: 0,
          scope: EffectScope.controller,
          label: tt('s_vous_gagnez_la_somme'),
          needsAmount: true,
          confidence: 0.9,
        ),
      ],
      'toxic deluge': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_x_x_jusqu_la_fin_du_tour_cr_atures_manue_cb52d7'),
          confidence: 0.5,
        ),
      ],
      'swords to plowshares': [
        EffectSuggestion(
          kind: EffectKind.life,
          amount: 0,
          scope: EffectScope.target,
          label: tt('s_le_contr_leur_de_la_cr_ature_gagne_autan_d33b77'),
          needsAmount: true,
          confidence: 0.85,
        ),
      ],
      'path to exile': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_exile_la_cr_ature_son_contr_leur_peut_ch_7cbd56'),
          confidence: 0.6,
        ),
      ],
      'sol ring': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_artefact_de_mana_journal_seulement_fc9c5f'),
          confidence: 1,
        ),
      ],
      'feed the swarm': [
        EffectSuggestion(
          kind: EffectKind.life,
          amount: 0,
          scope: EffectScope.controller,
          label: tt('s_vous_perdez_autant_de_points_de_vie_que__cf0d51'),
          needsAmount: true,
          confidence: 0.85,
        ),
      ],
      'vampiric tutor': [
        const EffectSuggestion(
          kind: EffectKind.life,
          amount: -2,
          scope: EffectScope.controller,
          label: 'Vous perdez 2 PV',
          confidence: 1,
        ),
      ],
      'demonic tutor': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_recherche_de_carte_journal_seulement_66c888'),
          confidence: 1,
        ),
      ],
      'fracture': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_d_truit_artefact_ou_enchantement_journal_55d9ef'),
          confidence: 0.7,
        ),
      ],
      'generous gift': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_d_truit_permanent_jeton_3_3_journal_6e0dd9'),
          confidence: 0.7,
        ),
      ],
      'beast within': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_d_truit_permanent_jeton_3_3_journal_6e0dd9'),
          confidence: 0.7,
        ),
      ],
      'aetherflux reservoir': [
        EffectSuggestion(
          kind: EffectKind.life,
          amount: -50,
          scope: EffectScope.target,
          label: tt('s_payer_50_pv_50_blessures_une_cible_8c542a'),
          confidence: 0.9,
        ),
      ],
      'deflecting swat': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_change_la_cible_d_un_sort_journal_cb8d37'),
          confidence: 0.5,
        ),
      ],
      'fierce guardianship': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_contrecarre_un_sort_non_cr_ature_journal_7131e7'),
          confidence: 0.6,
        ),
      ],
      'deadly rollick': [
        EffectSuggestion(
          kind: EffectKind.noteOnly,
          amount: 0,
          scope: EffectScope.none,
          label: tt('s_exile_une_cr_ature_journal_58d752'),
          confidence: 0.6,
        ),
      ],
    };

    // Alias FR courants
    final aliases = <String, String>{
      'éclair': 'lightning bolt',
      'foudre': 'lightning bolt',
      'choc': 'shock',
      'pointe de lave': 'lava spike',
      'marchand gris d\'asphodèle': 'gray merchant of asphodel',
      'exsangue': 'exsanguinate',
      'déluge toxique': 'toxic deluge',
      'épées en socs de charrue': 'swords to plowshares',
      'voie de l\'exil': 'path to exile',
      'anneau solaire': 'sol ring',
      'nourrir l\'essaim': 'feed the swarm',
      'précepteur vampirique': 'vampiric tutor',
      'précepteur démoniaque': 'demonic tutor',
    };

    final resolved = aliases[key] ?? key;
    return templates[resolved] ?? const [];
  }
}

const cardEffectEngine = CardEffectEngine();
