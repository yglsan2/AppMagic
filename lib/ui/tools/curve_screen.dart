import 'package:flutter/material.dart';
import 'package:mtg_table/data/scryfall_client.dart';
import 'package:mtg_table/domain/deck_audit.dart';
import 'package:mtg_table/domain/mana_curve.dart';
import 'package:mtg_table/domain/stats.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/l10n/tt.dart';

class CurveScreen extends StatefulWidget {
  const CurveScreen({super.key, required this.ledger});

  final LocalLedger ledger;

  @override
  State<CurveScreen> createState() => _CurveScreenState();
}

class _CurveScreenState extends State<CurveScreen> {
  final _list = TextEditingController();
  final _commander = TextEditingController();
  var _busy = false;
  String? _error;
  DeckAudit? _audit;

  @override
  void dispose() {
    _list.dispose();
    _commander.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    final zoned = parseZonedDeck(_list.text);
    if (zoned.isEmpty) {
      setState(() {
        _error = tt('s_collez_le_deck_une_carte_par_ligne_avec_le_n_2f33ab');
        _audit = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final counts = <String, int>{};
    for (final line in [...zoned.commander, ...zoned.main, ...zoned.sideboard]) {
      if (basicCurveCard(line.name, line.count) != null) continue;
      counts[line.name] = (counts[line.name] ?? 0) + line.count;
    }
    var found = <String, CurveCard>{};
    if (counts.isNotEmpty) {
      try {
        final looked = await fetchCurveCards(counts);
        found = looked.found;
      } on Object {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _error = tt('s_scryfall_ne_repond_pas_les_terrains_de_base_ce1c17');
          _audit = _auditOf(zoned, const {});
        });
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _audit = _auditOf(zoned, found);
    });
  }

  List<CurveCard> _cards(List<DeckLine> lines, Map<String, CurveCard> found) {
    final cards = <CurveCard>[];
    for (final line in lines) {
      final basic = basicCurveCard(line.name, line.count);
      if (basic != null) {
        cards.add(basic);
        continue;
      }
      final known = found[line.name.toLowerCase()];
      if (known == null) {
        cards.add(CurveCard(name: line.name, count: line.count, mv: 0, unknown: true));
        continue;
      }
      cards.add(copyCount(known, line.count));
    }
    return cards;
  }

  DeckAudit _auditOf(ZonedDeck zoned, Map<String, CurveCard> found) {
    final commanderName = zoned.commander.isEmpty
        ? _commander.text
        : zoned.commander.first.name;
    final record = widget.ledger.commanderNamed(commanderName);
    return auditDeck(
      commander: _cards(zoned.commander, found),
      main: _cards(zoned.main, found),
      side: _cards(zoned.sideboard, found),
      dropped: zoned.dropped,
      context: CurveContext(
        averageGameSec: widget.ledger.averageDurationSec(),
        commanderName: record?.commander,
        commanderWins: record?.wins,
        commanderGames: record?.games,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final audit = _audit;
    return Scaffold(
      appBar: AppBar(title: Text(tt('s_analyse_de_deck_fff702'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            tt('s_outil_a_part_hors_de_la_partie_collez_jusqu_5e79ba'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _commander,
            decoration: InputDecoration(
              labelText: tt('s_commandant_si_la_liste_n_a_pas_de_section_ecbb0c'),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _list,
            minLines: 10,
            maxLines: 16,
            decoration: InputDecoration(
              alignLabelWithHint: true,
              labelText: tt('s_deck_complet_c06be9'),
              hintText: 'Commandant\n1 Atraxa, Praetors\' Voice\n\nDeck\n1 Sol Ring\n36 Forest\n\nRéserve\n1 Swords to Plowshares',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _analyze,
            child: Text(_busy ? tt('s_lecture_304d18'): 'Analyser'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: dangerCrit)),
          ],
          if (audit != null) ...[
            const SizedBox(height: 16),
            Text(
              tt('d_audit_counts', {'commander': '${audit.commanderCards}', 'main': '${audit.mainCards}', 'side': '${audit.sideCards}', 'recognized': '${audit.recognized}', 'unknown': '${audit.unknown}'}),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            if (audit.dropped > 0)
              Text(
                tt('d_audit_dropped', {'dropped': '${audit.dropped}'}),
                style: const TextStyle(color: dangerWarn),
              ),
            const SizedBox(height: 8),
            Text(
              tt('d_audit_curve', {'lands': '${audit.curve.lands}', 'spells': '${audit.curve.spells}', 'avg': audit.curve.averageSpellMv.toStringAsFixed(1), 'ramp': '${audit.ramp}', 'draw': '${audit.draw}', 'interaction': '${audit.interaction}', 'wipes': '${audit.wipes}', 'fixing': '${audit.fixing}', 'threats': '${audit.threats}'}),
            ),
            if (audit.manaLine.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(audit.manaLine),
            ],
            if (audit.rarityLine.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(audit.rarityLine),
            ],
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: CustomPaint(
                painter: _CurvePainter(audit.curve.buckets),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < audit.curve.buckets.length; i++)
                  Expanded(
                    child: Text(
                      i == 7 ? '7+' : '$i',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              tt('s_repartition_ab17a6'),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(
              tt('d_audit_types', {'creatures': '${audit.creatures}', 'instants': '${audit.instants}', 'sorceries': '${audit.sorceries}', 'artifacts': '${audit.artifacts}', 'enchantments': '${audit.enchantments}', 'planeswalkers': '${audit.planeswalkers}'}),
            ),
            const SizedBox(height: 16),
            Text(
              tt('s_lecture_7d6df6'),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(audit.portrait),
            const SizedBox(height: 16),
            const Text(
              'Conseils',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            for (var i = 0; i < audit.advice.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${i + 1}. ${audit.advice[i]}'),
              ),
            const SizedBox(height: 16),
            Text(
              tt('s_points_forts_14071b'),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            for (final line in audit.strengths)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(line),
              ),
            const SizedBox(height: 16),
            Text(
              tt('s_points_faibles_3fe44f'),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            if (audit.weaknesses.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(tt('s_rien_de_net_sur_cette_liste_6d3eb4')),
              ),
            for (final line in audit.weaknesses)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(line),
              ),
            ..._nameBlock(tt('s_hors_identite_a6d8a5'), audit.offIdentity),
            ..._nameBlock('Doublons', audit.duplicates),
            ..._nameBlock(tt('s_illegales_en_commandant_7c2ced'), audit.illegal),
            ..._nameBlock(
              tt('s_peu_jouees_en_commandant_d417f2'),
              audit.rarelyPlayed,
            ),
            ..._nameBlock('Inconnues', audit.unknownNames),
          ],
        ],
      ),
    );
  }
}

List<Widget> _nameBlock(String title, List<String> names) {
  if (names.isEmpty) return const [];
  return [
    const SizedBox(height: 16),
    Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
    ),
    const SizedBox(height: 6),
    Text(names.join(', ')),
  ];
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.buckets);

  final List<int> buckets;

  @override
  void paint(Canvas canvas, Size size) {
    final maxCount = buckets.fold<int>(1, (max, value) => value > max ? value : max);
    final slot = size.width / buckets.length;
    final paint = Paint()..color = accent;
    for (var i = 0; i < buckets.length; i++) {
      final height = size.height * buckets[i] / maxCount;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(slot * i + 4, size.height - height, slot - 8, height),
          const Radius.circular(3),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CurvePainter oldDelegate) => true;
}
