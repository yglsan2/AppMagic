import 'package:flutter/material.dart';
import 'package:mtg_table/domain/play_structure.dart';
import 'package:mtg_table/l10n/tt.dart';
import 'package:mtg_table/domain/models.dart';

class StructureNotes extends StatelessWidget {
  const StructureNotes({super.key, required this.seats});

  final List<SeatStructure> seats;

  @override
  Widget build(BuildContext context) {
    final noted = seats.where((seat) => seat.noted > 0).toList();
    if (noted.isEmpty) return SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tt('s_structure_jouee_6292e8'),
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        SizedBox(height: 4),
        Text(
          tt('s_compte_sur_les_cartes_notees_pendant_la_soir_d0b15a'),
        ),
        for (final seat in noted) ...[
          SizedBox(height: 8),
          Text(
            tt('d_seat_structure', {'name': displayPlayerName(seat.name), 'lands': '${seat.lands}', 'ramp': '${seat.ramp}', 'draw': '${seat.draw}', 'creatures': '${seat.creatures}', 'threats': '${seat.threats}'}),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          for (final note in seat.notes)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(note),
            ),
        ],
      ],
    );
  }
}
