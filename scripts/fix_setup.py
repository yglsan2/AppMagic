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

# _field : nom par défaut re-traduit quand la langue change (réactif au drapeau)
edit('lib/ui/setup/setup_screen.dart',
     """  TextEditingController _field(String id, String text) {
    return _fields.putIfAbsent(id, () => TextEditingController(text: text));
  }""",
     """  TextEditingController _field(String id, String text) {
    final existing = _fields[id];
    if (existing != null) {
      // Nom par défaut (« Joueur 1 ») : re-traduit si la langue a changé.
      // Un nom personnalisé n'est jamais écrasé.
      final translated = displayPlayerName(existing.text);
      if (translated != existing.text) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_fields[id] == existing &&
              displayPlayerName(existing.text) == translated) {
            existing.text = translated;
          }
        });
      }
      return existing;
    }
    return _fields[id] = TextEditingController(text: displayPlayerName(text));
  }""")

# avatar : numéro plutôt que « J »
edit('lib/ui/setup/first_player_draw.dart',
     'playerInitial(player.name),',
     'playerTag(player.name),')
print('done')
