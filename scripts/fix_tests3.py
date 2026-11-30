# -*- coding: utf-8 -*-
f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# Test 1 (4 joueurs, selfScoring) : tap par clé du compteur de Celia dans le panneau d'Ana
old1 = """    final anaPanel = find.ancestor(
      of: find.text('Ana'),
      matching: find.byType(PlayerPanel),
    ).first;
    await tester.tap(
      find.descendant(of: anaPanel, matching: find.text('Cdt')).first,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cdt Celia'), findsOneWidget);
    await tester.tap(find.text('Cdt Celia'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Cdt Celia'), findsOneWidget);
    expect(find.text('Cdt Bo'), findsNothing);
    noOverflow(tester.takeException(), 'choix commandant');"""
new1 = """    final ana = picked.game.players.firstWhere((p) => p.name == 'Ana');
    final celiaCmd = picked.game.players
        .firstWhere((p) => p.name == 'Celia')
        .commanders
        .first
        .id;
    // Tous les compteurs sont visibles ; le tap ouvre le picker.
    expect(find.textContaining('reste'), findsWidgets);
    await tester.tap(find.byKey(ValueKey('cmd-tick-${ana.id}-$celiaCmd')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cdt Celia'), findsOneWidget);
    await tester.tap(find.text('Cdt Celia'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Cdt Bo'), findsNothing);
    noOverflow(tester.takeException(), 'choix commandant');"""
assert old1 in txt, 'test1 introuvable'
txt = txt.replace(old1, new1)

# Test 2 (3 joueurs)
old2 = """    final anaPanel = find.ancestor(
      of: find.text('Ana'),
      matching: find.byType(PlayerPanel),
    ).first;
    await tester.tap(
      find.descendant(of: anaPanel, matching: find.text('Cdt')).first,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cdt Celia'), findsOneWidget);
    await tester.tap(find.text('Cdt Celia'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Cdt Celia'), findsOneWidget);
    expect(find.text('Cdt Bo'), findsNothing);
    expect(find.byIcon(Icons.visibility), findsNothing);"""
new2 = """    final ana = three.game.players.firstWhere((p) => p.name == 'Ana');
    final celiaCmd = three.game.players
        .firstWhere((p) => p.name == 'Celia')
        .commanders
        .first
        .id;
    expect(find.textContaining('reste'), findsWidgets);
    await tester.tap(find.byKey(ValueKey('cmd-tick-${ana.id}-$celiaCmd')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cdt Celia'), findsOneWidget);
    await tester.tap(find.text('Cdt Celia'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Cdt Bo'), findsNothing);
    expect(find.byIcon(Icons.visibility), findsNothing);"""
assert old2 in txt, 'test2 introuvable'
txt = txt.replace(old2, new2)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok tests 1&2')
