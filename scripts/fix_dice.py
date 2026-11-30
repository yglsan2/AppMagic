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

edit('lib/ui/sheets/dice_sheet.dart',
     '_result = players[index].name;',
     '_result = displayPlayerName(players[index].name);')
edit('lib/ui/sheets/dice_sheet.dart',
     "_result = face ? 'Pile' : tt('s_face_8af586');",
     "_result = face ? tt('s_pile_face') : tt('s_face_8af586');")
print('done')
