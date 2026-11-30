# -*- coding: utf-8 -*-
f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# Test 1 : tap par clé du compteur de Kraum (libellé distinct maintenant)
old1 = "    await tester.tap(find.descendant(of: anaPanel, matching: find.text('Cdt')).first);\n    await tester.pump();\n    await tester.pump(const Duration(milliseconds: 300));\n    await tester.tap(find.text('Cdt Bo · Kraum'));"
new1 = "    await tester.tap(find.byKey(ValueKey('cmd-tick-${ana.id}-${kraum.id}')));\n    await tester.pump();\n    await tester.pump(const Duration(milliseconds: 300));\n    await tester.tap(find.text('Cdt Bo · Kraum').last);"
assert old1 in txt, 'test1'
txt = txt.replace(old1, new1)

# Test 2 (couronne) : tap par clé du compteur d'Atraxa dans le panneau de Bo
old2 = """    await tester.tap(find.descendant(of: boPanel, matching: find.text('Cdt')).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cdt Ana · Atraxa'), findsOneWidget);
    expect(find.text('Cdt Ana · 2'), findsOneWidget);"""
new2 = """    final bo = three.game.players.firstWhere((p) => p.name == 'Bo');
    final atraxaId = ana.commanders[0].id;
    await tester.tap(find.byKey(ValueKey('cmd-tick-${bo.id}-$atraxaId')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Le picker liste les deux commandants d'Ana (Atraxa + Cdt 2).
    expect(find.text('Cdt Ana · Atraxa'), findsWidgets);
    expect(find.text('Cdt Ana · 2'), findsWidgets);"""
assert old2 in txt, 'test2'
txt = txt.replace(old2, new2)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok')
