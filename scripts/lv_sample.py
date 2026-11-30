# -*- coding: utf-8 -*-
import re
def load(p):
    txt = open(p, encoding='utf-8', newline='').read().replace('\r\n', '\n')
    return dict(re.findall(r"'([^']+)': '((?:[^'\\]|\\.)*)'", txt))
fr = load('lib/l10n/catalog_fr.dart'); lv = load('lib/l10n/catalog_lv.dart'); en = load('lib/l10n/catalog_en.dart')
print('--- LV identiques au FR:')
for k in fr:
    if lv.get(k) == fr[k]:
        print(' ', k, '=>', fr[k][:70])
print('--- echantillon cles UI (EN | LV):')
for k in ['s_reprendre_99009a', 'd_resume', 'd_player_n', 'common_ok', 'menu_players',
          'bar_dice', 'cmd_pick', 'got_it', 'main_night_closed', 'night_no_winner',
          's_classement_8bf7f9', 'd_starts', 'draw_go', 'd_concede', 'leave_salon_title',
          'setup_default_commander', 'd_cdt_n', 's_nom_du_joueur_169a0c']:
    if k in en:
        print(' ', k, '| EN:', en[k][:42], '| LV:', lv.get(k, '?')[:42])
