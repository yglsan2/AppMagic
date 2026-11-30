# -*- coding: utf-8 -*-
for f in ['lib/ui/sheets/dice_sheet.dart', 'lib/ui/sheets/restart_sheet.dart']:
    raw = open(f, encoding='utf-8', newline='').read()
    if 'displayPlayerName' not in raw or 'domain/models.dart' in raw:
        continue
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    lines = txt.split('\n')
    idxs = [i for i, l in enumerate(lines) if l.startswith('import ')]
    lines.insert(idxs[-1] + 1 if idxs else 0, "import 'package:mtg_table/domain/models.dart';")
    txt = '\n'.join(lines)
    if crlf:
        txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('+import models:', f)
print('done')
