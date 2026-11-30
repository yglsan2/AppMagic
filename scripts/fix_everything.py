# -*- coding: utf-8 -*-
"""Traduction totale : commandants par défaut, formats archivés, stats, chips Cdt."""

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

# --- models.dart : displayCommanderName + archivedFormatLabel + translateEmbeddedNames étendu ---
edit('lib/domain/models.dart',
     """/// Re-traduit dans un texte composé les noms par défaut embarqués
/// (« Joueur 2 » -> « Player 2 ») : journaux, flashs, logs enregistrés.
String translateEmbeddedNames(String text) {
  return text.replaceAllMapped(_embeddedNamePattern, (m) {
    return tt('d_player_n', {'n': m.group(1)!});
  });
}""",
     """/// Re-traduit dans un texte composé les noms par défaut embarqués
/// (« Joueur 2 » -> « Player 2 », « Cdt 2 » -> « Cdr 2 », « Commandant » -> ...).
String translateEmbeddedNames(String text) {
  var out = text.replaceAllMapped(_embeddedNamePattern, (m) {
    return tt('d_player_n', {'n': m.group(1)!});
  });
  out = out.replaceAllMapped(
    RegExp(r'\\b(?:cdt|cdr|kmd|cmd)\\s*(\\d+)\\b', caseSensitive: false),
    (m) => tt('d_cdt_n', {'n': m.group(1)!}),
  );
  out = out.replaceAllMapped(
    RegExp(r'\\b(?:commandant|komandieris)\\b', caseSensitive: false),
    (_) => tt('setup_default_commander'),
  );
  return out;
}

/// Nom de commandant par défaut (« Commandant », « Cdt 2 ») re-traduit.
/// (« commander » anglais exclu volontairement : trop proche des textes de cartes.)
String displayCommanderName(String name) {
  final t = name.trim();
  final m = RegExp(r'^(?:cdt|cdr|kmd|cmd)\\s*(\\d+)$', caseSensitive: false)
      .firstMatch(t);
  if (m != null) return tt('d_cdt_n', {'n': m.group(1)!});
  if (RegExp(r'^(?:commandant|komandieris)$', caseSensitive: false).hasMatch(t)) {
    return tt('setup_default_commander');
  }
  return name;
}""")

edit('lib/domain/models.dart',
     """FormatInfo formatInfo(MatchFormat format) {
  return formatCatalog.firstWhere((info) => info.format == format);
}""",
     """FormatInfo formatInfo(MatchFormat format) {
  return formatCatalog.firstWhere((info) => info.format == format);
}

/// Label traduit d'un format archivé (stocké comme nom d'enum : « commander »).
String archivedFormatLabel(String formatName) {
  final format = MatchFormat.values.firstWhere(
    (f) => f.name == formatName,
    orElse: () => MatchFormat.commander,
  );
  return formatInfo(format).label;
}""")

# --- commanderChipLabel : préfixe traduit + noms traduits ---
edit('lib/domain/models.dart',
     """  final generic = isGenericCommanderName(commander.name);
  final String base;
  if (!multiple) {
    base = generic ? 'Cdt ${owner.name}' : 'Cdt ${commander.name}';
  } else {
    final index =
        owner.commanders.indexWhere((item) => item.id == commander.id) + 1;
    return generic
        ? 'Cdt ${owner.name} · $index'
        : 'Cdt ${owner.name} · ${commander.name}';
  }
  return base;""",
     """  final generic = isGenericCommanderName(commander.name);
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
      : '${tt('d_cdt_name', {'name': ownerName})} · ${displayCommanderName(commander.name)}';""")

# --- counters_sheet (dent crantée) : titre joueur + taxe commandant ---
edit('lib/ui/sheets/counters_sheet.dart',
     'Text(\n              player.name,',
     'Text(\n              displayPlayerName(player.name),')
edit('lib/ui/sheets/counters_sheet.dart',
     "{'v0': commander.name}",
     "{'v0': displayCommanderName(commander.name)}")

# --- player_panel : shortCmd ---
edit('lib/ui/widgets/player_panel.dart',
     'shortCmd(commander.name)',
     'shortCmd(displayCommanderName(commander.name))')

# --- stats_screen : titres en dur, commandants, duels, parties archivées ---
edit('lib/ui/stats/stats_screen.dart',
     "Text(\n                  'Victoires',",
     "Text(\n                  tt('s_stats_victoires'),")
edit('lib/ui/stats/stats_screen.dart',
     "Text(\n                    'Commandants',",
     "Text(\n                    tt('s_stats_commandants'),")
edit('lib/ui/stats/stats_screen.dart',
     'title: Text(commander.commander),',
     'title: Text(displayCommanderName(commander.commander)),')
edit('lib/ui/stats/stats_screen.dart',
     "'v2': commander.owner",
     "'v2': displayPlayerName(commander.owner)")
edit('lib/ui/stats/stats_screen.dart',
     "title: Text('${duel.a}  vs  ${duel.b}'),",
     "title: Text(tt('d_stats_vs', {'a': displayPlayerName(duel.a), 'b': displayPlayerName(duel.b)})),")
edit('lib/ui/stats/stats_screen.dart',
     "? tt('s_sans_vainqueur_clair_5eb50d'): '${game.winner} gagne',",
     "? tt('s_sans_vainqueur_clair_5eb50d'): tt('d_stats_winner_wins', {'winner': translateEmbeddedNames(game.winner!)}),")
edit('lib/ui/stats/stats_screen.dart',
     "'${game.players.join(' · ')}\\\\n'",
     "'${translateEmbeddedNames(game.players.join(' · '))}\\\\n'")
edit('lib/ui/stats/stats_screen.dart',
     "'${game.planechase ? ' · Planechase' : ''}'",
     "'${game.planechase ? ' · ${tt('s_stats_planechase_tag')}' : ''}'")

# --- night_hub / night_stats : format + vainqueur + commandants archivés ---
edit('lib/ui/night/night_hub_screen.dart',
     "'${game.format} · ${game.players.map(displayPlayerName).join(', ')}',",
     "'${archivedFormatLabel(game.format)} · ${game.players.map(displayPlayerName).join(', ')}',")
edit('lib/ui/night/night_stats_sheet.dart',
     "? tt('s_sans_vainqueur_clair_5eb50d'): tt('d_victoire_6e60c4', {'v0': game.winner}),",
     "? tt('s_sans_vainqueur_clair_5eb50d'): tt('d_victoire_6e60c4', {'v0': translateEmbeddedNames(game.winner!)}),")
edit('lib/ui/night/night_stats_sheet.dart',
     """                        [
                          game.format,""",
     """                        [
                          archivedFormatLabel(game.format),""")
edit('lib/ui/night/night_stats_sheet.dart',
     "game.commanders.take(2).join(' · '),",
     "translateEmbeddedNames(game.commanders.take(2).join(' · ')),")

# --- recap : commandants ---
edit('lib/domain/recap.dart',
     "final cmds = player.commanders.map((c) => c.name).join(' / ');",
     "final cmds = player.commanders.map((c) => displayCommanderName(c.name)).join(' / ');")
edit('lib/domain/recap.dart',
     "buf.writeln(tt('d_recap_commandants', {'v0': game.commanders.join(' · ')}));",
     "buf.writeln(tt('d_recap_commandants', {'v0': translateEmbeddedNames(game.commanders.join(' · '))}));")

# --- setup_screen _field : aussi re-traduire les noms de commandant par défaut ---
edit('lib/ui/setup/setup_screen.dart',
     """      final translated = displayPlayerName(existing.text);
      if (translated != existing.text) {""",
     """      var translated = displayPlayerName(existing.text);
      if (translated == existing.text) {
        translated = displayCommanderName(existing.text);
      }
      if (translated != existing.text) {""")
edit('lib/ui/setup/setup_screen.dart',
     "return _fields[id] = TextEditingController(text: displayPlayerName(text));",
     "return _fields[id] = TextEditingController(text: displayCommanderName(displayPlayerName(text)));")

# --- imports models.dart manquants ---
for f in ['lib/ui/sheets/counters_sheet.dart', 'lib/ui/stats/stats_screen.dart',
          'lib/ui/night/night_hub_screen.dart', 'lib/ui/night/night_stats_sheet.dart']:
    raw = open(f, encoding='utf-8', newline='').read()
    if ('displayPlayerName' in raw or 'displayCommanderName' in raw or 'translateEmbeddedNames' in raw or 'archivedFormatLabel' in raw) \
       and 'domain/models.dart' not in raw:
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
