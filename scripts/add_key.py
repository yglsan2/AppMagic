# -*- coding: utf-8 -*-
import sys

def esc(s):
    return s.replace('\\', '\\\\').replace("'", "\\'")

key = sys.argv[1]
entries = {'fr': sys.argv[2], 'en': sys.argv[3], 'lv': sys.argv[4]}
for lang, p in [('fr', 'lib/l10n/catalog_fr.dart'), ('en', 'lib/l10n/catalog_en.dart'), ('lv', 'lib/l10n/catalog_lv.dart')]:
    raw = open(p, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    body = raw.replace('\r\n', '\n')
    assert key not in body, key
    idx = body.rfind('\n};')
    body = body[:idx+1] + "  '" + key + "': '" + esc(entries[lang]) + "',\n" + body[idx+1:]
    if crlf:
        body = body.replace('\n', '\r\n')
    open(p, 'w', encoding='utf-8', newline='').write(body)
    print(p, 'ok')
