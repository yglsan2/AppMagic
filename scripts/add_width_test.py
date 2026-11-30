# -*- coding: utf-8 -*-
f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
test = """
  testWidgets('à 2 joueurs le compteur commandant occupe toute la largeur', (
    tester,
  ) async {
    final controller = GameController(
      game: Game.start(playerCount: 2, names: ['J1', 'J2']),
    );
    addTearDown(controller.dispose);
    await pumpTable(tester, const Size(390, 844), controller);
    await tester.pump(const Duration(milliseconds: 300));
    final ana = controller.game.players.first;
    final cmd = controller.game.players[1].commanders.first;
    final tick = find.byKey(ValueKey('cmd-tick-${ana.id}-${cmd.id}'));
    expect(tick, findsOneWidget);
    final tickW = tester.getRect(tick.first).width;
    final panel = find
        .ancestor(of: find.text('J1'), matching: find.byType(PlayerPanel))
        .first;
    final panelW = tester.getRect(panel).width;
    // Le compteur s'étire sur (presque) toute la largeur du panneau.
    expect(tickW, greaterThan(panelW * 0.6),
        reason: 'tick=$tickW panel=$panelW');
    expect(tester.takeException(), isNull);
  });
"""
idx = txt.rstrip().rfind('\n}')
txt = txt[:idx] + test + txt[idx:]
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok')
