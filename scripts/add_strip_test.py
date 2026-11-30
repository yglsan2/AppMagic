# -*- coding: utf-8 -*-
import os
for f in ['test/repro_cmd_test.dart', 'test/repro_cmd2_test.dart', 'test/repro_cmd3_test.dart', 'test/repro_cmd4_test.dart', 'test/repro_cmd5_test.dart']:
    if os.path.exists(f):
        os.remove(f)
        print('rm', f)

f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
test = """
  testWidgets('les compteurs de dégâts de commandant sont visibles à 4 joueurs', (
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
    for (final size in [Size(390, 844), Size(844, 390)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await pumpTable(tester, size, controller);
      await tester.pump(const Duration(milliseconds: 300));
      // Chaque panneau affiche les compteurs des commandants adverses.
      expect(find.textContaining('reste'), findsWidgets,
          reason: 'compteurs commandant manquants en ${size.width}x${size.height}');
      expect(tester.takeException(), isNull);
    }
  });
"""
idx = txt.rstrip().rfind('\n}')
txt = txt[:idx] + test + txt[idx:]
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok test ajouté')
