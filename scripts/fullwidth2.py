# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

old = """    return _placeEndTurn(counters: counters, turn: endTurn);
  }
}
/// Dialogue de choix d'un commandant adverse"""
new = """    // Compteurs pleine largeur ; le bouton de fin de tour passe en dessous
    // pour garder de grosses zones tactiles sur téléphone.
    if (endTurn == null) return counters;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        counters,
        const SizedBox(height: 4),
        Align(alignment: Alignment.centerRight, child: endTurn),
      ],
    );
  }
}
/// Dialogue de choix d'un commandant adverse"""
assert old in txt
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok strip pleine largeur')
