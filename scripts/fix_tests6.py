# -*- coding: utf-8 -*-
f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

txt = txt.replace('  });;\n', '  });\n')
# les commandants nommés CmdN donnent des libellés « Cdt CmdN »
txt = txt.replace("expect(find.text('Cdt J2'), findsOneWidget);", "expect(find.text('Cdt Cmd2'), findsOneWidget);")
txt = txt.replace("expect(find.text('Cdt J3'), findsOneWidget);", "expect(find.text('Cdt Cmd3'), findsOneWidget);")
txt = txt.replace("expect(find.text('Cdt J4'), findsOneWidget);", "expect(find.text('Cdt Cmd4'), findsOneWidget);")
txt = txt.replace("await tester.tap(find.text('Cdt J3'));", "await tester.tap(find.text('Cdt Cmd3'));")

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok')
