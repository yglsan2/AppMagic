import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mtg_table/domain/game_controller.dart';
import 'package:mtg_table/domain/session_transfer.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mtg_table/l10n/tt.dart';

Future<void> showExportTransferSheet(
  BuildContext context,
  GameController controller,
) {
  final code = encodeSessionTransfer(controller.exportSession());
  if (code == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tt('s_impossible_d_encoder_la_partie_reessayez_33cf78')),
      ),
    );
    return Future<void>.value();
  }
  final fits = sessionTransferFitsQr(code);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tt('s_transferer_la_partie_2534a2'),
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                fits
                    ? tt('s_scannez_ce_qr_sur_l_autre_telephone_outils_p_156e4a'): tt('s_partie_trop_riche_pour_un_qr_fiable_copiez_l_a87d84'),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 16),
              if (fits)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: QrImageView(
                    data: code,
                    size: 220,
                    backgroundColor: Colors.white,
                  ),
                ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  try {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tt('s_code_copie_84269a'))),
                    );
                  } on Object {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(tt('s_copie_impossible_sur_cet_appareil_55b390')),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.copy),
                label: Text(tt('s_copier_le_code_4822d5')),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer'),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<Map<String, dynamic>?> showImportTransferSheet(BuildContext context) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _ImportSheet(),
  );
}

class _ImportSheet extends StatefulWidget {
  const _ImportSheet();

  @override
  State<_ImportSheet> createState() => _ImportSheetState();
}

class _ImportSheetState extends State<_ImportSheet> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text;
      if (text == null || text.isEmpty) {
        setState(() => _error = tt('s_presse_papiers_vide_fee957'));
        return;
      }
      setState(() {
        _controller.text = text.trim();
        _error = null;
      });
    } on Object {
      setState(() => _error = tt('s_impossible_de_lire_le_presse_papiers_0e664a'));
    }
  }

  void _submit() {
    try {
      final decoded = decodeSessionTransfer(_controller.text);
      if (decoded == null) {
        setState(() => _error = tt('s_code_invalide_collez_un_code_mtgs1_6a3cd8'));
        return;
      }
      Navigator.pop(context, decoded);
    } on Object {
      setState(() => _error = tt('s_lecture_du_code_impossible_28da0c'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tt('s_importer_une_partie_bf20c9'),
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            tt('s_collez_le_code_genere_sur_l_autre_telephone_b6bbb1'),
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'MTGS1.…',
              labelText: tt('s_code_de_partie_bb299b'),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Color(0xFFFF8FA3))),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _paste,
                  icon: const Icon(Icons.paste),
                  label: Text(tt('s_coller_210809')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _submit,
                  child: Text(tt('s_ouvrir_08d2d2')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
