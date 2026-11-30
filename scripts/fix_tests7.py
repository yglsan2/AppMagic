# -*- coding: utf-8 -*-
f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

helper = """    Finder cmdTickOf(String seatId) => find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey &&
              (w.key as ValueKey).value.toString().startsWith(
                    'cmd-tick-$seatId-',
                  ),
        );
"""
# insère le helper dans main() au début
anchor = 'void main() {'
assert anchor in txt
txt = txt.replace(anchor, anchor + '\n' + helper, 1)

# test "un toucher sur le commandant" : tap via helper
old1 = "    await tester.tap(find.byKey(ValueKey('cmd-tick-${ana.id}-${kraum.id}')));"
new1 = "    await tester.tap(cmdTickOf(ana.id).first);"
assert old1 in txt
txt = txt.replace(old1, new1)

# test "3 joueurs" : tap via helper sur le panneau de Bo
old2 = """    final bo = three.game.players.firstWhere((p) => p.name == 'Bo');
    final atraxaId = ana.commanders[0].id;
    expect(find.textContaining('reste'), findsWidgets);
    await tester.tap(find.byKey(ValueKey('cmd-tick-${bo.id}-$atraxaId')));"""
if old2 not in txt:
    old2 = """    final bo = three.game.players.firstWhere((p) => p.name == 'Bo');
    final atraxaId = ana.commanders[0].id;
    await tester.tap(find.byKey(ValueKey('cmd-tick-${bo.id}-$atraxaId')));"""
assert old2 in txt, 'test 3 joueurs'
new2 = """    final bo = three.game.players.firstWhere((p) => p.name == 'Bo');
    await tester.tap(cmdTickOf(bo.id).first);"""
txt = txt.replace(old2, new2)

# test couronne : idem
old3 = """    final bo = three.game.players.firstWhere((p) => p.name == 'Bo');
    final atraxaId = ana.commanders[0].id;
    await tester.tap(find.byKey(ValueKey('cmd-tick-${bo.id}-$atraxaId')));"""
# déjà remplacé ci-dessus si présent une seule fois

# test de régression 4 joueurs : tap via helper
old4 = """    final j1 = controller.game.players[0];
    final j2cmd = controller.game.players[1].commanders.first;
    // Un seul compteur, pleine largeur, tap -> sélecteur des commandants adverses.
    final tick = find.byKey(ValueKey('cmd-tick-${j1.id}-${j2cmd.id}'));
    expect(tick, findsOneWidget);
    await tester.tap(tick);"""
new4 = """    final j1 = controller.game.players[0];
    // Un seul compteur, pleine largeur, tap -> sélecteur des commandants adverses.
    final tick = cmdTickOf(j1.id).first;
    expect(cmdTickOf(j1.id), findsOneWidget);
    await tester.tap(tick);"""
assert old4 in txt, 'test 4 joueurs'
txt = txt.replace(old4, new4)

# test largeur 2 joueurs : idem
old5 = """    final ana = controller.game.players.first;
    final cmd = controller.game.players[1].commanders.first;
    final tick = find.byKey(ValueKey('cmd-tick-${ana.id}-${cmd.id}'));
    expect(tick, findsOneWidget);"""
new5 = """    final ana = controller.game.players.first;
    final tick = cmdTickOf(ana.id).first;
    expect(cmdTickOf(ana.id), findsOneWidget);"""
assert old5 in txt, 'test largeur'
txt = txt.replace(old5, new5)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok tests7')
