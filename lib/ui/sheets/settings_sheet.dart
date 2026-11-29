import 'package:flutter/material.dart';
import 'package:mtg_table/domain/models.dart';
import 'package:mtg_table/ui/widgets/finale_fx.dart';
import 'package:mtg_table/ui/widgets/help_tip.dart';
import 'package:mtg_table/ui/widgets/language_button.dart';
import 'package:mtg_table/l10n/l10n.dart';
import 'package:mtg_table/l10n/tt.dart';

Future<void> showSettingsSheet(
  BuildContext context, {
  required AppSettings settings,
  required ValueChanged<AppSettings> onChanged,
  required CastTone? cast,
  required ValueChanged<CastTone> onCast,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: SettingsSheet(
          settings: settings,
          onChanged: onChanged,
          cast: cast,
          onCast: onCast,
        ),
      );
    },
  );
}

class SettingsSheet extends StatefulWidget {
  const SettingsSheet({
    super.key,
    required this.settings,
    required this.onChanged,
    required this.cast,
    required this.onCast,
  });

  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;
  final CastTone? cast;
  final ValueChanged<CastTone> onCast;

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late AppSettings _settings = widget.settings;
  late CastTone? _cast = widget.cast;
  late final TextEditingController _lifeLine = TextEditingController(
    text: _shownLife(widget.settings),
  );
  late final TextEditingController _poisonLine = TextEditingController(
    text: widget.settings.epitaphPoison,
  );
  late final TextEditingController _commanderLine = TextEditingController(
    text: widget.settings.epitaphCommander,
  );
  late final TextEditingController _leaveLine = TextEditingController(
    text: widget.settings.epitaphLeave,
  );
  late final TextEditingController _winLine = TextEditingController(
    text: widget.settings.epitaphWin,
  );

  static String _shownLife(AppSettings settings) {
    if (settings.epitaphLife.isNotEmpty) return settings.epitaphLife;
    if (settings.saltLines.isEmpty) return '';
    return settings.saltLines.first;
  }

  @override
  void dispose() {
    _lifeLine.dispose();
    _poisonLine.dispose();
    _commanderLine.dispose();
    _leaveLine.dispose();
    _winLine.dispose();
    super.dispose();
  }

  void _update(AppSettings next) {
    setState(() => _settings = next);
    widget.onChanged(next);
  }

  Widget _epitaphField({
    required TextEditingController controller,
    required String label,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        onChanged: (value) {
          final line = value.trim();
          onChanged(line.length > 90 ? line.substring(0, 90) : line);
        },
      ),
    );
  }

  Widget _help(String title, String message, Widget child) {
    return HelpTip(
      enabled: _settings.beginnerTips,
      showIcon: _settings.beginnerTips,
      title: title,
      message: message,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(
          context.t('settings_title'),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('language_title')),
          trailing: LanguageButton(
            lang: _settings.lang,
            onChanged: (lang) {
              final next = _settings.copyWith(lang: lang);
              setState(() => _settings = next);
              widget.onChanged(next);
            },
          ),
        ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_cmd_life_title')),
          subtitle: Text(
            tt('settings_cmd_life_body'),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_no_end_turn')),
          subtitle: Text(
            tt('settings_no_end_turn_subtitle'),
          ),
          value: _settings.noEndTurn,
          onChanged: (value) =>
              _update(_settings.copyWith(noEndTurn: value)),
        ),
        _help(
          'Mana en fin de tour',
          tt('s_le_mana_flottant_disparait_a_l_etape_de_nett_007f71'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.t('settings_reset_mana')),
            value: _settings.resetManaOnTurn,
            onChanged: (value) =>
                _update(_settings.copyWith(resetManaOnTurn: value)),
          ),
        ),
        _help(
          tt('s_tempete_83afa8'),
          tt('s_le_compteur_de_tempete_de_chaque_joueur_note_d3df8f'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.t('settings_reset_storm')),
            value: _settings.resetStormOnTurn,
            onChanged: (value) =>
                _update(_settings.copyWith(resetStormOnTurn: value)),
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_all_sounds')),
          value: _settings.sounds,
          onChanged: (value) => _update(
            _settings.copyWith(
              sounds: value,
              effectSounds: value,
              touchSounds: value,
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_effect_sounds')),
          subtitle: Text(tt('settings_effect_sounds_subtitle')),
          value: _settings.sounds && _settings.effectSounds,
          onChanged: (value) => _update(
            _settings.copyWith(
              effectSounds: value,
              sounds: value || _settings.touchSounds,
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_touch_sounds')),
          value: _settings.sounds && _settings.touchSounds,
          onChanged: (value) => _update(
            _settings.copyWith(
              touchSounds: value,
              sounds: value || _settings.effectSounds,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Animations',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        const SizedBox(height: 4),
        for (final choice in CastTone.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            selected: _cast == choice,
            title: Text(
              _cast == choice
                  ? '${castToneLabel(choice)}  · actuel'
                  : castToneLabel(choice),
            ),
            subtitle: Text(castToneHint(choice)),
            onTap: () {
              setState(() => _cast = choice);
              widget.onCast(choice);
            },
          ),
        if (_settings.finaleStyle == FinaleStyle.lotus) ...[
          const SizedBox(height: 8),
          const Text(
            '{nom}, {vainqueur}, {perte} et {cause} se remplissent tout seuls.',
          ),
          const SizedBox(height: 8),
          _epitaphField(
            controller: _lifeLine,
            label: tt('s_phrase_de_vie_630190'),
            onChanged: (value) => _update(
              _settings.copyWith(epitaphLife: value, saltLines: const []),
            ),
          ),
          _epitaphField(
            controller: _poisonLine,
            label: tt('s_phrase_de_poison_b08135'),
            onChanged: (value) =>
                _update(_settings.copyWith(epitaphPoison: value)),
          ),
          _epitaphField(
            controller: _commanderLine,
            label: tt('s_phrase_de_commandant_b74fd7'),
            onChanged: (value) =>
                _update(_settings.copyWith(epitaphCommander: value)),
          ),
          _epitaphField(
            controller: _leaveLine,
            label: tt('s_phrase_de_depart_53aac5'),
            onChanged: (value) =>
                _update(_settings.copyWith(epitaphLeave: value)),
          ),
          _epitaphField(
            controller: _winLine,
            label: tt('s_phrase_du_vainqueur_94fb86'),
            onChanged: (value) => _update(_settings.copyWith(epitaphWin: value)),
          ),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_haptic')),
          value: _settings.haptic,
          onChanged: (value) => _update(_settings.copyWith(haptic: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_keep_awake')),
          subtitle: Text(context.t('settings_keep_awake_subtitle')),
          value: _settings.keepAwake,
          onChanged: (value) => _update(_settings.copyWith(keepAwake: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_beginner_tips')),
          subtitle: Text(
            tt('s_eteintes_la_table_reste_nette_allumees_un_ma_1d41b8'),
          ),
          value: _settings.beginnerTips,
          onChanged: (value) =>
              _update(_settings.copyWith(beginnerTips: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tt('s_fil_des_decomptes_de_vie_26c371')),
          subtitle: const Text(
            'Bandeau des derniers points. Touchez-le pour tout l’historique.',
          ),
          value: _settings.showLifeFeed,
          onChanged: (value) =>
              _update(_settings.copyWith(showLifeFeed: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tt('s_memoire_des_commandants_d09887')),
          subtitle: Text(
            tt('s_garde_sur_cet_appareil_chaque_coup_de_comman_92f80c'),
          ),
          value: _settings.rememberCommanderLog,
          onChanged: (value) =>
              _update(_settings.copyWith(rememberCommanderLog: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tt('s_journal_de_cartes_scryfall_94afd3')),
          subtitle: const Text(
            'Enregistrer une carte / terrain, suggestions d’effets, '
            'confirmation avant d’appliquer les PV',
          ),
          value: _settings.cardJournalAssist,
          onChanged: (value) =>
              _update(_settings.copyWith(cardJournalAssist: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tt('s_proposer_les_handicaps_avant_la_partie_53aea7')),
          subtitle: Text(
            tt('s_paliers_ou_points_de_vie_libres_de_30_a_30_a_d84633'),
          ),
          value: _settings.handicapsEnabled,
          onChanged: (value) =>
              _update(_settings.copyWith(handicapsEnabled: value)),
        ),
        const SizedBox(height: 8),
        const Text('Affichage', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        SegmentedButton<ViewMode>(
          segments: const [
            ButtonSegment(value: ViewMode.auto, label: Text('Auto')),
            ButtonSegment(value: ViewMode.table, label: Text('Table')),
            ButtonSegment(value: ViewMode.list, label: Text('Liste')),
            ButtonSegment(value: ViewMode.focus, label: Text('Gros plan')),
          ],
          selected: {_settings.viewMode},
          onSelectionChanged: (selection) =>
              _update(_settings.copyWith(viewMode: selection.first)),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tt('s_noms_sous_les_logos_f784f5')),
          subtitle: Text(
            tt('s_sans_nom_les_symboles_seuls_y_compris_le_sol_3c1337'),
          ),
          value: _settings.optionNames,
          onChanged: (value) =>
              _update(_settings.copyWith(optionNames: value)),
        ),
        const SizedBox(height: 6),
        Text(
          'Gros plan : un joueur en grand. Le bandeau change de joueur sans passer le tour.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 12),
        _help(
          'Seuil de commandant',
          tt('s_vingt_et_un_points_de_degats_de_combat_du_me_f56d88'),
          _StepperTile(
            label: tt('s_seuil_de_commandant_officiel_21_a494b1'),
            value: _settings.commanderThreshold,
            onChanged: (value) =>
                _update(_settings.copyWith(commanderThreshold: value)),
          ),
        ),
        _help(
          tt('s_seuil_de_poison_5cc1c0'),
          tt('s_dix_marqueurs_poison_font_perdre_en_geant_a_e3c6e5'),
          _StepperTile(
          label: tt('s_seuil_de_poison_5cc1c0'),
          value: _settings.poisonThreshold,
          min: 1,
          max: 20,
          onChanged: (value) =>
              _update(_settings.copyWith(poisonThreshold: value)),
        ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_tournament')),
          subtitle: Text(
            tt('s_le_compteur_et_l_horloge_si_elle_est_allumee_490145'),
          ),
          value: _settings.tournament,
          onChanged: (value) => _update(_settings.copyWith(tournament: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('settings_timer')),
          subtitle: Text(
            _settings.timersEnabled
                ? tt('s_active_le_temps_du_tour_et_de_la_partie_s_af_da8cf0'): tt('s_desactive_aucun_temps_n_est_affiche_ni_impos_3cd1dc'),
          ),
          value: _settings.timersEnabled,
          onChanged: (value) =>
              _update(_settings.copyWith(timersEnabled: value)),
        ),
        if (_settings.timersEnabled) ...[
        SizedBox(height: 4),
        SegmentedButton<TimerMode>(
          segments: [
            ButtonSegment(
              value: TimerMode.alert,
              label: Text(tt('s_alerte_tour_7ca486')),
            ),
            ButtonSegment(
              value: TimerMode.chess,
              label: Text(tt('s_horloge_1ec269')),
            ),
          ],
          selected: {_settings.timerMode},
          onSelectionChanged: (selection) =>
              _update(_settings.copyWith(timerMode: selection.first)),
        ),
        const SizedBox(height: 8),
        if (_settings.timerMode == TimerMode.alert) ...[
          Text(
            tt('s_barre_sous_le_menu_alerte_quand_le_tour_depa_440686'),
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final seconds in const [0, 60, 90, 120, 180, 300])
                ChoiceChip(
                  label: Text(seconds == 0 ? tt('s_sans_alerte_01b4d6'): '${seconds}s'),
                  selected: _settings.turnAlertSeconds == seconds,
                  onSelected: (_) =>
                      _update(_settings.copyWith(turnAlertSeconds: seconds)),
                ),
            ],
          ),
          _StepperTile(
            label: tt('s_limite_en_secondes_0_sans_alerte_262946'),
            value: _settings.turnAlertSeconds,
            min: 0,
            max: 600,
            step: 15,
            onChanged: (value) =>
                _update(_settings.copyWith(turnAlertSeconds: value)),
          ),
        ] else ...[
          Text(
            tt('s_chaque_joueur_a_une_banque_pour_ses_tours_le_4fa1f5'),
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final seconds in const [600, 900, 1200, 1800, 2700])
                ChoiceChip(
                  label: Text('${seconds ~/ 60} min'),
                  selected: _settings.chessBankSeconds == seconds,
                  onSelected: (_) =>
                      _update(_settings.copyWith(chessBankSeconds: seconds)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(tt('s_secondes_rendues_a_chaque_fin_de_tour_bced1f')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final seconds in const [0, 10, 15, 30])
                ChoiceChip(
                  label: Text(seconds == 0 ? tt('s_aucune_99ffba'): '+$seconds s'),
                  selected: _settings.chessBonusSeconds == seconds,
                  onSelected: (_) =>
                      _update(_settings.copyWith(chessBonusSeconds: seconds)),
                ),
            ],
          ),
        ],
        ],
      ],
    );
  }
}

class _StepperTile extends StatelessWidget {
  const _StepperTile({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.step = 1,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final int step;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          onPressed: value - step >= min ? () => onChanged(value - step) : null,
          icon: const Icon(Icons.remove),
        ),
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w800)),
        IconButton(
          onPressed: value + step <= max ? () => onChanged(value + step) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
