# -*- coding: utf-8 -*-
f = 'lib/domain/models.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
# 'cmd' exclu : "Cmd0" est un nom propre, pas un nom par défaut
old1 = "RegExp(r'\\b(?:cdt|cdr|kmd|cmd)\\s*(\\d+)\\b', caseSensitive: false),"
new1 = "RegExp(r'\\b(?:cdt|cdr|kmd)\\s*(\\d+)\\b', caseSensitive: false),"
old2 = "RegExp(r'^(?:cdt|cdr|kmd|cmd)\\s*(\\d+)$', caseSensitive: false)"
new2 = "RegExp(r'^(?:cdt|cdr|kmd)\\s*(\\d+)$', caseSensitive: false)"
assert old1 in txt and old2 in txt
txt = txt.replace(old1, new1).replace(old2, new2)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok')
