import 'package:mtg_table/domain/mana_curve.dart';
import 'package:mtg_table/l10n/tt.dart';

const deckAuditCap = 110;

enum DeckZone { commander, main, sideboard }

class ZonedDeck {
  const ZonedDeck({
    required this.commander,
    required this.main,
    required this.sideboard,
    required this.dropped,
  });

  final List<DeckLine> commander;
  final List<DeckLine> main;
  final List<DeckLine> sideboard;
  final int dropped;

  int get total =>
      _sum(commander) + _sum(main) + _sum(sideboard);

  bool get isEmpty => total == 0;
}

int _sum(List<DeckLine> lines) =>
    lines.fold<int>(0, (total, line) => total + line.count);

DeckZone? _zoneHeader(String line) {
  switch (line.toLowerCase()) {
    case 'commander':
    case 'commandant':
      return DeckZone.commander;
    case 'deck':
    case 'main':
    case 'principal':
      return DeckZone.main;
    case 'sideboard':
    case 'side':
    case 'sb':
    case 'réserve':
    case 'reserve':
      return DeckZone.sideboard;
    default:
      return null;
  }
}

DeckLine? _deckLine(String line) {
  final match = RegExp(r'^(\d+)\s*[xX]?\s+(.+)$').firstMatch(line);
  if (match != null) {
    final count = int.tryParse(match.group(1)!);
    final name = tidyCardName(match.group(2)!);
    if (count != null && count > 0 && name.isNotEmpty) {
      return DeckLine(count, name);
    }
    return null;
  }
  if (line.isEmpty) return null;
  return DeckLine(1, tidyCardName(line));
}

/// Commandant, deck et réserve. Au-delà de 110 cartes, le surplus est ignoré.
ZonedDeck parseZonedDeck(String raw) {
  final commander = <DeckLine>[];
  final main = <DeckLine>[];
  final sideboard = <DeckLine>[];
  var zone = DeckZone.main;
  var kept = 0;
  var dropped = 0;
  for (final rawLine in raw.split(RegExp(r'\r?\n'))) {
    var line = rawLine.trim();
    if (line.isEmpty || line.startsWith('//') || line.startsWith('#')) {
      continue;
    }
    line = line.replaceFirst(RegExp(r'^[-*•]\s+'), '');
    DeckZone? forced;
    final sideMark = RegExp(
      r'^(?:sb|sideboard|réserve|reserve)\s*:\s*(.+)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (sideMark != null) {
      forced = DeckZone.sideboard;
      line = sideMark.group(1)!.trim();
    }
    final header = _zoneHeader(line);
    if (header != null && forced == null) {
      zone = header;
      continue;
    }
    final parsed = _deckLine(line);
    if (parsed == null) continue;
    final room = deckAuditCap - kept;
    if (room <= 0) {
      dropped += parsed.count;
      continue;
    }
    final take = parsed.count > room ? room : parsed.count;
    dropped += parsed.count - take;
    kept += take;
    final stored = DeckLine(take, parsed.name);
    switch (forced ?? zone) {
      case DeckZone.commander:
        commander.add(stored);
      case DeckZone.main:
        main.add(stored);
      case DeckZone.sideboard:
        sideboard.add(stored);
    }
  }
  return ZonedDeck(
    commander: commander,
    main: main,
    sideboard: sideboard,
    dropped: dropped,
  );
}

class DeckAudit {
  const DeckAudit({
    required this.commanderCards,
    required this.mainCards,
    required this.sideCards,
    required this.dropped,
    required this.recognized,
    required this.unknown,
    required this.curve,
    required this.creatures,
    required this.instants,
    required this.sorceries,
    required this.artifacts,
    required this.enchantments,
    required this.planeswalkers,
    required this.ramp,
    required this.draw,
    required this.interaction,
    required this.threats,
    required this.wipes,
    required this.fixing,
    required this.rarityLine,
    required this.manaLine,
    required this.unknownNames,
    required this.offIdentity,
    required this.duplicates,
    required this.rarelyPlayed,
    required this.illegal,
    required this.portrait,
    required this.advice,
    required this.strengths,
    required this.weaknesses,
  });

  final int commanderCards;
  final int mainCards;
  final int sideCards;
  final int dropped;
  final int recognized;
  final int unknown;
  final CurveReport curve;
  final int creatures;
  final int instants;
  final int sorceries;
  final int artifacts;
  final int enchantments;
  final int planeswalkers;
  final int ramp;
  final int draw;
  final int interaction;
  final int threats;
  final int wipes;
  final int fixing;
  final String rarityLine;
  final String manaLine;
  final List<String> unknownNames;
  final List<String> offIdentity;
  final List<String> duplicates;
  final List<String> rarelyPlayed;
  final List<String> illegal;
  final String portrait;
  final List<String> advice;
  final List<String> strengths;
  final List<String> weaknesses;
}

int _count(List<CurveCard> cards, bool Function(CurveCard card) test) {
  var total = 0;
  for (final card in cards) {
    if (test(card)) total += card.count;
  }
  return total;
}

bool _littlePlayed(CurveCard card) {
  if (card.unknown || card.basic || card.land) return false;
  final rank = card.edhrecRank;
  return rank == null || rank > 15000;
}

List<String> _names(Iterable<CurveCard> cards, {int cap = 8}) {
  final names = <String>[];
  for (final card in cards) {
    if (names.length == cap) break;
    if (names.contains(card.name)) continue;
    names.add(card.name);
  }
  return names;
}

String _manaLine(CurveReport curve) {
  const labels = {
    'W': 'Blanc',
    'U': 'Bleu',
    'B': 'Noir',
    'R': 'Rouge',
    'G': 'Vert',
  };
  final parts = <String>[];
  for (final color in curveColors) {
    final pips = curve.pips[color] ?? 0;
    final sources = curve.sources[color] ?? 0;
    if (pips == 0 && sources == 0) continue;
    parts.add('${labels[color]} $sources sources / $pips symboles');
  }
  return parts.join(' · ');
}

Map<String, CurveCard> _byName(List<CurveCard> cards) {
  final totals = <String, int>{};
  final sample = <String, CurveCard>{};
  for (final card in cards) {
    final key = card.name.toLowerCase();
    totals[key] = (totals[key] ?? 0) + card.count;
    sample[key] = card;
  }
  return {
    for (final entry in sample.entries)
      entry.key: copyCount(entry.value, totals[entry.key]!),
  };
}

/// Le commandant et la réserve ne rentrent pas dans la courbe du deck.
/// Les cartes inconnues comptent dans la taille, pas dans les rôles.
DeckAudit auditDeck({
  required List<CurveCard> commander,
  required List<CurveCard> main,
  List<CurveCard> side = const [],
  required int dropped,
  CurveContext? context,
}) {
  final knownMain = [for (final card in main) if (!card.unknown) card];
  final curve = buildCurve(knownMain, context: context);
  final commanderSize = _sumCards(commander);
  final mainSize = _sumCards(main);
  final sideCards = _sumCards(side);
  final unknownCards = [for (final card in main) if (card.unknown) card];
  final unknown = _sumCards(unknownCards);
  final recognized = mainSize - unknown;
  final commanderDeck = commanderSize > 0 || mainSize >= 80;
  final creatures = _count(knownMain, (card) => card.creature);
  final ramp = _count(knownMain, (card) => card.ramp);
  final draw = _count(knownMain, (card) => card.draw);
  final interaction = _count(knownMain, (card) => card.interaction);
  final wipes = _count(knownMain, (card) => card.wipe);
  final fixing = _count(
    knownMain,
    (card) => card.land && card.produces.length >= 2,
  );
  final threats = _count(
    knownMain,
    (card) =>
        card.mv >= 6 &&
        !card.land &&
        (card.creature || (!card.ramp && !card.draw)),
  );
  final merged = _byName(main);
  final identity = <String>{
    for (final card in commander)
      if (!card.unknown) ...card.colorIdentity,
  };
  final offCards = <CurveCard>[
    for (final card in [...main, ...side])
      if (!card.unknown &&
          identity.isNotEmpty &&
          card.colorIdentity.any((color) => !identity.contains(color)))
        card,
  ];
  final duplicateCards = <CurveCard>[
    for (final card in merged.values)
      if (card.count > (commanderDeck ? 1 : 4) &&
          !card.basic &&
          !card.anyNumber &&
          !card.unknown)
        card,
  ];
  final illegalCards = <CurveCard>[
    for (final card in [...commander, ...knownMain, ...side])
      if (commanderDeck && !card.legalCommander && !card.unknown) card,
  ];
  final rareCards = <CurveCard>[
    for (final card in knownMain)
      if (_littlePlayed(card)) card,
  ];
  final deckColors = <String>{
    for (final card in [...commander, ...knownMain]) ...card.colorIdentity,
  };
  final reading = _counsel(
    commanderDeck: commanderDeck,
    commanderSize: commanderSize,
    mainSize: mainSize,
    sideCards: sideCards,
    recognized: recognized,
    unknown: unknown,
    unknownCards: unknownCards,
    curve: curve,
    creatures: creatures,
    ramp: ramp,
    draw: draw,
    interaction: interaction,
    threats: threats,
    wipes: wipes,
    fixing: fixing,
    planeswalkers: _count(knownMain, (card) => card.planeswalker),
    colors: deckColors.length,
    offCards: offCards,
    duplicateCards: duplicateCards,
    illegalCards: illegalCards,
    rareCards: rareCards,
  );
  var commons = 0;
  var uncommons = 0;
  var rares = 0;
  var mythics = 0;
  for (final card in knownMain) {
    if (card.land) continue;
    switch (card.rarity) {
      case 'common':
        commons += card.count;
      case 'uncommon':
        uncommons += card.count;
      case 'rare':
        rares += card.count;
      case 'mythic':
        mythics += card.count;
    }
  }
  final rarityLine = commons + uncommons + rares + mythics == 0
      ? ''
      : '$commons communes, $uncommons peu communes, $rares rares, $mythics mythiques';
  return DeckAudit(
    commanderCards: commanderSize,
    mainCards: mainSize,
    sideCards: sideCards,
    dropped: dropped,
    recognized: recognized,
    unknown: unknown,
    curve: curve,
    creatures: creatures,
    instants: _count(knownMain, (card) => card.instant),
    sorceries: _count(knownMain, (card) => card.sorcery),
    artifacts: _count(knownMain, (card) => card.artifact),
    enchantments: _count(knownMain, (card) => card.enchantment),
    planeswalkers: _count(knownMain, (card) => card.planeswalker),
    ramp: ramp,
    draw: draw,
    interaction: interaction,
    threats: threats,
    wipes: wipes,
    fixing: fixing,
    rarityLine: rarityLine,
    manaLine: _manaLine(curve),
    unknownNames: _names(unknownCards),
    offIdentity: _names(offCards),
    duplicates: _names(duplicateCards),
    rarelyPlayed: commanderDeck ? _names(rareCards) : const [],
    illegal: _names(illegalCards),
    portrait: reading.portrait,
    advice: reading.advice,
    strengths: reading.strengths,
    weaknesses: reading.weaknesses,
  );
}

class _Reading {
  const _Reading(this.portrait, this.advice, this.strengths, this.weaknesses);

  final String portrait;
  final List<String> advice;
  final List<String> strengths;
  final List<String> weaknesses;
}

int _landTarget(CurveReport curve, bool commanderDeck) {
  if (!commanderDeck) return curve.suggestedLands;
  final shift = ((curve.averageSpellMv - 3).clamp(-1.5, 2.0) * 2).round();
  return (37 + shift).clamp(30, 45);
}

List<String> _shortColors(CurveReport curve) {
  const labels = {
    'W': 'blanc',
    'U': 'bleu',
    'B': 'noir',
    'R': 'rouge',
    'G': 'vert',
  };
  final pipTotal = curve.pips.values.fold<int>(0, (sum, value) => sum + value);
  final sourceTotal = curve.sources.values.fold<int>(0, (sum, value) => sum + value);
  if (pipTotal == 0 || sourceTotal == 0) return const [];
  final short = <String>[];
  for (final color in curveColors) {
    final pipShare = curve.pips[color]! / pipTotal;
    final sourceShare = curve.sources[color]! / sourceTotal;
    if (pipShare >= 0.2 && sourceShare + 0.12 < pipShare) {
      short.add(labels[color]!);
    }
  }
  return short;
}

_Reading _counsel({
  required bool commanderDeck,
  required int commanderSize,
  required int mainSize,
  required int sideCards,
  required int recognized,
  required int unknown,
  required List<CurveCard> unknownCards,
  required CurveReport curve,
  required int creatures,
  required int ramp,
  required int draw,
  required int interaction,
  required int threats,
  required int wipes,
  required int fixing,
  required int planeswalkers,
  required int colors,
  required List<CurveCard> offCards,
  required List<CurveCard> duplicateCards,
  required List<CurveCard> illegalCards,
  required List<CurveCard> rareCards,
}) {
  final strengths = <String>[];
  final weaknesses = <String>[];
  final advice = <String>[];
  final sentences = <String>[];
  final average = curve.averageSpellMv;
  final avgText = average.toStringAsFixed(1);
  final target = _landTarget(curve, commanderDeck);
  final landGap = curve.lands - target;
  final shortColors = _shortColors(curve);
  final early = curve.buckets[1] + curve.buckets[2];
  final top = curve.buckets[6] + curve.buckets[7];
  final middle = curve.buckets[2] + curve.buckets[3];
  final setupHeavy = commanderDeck &&
      curve.lands >= 36 &&
      ramp >= 6 &&
      creatures < 24 &&
      curve.spells >= 20;
  final canCast = recognized > 0 &&
      landGap > -4 &&
      shortColors.isEmpty &&
      (average < 4.0 || ramp >= 6);
  final obscure = commanderDeck &&
      curve.spells > 0 &&
      rareCards.length >= 8 &&
      rareCards.length >= (curve.spells * 0.25).round();
  final illegalShape = offCards.isNotEmpty ||
      duplicateCards.isNotEmpty ||
      illegalCards.isNotEmpty;

  if (recognized == 0 && unknown > 0) {
    sentences.add(
      tt('s_aucun_nom_n_a_t_reconnu_la_taille_est_l__8128ce'),
    );
    advice.add(
      tt('s_cris_un_nom_de_carte_par_ligne_avec_le_n_545227'),
    );
  } else if (recognized > 0) {
    if (commanderSize == 1 && mainSize == 99 && unknown == 0) {
      strengths.add(tt('s_taille_de_commandant_1_99_b50317'));
    } else if (!commanderDeck && mainSize >= 58 && mainSize <= 62) {
      strengths.add(tt('s_taille_de_deck_construit_autour_de_60_ca_f24a9a'));
    }
    if (landGap.abs() <= 2 && curve.spells > 0) {
      strengths.add(tt('d_les_terrains_suivent_la_courbe_autour_de_882339', {'v0': target}));
    }
    if (commanderDeck && ramp >= 8 && ramp <= 14) {
      strengths.add(tt('d_acc_l_rations_un_bon_milieu_pour_un_comm_781144', {'v0': ramp}));
    }
    if ((commanderDeck && draw >= 8) || (!commanderDeck && draw >= 6)) {
      strengths.add(tt('d_cartes_de_pioche_le_deck_se_recharge_c72544', {'v0': draw}));
    }
    if (interaction >= (commanderDeck ? 8 : 6)) {
      strengths.add(tt('d_cartes_d_interaction_le_deck_peut_r_pond_7e60d8', {'v0': interaction}));
    }
    if (threats >= 6 || planeswalkers >= 3) {
      strengths.add(tt('s_il_y_a_de_quoi_finir_la_partie_902933'));
    }
    if (curve.spells >= 12 && middle >= (curve.spells * 0.35).round()) {
      strengths.add(tt('s_le_milieu_de_courbe_2_et_3_est_fourni_9500d3'));
    }

    if (illegalShape) {
      final bits = <String>[
        if (offCards.isNotEmpty) tt('s_des_cartes_sortent_de_l_identit_7a1884'),
        if (illegalCards.isNotEmpty) tt('s_certaines_sont_ill_gales_en_commandant_663200'),
        if (duplicateCards.isNotEmpty) tt('s_des_doublons_d_passent_la_limite_fe2a11'),
      ];
      sentences.add(
        tt('d_la_liste_n_est_pas_jouable_en_l_tat_d0dd69', {'v0': _andJoin(bits)}),
      );
    }
    if (commanderDeck && mainSize != 99 && commanderSize > 0) {
      weaknesses.add(
        tt('d_le_deck_principal_a_cartes_un_commandant_a43ae9', {'v0': mainSize}),
      );
    }
    if (sideCards > 15) {
      weaknesses.add(tt('d_la_r_serve_a_cartes_le_rep_re_habituel_e_d572fd', {'v0': sideCards}));
    }
    if (unknown > 0) {
      final shownNames = _names(unknownCards);
      final hidden = unknownCards
          .where((card) => !shownNames.contains(card.name))
          .length;
      final list = shownNames.join(', ');
      final tail = hidden > 0 ? tt('d_et_autres_noms_ae5976', {'v0': list, 'v1': hidden}) : list;
      weaknesses.add(
        tt('d_cartes_inconnues_leurs_r_les_ne_sont_pas_265fc8', {'v0': unknown, 'v1': tail}),
      );
    }
    if (offCards.isNotEmpty) {
      weaknesses.add(
        tt('d_hors_identit_du_commandant_775248', {'v0': _names(offCards).join(', ')}),
      );
    }
    if (duplicateCards.isNotEmpty) {
      final limit = commanderDeck ? 1 : 4;
      weaknesses.add(
        'Doublons au-dessus de $limit : ${_names(duplicateCards).join(', ')}.',
      );
    }
    if (illegalCards.isNotEmpty) {
      weaknesses.add(
        tt('d_interdites_ou_ill_gales_en_commandant_0cc3fd', {'v0': _names(illegalCards).join(', ')}),
      );
    }
    if (setupHeavy) {
      weaknesses.add(
        tt('d_cr_atures_pour_terrains_et_acc_l_rations_724626', {'v0': creatures, 'v1': curve.lands, 'v2': ramp}),
      );
      sentences.add(
        tt('d_le_deck_penche_vers_la_pr_paration_terra_f2410c', {'v0': curve.lands, 'v1': ramp, 'v2': draw, 'v3': creatures, 'v4': threats < 6 ? ' et $threats gros sorts' : ''}),
      );
    } else if (landGap <= -4) {
      weaknesses.add(
        tt('d_terrains_pour_une_moyenne_de_le_rep_re_e_828674', {'v0': curve.lands, 'v1': avgText, 'v2': target}),
      );
      sentences.add(
        tt('d_la_mana_est_trop_juste_pour_la_courbe_te_0e27b1', {'v0': curve.lands, 'v1': avgText, 'v2': target}),
      );
    } else if (landGap >= 4) {
      weaknesses.add(
        tt('d_terrains_soit_de_plus_que_le_rep_re_pour_1990be', {'v0': curve.lands, 'v1': landGap, 'v2': target, 'v3': avgText}),
      );
    }
    if (shortColors.isNotEmpty) {
      final label = shortColors.join(' et le ');
      weaknesses.add(
        shortColors.length == 1
            ? 'Le $label demande beaucoup de symboles et peu de sources le produisent.'
            : 'Le $label demandent beaucoup de symboles et peu de sources les produisent.',
      );
      sentences.add(
        tt('d_la_base_de_mana_ne_suit_pas_les_couleurs_766665', {'v0': shortColors.join(', ')}),
      );
    }
    if (commanderDeck && colors >= 3 && fixing < 6 && recognized >= 30 && canCast) {
      weaknesses.add(
        tt('d_couleurs_et_terrains_qui_en_produisent_a_0d9e8a', {'v0': colors, 'v1': fixing}),
      );
    }
    if (canCast && !setupHeavy && commanderDeck && ramp < 6 && recognized >= 40) {
      weaknesses.add(tt('d_peu_d_acc_l_ration_pour_un_commandant_98757e', {'v0': ramp}));
    } else if (commanderDeck && ramp > 16 && !setupHeavy) {
      weaknesses.add(
        tt('d_acc_l_rations_la_pr_paration_prend_la_pl_d3a286', {'v0': ramp}),
      );
    }
    if (canCast && draw < (commanderDeck ? 6 : 4) && recognized >= 40) {
      weaknesses.add(tt('d_peu_de_pioche_apr_s_la_mana_la_main_se_v_61c59b', {'v0': draw}));
    }
    if (canCast && interaction < (commanderDeck ? 6 : 4) && recognized >= 40) {
      weaknesses.add(
        tt('d_peu_d_interaction_une_menace_install_e_r_2a1f28', {'v0': interaction}),
      );
    }
    if (canCast &&
        recognized >= 40 &&
        threats == 0 &&
        planeswalkers == 0 &&
        !setupHeavy) {
      weaknesses.add(tt('s_aucun_sort_de_fin_de_partie_rep_r_parmi__244339'));
    }
    if (top > curve.buckets[2] &&
        curve.spells >= 12 &&
        ramp < 8 &&
        landGap > -4) {
      sentences.add(
        tt('d_la_courbe_est_lourde_plus_de_sorts_6_ou__16b1b8', {'v0': ramp}),
      );
    }
    if (curve.spells >= 15 && early == 0) {
      sentences.add(tt('s_aucun_sort_1_ou_2_le_premier_tour_ne_pos_f765b6'));
    }
    if (obscure) {
      weaknesses.add(
        tt('d_sorts_sont_peu_vus_dans_les_decks_de_com_e83a44', {'v0': rareCards.length}),
      );
      sentences.add(
        tt('d_sorts_sont_peu_vus_en_commandant_la_fr_q_ba9f7d', {'v0': rareCards.length}),
      );
    }
    for (final line in curve.advice) {
      final low = line.toLowerCase();
      if (low.contains('parties enregistrées') ||
          low.contains('games recorded') ||
          low.contains('ierakstītām') ||
          low.contains('durent longtemps') ||
          low.contains('run long') ||
          low.contains('ir garas')) {
        sentences.add(line);
      }
    }
    if (sentences.isEmpty && canCast) {
      sentences.add(
        commanderDeck
            ? tt('s_le_squelette_tient_taille_terrains_et_r__b4b5f7')
            : tt('s_le_squelette_tient_taille_terrains_et_r__dee54f'),
      );
    }
  }

  if (illegalShape) {
    final names = _names([...illegalCards, ...offCards, ...duplicateCards], cap: 4);
    advice.add(
      tt('d_commence_par_rendre_la_liste_jouable_la__3aff98', {'v0': names.join(', ')}),
    );
  }
  if (setupHeavy) {
    advice.add(
      tt('d_la_mana_est_d_j_haute_remplace_une_parti_bc6f16', {'v0': target}),
    );
    if (draw >= 10) {
      advice.add(
        tt('d_pioches_suffisent_une_pioche_de_plus_ret_b8ff36', {'v0': draw}),
      );
    }
  } else if (landGap <= -4 || shortColors.isNotEmpty) {
    final colorBit = shortColors.isEmpty
        ? ''
        : ' Ajoute d’abord des sources ${shortColors.join(' et ')}.';
    advice.add(
      tt('d_descends_des_sorts_de_6_ou_plus_vers_des_ca2a31', {'v0': target, 'v1': colorBit}),
    );
  } else if (landGap >= 4) {
    advice.add(
      tt('d_retire_environ_terrains_et_mets_des_sort_67962b', {'v0': landGap, 'v1': avgText, 'v2': target}),
    );
  }
  if (canCast && !setupHeavy && commanderDeck && ramp < 6 && recognized >= 40) {
    advice.add(
      tt('s_ajoute_des_acc_l_rations_jusqu_autour_de_7f2197'),
    );
  }
  if (canCast && interaction < (commanderDeck ? 6 : 4) && recognized >= 40) {
    advice.add(
      tt('d_ajoute_des_r_ponses_autour_de_d_truire_e_0f3f9a', {'v0': commanderDeck ? 'huit' : 'six'}),
    );
  } else if (canCast && draw < (commanderDeck ? 6 : 4) && recognized >= 40) {
    advice.add(
      tt('s_ajoute_quelques_pioches_une_fois_les_ter_204d4b'),
    );
  }
  if (canCast && wipes >= 6) {
    advice.add(
      tt('d_cartes_vident_la_table_y_compris_ton_pro_419a08', {'v0': wipes}),
    );
  }
  if (unknown >= 8 && advice.length < 4) {
    advice.add(
      tt('d_cartes_n_ont_pas_t_lues_un_nom_anglais_e_7f4907', {'v0': unknown}),
    );
  }
  if (advice.isEmpty && recognized > 0) {
    advice.add(
      tt('s_le_squelette_est_en_place_le_r_glage_sui_ce79b7'),
    );
  }
  if (strengths.isEmpty && recognized > 0 && !illegalShape) {
    strengths.add(tt('s_les_cartes_reconnues_ne_d_gagent_pas_de__81c710'));
  }
  if (sentences.isEmpty) {
    sentences.add(tt('s_la_lecture_n_a_pas_assez_de_cartes_recon_dc404f'));
  }
  return _Reading(
    sentences.join(' '),
    advice.take(4).toList(),
    strengths,
    weaknesses,
  );
}

int _sumCards(List<CurveCard> cards) =>
    cards.fold<int>(0, (total, card) => total + card.count);

String _andJoin(List<String> bits) {
  if (bits.length <= 1) return bits.join();
  if (bits.length == 2) return '${bits[0]} et ${bits[1]}';
  return '${bits.sublist(0, bits.length - 1).join(', ')} et ${bits.last}';
}
