import 'package:mtg_table/l10n/tt.dart';
/// Donjons de l’initiative. Les noms de salles suivent les deux donjons
/// officiels. Le rappel est une indication de table, pas le texte de la carte.
class DungeonRoom {
  const DungeonRoom({
    required this.id,
    required this.name,
    required this.hint,
    this.exits = const [],
  });

  final String id;
  final String name;
  final String hint;
  final List<String> exits;

  bool get finished => exits.isEmpty;
}

class DungeonDef {
  const DungeonDef({
    required this.id,
    required this.name,
    required this.rooms,
  });

  final String id;
  final String name;
  final List<DungeonRoom> rooms;

  DungeonRoom get start => rooms.first;

  DungeonRoom? room(String id) {
    for (final room in rooms) {
      if (room.id == id) return room;
    }
    return null;
  }
}

final lostMine = DungeonDef(
  id: 'mine',
  name: 'Mine perdue',
  rooms: [
    DungeonRoom(
      id: 'entrance',
      name: tt('s_entr_e_de_la_grotte_ed1715'),
      hint: tt('s_premi_re_salle_deux_chemins_s_ouvrent_3ac749'),
      exits: ['goblins', 'tunnels'],
    ),
    DungeonRoom(
      id: 'goblins',
      name: 'Repaire gobelin',
      hint: tt('s_une_salle_de_gobelins_choisis_la_suite_a949e7'),
      exits: ['storeroom', 'pool'],
    ),
    DungeonRoom(
      id: 'tunnels',
      name: 'Tunnels de la mine',
      hint: tt('s_les_tunnels_se_s_parent_c18a20'),
      exits: ['pool', 'fungi'],
    ),
    DungeonRoom(
      id: 'storeroom',
      name: tt('s_r_serve_f1bbfa'),
      hint: tt('s_une_r_serve_le_temple_est_au_bout_00ff64'),
      exits: ['temple'],
    ),
    DungeonRoom(
      id: 'pool',
      name: 'Bassin sombre',
      hint: 'Un bassin. Le temple est au bout.',
      exits: ['temple'],
    ),
    DungeonRoom(
      id: 'fungi',
      name: 'Caverne aux champignons',
      hint: 'Des champignons. Le temple est au bout.',
      exits: ['temple'],
    ),
    DungeonRoom(
      id: 'temple',
      name: 'Temple de Dumathoin',
      hint: tt('s_derni_re_salle_le_donjon_est_achev_d4b4c6'),
    ),
  ],
);

final undercity = DungeonDef(
  id: 'undercity',
  name: 'Ville souterraine',
  rooms: [
    DungeonRoom(
      id: 'secret',
      name: tt('s_entr_e_secr_te_2b85f5'),
      hint: 'Trois portes. Une seule se prend.',
      exits: ['forge', 'well', 'arena'],
    ),
    DungeonRoom(
      id: 'forge',
      name: 'Forge',
      hint: 'La forge. Deux suites.',
      exits: ['trap', 'vault'],
    ),
    DungeonRoom(
      id: 'well',
      name: 'Puits perdu',
      hint: 'Le puits. Deux suites.',
      exits: ['vault', 'catacombs'],
    ),
    DungeonRoom(
      id: 'arena',
      name: tt('s_arene_4dcfee'),
      hint: tt('s_l_ar_ne_deux_suites_50c508'),
      exits: ['catacombs', 'trap'],
    ),
    DungeonRoom(
      id: 'trap',
      name: tt('s_pi_ge_253cc4'),
      hint: tt('s_un_pi_ge_le_tr_ne_est_ensuite_283c55'),
      exits: ['throne'],
    ),
    DungeonRoom(
      id: 'vault',
      name: 'Chambre forte',
      hint: tt('s_une_chambre_le_tr_ne_est_ensuite_8d24a5'),
      exits: ['throne'],
    ),
    DungeonRoom(
      id: 'catacombs',
      name: 'Catacombes',
      hint: tt('s_les_catacombes_le_tr_ne_est_ensuite_1b6b2d'),
      exits: ['throne'],
    ),
    DungeonRoom(
      id: 'throne',
      name: tt('s_tr_ne_des_trois_morts_f7dab7'),
      hint: tt('s_derni_re_salle_le_donjon_est_achev_d4b4c6'),
    ),
  ],
);

final dungeons = <DungeonDef>[lostMine, undercity];

DungeonDef? dungeonById(String? id) {
  if (id == null) return null;
  for (final dungeon in dungeons) {
    if (dungeon.id == id) return dungeon;
  }
  return null;
}
