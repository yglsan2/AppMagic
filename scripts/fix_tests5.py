# -*- coding: utf-8 -*-
f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# 1) supprime les assertions 'reste' ajoutées pour la version liste
n = txt.count("    expect(find.textContaining('reste'), findsWidgets);\n")
txt = txt.replace("    expect(find.textContaining('reste'), findsWidgets);\n", "")
print('reste assertions supprimées:', n)

# 2) réécrit le test de régression : picker de sélection + compteur choisi
old = txt[txt.find("  testWidgets('les compteurs de dégâts de commandant sont visibles à 4 joueurs'"):]
old = old[:old.find('\n  });') + 5]
new = """  testWidgets('à 4 joueurs, le sélecteur choisit le commandant et affiche son compteur', (
    tester,
  ) async {
    final controller = GameController(
      game: Game.start(
        playerCount: 4,
        names: ['J1', 'J2', 'J3', 'J4'],
        commanderNames: [
          ['Cmd1'],
          ['Cmd2'],
          ['Cmd3'],
          ['Cmd4'],
        ],
      ),
    );
    addTearDown(controller.dispose);
    await pumpTable(tester, const Size(390, 844), controller);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    final j1 = controller.game.players[0];
    final j2cmd = controller.game.players[1].commanders.first;
    // Un seul compteur, pleine largeur, tap -> sélecteur des commandants adverses.
    final tick = find.byKey(ValueKey('cmd-tick-${j1.id}-${j2cmd.id}'));
    expect(tick, findsOneWidget);
    await tester.tap(tick);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cdt J2'), findsOneWidget);
    expect(find.text('Cdt J3'), findsOneWidget);
    expect(find.text('Cdt J4'), findsOneWidget);
    // On choisit J3 : son compteur s'affiche.
    await tester.tap(find.text('Cdt J3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('reste'), findsWidgets);
    expect(tester.takeException(), isNull);
  });"""
assert old in txt
txt = txt.replace(old, new)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok tests5')
