# -*- coding: utf-8 -*-
f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

if "option_glyphs.dart" not in txt:
    txt = txt.replace(
        "import 'package:mtg_table/ui/widgets/help_tip.dart';",
        "import 'package:mtg_table/ui/widgets/help_tip.dart';\nimport 'package:mtg_table/ui/widgets/option_glyphs.dart';")

test = """
  testWidgets('le logo de bénédiction suit le toggle (gris éteint, vert allumé)', (
    tester,
  ) async {
    final controller = GameController(
      game: Game.start(playerCount: 2, names: ['J1', 'J2']),
    );
    addTearDown(controller.dispose);
    await pumpTable(tester, const Size(1280, 800), controller);
    await tester.pump(const Duration(milliseconds: 300));

    Finder blessingMarksOf(String name) => find.descendant(
          of: find.ancestor(
            of: find.text(name),
            matching: find.byType(PlayerPanel),
          ).first,
          matching: find.byWidgetPredicate(
            (w) => w is LitMark && w.kind == OptionMarkKind.blessing,
          ),
        );

    final id = controller.game.players.first.id;
    expect(
      tester.widget<LitMark>(blessingMarksOf('J1')).lit,
      isFalse,
      reason: 'éteinte au départ : logo gris',
    );
    controller.toggleBlessing(id);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.widget<LitMark>(blessingMarksOf('J1')).lit,
      isTrue,
      reason: 'allumée après toggle : logo vert',
    );
    controller.toggleBlessing(id);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.widget<LitMark>(blessingMarksOf('J1')).lit,
      isFalse,
      reason: 'désactivée après second toggle : logo repasse gris',
    );
  });
"""
idx = txt.rstrip().rfind('\n}')
txt = txt[:idx] + test + txt[idx:]
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok')
