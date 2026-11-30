import 'package:flutter/material.dart';
import 'package:mtg_table/l10n/l10n.dart';
import 'package:mtg_table/domain/night_session.dart';
import 'package:mtg_table/domain/night_transfer.dart';
import 'package:mtg_table/l10n/tt.dart';

Future<NightSession?> showCreateOrImportNightSheet(BuildContext context) {
  return showModalBottomSheet<NightSession>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _NightStartSheet(),
  );
}

class _NightStartSheet extends StatefulWidget {
  const _NightStartSheet();

  @override
  State<_NightStartSheet> createState() => _NightStartSheetState();
}

class _NightStartSheetState extends State<_NightStartSheet> {
  final _title = TextEditingController();
  final _import = TextEditingController();
  int _pods = 2;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _import.dispose();
    super.dispose();
  }

  void _create() {
    final night = NightSession.create(
      title: _title.text,
      podCount: _pods,
    );
    Navigator.pop(context, night);
  }

  void _importNight() {
    final decoded = decodeNightTransfer(_import.text);
    if (decoded == null) {
      setState(() => _error = tt('s_code_mtgn1_invalide_8da892'));
      return;
    }
    Navigator.pop(context, decoded);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tt('s_mode_soiree_7a272a'),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              tt('s_plusieurs_tables_un_classement_commun_partag_152461'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: tt('s_nom_de_la_soiree_0e2d25'),
                hintText: tt('s_ex_commander_chez_lea_0998d5'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tt('s_nombre_de_tables_175b31'),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final n in const [1, 2, 3, 4])
                  ChoiceChip(
                    label: Text('$n'),
                    selected: _pods == n,
                    onSelected: (_) => setState(() => _pods = n),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _create,
              child: Text(context.t('night_open')),
            ),
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Rejoindre / fusionner',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _import,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: tt('s_code_mtgn1_269169'),
                hintText: tt('s_collez_le_code_d_une_autre_table_b2ab82'),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(_error!, style: const TextStyle(color: Color(0xFFFF8FA3))),
            ],
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _importNight,
              child: Text(context.t('night_import')),
            ),
          ],
        ),
      ),
    );
  }
}
