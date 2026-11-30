# -*- coding: utf-8 -*-
"""Noms par défaut stockés comme marqueurs neutres de langue (@joueur:N, @cmd:N)."""

def edit(f, old, new, count=1):
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    if old not in txt:
        print('SKIP', f, repr(old[:70])); return
    txt = txt.replace(old, new) if count == 0 else txt.replace(old, new, count)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok', f, repr(old[:55]))

# ---------- models.dart : helpers marqueurs ----------
edit('lib/domain/models.dart',
     """/// Nom affiché : re-traduit à la volée les noms par défaut stockés dans une
/// partie ("Joueur 3", "Player 3", "Spēlētājs 3") dans la langue courante.
String displayPlayerName(String name) {
  final m = RegExp(r'^(?:joueur|player|spēlētājs)\\s*(\\d+)$', caseSensitive: false)
      .firstMatch(name.trim());
  if (m == null) return name;
  return tt('d_player_n', {'n': m.group(1)!});
}""",
     """/// Marqueur neutre de langue stocké à la place d'un nom de joueur par défaut.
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
  final m = RegExp(r'^(?:joueur|player|spēlētājs)\\s*(\\d+)$', caseSensitive: false)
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
}""")

# translateEmbeddedNames : aussi les marqueurs
edit('lib/domain/models.dart',
     """String translateEmbeddedNames(String text) {
  var out = text.replaceAllMapped(_embeddedNamePattern, (m) {
    return tt('d_player_n', {'n': m.group(1)!});
  });""",
     """String translateEmbeddedNames(String text) {
  var out = text.replaceAllMapped(
    RegExp(RegExp.escape(defaultPlayerMarker) + r'(\\d+)\\b'),
    (m) => tt('d_player_n', {'n': m.group(1)!}),
  );
  out = out.replaceAllMapped(
    RegExp(RegExp.escape(defaultCommanderMarker) + r'(\\d*)\\b'),
    (m) {
      final n = m.group(1)!;
      return n.isEmpty ? tt('setup_default_commander') : tt('d_cdt_n', {'n': n});
    },
  );
  out = out.replaceAllMapped(_embeddedNamePattern, (m) {
    return tt('d_player_n', {'n': m.group(1)!});
  });""")

# displayCommanderName : marqueur en priorité
edit('lib/domain/models.dart',
     """String displayCommanderName(String name) {
  final t = name.trim();
  final m = RegExp(r'^(?:cdt|cdr|kmd)\\s*(\\d+)$', caseSensitive: false)
      .firstMatch(t);""",
     """String displayCommanderName(String name) {
  final t = name.trim();
  if (t.startsWith(defaultCommanderMarker)) {
    final n = t.substring(defaultCommanderMarker.length);
    return n.isEmpty ? tt('setup_default_commander') : tt('d_cdt_n', {'n': n});
  }
  final m = RegExp(r'^(?:cdt|cdr|kmd)\\s*(\\d+)$', caseSensitive: false)
      .firstMatch(t);""")

# normalizeCommanderName (nouveau, après displayCommanderName)
edit('lib/domain/models.dart',
     """/// Nom de commandant par défaut (« Commandant », « Cdt 2 ») re-traduit.
/// (« commander » anglais exclu volontairement : trop proche des textes de cartes.)""",
     """/// Nom de commandant stocké : nom par défaut -> marqueur neutre, pseudo conservé.
String normalizeCommanderName(String name) {
  final t = name.trim();
  if (t.startsWith(defaultCommanderMarker)) return t;
  final m = RegExp(r'^(?:cdt|cdr|kmd)\\s*(\\d+)$', caseSensitive: false).firstMatch(t);
  if (m != null) return '$defaultCommanderMarker${m.group(1)}';
  if (RegExp(r'^(?:commandant|komandieris)$', caseSensitive: false).hasMatch(t)) {
    return defaultCommanderMarker;
  }
  return name;
}

/// Nom de commandant par défaut (« Commandant », « Cdt 2 ») re-traduit.
/// (« commander » anglais exclu volontairement : trop proche des textes de cartes.)""")

# isGenericCommanderName : reconnaît les marqueurs et les variantes traduites
edit('lib/domain/models.dart',
     """  return RegExp(
    r'^(Commandant|Cdt|Cmd)( \\d+)?$',
    caseSensitive: false,
  ).hasMatch(trimmed);""",
     """  if (trimmed.startsWith(defaultCommanderMarker)) return true;
  return RegExp(
    r'^(Commandant|Commander|Komandieris|Cdt|Cdr|Kmd|Cmd)( \\d+)?$',
    caseSensitive: false,
  ).hasMatch(trimmed);""")

# Player : getter displayName + fromJson normalisé
edit('lib/domain/models.dart',
     '  factory Player.fromJson(Map<String, dynamic> json) {',
     """  /// Nom affiché, toujours résolu dans la langue courante.
  String get displayName => displayPlayerName(name);

  factory Player.fromJson(Map<String, dynamic> json) {""")
edit('lib/domain/models.dart',
     "      name: json['name'] as String? ?? tt('night_player'),",
     "      name: normalizePlayerName(json['name'] as String? ?? tt('night_player')),")

# Commander.fromJson
edit('lib/domain/models.dart',
     "      name: json['name'] as String? ?? tt('setup_default_commander'),",
     "      name: normalizeCommanderName(json['name'] as String? ?? tt('setup_default_commander')),")

# Game.start : marqueur si nom vide, sinon normalisé
edit('lib/domain/models.dart',
     "          name: rawName.isEmpty ? tt('d_player_n', {'n': '${i + 1}'}) : rawName,",
     "          name: rawName.isEmpty ? '$defaultPlayerMarker${i + 1}' : normalizePlayerName(rawName),")

# création commandant par défaut (models)
edit('lib/domain/models.dart',
     "        commanders.add(Commander(id: newId('cmd'), name: tt('setup_default_commander')));",
     "        commanders.add(Commander(id: newId('cmd'), name: defaultCommanderMarker));")

# PlaygroupPlayer fromJson + fromGame
edit('lib/domain/models.dart',
     "      name: json['name'] as String? ?? '',",
     "      name: normalizePlayerName(json['name'] as String? ?? ''),")
edit('lib/domain/models.dart',
     '            name: player.name,',
     '            name: normalizePlayerName(player.name),')

# ---------- game_controller.dart ----------
edit('lib/domain/game_controller.dart',
     """    final label = (name ?? '').trim().isEmpty
        ? tt('d_player_n', {'n': '${index + 1}'})
        : name!.trim();
    _commit('Ajout de $label', () {""",
     """    final label = (name ?? '').trim().isEmpty
        ? '$defaultPlayerMarker${index + 1}'
        : name!.trim();
    _commit(tt('d_ajout_de', {'name': displayPlayerName(label)}), () {""")
edit('lib/domain/game_controller.dart',
     '      final newbie = Player(\n        id: newId(\'p\'),\n        name: label,',
     '      final newbie = Player(\n        id: newId(\'p\'),\n        name: normalizePlayerName(label),')
edit('lib/domain/game_controller.dart',
     "          name: tt('d_player_n', {'n': '${index + 1}'}),",
     "          name: '$defaultPlayerMarker${index + 1}',")
edit('lib/domain/game_controller.dart',
     "name: tt('setup_default_commander')",
     "name: defaultCommanderMarker", count=0)
edit('lib/domain/game_controller.dart',
     "tt('d_cdt_n', {'n': '${i + 1}'})",
     "'$defaultCommanderMarker${i + 1}'")
edit('lib/domain/game_controller.dart',
     "    _commitSeat(playerId, '${displayPlayerName(player.name)} devient $trimmed', () => player.name = trimmed);",
     "    _commitSeat(playerId, tt('d_rename_deviens', {'old': displayPlayerName(player.name), 'new': trimmed}), () => player.name = normalizePlayerName(trimmed));")

# ---------- setup_screen.dart ----------
edit('lib/ui/setup/setup_screen.dart',
     "          name: tt('d2_joueur_index_1_febcea', {'v0': index + 1}),",
     "          name: '$defaultPlayerMarker${index + 1}',")
edit('lib/ui/setup/setup_screen.dart',
     "name: tt('setup_default_commander')",
     "name: defaultCommanderMarker", count=0)
edit('lib/ui/setup/setup_screen.dart',
     "                              ? player.name\n",
     "                              ? displayPlayerName(player.name)\n")

# ---------- player_profile.dart ----------
edit('lib/domain/player_profile.dart',
     "      name: json['name'] as String? ?? tt('night_player'),",
     "      name: normalizePlayerName(json['name'] as String? ?? tt('night_player')),")
edit('lib/domain/player_profile.dart',
     "      name: name.trim().isEmpty ? tt('night_player') : name.trim(),",
     "      name: normalizePlayerName(name.trim().isEmpty ? tt('night_player') : name.trim()),")

# ---------- night_session.dart ----------
edit('lib/domain/night_session.dart',
     """      name: (json['name'] as String? ?? tt('night_player')).trim().isEmpty
          ? tt('night_player')
          : (json['name'] as String).trim(),""",
     """      name: normalizePlayerName(
        (json['name'] as String? ?? '').trim().isEmpty
            ? tt('night_player')
            : (json['name'] as String).trim(),
      ),""")
edit('lib/domain/night_session.dart',
     "    roster.add(NightPlayer(id: newId('np'), name: trimmed, color: color));",
     "    roster.add(NightPlayer(id: newId('np'), name: normalizePlayerName(trimmed), color: color));")

# ---------- night_hub_screen.dart ----------
edit('lib/ui/night/night_hub_screen.dart',
     "            ? [tt('setup_default_commander')]",
     "            ? [defaultCommanderMarker]")

# ---------- profiles_sheet.dart : affichage ----------
edit('lib/ui/sheets/profiles_sheet.dart',
     'title: Text(profile.name),',
     'title: Text(displayPlayerName(profile.name)),')

# imports models.dart manquants
for f in ['lib/ui/sheets/profiles_sheet.dart']:
    raw = open(f, encoding='utf-8', newline='').read()
    if 'displayPlayerName' in raw and 'domain/models.dart' not in raw:
        crlf = '\r\n' in raw
        txt = raw.replace('\r\n', '\n')
        lines = txt.split('\n')
        idxs = [i for i, l in enumerate(lines) if l.startswith('import ')]
        lines.insert(idxs[-1] + 1 if idxs else 0, "import 'package:mtg_table/domain/models.dart';")
        txt = '\n'.join(lines)
        if crlf: txt = txt.replace('\n', '\r\n')
        open(f, 'w', encoding='utf-8', newline='').write(txt)
        print('+import models:', f)
print('done')
