# -*- coding: utf-8 -*-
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

# playerTag : reconnaît le marqueur neutre
edit('lib/theme/app_theme.dart',
     """String playerTag(String name) {
  final match = RegExp(
    r'^(?:joueur|player|spēlētājs)\\s*(\\d+)$',
    caseSensitive: false,
  ).firstMatch(name.trim());
  if (match != null) return match.group(1)!;
  return playerInitial(name);
}""",
     """String playerTag(String name) {
  final n = defaultPlayerNumber(name);
  if (n != null) return n;
  return playerInitial(name);
}""")
edit('lib/theme/app_theme.dart',
     "import 'package:flutter/material.dart';",
     "import 'package:flutter/material.dart';\nimport 'package:mtg_table/domain/models.dart';")

# players_sheet : pastille avec playerTag
edit('lib/ui/sheets/players_sheet.dart',
     'initial: player.name,',
     'initial: playerTag(player.name),')

# test : la donnée stockée est le marqueur neutre, l'affichage reste « Cdt 2 »
edit('test/widget_test.dart',
     "    expect(ana.commanders[1].name, 'Cdt 2');",
     "    expect(ana.commanders[1].name, '@cmd:2');\n    expect(displayCommanderName(ana.commanders[1].name), 'Cdt 2');")
print('done')
