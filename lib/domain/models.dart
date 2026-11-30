import 'package:mtg_table/domain/handicap.dart';
import 'package:mtg_table/l10n/app_lang.dart';
import 'package:mtg_table/domain/planar_decks.dart';
import 'package:mtg_table/l10n/tt.dart';

enum MatchFormat {
  commander,
  treachery,
  duel,
  brawl,
  constructed,
  limited,
  twoHeaded,
  oathbreaker,
  jumpstart,
  custom,
}

enum TreacheryRole { none, leader, guardian, assassin, traitor }

enum DayState { unset, day, night }

enum ViewMode { auto, table, list, focus }

/// Rendu des points, de la défaite et de la victoire.
/// Souffrance du joueur. Standard : une cendre grise, sans couleur.
enum CastTone {
  aucune,
  standard,
  faille,
  sceau,
  nova,
  pilier,
  blanc,
  bleu,
  noir,
  rouge,
  vert,
  teinte,
}

enum FinaleStyle {
  mythic,
  lotus,
  carbon,
  arena,
  seal,
  lean,
  still,
  blanc,
  noir,
  bleu,
  vert,
  rouge,
  teinte,
}

/// Quelle partie du profil est ouverte.
/// [own] : mes pertes et les commandants reçus.
/// [foes] : points et commandants infligés aux adversaires.
/// [both] : les deux, rien n’est rangé.
enum ScorePane { own, both, foes }

String scorePaneLabel(ScorePane pane) => switch (pane) {
  ScorePane.own => 'Mes pertes',
  ScorePane.both => tt('score_pane_both'),
  ScorePane.foes => 'Adversaires',
};

String playerNameKey(String name) => name.trim().toLowerCase();

/// Marqueur neutre de langue stocké à la place d'un nom de joueur par défaut.
/// Le nom affiché est résolu à la volée : il suit toujours la langue courante.
const defaultPlayerMarker = '@joueur:';

/// Marqueur neutre pour un nom de commandant par défaut (« @cmd: » ou « @cmd:2 »).
const defaultCommanderMarker = '@cmd:';

/// Numéro du nom par défaut ([defaultPlayerMarker] ou ancien nom localisé
/// « Joueur 3 » / « Player 3 » / « Spēlētājs 3 »), sinon null.
String? defaultPlayerNumber(String name) {
  final t = name.trim();
  if (t.startsWith(defaultPlayerMarker)) {
    return t.substring(defaultPlayerMarker.length);
  }
  final m = RegExp(r'^(?:joueur|player|spēlētājs)\s*(\d+)$', caseSensitive: false)
      .firstMatch(t);
  return m?.group(1);
}

/// Nom de joueur stocké : tout nom par défaut devient le marqueur neutre,
/// un pseudo personnalisé est conservé tel quel.
String normalizePlayerName(String name) {
  final n = defaultPlayerNumber(name);
  return n == null ? name : '$defaultPlayerMarker$n';
}

/// Nom affiché : résout le marqueur (ou un ancien nom localisé) dans la
/// langue courante.
String displayPlayerName(String name) {
  final n = defaultPlayerNumber(name);
  if (n == null) return name;
  return tt('d_player_n', {'n': n});
}

final RegExp _embeddedNamePattern = RegExp(
  r'\b(?:joueur|player|spēlētājs)\s*(\d+)\b',
  caseSensitive: false,
);

/// Re-traduit dans un texte composé les noms par défaut embarqués
/// (« Joueur 2 » -> « Player 2 », « Cdt 2 » -> « Cdr 2 », « Commandant » -> ...).
String translateEmbeddedNames(String text) {
  var out = text.replaceAllMapped(
    RegExp(RegExp.escape(defaultPlayerMarker) + r'(\d+)\b'),
    (m) => tt('d_player_n', {'n': m.group(1)!}),
  );
  out = out.replaceAllMapped(
    RegExp(RegExp.escape(defaultCommanderMarker) + r'(\d*)\b'),
    (m) {
      final n = m.group(1)!;
      return n.isEmpty ? tt('setup_default_commander') : tt('d_cdt_n', {'n': n});
    },
  );
  out = out.replaceAllMapped(_embeddedNamePattern, (m) {
    return tt('d_player_n', {'n': m.group(1)!});
  });
  out = out.replaceAllMapped(
    RegExp(r'\b(?:cdt|cdr|kmd)\s*(\d+)\b', caseSensitive: false),
    (m) => tt('d_cdt_n', {'n': m.group(1)!}),
  );
  out = out.replaceAllMapped(
    RegExp(r'\b(?:commandant|komandieris)\b', caseSensitive: false),
    (_) => tt('setup_default_commander'),
  );
  return out;
}

/// Nom de commandant stocké : nom par défaut -> marqueur neutre, pseudo conservé.
String normalizeCommanderName(String name) {
  final t = name.trim();
  if (t.startsWith(defaultCommanderMarker)) return t;
  final m = RegExp(r'^(?:cdt|cdr|kmd)\s*(\d+)$', caseSensitive: false).firstMatch(t);
  if (m != null) return '$defaultCommanderMarker${m.group(1)}';
  if (RegExp(r'^(?:commandant|komandieris)$', caseSensitive: false).hasMatch(t)) {
    return defaultCommanderMarker;
  }
  return name;
}

/// Nom de commandant par défaut (« Commandant », « Cdt 2 ») re-traduit.
/// (« commander » anglais exclu volontairement : trop proche des textes de cartes.)
String displayCommanderName(String name) {
  final t = name.trim();
  if (t.startsWith(defaultCommanderMarker)) {
    final n = t.substring(defaultCommanderMarker.length);
    return n.isEmpty ? tt('setup_default_commander') : tt('d_cdt_n', {'n': n});
  }
  final m = RegExp(r'^(?:cdt|cdr|kmd)\s*(\d+)$', caseSensitive: false)
      .firstMatch(t);
  if (m != null) return tt('d_cdt_n', {'n': m.group(1)!});
  if (RegExp(r'^(?:commandant|komandieris)$', caseSensitive: false).hasMatch(t)) {
    return tt('setup_default_commander');
  }
  return name;
}


/// Mode de chronométrage.
enum TimerMode {
  /// Compteur de tour simple + alerte (turnAlertSeconds).
  alert,
  /// Banque de temps par joueur (chess clock).
  chess,
}

enum Stat {
  poison,
  energy,
  experience,
  rad,
  speed,
  treasure,
  storm,
  clue,
  food,
  blood,
  trail,
  gold,
  powerstone,
  signature,
}

/// Du plus suivi au plus rare. Tout est encore dans les règles
/// (septembre 2026) : rien de cette liste n’a été retiré.
const statPlayOrder = <Stat>[
  Stat.poison,
  Stat.treasure,
  Stat.energy,
  Stat.experience,
  Stat.storm,
  Stat.clue,
  Stat.food,
  Stat.blood,
  Stat.trail,
  Stat.gold,
  Stat.powerstone,
  Stat.rad,
  Stat.speed,
  Stat.signature,
];

const manaKeys = ['W', 'U', 'B', 'R', 'G', 'C'];

/// W U B R G, dans l’ordre, sans doublon. Le C incolore n’entre pas dans les effets.
List<String> manaInkList(Iterable<Object?> raw) {
  const order = ['W', 'U', 'B', 'R', 'G'];
  final got = <String>{};
  for (final item in raw) {
    if (item is! String) continue;
    final key = item.trim().toUpperCase();
    if (order.contains(key)) got.add(key);
  }
  return [for (final key in order) if (got.contains(key)) key];
}

/// Ancien paquet de démo — conservé pour compat lecture sessions.
final defaultPlaneNames = [
  tt('s_rivage_des_lanternes_6cbf41'),
  'Bois murmurant',
  tt('s_citadelle_brisee_20cc37'),
  'Sables miroir',
  tt('s_tourbiere_pale_c9dd31'),
  tt('s_crete_de_foudre_7bf396'),
  tt('s_archipel_voile_43053c'),
  tt('s_bibliotheque_noyee_c503b1'),
  tt('s_necropole_calme_33e490'),
  tt('s_bazar_des_ombres_96d0da'),
  tt('s_jardin_de_verre_124df1'),
  'Forges endormies',
];

/// Plus que les 10 places des compteurs qui relient les téléphones.
const maxTablePlayers = 12;

class FormatInfo {
  const FormatInfo({
    required this.format,
    required this.label,
    required this.detail,
    required this.help,
    required this.startingLife,
    required this.commanderDamage,
    required this.commanderTax,
    required this.sharedLife,
    required this.defaultPlayers,
    this.minPlayers = 1,
    this.maxPlayers = maxTablePlayers,
  });

  final MatchFormat format;
  /// Libellé FR (éventuellement avec nom EN entre parenthèses).
  final String label;
  final String detail;
  /// Texte long pour bulle / dialogue d’aide.
  final String help;
  final int startingLife;
  final bool commanderDamage;
  final bool commanderTax;
  final bool sharedLife;
  final int defaultPlayers;
  /// Borne basse du sélecteur de sièges (incluse).
  final int minPlayers;
  /// Borne haute du sélecteur de sièges (incluse).
  final int maxPlayers;

  bool get fixedPlayerCount => minPlayers == maxPlayers;
}

final formatCatalog = <FormatInfo>[
  FormatInfo(
    format: MatchFormat.commander,
    label: 'Commander (EDH)',
    detail: tt('format_commander_detail'),
    help:
        tt('s_un_commandant_et_un_deck_de_100_cartes_chacu_5afa24'),
    startingLife: 40,
    commanderDamage: true,
    commanderTax: true,
    sharedLife: false,
    defaultPlayers: 4,
    minPlayers: 2,
    maxPlayers: maxTablePlayers,
  ),
  FormatInfo(
    format: MatchFormat.treachery,
    label: tt('format_treachery_label'),
    detail: tt('format_treachery_detail'),
    help:
        tt('s_commander_avec_des_roles_secrets_chef_gardie_7e7293'),
    startingLife: 40,
    commanderDamage: true,
    commanderTax: true,
    sharedLife: false,
    defaultPlayers: 5,
    minPlayers: 3,
    maxPlayers: maxTablePlayers,
  ),
  FormatInfo(
    format: MatchFormat.duel,
    label: 'Duel Commander',
    detail: tt('format_duel_detail'),
    help:
        tt('s_le_face_a_face_toujours_deux_joueurs_20_poin_47ef22'),
    startingLife: 20,
    commanderDamage: false,
    commanderTax: true,
    sharedLife: false,
    defaultPlayers: 2,
    minPlayers: 2,
    maxPlayers: 2,
  ),
  FormatInfo(
    format: MatchFormat.brawl,
    label: 'Bagarre (Brawl)',
    detail: tt('format_brawl_detail'),
    help:
        tt('s_un_commandant_et_un_deck_plus_petit_souvent_17bcf0'),
    startingLife: 25,
    commanderDamage: true,
    commanderTax: true,
    sharedLife: false,
    defaultPlayers: 2,
  ),
  FormatInfo(
    format: MatchFormat.constructed,
    label: tt('format_constructed_label'),
    detail: tt('format_constructed_detail'),
    help:
        tt('s_standard_moderne_pioneer_legacy_le_deck_est_ebb719'),
    startingLife: 20,
    commanderDamage: false,
    commanderTax: false,
    sharedLife: false,
    defaultPlayers: 2,
  ),
  FormatInfo(
    format: MatchFormat.limited,
    label: tt('format_limited_label'),
    detail: tt('format_limited_detail'),
    help:
        tt('s_draft_ou_scelle_le_deck_se_monte_sur_place_a_153643'),
    startingLife: 20,
    commanderDamage: false,
    commanderTax: false,
    sharedLife: false,
    defaultPlayers: 2,
  ),
  FormatInfo(
    format: MatchFormat.twoHeaded,
    label: tt('format_2hg_label'),
    detail: tt('format_2hg_detail'),
    help:
        tt('s_deux_equipes_de_deux_chaque_equipe_a_un_seul_73a207'),
    startingLife: 30,
    commanderDamage: true,
    commanderTax: true,
    sharedLife: true,
    defaultPlayers: 4,
  ),
  FormatInfo(
    format: MatchFormat.oathbreaker,
    label: 'Briseur de serment (Oathbreaker)',
    detail: tt('format_oathbreaker_detail'),
    help:
        tt('s_chaque_joueur_a_un_planeswalker_comme_co_eb0250'),
    startingLife: 20,
    commanderDamage: true,
    commanderTax: true,
    sharedLife: false,
    defaultPlayers: 4,
  ),
  FormatInfo(
    format: MatchFormat.jumpstart,
    label: 'Jumpstart',
    detail: tt('format_jumpstart_detail'),
    help:
        tt('s_deux_decks_jumpstart_prefabriques_melanges_e_a12a87'),
    startingLife: 40,
    commanderDamage: false,
    commanderTax: false,
    sharedLife: false,
    defaultPlayers: 2,
    minPlayers: 2,
    maxPlayers: 2,
  ),
  FormatInfo(
    format: MatchFormat.custom,
    label: tt('format_custom_label'),
    detail: tt('format_custom_detail'),
    help:
        tt('s_tout_se_regle_a_la_main_points_de_vie_degats_f9f486'),
    startingLife: 40,
    commanderDamage: true,
    commanderTax: true,
    sharedLife: false,
    defaultPlayers: 4,
  ),
];

FormatInfo formatInfo(MatchFormat format) {
  return formatCatalog.firstWhere((info) => info.format == format);
}

/// Label traduit d'un format archivé (stocké comme nom d'enum : « commander »).
String archivedFormatLabel(String formatName) {
  final format = MatchFormat.values.firstWhere(
    (f) => f.name == formatName,
    orElse: () => MatchFormat.commander,
  );
  return formatInfo(format).label;
}

/// 10 par défaut. En Géant à deux têtes, ce 10 officiel n’existe pas :
/// le seuil est 15, sauf si la table a choisi un autre nombre.
int poisonThresholdFor(MatchFormat format, int configured) {
  final value = configured.clamp(1, 30);
  if (format == MatchFormat.twoHeaded && value == 10) return 15;
  return value;
}

int _idSeq = 0;

String newId(String prefix) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_idSeq++}';

int asInt(Object? value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return fallback;
}

Map<String, int> intMap(Object? raw) {
  if (raw is! Map) return {};
  return raw.map((key, value) => MapEntry('$key', asInt(value)));
}

class Commander {
  Commander({
    required this.id,
    required this.name,
    this.casts = 0,
    this.artUrl,
  });

  final String id;
  String name;
  int casts;
  String? artUrl;

  int get tax => casts * 2;

  Commander clone() => Commander(
    id: id,
    name: name,
    casts: casts,
    artUrl: artUrl,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'casts': casts,
    if (artUrl != null) 'artUrl': artUrl,
  };

  factory Commander.fromJson(Map<String, dynamic> json) {
    return Commander(
      id: json['id'] as String? ?? newId('cmd'),
      name: normalizeCommanderName(json['name'] as String? ?? tt('setup_default_commander')),
      casts: asInt(json['casts']),
      artUrl: json['artUrl'] as String?,
    );
  }
}

class NamedCounter {
  NamedCounter({required this.id, required this.name, this.value = 0});

  final String id;
  String name;
  int value;

  NamedCounter clone() => NamedCounter(id: id, name: name, value: value);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'value': value};

  factory NamedCounter.fromJson(Map<String, dynamic> json) {
    return NamedCounter(
      id: json['id'] as String? ?? newId('cnt'),
      name: json['name'] as String? ?? 'Suivi',
      value: asInt(json['value']),
    );
  }
}

class Player {
  Player({
    required this.id,
    required this.name,
    required this.color,
    this.inks = const [],
    this.cast = CastTone.standard,
    required this.life,
    required this.mana,
    List<Commander>? commanders,
    Map<String, int>? damageTaken,
    Map<String, int>? lifeDrainedByCommander,
    List<NamedCounter>? custom,
    this.poison = 0,
    this.energy = 0,
    this.experience = 0,
    this.rad = 0,
    this.speed = 0,
    this.treasure = 0,
    this.storm = 0,
    this.clue = 0,
    this.food = 0,
    this.blood = 0,
    this.trail = 0,
    this.gold = 0,
    this.powerstone = 0,
    this.signatureCasts = 0,
    this.signatureName = '',
    this.blessing = false,
    this.ring = 0,
    this.dungeonId,
    this.roomId,
    this.speedGainTurn = -1,
    this.bountyIndex = -1,
    this.conceded = false,
    this.treacheryRole = TreacheryRole.none,
    this.treacheryRevealed = false,
    this.deckBracket = DeckBracket.fair,
    int? handicapLifeDelta,
    this.panelArtUrl,
    this.clockBankMs = 0,
    this.timeSpentMs = 0,
  }) : handicapLifeDelta = clampHandicapLife(
         handicapLifeDelta ?? deckBracket.suggestedLifeDelta,
       ),
       commanders = commanders ?? [],
       damageTaken = damageTaken ?? {},
       lifeDrainedByCommander = lifeDrainedByCommander ?? {},
       custom = custom ?? [];

  final String id;
  String name;
  int color;
  /// Couleurs de mana du joueur : W U B R G. Vide : pas de teinte forcée.
  List<String> inks;

  /// Animations de ce joueur quand on le touche.
  CastTone cast;
  int life;
  /// Illustration plein panneau (Scryfall) — sinon art du 1er commandant.
  String? panelArtUrl;
  /// Banque chess clock restante (ms). Peut être négative si le tour a débordé.
  int clockBankMs;
  /// Temps de jeu accumulé sur ses tours (ms).
  int timeSpentMs;
  List<Commander> commanders;

  String? get displayArtUrl {
    if (panelArtUrl != null && panelArtUrl!.isNotEmpty) return panelArtUrl;
    for (final commander in commanders) {
      if (commander.artUrl != null && commander.artUrl!.isNotEmpty) {
        return commander.artUrl;
      }
    }
    return null;
  }
  Map<String, int> damageTaken;
  /// PV réellement retirés via le suivi de commandant (évite de « créer » de la vie en corrigeant).
  Map<String, int> lifeDrainedByCommander;
  int poison;
  int energy;
  int experience;
  int rad;
  int speed;
  int treasure;
  int storm;
  int clue;
  int food;
  int blood;
  int trail;
  int gold;
  int powerstone;
  int signatureCasts;
  String signatureName;

  /// Nom affiché du sort signature (repli traduit si vide).
  String get signatureLabel =>
      signatureName.isEmpty ? tt('s_sort_signature_b13c73') : signatureName;
  bool blessing;
  int ring;
  String? dungeonId;
  String? roomId;
  /// Tour où la vitesse a déjà monté. −1 : pas encore ce tour.
  int speedGainTurn;
  /// Contrat de prime de ce joueur. −1 : pas de prime.
  int bountyIndex;
  bool conceded;
  TreacheryRole treacheryRole;
  bool treacheryRevealed;
  /// Libellé du palier (raccourci ou [DeckBracket.custom]).
  DeckBracket deckBracket;
  /// Bonus / malus de PV de départ (−30…+30) — source de vérité.
  int handicapLifeDelta;
  Map<String, int> mana;
  List<NamedCounter> custom;

  int handicapDelta(bool enabled) {
    if (!enabled) return 0;
    return clampHandicapLife(handicapLifeDelta);
  }

  int startingLifeFor(Game game) {
    return effectiveStartingLife(
      baseLife: game.startingLife,
      handicapsEnabled: game.handicapsEnabled,
      lifeDelta: handicapLifeDelta,
    );
  }

  int readStat(Stat stat) {
    return switch (stat) {
      Stat.poison => poison,
      Stat.energy => energy,
      Stat.experience => experience,
      Stat.rad => rad,
      Stat.speed => speed,
      Stat.treasure => treasure,
      Stat.storm => storm,
      Stat.clue => clue,
      Stat.food => food,
      Stat.blood => blood,
      Stat.trail => trail,
      Stat.gold => gold,
      Stat.powerstone => powerstone,
      Stat.signature => signatureCasts,
    };
  }

  void writeStat(Stat stat, int value) {
    switch (stat) {
      case Stat.poison:
        poison = value;
      case Stat.energy:
        energy = value;
      case Stat.experience:
        experience = value;
      case Stat.rad:
        rad = value;
      case Stat.speed:
        speed = value;
      case Stat.treasure:
        treasure = value;
      case Stat.storm:
        storm = value;
      case Stat.clue:
        clue = value;
      case Stat.food:
        food = value;
      case Stat.blood:
        blood = value;
      case Stat.trail:
        trail = value;
      case Stat.gold:
        gold = value;
      case Stat.powerstone:
        powerstone = value;
      case Stat.signature:
        signatureCasts = value;
    }
  }

  /// Copie profonde rapide : évite le passage par JSON pour l'undo.
  Player clone() => Player(
    id: id,
    name: name,
    color: color,
    inks: List<String>.from(inks),
    cast: cast,
    life: life,
    mana: Map<String, int>.from(mana),
    commanders: [for (final c in commanders) c.clone()],
    damageTaken: Map<String, int>.from(damageTaken),
    lifeDrainedByCommander: Map<String, int>.from(lifeDrainedByCommander),
    custom: [for (final c in custom) c.clone()],
    poison: poison,
    energy: energy,
    experience: experience,
    rad: rad,
    speed: speed,
    treasure: treasure,
    storm: storm,
    clue: clue,
    food: food,
    blood: blood,
    trail: trail,
    gold: gold,
    powerstone: powerstone,
    signatureCasts: signatureCasts,
    signatureName: signatureName,
    blessing: blessing,
    ring: ring,
    dungeonId: dungeonId,
    roomId: roomId,
    speedGainTurn: speedGainTurn,
    bountyIndex: bountyIndex,
    conceded: conceded,
    treacheryRole: treacheryRole,
    treacheryRevealed: treacheryRevealed,
    deckBracket: deckBracket,
    handicapLifeDelta: handicapLifeDelta,
    panelArtUrl: panelArtUrl,
    clockBankMs: clockBankMs,
    timeSpentMs: timeSpentMs,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'color': color,
    'inks': List<String>.from(inks),
    'cast': cast.name,
    'life': life,
    'commanders': commanders.map((c) => c.toJson()).toList(),
    'damageTaken': Map<String, int>.from(damageTaken),
    'lifeDrainedByCommander': Map<String, int>.from(lifeDrainedByCommander),
    'poison': poison,
    'energy': energy,
    'experience': experience,
    'rad': rad,
    'speed': speed,
    'treasure': treasure,
    'storm': storm,
    'clue': clue,
    'food': food,
    'blood': blood,
    'trail': trail,
    'gold': gold,
    'powerstone': powerstone,
    'signatureCasts': signatureCasts,
    'signatureName': signatureName,
    'blessing': blessing,
    'ring': ring,
    'dungeonId': dungeonId,
    'roomId': roomId,
    'speedGainTurn': speedGainTurn,
    'bountyIndex': bountyIndex,
    'conceded': conceded,
    'treacheryRole': treacheryRole.name,
    'treacheryRevealed': treacheryRevealed,
    'deckBracket': deckBracket.name,
    'handicapLifeDelta': handicapLifeDelta,
    'mana': Map<String, int>.from(mana),
    'custom': custom.map((c) => c.toJson()).toList(),
    'panelArtUrl': panelArtUrl,
    'clockBankMs': clockBankMs,
    'timeSpentMs': timeSpentMs,
  };

  /// Nom affiché, toujours résolu dans la langue courante.
  String get displayName => displayPlayerName(name);

  factory Player.fromJson(Map<String, dynamic> json) {
    final mana = {for (final key in manaKeys) key: 0};
    mana.addAll(intMap(json['mana']));
    final bracket = deckBracketFromName(json['deckBracket'] as String?);
    final legacyFine = asInt(json['handicapFineTune']);
    final storedDelta = json['handicapLifeDelta'];
    final lifeDelta = storedDelta != null
        ? clampHandicapLife(asInt(storedDelta))
        : clampHandicapLife(bracket.suggestedLifeDelta + legacyFine);
    return Player(
      id: json['id'] as String? ?? newId('p'),
      name: normalizePlayerName(json['name'] as String? ?? tt('night_player')),
      color: asInt(json['color']),
      inks: manaInkList(json['inks'] is List ? json['inks'] as List : const []),
      cast: CastTone.values.firstWhere(
        (tone) => tone.name == json['cast'],
        orElse: () => CastTone.standard,
      ),
      life: asInt(json['life'], 40),
      commanders: [
        for (final raw in (json['commanders'] as List? ?? []))
          if (raw is Map<String, dynamic>)
            Commander.fromJson(raw)
          else if (raw is Map)
            Commander.fromJson(Map<String, dynamic>.from(raw)),
      ],
      damageTaken: intMap(json['damageTaken']),
      lifeDrainedByCommander: intMap(json['lifeDrainedByCommander']),
      custom: [
        for (final raw in (json['custom'] as List? ?? []))
          if (raw is Map<String, dynamic>)
            NamedCounter.fromJson(raw)
          else if (raw is Map)
            NamedCounter.fromJson(Map<String, dynamic>.from(raw)),
      ],
      poison: asInt(json['poison']),
      energy: asInt(json['energy']),
      experience: asInt(json['experience']),
      rad: asInt(json['rad']),
      speed: asInt(json['speed']),
      treasure: asInt(json['treasure']),
      storm: asInt(json['storm']),
      clue: asInt(json['clue']),
      food: asInt(json['food']),
      blood: asInt(json['blood']),
      trail: asInt(json['trail']),
      gold: asInt(json['gold']),
      powerstone: asInt(json['powerstone']),
      signatureCasts: asInt(json['signatureCasts']),
      signatureName: json['signatureName'] as String? ?? tt('s_sort_signature_b13c73'),
      blessing: json['blessing'] as bool? ?? false,
      ring: asInt(json['ring']),
      dungeonId: json['dungeonId'] as String?,
      roomId: json['roomId'] as String?,
      speedGainTurn: asInt(json['speedGainTurn'], -1),
      bountyIndex: asInt(json['bountyIndex'], -1),
      conceded: json['conceded'] as bool? ?? false,
      treacheryRole: TreacheryRole.values.firstWhere(
        (role) => role.name == json['treacheryRole'],
        orElse: () => TreacheryRole.none,
      ),
      treacheryRevealed: json['treacheryRevealed'] as bool? ?? false,
      deckBracket: bracketMatchingLifeDelta(lifeDelta),
      handicapLifeDelta: lifeDelta,
      mana: mana,
      panelArtUrl: json['panelArtUrl'] as String?,
      clockBankMs: asInt(json['clockBankMs']),
      timeSpentMs: asInt(json['timeSpentMs']),
    );
  }
}

String treacheryRoleLabel(TreacheryRole role) {
  return switch (role) {
    TreacheryRole.none => tt('s_sans_role_eab569'),
    TreacheryRole.leader => 'Chef (Leader)',
    TreacheryRole.guardian => 'Gardien (Guardian)',
    TreacheryRole.assassin => 'Assassin',
    TreacheryRole.traitor => tt('s_traitre_traitor_2cd7cc'),
  };
}

class Game {
  Game({
    required this.format,
    required this.startingLife,
    required this.commanderThreshold,
    required this.poisonThreshold,
    required this.trackCommanderDamage,
    required this.trackCommanderTax,
    required this.sharedLife,
    required this.linkDamageToLife,
    required this.resetManaOnTurn,
    required this.resetStormOnTurn,
    required this.turnAlertSeconds,
    required this.players,
    required this.planes,
    List<String>? schemes,
    this.activeIndex = 0,
    this.roundNumber = 1,
    this.turnCount = 1,
    this.monarchId,
    this.initiativeId,
    this.dayState = DayState.unset,
    this.planechase = false,
    this.planeIndex = 0,
    this.planarRolls = 0,
    this.archenemy = false,
    this.archenemyId,
    this.schemeIndex = 0,
    this.schemeNumber = 0,
    this.bounty = false,
    this.bountyLevel = 0,
    this.seatShift = 0,
    this.phonePanels = 1,
    this.handicapsEnabled = false,
    this.timerMode = TimerMode.alert,
    this.timersEnabled = false,
    this.tournament = false,
    this.chessBankSeconds = 1200,
    this.chessBonusSeconds = 0,
  }) : schemes = schemes ?? [];

  MatchFormat format;
  int startingLife;
  int commanderThreshold;
  int poisonThreshold;
  bool trackCommanderDamage;
  bool trackCommanderTax;
  bool sharedLife;
  /// Legacy JSON / MTGS1 — toujours `true` (dégâts de combat → PV).
  bool linkDamageToLife;
  bool resetManaOnTurn;
  bool resetStormOnTurn;
  int turnAlertSeconds;
  List<Player> players;
  int activeIndex;
  int roundNumber;
  int turnCount;
  String? monarchId;
  String? initiativeId;
  DayState dayState;
  bool planechase;
  List<String> planes;
  int planeIndex;
  /// Lancers du dé planaire déjà faits ce tour. Le prochain coûte ce nombre.
  int planarRolls;
  bool archenemy;
  String? archenemyId;
  List<String> schemes;
  int schemeIndex;
  /// Compteur legacy (parties anciennes) — préférer [schemeIndex] + [schemes].
  int schemeNumber;
  bool bounty;
  int bountyLevel;
  int seatShift;
  /// 1 = un écran ; 2 = grande table (6–8) ; 3 = obligatoire (9–10).
  int phonePanels;
  /// Handicaps de niveau de deck (PV de départ ajustés).
  bool handicapsEnabled;
  TimerMode timerMode;
  /// Faux : aucun chrono n’est affiché ni imposé.
  bool timersEnabled;
  /// Compteur public seulement : pas de conseil ni de recherche pendant le match.
  bool tournament;
  int chessBankSeconds;
  /// Secondes rendues à la banque à chaque fin de tour. 0 : rien.
  int chessBonusSeconds;

  factory Game.start({
    MatchFormat format = MatchFormat.commander,
    int playerCount = 4,
    int? startingLife,
    bool? trackCommanderDamage,
    bool? trackCommanderTax,
    bool? sharedLife,
    bool resetManaOnTurn = true,
    bool resetStormOnTurn = true,
    int commanderThreshold = 21,
    int poisonThreshold = 10,
    int turnAlertSeconds = 90,
    TimerMode timerMode = TimerMode.alert,
    bool timersEnabled = false,
    bool tournament = false,
    int chessBankSeconds = 1200,
    int chessBonusSeconds = 0,
    bool planechase = false,
    bool archenemy = false,
    bool bounty = false,
    bool handicapsEnabled = false,
    List<String>? names,
    List<int>? colors,
    List<List<String>>? commanderNames,
    List<List<String?>>? commanderArts,
    List<DeckBracket>? deckBrackets,
    List<int>? handicapLifeDeltas,
    int phonePanels = 1,
  }) {
    final info = formatInfo(format);
    final life = startingLife ?? info.startingLife;
    final damage = trackCommanderDamage ?? info.commanderDamage;
    final tax = trackCommanderTax ?? info.commanderTax;
    final shared = sharedLife ?? info.sharedLife;
    // Two-Headed : une seule jauge — les handicaps individuels n’ont pas de sens.
    final useHandicaps = handicapsEnabled && !shared;
    final count = playerCount.clamp(1, maxTablePlayers);
    final planes = shuffledPlaneNames();
    final schemes = shuffledSchemeNames();
    final players = <Player>[];
    for (var i = 0; i < count; i++) {
      final commanders = <Commander>[];
      final provided = commanderNames != null && i < commanderNames.length
          ? commanderNames[i]
          : null;
      final arts = commanderArts != null && i < commanderArts.length
          ? commanderArts[i]
          : null;
      if (provided != null) {
        for (var k = 0; k < provided.length && k < 4; k++) {
          final raw = provided[k].trim();
          commanders.add(
            Commander(
              id: newId('cmd'),
              name: raw.isEmpty ? tt('d_commandant_1741ad', {'v0': k + 1}) : raw,
              artUrl: arts != null && k < arts.length ? arts[k] : null,
            ),
          );
        }
      } else if (damage || tax) {
        commanders.add(Commander(id: newId('cmd'), name: defaultCommanderMarker));
      }
      final rawName = names != null && i < names.length ? names[i].trim() : '';
      final bracket =
          deckBrackets != null && i < deckBrackets.length
          ? deckBrackets[i]
          : DeckBracket.fair;
      final delta = handicapLifeDeltas != null && i < handicapLifeDeltas.length
          ? clampHandicapLife(handicapLifeDeltas[i])
          : bracket.suggestedLifeDelta;
      final resolvedBracket = handicapLifeDeltas != null
          ? bracketMatchingLifeDelta(delta)
          : bracket;
      final start = effectiveStartingLife(
        baseLife: life,
        handicapsEnabled: useHandicaps,
        lifeDelta: delta,
      );
      players.add(
        Player(
          id: newId('p'),
          name: rawName.isEmpty ? '$defaultPlayerMarker${i + 1}' : normalizePlayerName(rawName),
          color: colors != null && i < colors.length ? colors[i] : i,
          life: start,
          commanders: commanders,
          deckBracket: resolvedBracket,
          handicapLifeDelta: delta,
          mana: {for (final key in manaKeys) key: 0},
          clockBankMs: chessBankSeconds * 1000,
        ),
      );
    }
    if (bounty) {
      for (var i = 0; i < players.length; i++) {
        players[i].bountyIndex = i % officialBounties.length;
      }
    }
    return Game(
      format: format,
      startingLife: life,
      commanderThreshold: commanderThreshold,
      poisonThreshold: poisonThreshold,
      trackCommanderDamage: damage,
      trackCommanderTax: tax,
      sharedLife: shared,
      // Toujours liés aux PV (CR) — champ conservé pour compat MTGS1.
      linkDamageToLife: true,
      resetManaOnTurn: resetManaOnTurn,
      resetStormOnTurn: resetStormOnTurn,
      turnAlertSeconds: turnAlertSeconds,
      timerMode: timerMode,
      timersEnabled: timersEnabled,
      tournament: tournament,
      chessBankSeconds: chessBankSeconds,
      chessBonusSeconds: chessBonusSeconds,
      planechase: planechase,
      archenemy: archenemy,
      archenemyId: archenemy && players.isNotEmpty ? players.first.id : null,
      planes: planes,
      schemes: schemes,
      bounty: bounty,
      players: players,
      phonePanels: phonePanels.clamp(1, 3),
      handicapsEnabled: useHandicaps,
    );
  }

  Player playerById(String id) {
    return players.firstWhere((player) => player.id == id);
  }

  /// Lookup tolérant : null si le joueur n'est plus à la table (id réseau périmé).
  Player? playerByIdOrNull(String id) {
    for (final player in players) {
      if (player.id == id) return player;
    }
    return null;
  }

  int indexOf(String id) => players.indexWhere((player) => player.id == id);

  int commanderRemaining(Player player, String commanderId) {
    final taken = player.damageTaken[commanderId] ?? 0;
    return (commanderThreshold - taken).clamp(0, commanderThreshold);
  }

  bool commanderLethal(Player player) {
    if (!trackCommanderDamage) return false;
    return player.damageTaken.values.any(
      (value) => value >= commanderThreshold,
    );
  }

  bool poisonLethal(Player player) => player.poison >= poisonThreshold;

  bool lifeLethal(Player player) => player.life <= 0;

  bool isDefeated(Player player) {
    return player.conceded ||
        commanderLethal(player) ||
        poisonLethal(player) ||
        lifeLethal(player);
  }

  List<Player> get alive =>
      players.where((player) => !isDefeated(player)).toList();

  /// Titre à l’écran : Défaite, Hors jeu, ou le départ.
  String defeatTitle(Player player) {
    if (player.conceded) return tt('left_table');
    if (commanderLethal(player)) return tt('out_of_game');
    if (poisonLethal(player)) return tt('out_of_game');
    if (lifeLethal(player)) return tt('defeat');
    return tt('out_of_game');
  }

  String? lethalBanner(Player player) {
    final reasons = <String>[];
    if (player.conceded) reasons.add(tt('defeat_reason_concede'));
    if (lifeLethal(player)) reasons.add(tt('defeat_reason_no_life'));
    if (poisonLethal(player)) {
      reasons.add(tt('defeat_reason_poison', {'n': '$poisonThreshold'}));
    }
    if (trackCommanderDamage) {
      for (final entry in player.damageTaken.entries) {
        if (entry.value >= commanderThreshold) {
          reasons.add(
            tt('defeat_reason_commander', {
              'commander': _commanderLabel(entry.key),
              'threshold': '$commanderThreshold',
            }),
          );
        }
      }
    }
    if (reasons.isEmpty) return null;
    return reasons.join(' · ');
  }

  /// Joueurs encore en lice qui forment le camp vainqueur (solo ou équipe 2HG).
  List<Player> winningPlayers() {
    final standing = alive;
    if (players.length < 2 || standing.isEmpty) return const [];
    // Traîtrise : la victoire dépend des rôles, pas seulement du dernier vivant.
    if (format == MatchFormat.treachery &&
        players.any((p) => p.treacheryRole != TreacheryRole.none)) {
      final leaderAlive = standing
          .where((p) => p.treacheryRole == TreacheryRole.leader)
          .toList();
      final traitorsAlive = standing
          .where((p) => p.treacheryRole == TreacheryRole.traitor)
          .toList();
      final assassinsAlive = standing
          .where((p) => p.treacheryRole == TreacheryRole.assassin)
          .toList();
      if (leaderAlive.isEmpty) {
        // Chef mort : le traître vivant gagne, sinon l’assassin vivant.
        if (traitorsAlive.isNotEmpty) return traitorsAlive;
        if (assassinsAlive.isNotEmpty) return assassinsAlive;
        return const [];
      }
      final loyalists = standing
          .where(
            (p) =>
                p.treacheryRole == TreacheryRole.leader ||
                p.treacheryRole == TreacheryRole.guardian,
          )
          .toList();
      // Chef + gardiens gagnent ensemble quand il ne reste qu’eux.
      if (loyalists.isNotEmpty && loyalists.length == standing.length) {
        return loyalists;
      }
      return const [];
    }
    if (sharedLife) {
      final teams = <int>{};
      for (var i = 0; i < players.length; i++) {
        if (!isDefeated(players[i])) teams.add(i ~/ 2);
      }
      if (teams.length != 1) return const [];
      return standing;
    }
    if (standing.length != 1) return const [];
    return standing;
  }

  /// Libellé vainqueur pour archive / récap (« Ana » ou « Ana & Bo »).
  String? winnerLabel() {
    final winners = winningPlayers();
    if (winners.isEmpty) return null;
    return winners.map((player) => displayPlayerName(player.name)).join(' & ');
  }

  /// Bandeau quand un camp a gagné (1 joueur ou équipe Two-Headed).
  String? victoryBanner() {
    final winners = winningPlayers();
    if (winners.isEmpty) return null;
    if (winners.length > 1) {
      return tt('victory_team', {'names': winners.map((p) => displayPlayerName(p.name)).join(' & ')});
    }
    return tt('victory_solo', {'name': displayPlayerName(winners.first.name)});
  }

  String _commanderLabel(String commanderId) {
    for (final player in players) {
      for (final commander in player.commanders) {
        if (commander.id == commanderId) {
          return commanderChipLabel(player, commander);
        }
      }
    }
    return 'commandant';
  }

  String get currentPlane {
    if (planes.isEmpty) return tt('s_plan_0b6cbd');
    final index = planeIndex.clamp(0, planes.length - 1);
    return planes[index];
  }

  String get currentPlaneChaos => chaosForPlane(currentPlane);

  bool get currentIsPhenomenon => isPhenomenon(currentPlane);

  BountyCard bountyFor(Player player) {
    final index = player.bountyIndex < 0 ? bountyLevel : player.bountyIndex;
    return bountyAtLevel(index);
  }

  String get currentScheme {
    if (schemes.isEmpty) {
      return schemeNumber > 0 ? 'Stratagème $schemeNumber' : tt('s_stratageme_63e57a');
    }
    final index = schemeIndex.clamp(0, schemes.length - 1);
    return schemes[index];
  }

  String get currentSchemeEffect => effectForScheme(currentScheme);

  BountyCard get currentBounty => bountyAtLevel(bountyLevel);

  bool get tracksCommanders => trackCommanderDamage || trackCommanderTax;

  /// Copie profonde rapide : évite le passage par JSON pour l'undo.
  Game clone() => Game(
    format: format,
    startingLife: startingLife,
    commanderThreshold: commanderThreshold,
    poisonThreshold: poisonThreshold,
    trackCommanderDamage: trackCommanderDamage,
    trackCommanderTax: trackCommanderTax,
    sharedLife: sharedLife,
    linkDamageToLife: linkDamageToLife,
    resetManaOnTurn: resetManaOnTurn,
    resetStormOnTurn: resetStormOnTurn,
    turnAlertSeconds: turnAlertSeconds,
    players: [for (final p in players) p.clone()],
    planes: List<String>.from(planes),
    schemes: List<String>.from(schemes),
    activeIndex: activeIndex,
    roundNumber: roundNumber,
    turnCount: turnCount,
    monarchId: monarchId,
    initiativeId: initiativeId,
    dayState: dayState,
    planechase: planechase,
    planeIndex: planeIndex,
    planarRolls: planarRolls,
    archenemy: archenemy,
    archenemyId: archenemyId,
    schemeIndex: schemeIndex,
    schemeNumber: schemeNumber,
    bounty: bounty,
    bountyLevel: bountyLevel,
    seatShift: seatShift,
    phonePanels: phonePanels,
    handicapsEnabled: handicapsEnabled,
    timerMode: timerMode,
    timersEnabled: timersEnabled,
    tournament: tournament,
    chessBankSeconds: chessBankSeconds,
    chessBonusSeconds: chessBonusSeconds,
  );

  Map<String, dynamic> toJson() => {
    'format': format.name,
    'startingLife': startingLife,
    'commanderThreshold': commanderThreshold,
    'poisonThreshold': poisonThreshold,
    'trackCommanderDamage': trackCommanderDamage,
    'trackCommanderTax': trackCommanderTax,
    'sharedLife': sharedLife,
    'linkDamageToLife': linkDamageToLife,
    'resetManaOnTurn': resetManaOnTurn,
    'resetStormOnTurn': resetStormOnTurn,
    'turnAlertSeconds': turnAlertSeconds,
    'timerMode': timerMode.name,
    'timersEnabled': timersEnabled,
    'tournament': tournament,
    'chessBankSeconds': chessBankSeconds,
    'chessBonusSeconds': chessBonusSeconds,
    'players': players.map((player) => player.toJson()).toList(),
    'activeIndex': activeIndex,
    'roundNumber': roundNumber,
    'turnCount': turnCount,
    'monarchId': monarchId,
    'initiativeId': initiativeId,
    'dayState': dayState.name,
    'planechase': planechase,
    'planes': planes,
    'planeIndex': planeIndex,
    'planarRolls': planarRolls,
    'archenemy': archenemy,
    'archenemyId': archenemyId,
    'schemes': schemes,
    'schemeIndex': schemeIndex,
    'schemeNumber': schemeNumber,
    'bounty': bounty,
    'bountyLevel': bountyLevel,
    'seatShift': seatShift,
    'phonePanels': phonePanels,
    'handicapsEnabled': handicapsEnabled,
  };

  /// Au plus [maxTablePlayers] joueurs : un transfert ou un message réseau
  /// ne peut pas gonfler la table au-delà de ce que l’écran sait afficher.
  static List<Player> _rosterFromJson(Object? raw) {
    if (raw is! List) return const [];
    final roster = <Player>[];
    for (final item in raw) {
      if (roster.length >= maxTablePlayers) break;
      if (item is Map<String, dynamic>) {
        roster.add(Player.fromJson(item));
      } else if (item is Map) {
        roster.add(Player.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return roster;
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    final roster = _rosterFromJson(json['players']);
    final active = asInt(json['activeIndex']);
    return Game(
      format: MatchFormat.values.firstWhere(
        (format) => format.name == json['format'],
        orElse: () => MatchFormat.commander,
      ),
      startingLife: asInt(json['startingLife'], 40),
      commanderThreshold: asInt(json['commanderThreshold'], 21),
      poisonThreshold: asInt(json['poisonThreshold'], 10),
      trackCommanderDamage: json['trackCommanderDamage'] as bool? ?? true,
      trackCommanderTax: json['trackCommanderTax'] as bool? ?? true,
      sharedLife: json['sharedLife'] as bool? ?? false,
      linkDamageToLife: true,
      resetManaOnTurn: json['resetManaOnTurn'] as bool? ?? true,
      resetStormOnTurn: json['resetStormOnTurn'] as bool? ?? true,
      turnAlertSeconds: asInt(json['turnAlertSeconds'], 90),
      timerMode: TimerMode.values.firstWhere(
        (mode) => mode.name == json['timerMode'],
        orElse: () => TimerMode.alert,
      ),
      timersEnabled: json['timersEnabled'] as bool? ?? false,
      tournament: json['tournament'] as bool? ?? false,
      chessBankSeconds: asInt(json['chessBankSeconds'], 1200),
      chessBonusSeconds: asInt(json['chessBonusSeconds']),
      players: roster,
      activeIndex: roster.isEmpty ? 0 : active.clamp(0, roster.length - 1),
      roundNumber: asInt(json['roundNumber'], 1),
      turnCount: asInt(json['turnCount'], 1),
      monarchId: json['monarchId'] as String?,
      initiativeId: json['initiativeId'] as String?,
      dayState: DayState.values.firstWhere(
        (state) => state.name == json['dayState'],
        orElse: () => DayState.unset,
      ),
      planechase: json['planechase'] as bool? ?? false,
      planes: [for (final plane in (json['planes'] as List? ?? [])) '$plane'],
      planeIndex: asInt(json['planeIndex']),
      planarRolls: asInt(json['planarRolls']),
      archenemy: json['archenemy'] as bool? ?? false,
      archenemyId: json['archenemyId'] as String?,
      schemes: [
        for (final scheme in (json['schemes'] as List? ?? [])) '$scheme',
      ],
      schemeIndex: asInt(json['schemeIndex']),
      schemeNumber: asInt(json['schemeNumber']),
      bounty: json['bounty'] as bool? ?? false,
      bountyLevel: asInt(json['bountyLevel']),
      seatShift: asInt(json['seatShift']),
      phonePanels: asInt(json['phonePanels'], 1).clamp(1, 3),
      handicapsEnabled: json['handicapsEnabled'] as bool? ?? false,
    );
  }
}

bool isGenericCommanderName(String name) {
  final trimmed = name.trim();
  if (trimmed.startsWith(defaultCommanderMarker)) return true;
  return RegExp(
    r'^(Commandant|Commander|Komandieris|Cdt|Cdr|Kmd|Cmd)( \d+)?$',
    caseSensitive: false,
  ).hasMatch(trimmed);
}

/// Libellé court et clair sur la table : « Cdt Alice », « Cdt Bob · 2 », etc.
String commanderChipLabel(Player owner, Commander commander) {
  final multiple = owner.commanders.length > 1;
  final generic = isGenericCommanderName(commander.name);
  final ownerName = displayPlayerName(owner.name);
  if (!multiple) {
    return tt('d_cdt_name', {
      'name': generic ? ownerName : displayCommanderName(commander.name),
    });
  }
  final index =
      owner.commanders.indexWhere((item) => item.id == commander.id) + 1;
  return generic
      ? '${tt('d_cdt_name', {'name': ownerName})} · $index'
      : '${tt('d_cdt_name', {'name': ownerName})} · ${displayCommanderName(commander.name)}';
}

/// Nom affiché. En Géant à deux têtes, le camp est devant le nom.
String seatTitle(Game game, Player player) {
  if (!game.sharedLife) return displayPlayerName(player.name);
  final index = game.indexOf(player.id);
  if (index < 0) return displayPlayerName(player.name);
  return tt('d2_eq_index_2_1_player_name_61321a', {'v0': index ~/ 2 + 1, 'v1': displayPlayerName(player.name)});
}

String statLabel(Stat stat) {
  return switch (stat) {
    Stat.poison => tt('label_poison'),
    Stat.energy => tt('s_energie_c4debb'),
    Stat.experience => tt('s_experience_f21843'),
    Stat.rad => tt('s_radiation_bff9b6'),
    Stat.speed => tt('s_vitesse_7e7527'),
    Stat.treasure => tt('s_tresors_eec8ee'),
    Stat.storm => tt('s_tempete_83afa8'),
    Stat.clue => tt('s_indice_c1beb4'),
    Stat.food => tt('s_nourriture_21b8ee'),
    Stat.blood => tt('s_sang_f4d0f1'),
    Stat.trail => tt('s_carte_a2ce94'),
    Stat.gold => tt('s_or_3a2d5f'),
    Stat.powerstone => tt('s_pierre_de_puissance_a7c9eb'),
    Stat.signature => tt('s_sort_signature_b13c73'),
  };
}

/// Un changement de PV (ou note liée) depuis le début de la partie.
class LifeChange {
  const LifeChange({
    this.id = '',
    required this.playerId,
    required this.playerName,
    required this.from,
    required this.to,
    required this.delta,
    required this.turnCount,
    required this.roundNumber,
    this.reason,
    this.atMs,
    this.retracted = false,
    this.sourceId,
  });

  final String id;
  final String playerId;
  final String playerName;
  final int from;
  final int to;
  final int delta;
  final int turnCount;
  final int roundNumber;
  final String? reason;
  final int? atMs;
  final bool retracted;
  /// Joueur qui a infligé la perte, s’il y en a un.
  final String? sourceId;

  LifeChange copy({int? to, int? delta, int? atMs, bool? retracted}) {
    return LifeChange(
      id: id,
      playerId: playerId,
      playerName: playerName,
      from: from,
      to: to ?? this.to,
      delta: delta ?? this.delta,
      turnCount: turnCount,
      roundNumber: roundNumber,
      reason: reason,
      atMs: atMs ?? this.atMs,
      retracted: retracted ?? this.retracted,
      sourceId: sourceId,
    );
  }

  String get deltaLabel => delta > 0
      ? '+$delta'
      : delta < 0
      ? '$delta'
      : '·';

  String get summary {
    if (from == to && reason != null) {
      return '$playerName · $reason';
    }
    return '$playerName $from → $to';
  }

  String get line {
    if (retracted) {
      final d = deltaLabel == '·' ? '' : ' ($deltaLabel)';
      return tt('d2_playername_d_annule_4d13f1', {'playerName': playerName, 'd': d});
    }
    if (from == to && reason != null) {
      return '$playerName · $reason';
    }
    final d = deltaLabel == '·' ? '' : ' ($deltaLabel)';
    final why = reason == null ? '' : ' · $reason';
    return '$playerName $from → $to$d$why';
  }

  /// Phrase courte lue sur les autres téléphones.
  String get story {
    if (retracted) return tt('d2_playername_annule_9126c2', {'playerName': playerName});
    if (delta == 0 && reason != null) return '$playerName · $reason';
    final d = delta > 0 ? '+$delta' : '$delta';
    if (reason == null || reason!.isEmpty) return '$playerName $d';
    return '$playerName $d · $reason';
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'playerId': playerId,
    'playerName': playerName,
    'from': from,
    'to': to,
    'delta': delta,
    'turnCount': turnCount,
    'roundNumber': roundNumber,
    if (reason != null) 'reason': reason,
    if (atMs != null) 'atMs': atMs,
    if (retracted) 'retracted': true,
    if (sourceId != null) 'sourceId': sourceId,
  };

  factory LifeChange.fromJson(Map<String, dynamic> json) {
    final from = asInt(json['from']);
    final to = asInt(json['to']);
    final playerId = '${json['playerId'] ?? ''}';
    final at = json['atMs'];
    final stored = json['id'];
    return LifeChange(
      id: stored is String && stored.isNotEmpty
          ? stored
          : 'legacy-$playerId-$at-$from-$to',
      playerId: playerId,
      playerName: '${json['playerName'] ?? '?'}',
      from: from,
      to: to,
      delta: json['delta'] is int ? json['delta'] as int : to - from,
      turnCount: asInt(json['turnCount'], 1),
      roundNumber: asInt(json['roundNumber'], 1),
      reason: json['reason'] as String?,
      atMs: json['atMs'] is int ? json['atMs'] as int : null,
      retracted: json['retracted'] == true,
      sourceId: json['sourceId'] as String?,
    );
  }
}

/// Fenêtre de fusion des taps rapides (style Lifetap / Portal Counters).
const lifeDeltaMergeMs = 1400;

/// Un changement de dégâts de commandant (total infligé).
class CmdDamageChange {
  const CmdDamageChange({
    this.id = '',
    required this.defenderId,
    required this.defenderName,
    required this.commanderId,
    required this.commanderLabel,
    required this.fromTaken,
    required this.toTaken,
    required this.delta,
    required this.turnCount,
    required this.roundNumber,
    this.lifeFrom,
    this.lifeTo,
    this.atMs,
    this.retracted = false,
  });

  final String id;
  final String defenderId;
  final String defenderName;
  final String commanderId;
  final String commanderLabel;
  final int fromTaken;
  final int toTaken;
  final int delta;
  final int turnCount;
  final int roundNumber;
  final int? lifeFrom;
  final int? lifeTo;
  final int? atMs;
  final bool retracted;

  CmdDamageChange copy({
    int? toTaken,
    int? delta,
    int? lifeTo,
    int? atMs,
    bool? retracted,
  }) {
    return CmdDamageChange(
      id: id,
      defenderId: defenderId,
      defenderName: defenderName,
      commanderId: commanderId,
      commanderLabel: commanderLabel,
      fromTaken: fromTaken,
      toTaken: toTaken ?? this.toTaken,
      delta: delta ?? this.delta,
      turnCount: turnCount,
      roundNumber: roundNumber,
      lifeFrom: lifeFrom,
      lifeTo: lifeTo ?? this.lifeTo,
      atMs: atMs ?? this.atMs,
      retracted: retracted ?? this.retracted,
    );
  }

  String get deltaLabel => delta > 0
      ? '+$delta'
      : delta < 0
      ? '$delta'
      : '·';

  String get summary => '$commanderLabel → $defenderName · $fromTaken → $toTaken';

  String get line {
    if (retracted) return tt('d2_summary_annule_a705b9', {'summary': summary});
    final life = (lifeFrom != null && lifeTo != null && lifeFrom != lifeTo)
        ? ' · PV $lifeFrom→$lifeTo'
        : '';
    return '$summary ($deltaLabel)$life';
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'defenderId': defenderId,
    'defenderName': defenderName,
    'commanderId': commanderId,
    'commanderLabel': commanderLabel,
    'fromTaken': fromTaken,
    'toTaken': toTaken,
    'delta': delta,
    'turnCount': turnCount,
    'roundNumber': roundNumber,
    if (lifeFrom != null) 'lifeFrom': lifeFrom,
    if (lifeTo != null) 'lifeTo': lifeTo,
    if (atMs != null) 'atMs': atMs,
    if (retracted) 'retracted': true,
  };

  factory CmdDamageChange.fromJson(Map<String, dynamic> json) {
    final from = asInt(json['fromTaken']);
    final to = asInt(json['toTaken']);
    final defenderId = '${json['defenderId'] ?? ''}';
    final commanderId = '${json['commanderId'] ?? ''}';
    final stored = json['id'];
    return CmdDamageChange(
      id: stored is String && stored.isNotEmpty
          ? stored
          : 'legacy-$defenderId-$commanderId-${json['atMs']}-$from-$to',
      defenderId: defenderId,
      defenderName: '${json['defenderName'] ?? '?'}',
      commanderId: '${json['commanderId'] ?? ''}',
      commanderLabel: '${json['commanderLabel'] ?? 'Cdt'}',
      fromTaken: from,
      toTaken: to,
      delta: json['delta'] is int ? json['delta'] as int : to - from,
      turnCount: asInt(json['turnCount'], 1),
      roundNumber: asInt(json['roundNumber'], 1),
      lifeFrom: json['lifeFrom'] is int ? json['lifeFrom'] as int : null,
      lifeTo: json['lifeTo'] is int ? json['lifeTo'] as int : null,
      atMs: json['atMs'] is int ? json['atMs'] as int : null,
      retracted: json['retracted'] == true,
    );
  }
}

Map<String, ScorePane> _namedPanes(Object? raw) {
  if (raw is! Map) return const {};
  final panes = <String, ScorePane>{};
  for (final entry in raw.entries) {
    final name = '${entry.key}'.trim();
    if (name.isEmpty) continue;
    for (final pane in ScorePane.values) {
      if (pane.name == entry.value) {
        panes[name] = pane;
        break;
      }
    }
  }
  return panes;
}

List<String> _saltLines(Object? raw) {
  if (raw is! List) return const [];
  final lines = <String>[];
  for (final item in raw) {
    final line = '$item'.trim();
    if (line.isEmpty) continue;
    lines.add(line.length > 90 ? line.substring(0, 90) : line);
    if (lines.length == 8) break;
  }
  return lines;
}

String _epitaph(Object? raw) {
  final line = '$raw'.trim();
  if (raw == null || line.isEmpty || line == 'null') return '';
  return line.length > 90 ? line.substring(0, 90) : line;
}

class AppSettings {
  const AppSettings({
    required this.haptic,
    required this.resetManaOnTurn,
    required this.resetStormOnTurn,
    required this.viewMode,
    required this.commanderThreshold,
    required this.poisonThreshold,
    required this.turnAlertSeconds,
    required this.timerMode,
    required this.timersEnabled,
    required this.tournament,
    required this.chessBankSeconds,
    required this.chessBonusSeconds,
    required this.coachSeen,
    required this.showLifeFeed,
    required this.rememberCommanderLog,
    required this.cardJournalAssist,
    required this.handicapsEnabled,
    required this.beginnerTips,
    this.dayNightIntroSeen = false,
    this.noEndTurn = false,
    required this.optionNames,
    required this.scorePane,
    this.scorePaneChosen = false,
    required this.namedPanes,
    required this.finaleStyle,
    required this.saltLines,
    required this.epitaphLife,
    required this.epitaphPoison,
    required this.epitaphCommander,
    required this.epitaphLeave,
    required this.epitaphWin,
    this.sounds = true,
    this.effectSounds = true,
    this.touchSounds = true,
    this.keepAwake = true,
    this.lang = AppLang.fr,
  });

  static const defaults = AppSettings(
    haptic: true,
    resetManaOnTurn: true,
    resetStormOnTurn: true,
    viewMode: ViewMode.auto,
    commanderThreshold: 21,
    poisonThreshold: 10,
    turnAlertSeconds: 90,
    timerMode: TimerMode.alert,
    timersEnabled: false,
    tournament: false,
    chessBankSeconds: 1200,
    chessBonusSeconds: 0,
    coachSeen: false,
    showLifeFeed: true,
    rememberCommanderLog: true,
    cardJournalAssist: true,
    handicapsEnabled: false,
    beginnerTips: false,
    noEndTurn: false,
    optionNames: false,
    scorePane: ScorePane.own,
    namedPanes: {},
    finaleStyle: FinaleStyle.mythic,
    saltLines: [],
    epitaphLife: '',
    epitaphPoison: '',
    epitaphCommander: '',
    epitaphLeave: '',
    epitaphWin: '',
    sounds: true,
    effectSounds: true,
    touchSounds: true,
    keepAwake: true,
    lang: AppLang.fr,
  );

  final bool haptic;
  final bool resetManaOnTurn;
  final bool resetStormOnTurn;
  final ViewMode viewMode;
  final int commanderThreshold;
  final int poisonThreshold;
  final int turnAlertSeconds;
  final TimerMode timerMode;
  /// Chronomètre affiché et alertes. Désactivé par défaut.
  final bool timersEnabled;
  /// Table de tournoi : compteur visible, sans conseil de deck ni recherche.
  final bool tournament;
  /// Banque initiale chess clock (secondes par joueur).
  final int chessBankSeconds;
  /// Secondes rendues en fin de tour. 0 : la banque ne fait que baisser.
  final int chessBonusSeconds;
  final bool coachSeen;
  final bool showLifeFeed;
  /// Historique local des coups de commandant (pris / reste avant la défaite).
  final bool rememberCommanderLog;
  /// Journal Scryfall + suggestions d’effets (option, confirmation joueur).
  final bool cardJournalAssist;
  /// Handicaps de niveau de deck (PV de départ).
  final bool handicapsEnabled;
  /// Bulles d’aide (appui long / survol) sur Monarque, poison, etc.
  final bool beginnerTips;

  /// L’explication du jour et de la nuit a déjà été lue une fois.
  final bool dayNightIntroSeen;

  /// Pas de bouton Fin de tour. Une perte de points éclaire ce compte.
  final bool noEndTurn;

  /// Nom écrit sous chaque logo. Sans ça, le symbole seul, comme au centre de la table.
  final bool optionNames;
  /// Affichage quand le pseudo n’a pas de préférence enregistrée.
  final ScorePane scorePane;

  /// Vrai dès qu’un choix d’affichage a été fait dans les réglages.
  final bool scorePaneChosen;

  /// Affichage retenu par pseudo, d’une partie à l’autre.
  final Map<String, ScorePane> namedPanes;

  /// Style d’animation de la table.
  final FinaleStyle finaleStyle;

  /// Anciennes phrases d’épitaphe, encore lues si la phrase de vie est vide.
  final List<String> saltLines;

  /// Phrase d’épitaphe par cause. Blancs : {nom} {vainqueur} {perte} {cause}.
  final String epitaphLife;

  /// Interrupteur général. Coupé, plus aucun son.
  final bool sounds;

  /// Bruitages des coups, des sorts et de la fin de partie.
  final bool effectSounds;

  /// Clics des touches et frottement des glissements.
  final bool touchSounds;
  /// Écran toujours allumé pendant la partie (wakelock).
  final bool keepAwake;
  final AppLang lang;
  final String epitaphPoison;
  final String epitaphCommander;
  final String epitaphLeave;
  final String epitaphWin;

  ScorePane paneNamed(String name) {
    final key = playerNameKey(name);
    if (key.isNotEmpty) {
      for (final entry in namedPanes.entries) {
        if (playerNameKey(entry.key) == key) return entry.value;
      }
    }
    // Sans choix explicite dans les réglages, la table montre « Mes PV ».
    return scorePaneChosen ? scorePane : ScorePane.own;
  }

  AppSettings savingPane(String name, ScorePane pane) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return this;
    final next = <String, ScorePane>{};
    for (final entry in namedPanes.entries) {
      if (playerNameKey(entry.key) != playerNameKey(trimmed)) {
        next[entry.key] = entry.value;
      }
    }
    next[trimmed] = pane;
    return copyWith(namedPanes: next);
  }

  AppSettings forgettingPane(String name) {
    final next = <String, ScorePane>{};
    for (final entry in namedPanes.entries) {
      if (playerNameKey(entry.key) != playerNameKey(name)) {
        next[entry.key] = entry.value;
      }
    }
    return copyWith(namedPanes: next);
  }

  AppSettings copyWith({
    bool? haptic,
    bool? resetManaOnTurn,
    bool? resetStormOnTurn,
    ViewMode? viewMode,
    int? commanderThreshold,
    int? poisonThreshold,
    int? turnAlertSeconds,
    TimerMode? timerMode,
    bool? timersEnabled,
    bool? tournament,
    int? chessBankSeconds,
    int? chessBonusSeconds,
    bool? coachSeen,
    bool? showLifeFeed,
    bool? rememberCommanderLog,
    bool? cardJournalAssist,
    bool? handicapsEnabled,
    bool? beginnerTips,
    bool? dayNightIntroSeen,
    bool? noEndTurn,
    bool? optionNames,
    ScorePane? scorePane,
    bool? scorePaneChosen,
    Map<String, ScorePane>? namedPanes,
    FinaleStyle? finaleStyle,
    List<String>? saltLines,
    String? epitaphLife,
    String? epitaphPoison,
    String? epitaphCommander,
    String? epitaphLeave,
    String? epitaphWin,
    bool? sounds,
    bool? effectSounds,
    bool? touchSounds,
    bool? keepAwake,
    AppLang? lang,
  }) {
    return AppSettings(
      haptic: haptic ?? this.haptic,
      resetManaOnTurn: resetManaOnTurn ?? this.resetManaOnTurn,
      resetStormOnTurn: resetStormOnTurn ?? this.resetStormOnTurn,
      viewMode: viewMode ?? this.viewMode,
      commanderThreshold: commanderThreshold ?? this.commanderThreshold,
      poisonThreshold: poisonThreshold ?? this.poisonThreshold,
      turnAlertSeconds: turnAlertSeconds ?? this.turnAlertSeconds,
      timerMode: timerMode ?? this.timerMode,
      timersEnabled: timersEnabled ?? this.timersEnabled,
      tournament: tournament ?? this.tournament,
      chessBankSeconds: chessBankSeconds ?? this.chessBankSeconds,
      chessBonusSeconds: chessBonusSeconds ?? this.chessBonusSeconds,
      coachSeen: coachSeen ?? this.coachSeen,
      showLifeFeed: showLifeFeed ?? this.showLifeFeed,
      rememberCommanderLog:
          rememberCommanderLog ?? this.rememberCommanderLog,
      cardJournalAssist: cardJournalAssist ?? this.cardJournalAssist,
      handicapsEnabled: handicapsEnabled ?? this.handicapsEnabled,
      beginnerTips: beginnerTips ?? this.beginnerTips,
      dayNightIntroSeen: dayNightIntroSeen ?? this.dayNightIntroSeen,
      noEndTurn: noEndTurn ?? this.noEndTurn,
      optionNames: optionNames ?? this.optionNames,
      scorePane: scorePane ?? this.scorePane,
      scorePaneChosen: scorePaneChosen ?? this.scorePaneChosen,
      namedPanes: namedPanes ?? this.namedPanes,
      finaleStyle: finaleStyle ?? this.finaleStyle,
      saltLines: saltLines ?? this.saltLines,
      epitaphLife: epitaphLife ?? this.epitaphLife,
      epitaphPoison: epitaphPoison ?? this.epitaphPoison,
      epitaphCommander: epitaphCommander ?? this.epitaphCommander,
      epitaphLeave: epitaphLeave ?? this.epitaphLeave,
      epitaphWin: epitaphWin ?? this.epitaphWin,
      sounds: sounds ?? this.sounds,
      effectSounds: effectSounds ?? this.effectSounds,
      touchSounds: touchSounds ?? this.touchSounds,
      keepAwake: keepAwake ?? this.keepAwake,
      lang: lang ?? this.lang,
    );
  }

  Map<String, dynamic> toJson() => {
    'haptic': haptic,
    'resetManaOnTurn': resetManaOnTurn,
    'resetStormOnTurn': resetStormOnTurn,
    'viewMode': viewMode.name,
    'commanderThreshold': commanderThreshold,
    'poisonThreshold': poisonThreshold,
    'turnAlertSeconds': turnAlertSeconds,
    'timerMode': timerMode.name,
    'timersEnabled': timersEnabled,
    'tournament': tournament,
    'chessBankSeconds': chessBankSeconds,
    'chessBonusSeconds': chessBonusSeconds,
    'coachSeen': coachSeen,
    'showLifeFeed': showLifeFeed,
    'rememberCommanderLog': rememberCommanderLog,
    'cardJournalAssist': cardJournalAssist,
    'handicapsEnabled': handicapsEnabled,
    'beginnerTips': beginnerTips,
    'dayNightIntroSeen': dayNightIntroSeen,
    'noEndTurn': noEndTurn,
    'optionNames': optionNames,
    'scorePane': scorePane.name,
    'scorePaneChosen': scorePaneChosen,
    'finaleStyle': finaleStyle.name,
    'saltLines': saltLines,
    'epitaphLife': epitaphLife,
    'epitaphPoison': epitaphPoison,
    'epitaphCommander': epitaphCommander,
    'epitaphLeave': epitaphLeave,
    'epitaphWin': epitaphWin,
    'sounds': sounds,
    'effectSounds': effectSounds,
    'touchSounds': touchSounds,
    'keepAwake': keepAwake,
    'lang': lang.code,
    'namedPanes': {
      for (final entry in namedPanes.entries) entry.key: entry.value.name,
    },
  };

  static ScorePane _scorePane(Map<String, dynamic> json) {
    final saved = ScorePane.values.firstWhere(
      (pane) => pane.name == json['scorePane'],
      orElse: () => ScorePane.own,
    );
    if (json['scorePaneChosen'] == true) return saved;
    if (saved == ScorePane.foes) return ScorePane.own;
    return saved;
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      haptic: json['haptic'] as bool? ?? true,
      resetManaOnTurn: json['resetManaOnTurn'] as bool? ?? true,
      resetStormOnTurn: json['resetStormOnTurn'] as bool? ?? true,
      viewMode: ViewMode.values.firstWhere(
        (mode) => mode.name == json['viewMode'],
        orElse: () => ViewMode.auto,
      ),
      commanderThreshold: asInt(json['commanderThreshold'], 21),
      poisonThreshold: asInt(json['poisonThreshold'], 10),
      turnAlertSeconds: asInt(json['turnAlertSeconds'], 90),
      timerMode: TimerMode.values.firstWhere(
        (mode) => mode.name == json['timerMode'],
        orElse: () => TimerMode.alert,
      ),
      timersEnabled: json['timersEnabled'] as bool? ?? false,
      tournament: json['tournament'] as bool? ?? false,
      chessBankSeconds: asInt(json['chessBankSeconds'], 1200),
      chessBonusSeconds: asInt(json['chessBonusSeconds']),
      coachSeen: json['coachSeen'] as bool? ?? false,
      showLifeFeed: json['showLifeFeed'] as bool? ?? true,
      rememberCommanderLog: json['rememberCommanderLog'] as bool? ?? true,
      cardJournalAssist: json['cardJournalAssist'] as bool? ?? true,
      handicapsEnabled: json['handicapsEnabled'] as bool? ?? false,
      beginnerTips: json['beginnerTips'] as bool? ?? false,
      dayNightIntroSeen: json['dayNightIntroSeen'] as bool? ?? false,
      noEndTurn: json['noEndTurn'] as bool? ?? false,
      optionNames: json['optionNames'] as bool? ?? false,
      scorePane: _scorePane(json),
      scorePaneChosen: json['scorePaneChosen'] == true,
      namedPanes: _namedPanes(json['namedPanes']),
      finaleStyle: FinaleStyle.values.firstWhere(
        (style) => style.name == json['finaleStyle'],
        orElse: () => FinaleStyle.mythic,
      ),
      saltLines: _saltLines(json['saltLines']),
      epitaphLife: _epitaph(json['epitaphLife']),
      epitaphPoison: _epitaph(json['epitaphPoison']),
      epitaphCommander: _epitaph(json['epitaphCommander']),
      epitaphLeave: _epitaph(json['epitaphLeave']),
      epitaphWin: _epitaph(json['epitaphWin']),
      sounds: json['sounds'] as bool? ?? true,
      effectSounds: json['effectSounds'] as bool? ?? (json['sounds'] as bool? ?? true),
      touchSounds: json['touchSounds'] as bool? ?? (json['sounds'] as bool? ?? true),
      keepAwake: json['keepAwake'] as bool? ?? true,
      lang: AppLang.fromCode(json['lang'] as String?),
    );
  }
}

class PlaygroupPlayer {
  const PlaygroupPlayer({
    required this.name,
    required this.color,
    required this.commanders,
    this.commanderArts = const [],
    this.deckBracket = DeckBracket.fair,
    this.handicapLifeDelta = 0,
  });

  final String name;
  final int color;
  final List<String> commanders;
  final List<String?> commanderArts;
  final DeckBracket deckBracket;
  final int handicapLifeDelta;

  Map<String, dynamic> toJson() => {
    'name': name,
    'color': color,
    'commanders': commanders,
    'commanderArts': commanderArts,
    'deckBracket': deckBracket.name,
    'handicapLifeDelta': handicapLifeDelta,
  };

  factory PlaygroupPlayer.fromJson(Map<String, dynamic> json) {
    final commanders = [
      for (final name in (json['commanders'] as List? ?? [])) '$name',
    ];
    final artsRaw = json['commanderArts'] as List? ?? const [];
    final bracket = deckBracketFromName(json['deckBracket'] as String?);
    final legacyFine = asInt(json['handicapFineTune']);
    final stored = json['handicapLifeDelta'];
    final delta = stored != null
        ? clampHandicapLife(asInt(stored))
        : clampHandicapLife(bracket.suggestedLifeDelta + legacyFine);
    return PlaygroupPlayer(
      name: normalizePlayerName(json['name'] as String? ?? ''),
      color: asInt(json['color']),
      commanders: commanders,
      commanderArts: [
        for (var i = 0; i < commanders.length; i++)
          i < artsRaw.length ? artsRaw[i] as String? : null,
      ],
      deckBracket: stored != null ? bracketMatchingLifeDelta(delta) : bracket,
      handicapLifeDelta: delta,
    );
  }
}

class Playgroup {
  const Playgroup({
    required this.format,
    required this.startingLife,
    required this.trackCommanderDamage,
    required this.trackCommanderTax,
    required this.sharedLife,
    required this.linkDamageToLife,
    required this.planechase,
    required this.archenemy,
    required this.players,
    this.bounty = false,
    this.handicapsEnabled = false,
  });

  final MatchFormat format;
  final int startingLife;
  final bool trackCommanderDamage;
  final bool trackCommanderTax;
  final bool sharedLife;
  /// Legacy JSON — toujours `true`.
  final bool linkDamageToLife;
  final bool planechase;
  final bool archenemy;
  final bool bounty;
  final bool handicapsEnabled;
  final List<PlaygroupPlayer> players;

  factory Playgroup.fromGame(Game game) {
    return Playgroup(
      format: game.format,
      startingLife: game.startingLife,
      trackCommanderDamage: game.trackCommanderDamage,
      trackCommanderTax: game.trackCommanderTax,
      sharedLife: game.sharedLife,
      linkDamageToLife: true,
      planechase: game.planechase,
      archenemy: game.archenemy,
      bounty: game.bounty,
      handicapsEnabled: game.handicapsEnabled,
      players: [
        for (final player in game.players)
          PlaygroupPlayer(
            name: normalizePlayerName(player.name),
            color: player.color,
            commanders: [
              for (final commander in player.commanders) commander.name,
            ],
            commanderArts: [
              for (final commander in player.commanders) commander.artUrl,
            ],
            deckBracket: player.deckBracket,
            handicapLifeDelta: player.handicapLifeDelta,
          ),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
    'format': format.name,
    'startingLife': startingLife,
    'trackCommanderDamage': trackCommanderDamage,
    'trackCommanderTax': trackCommanderTax,
    'sharedLife': sharedLife,
    'linkDamageToLife': linkDamageToLife,
    'planechase': planechase,
    'archenemy': archenemy,
    'bounty': bounty,
    'handicapsEnabled': handicapsEnabled,
    'players': players.map((player) => player.toJson()).toList(),
  };

  factory Playgroup.fromJson(Map<String, dynamic> json) {
    return Playgroup(
      format: MatchFormat.values.firstWhere(
        (format) => format.name == json['format'],
        orElse: () => MatchFormat.commander,
      ),
      startingLife: asInt(json['startingLife'], 40),
      trackCommanderDamage: json['trackCommanderDamage'] as bool? ?? true,
      trackCommanderTax: json['trackCommanderTax'] as bool? ?? true,
      sharedLife: json['sharedLife'] as bool? ?? false,
      linkDamageToLife: true,
      planechase: json['planechase'] as bool? ?? false,
      archenemy: json['archenemy'] as bool? ?? false,
      bounty: json['bounty'] as bool? ?? false,
      handicapsEnabled: json['handicapsEnabled'] as bool? ?? false,
      players: [
        for (final raw in (json['players'] as List? ?? []))
          if (raw is Map<String, dynamic>)
            PlaygroupPlayer.fromJson(raw)
          else if (raw is Map)
            PlaygroupPlayer.fromJson(Map<String, dynamic>.from(raw)),
      ],
    );
  }
}
