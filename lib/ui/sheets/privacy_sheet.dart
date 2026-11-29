import 'package:flutter/material.dart';
import 'package:mtg_table/l10n/l10n.dart';
import 'package:mtg_table/data/app_log.dart';
import 'package:mtg_table/l10n/tt.dart';

/// Transparence données / RGPD + actions d’effacement (app locale).
Future<void> showPrivacySheet(
  BuildContext context, {
  required Future<void> Function() onWipeAll,
  Future<void> Function()? onClearCacheOnly,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.85,
        child: _PrivacySheet(
          onWipeAll: onWipeAll,
          onClearCacheOnly: onClearCacheOnly,
        ),
      );
    },
  );
}

class _PrivacySheet extends StatelessWidget {
  const _PrivacySheet({
    required this.onWipeAll,
    this.onClearCacheOnly,
  });

  final Future<void> Function() onWipeAll;
  final Future<void> Function()? onClearCacheOnly;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text(
          tt('privacy_title'),
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          tt('s_lifestack_fonctionne_sans_compte_la_partie_s_2a9adb'),
          style: TextStyle(color: Colors.white.withValues(alpha: 0.75)),
        ),
        const SizedBox(height: 16),
        _Block(
          title: tt('s_responsable_du_traitement_77c2c1'),
          body:
              tt('s_vous_meme_sur_votre_appareil_aucun_compte_n_c622dc'),
        ),
        _Block(
          title: tt('s_donnees_stockees_localement_b44f2e'),
          body:
              tt('s_reglages_et_partie_en_cours_n_profils_joueur_83b0f2'),
        ),
        _Block(
          title: tt('s_reseau_836d64'),
          body:
              tt('s_uniquement_vers_api_scryfall_com_https_lorsq_474409'),
        ),
        _Block(
          title: tt('s_bases_legales_app_locale_6aabf5'),
          body:
              tt('s_interet_legitime_execution_du_service_que_vo_354aec'),
        ),
        _Block(
          title: tt('s_vos_droits_d8527c'),
          body:
              tt('s_acces_et_portabilite_export_qr_code_mtgs1_et_3cae42'),
        ),
        _Block(
          title: tt('s_accessibilite_rgaa_1ae62c'),
          body:
              tt('s_l_interface_est_en_francais_le_texte_suit_la_54dfb0'),
        ),
        _Block(
          title: tt('s_magic_et_responsabilite_2261bf'),
          body:
              tt('s_lifestack_est_ecrit_par_desertygl_et_publie_5e9f1a'),
        ),
        const SizedBox(height: 12),
        if (onClearCacheOnly != null)
          OutlinedButton.icon(
            onPressed: () async {
              await onClearCacheOnly!();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.t('privacy_cache_cleared'))),
              );
            },
            icon: const Icon(Icons.cached_outlined),
            label: Text(context.t('privacy_clear_cache')),
          ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(context.t('privacy_wipe_confirm_title')),
                content: Text(
                  tt('privacy_wipe_confirm_body'),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(context.t('common_cancel')),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(context.t('privacy_wipe')),
                  ),
                ],
              ),
            );
            if (ok != true) return;
            try {
              await onWipeAll();
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.t('privacy_wiped'))),
              );
            } on Object catch (error, stack) {
              AppLog.error('privacy wipe', error, stack);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.t('privacy_wipe_failed'))),
              );
            }
          },
          icon: const Icon(Icons.delete_forever_outlined),
          label: Text(context.t('privacy_wipe_all')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.t('common_close')),
        ),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: TextStyle(
              height: 1.35,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}
