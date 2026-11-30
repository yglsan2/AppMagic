import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mtg_table/domain/game_controller.dart';
import 'package:mtg_table/domain/planar_decks.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/l10n/tt.dart';
import 'package:mtg_table/domain/models.dart';

Future<void> showDiceSheet(BuildContext context, GameController controller) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: DiceSheet(controller: controller),
      );
    },
  );
}

class DiceSheet extends StatefulWidget {
  const DiceSheet({super.key, required this.controller});

  final GameController controller;

  @override
  State<DiceSheet> createState() => _DiceSheetState();
}

class _DiceSheetState extends State<DiceSheet> {
  final Random _random = Random();
  int _sides = 20;
  int _count = 1;
  String _result = tt('s_pret_76dd26');
  String _detail = '';

  void _roll() {
    final dice = [for (var i = 0; i < _count; i++) _random.nextInt(_sides) + 1];
    final total = dice.fold<int>(0, (sum, value) => sum + value);
    setState(() {
      _result = '$total';
      _detail = _count == 1
          ? 'd$_sides'
          : '${dice.join(' + ')}  ·  ${_count}d$_sides';
    });
  }

  void _coin() {
    final face = _random.nextBool();
    setState(() {
      _result = face ? tt('s_pile_face') : tt('s_face_8af586');
      _detail = tt('s_piece_153d91');
    });
  }

  void _planar() {
    final roll = widget.controller.rollPlanarDie();
    setState(() {
      _result = planarFaceLabel(roll.face);
      _detail = widget.controller.game.planechase
          ? tt('d_roll_cost', {'cost': '${roll.cost}', 'next': '${roll.cost + 1}'})
          : tt('s_pas_de_course_planaire_e67f07');
    });
  }

  void _starter() {
    final players = widget.controller.game.players;
    final open = [
      for (var i = 0; i < players.length; i++)
        if (!players[i].conceded) i,
    ];
    if (open.isEmpty) return;
    final index = open[_random.nextInt(open.length)];
    widget.controller.setActive(index);
    setState(() {
      _result = displayPlayerName(players[index].name);
      _detail = tt('s_commence_5f36a4');
    });
  }

  void _highRoll() {
    final players = widget.controller.game.players;
    final rolls = <String>[];
    var best = -1;
    final winners = <int>[];
    for (var i = 0; i < players.length; i++) {
      if (players[i].conceded) continue;
      final value = _random.nextInt(20) + 1;
      rolls.add('${displayPlayerName(players[i].name)} $value');
      if (value > best) {
        best = value;
        winners
          ..clear()
          ..add(i);
      } else if (value == best) {
        winners.add(i);
      }
    }
    setState(() {
      if (winners.length == 1) {
        _result = players[winners.first].name;
        _detail = tt('d_best_roll', {'best': '$best', 'rolls': rolls.join(' · ')});
        widget.controller.setActive(winners.first);
      } else {
        _result = tt('s_egalite_3f5343');
        _detail = rolls.join(' · ');
      }
    });
  }

  void _randomOpponent() {
    final players = widget.controller.game.players;
    final active = players[widget.controller.game.activeIndex].id;
    final open = [
      for (final player in players)
        if (!player.conceded && player.id != active) player,
    ];
    if (open.isEmpty) {
      setState(() {
        _result = '—';
        _detail = tt('s_pas_d_adversaire_11771b');
      });
      return;
    }
    final pick = open[_random.nextInt(open.length)];
    setState(() {
      _result = pick.name;
      _detail = tt('s_adversaire_au_hasard_8681f7');
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(
          _result,
          textAlign: TextAlign.center,
          style: lifeStyle(64, Colors.white),
        ),
        Text(_detail, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final sides in const [2, 4, 6, 8, 10, 12, 20, 100])
              ChoiceChip(
                label: Text('d$sides'),
                selected: _sides == sides,
                onSelected: (_) => setState(() => _sides = sides),
              ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _count > 1 ? () => setState(() => _count--) : null,
              icon: Icon(Icons.remove),
            ),
            Text(
              tt('d_dice_count', {'count': '$_count', 's': _count > 1 ? 's' : ''}),
              style: TextStyle(fontSize: 18),
            ),
            IconButton(
              onPressed: _count < 12 ? () => setState(() => _count++) : null,
              icon: Icon(Icons.add),
            ),
          ],
        ),
        FilledButton(onPressed: _roll, child: Text(tt('s_lancer_f7407e'))),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton(onPressed: _coin, child: Text(tt('s_piece_153d91'))),
            OutlinedButton(
              onPressed: _planar,
              child: Text(tt('s_de_planaire_b315df')),
            ),
            OutlinedButton(
              onPressed: _starter,
              child: Text(tt('s_qui_commence_6f652d')),
            ),
            OutlinedButton(
              onPressed: _highRoll,
              child: Text(tt('s_plus_haut_d20_bd5a1b')),
            ),
            OutlinedButton(
              onPressed: _randomOpponent,
              child: Text(tt('s_adversaire_au_hasard_8681f7')),
            ),
          ],
        ),
      ],
    );
  }
}
