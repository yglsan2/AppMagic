import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_table/domain/game_controller.dart';
import 'package:mtg_table/domain/models.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/ui/sheets/settings_sheet.dart';

GameController pod({int players = 4, int life = 40}) {
  return GameController(
    game: Game.start(
      format: MatchFormat.commander,
      playerCount: players,
      startingLife: life,
      names: [for (var i = 0; i < players; i++) 'P$i'],
      commanderNames: [
        for (var i = 0; i < players; i++) ['Cmd$i'],
      ],
    ),
  );
}

void main() {
  test('undo/redo restaure exactement PV, compteurs, mana et dégâts cdt', () {
    final c = pod();
    final a = c.game.players[0];
    final b = c.game.players[1];
    c.bumpStat(a.id, Stat.clue, 3);
    c.bumpMana(a.id, 'U', 4);
    c.addCustom(a.id, 'Indices');
    final counter = a.custom.first;
    c.bumpCustom(a.id, counter.id, 2);
    c.addLife(a.id, -7);
    final cmd = b.commanders.first;
    c.addCommanderDamage(defenderId: a.id, commanderId: cmd.id, delta: 5);

    final lifeAfter = c.playerById(a.id).life;
    final clueAfter = c.playerById(a.id).clue;
    final takenAfter = c.playerById(a.id).damageTaken[cmd.id];

    c.undo(); // dégâts commandant
    c.undo(); // PV
    c.undo(); // valeur du compteur custom
    c.undo(); // ajout du compteur custom
    c.undo(); // mana
    c.undo(); // clue
    expect(c.playerById(a.id).life, 40);
    expect(c.playerById(a.id).clue, 0);
    expect(c.playerById(a.id).mana['U'], 0);
    expect(c.playerById(a.id).custom, isEmpty);
    expect(c.playerById(a.id).damageTaken[cmd.id] ?? 0, 0);

    c.redo();
    c.redo();
    c.redo();
    c.redo();
    c.redo();
    c.redo();
    expect(c.playerById(a.id).life, lifeAfter);
    expect(c.playerById(a.id).clue, clueAfter);
    expect(c.playerById(a.id).damageTaken[cmd.id], takenAfter);
  });

  test('le snapshot undo n’est pas muté par les actions suivantes', () {
    final c = pod();
    final a = c.game.players[0];
    c.addLife(a.id, -5);
    final snapshotLife = c.undoStack.last.before.playerById(a.id).life;
    expect(snapshotLife, 40);
    c.addLife(a.id, -5);
    c.addLife(a.id, -5);
    // Le premier snapshot vaut toujours 40, malgré les changements ultérieurs.
    expect(c.undoStack.first.before.playerById(a.id).life, 40);
    expect(c.undoStack.last.before.playerById(a.id).life, 30);
  });

  test('lifeSeries suit l’historique des PV', () {
    final c = pod();
    final a = c.game.players[0];
    c.addLife(a.id, -5);
    c.addLife(a.id, -3);
    c.addLife(a.id, 2);
    expect(c.lifeSeries(a.id), [40, 35, 32, 34]);
  });

  test('rematch remet à zéro les nouveaux compteurs', () {
    final c = pod();
    final a = c.game.players[0];
    c.bumpStat(a.id, Stat.clue, 2);
    c.bumpStat(a.id, Stat.food, 1);
    c.bumpStat(a.id, Stat.blood, 3);
    c.bumpStat(a.id, Stat.trail, 1);
    c.bumpStat(a.id, Stat.gold, 4);
    c.bumpStat(a.id, Stat.powerstone, 2);
    c.toggleBlessing(a.id);
    c.rematch();
    final p = c.playerById(a.id);
    expect(p.clue, 0);
    expect(p.food, 0);
    expect(p.blood, 0);
    expect(p.trail, 0);
    expect(p.gold, 0);
    expect(p.powerstone, 0);
    expect(p.blessing, false);
    expect(p.life, 40);
  });

  test('la bénédiction ne se retire pas (CR 702.153)', () {
    final c = pod();
    final a = c.game.players[0];
    c.toggleBlessing(a.id);
    expect(c.playerById(a.id).blessing, isTrue);
    c.toggleBlessing(a.id);
    expect(c.playerById(a.id).blessing, isTrue);
  });

  test('21 dégâts du même commandant éliminent', () {
    final c = pod();
    final a = c.game.players[0];
    final b = c.game.players[1];
    final cmd = b.commanders.first;
    c.addCommanderDamage(defenderId: a.id, commanderId: cmd.id, delta: 20);
    expect(c.game.isDefeated(c.playerById(a.id)), isFalse);
    c.addCommanderDamage(defenderId: a.id, commanderId: cmd.id, delta: 1);
    expect(c.game.isDefeated(c.playerById(a.id)), isTrue);
    // 20 d’un commandant + 20 d’un autre ne tuent pas (PV de départ hauts
    // pour que les dégâts liés aux PV ne tuent pas non plus).
    final c2 = pod(life: 100);
    final x = c2.game.players[0];
    final y = c2.game.players[1];
    final z = c2.game.players[2];
    c2.addCommanderDamage(defenderId: x.id, commanderId: y.commanders.first.id, delta: 20);
    c2.addCommanderDamage(defenderId: x.id, commanderId: z.commanders.first.id, delta: 20);
    expect(c2.game.isDefeated(c2.playerById(x.id)), isFalse);
  });

  test('keepAwake persiste en JSON et vaut true par défaut', () {
    final off = AppSettings.defaults.copyWith(keepAwake: false);
    expect(AppSettings.fromJson(off.toJson()).keepAwake, isFalse);
    expect(AppSettings.fromJson(const {}).keepAwake, isTrue);
    expect(AppSettings.defaults.keepAwake, isTrue);
  });

  testWidgets('le réglage écran toujours allumé est dans les réglages', (
    tester,
  ) async {
    var current = AppSettings.defaults;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SettingsSheet(
              settings: current,
              onChanged: (next) => setState(() => current = next),
              cast: CastTone.standard,
              onCast: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Écran toujours allumé'),
      120,
      scrollable: find.byType(Scrollable),
    );
    await tester.pump();
    expect(find.text('Écran toujours allumé'), findsOneWidget);
    final tile = find.ancestor(
      of: find.text('Écran toujours allumé'),
      matching: find.byType(SwitchListTile),
    );
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);
    await tester.tap(tile);
    await tester.pump();
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);
    expect(current.keepAwake, isFalse);
  });

  test('seatVersion ne bump que le siège touché', () {
    final c = pod();
    final a = c.game.players[0];
    final b = c.game.players[1];
    final va = c.seatVersion(a.id);
    final vb = c.seatVersion(b.id);
    var aCount = va.value;
    var bCount = vb.value;
    c.addLife(a.id, -1);
    expect(va.value, aCount + 1);
    expect(vb.value, bCount);
    expect(c.lastTouchedSeats, {a.id});
    c.nextTurn();
    expect(c.lastTouchedSeats, isEmpty);
    expect(vb.value, greaterThan(bCount));
  });
}
