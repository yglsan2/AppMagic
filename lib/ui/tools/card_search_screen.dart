import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mtg_table/data/app_log.dart';
import 'package:mtg_table/data/retry.dart';
import 'package:mtg_table/data/safe_image.dart';
import 'package:mtg_table/data/scryfall_client.dart';
import 'package:mtg_table/l10n/tt.dart';

class CardSearchScreen extends StatefulWidget {
  const CardSearchScreen({super.key});

  @override
  State<CardSearchScreen> createState() => _CardSearchScreenState();
}

class _CardSearchScreenState extends State<CardSearchScreen> {
  final TextEditingController _query = TextEditingController();
  Timer? _debounce;
  bool _loading = false;
  String? _error;
  List<_CardHit> _hits = [];
  int _type = 0;
  int _mv = 3;

  static final _types = ['creature', 'instant', 'sorcery'];
  static List<String> get _typeLabels => [tt('s_creature_14f0c2'), tt('s_ephemere_3c34c0'), 'Rituel'];

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _schedule(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(value));
  }

  Future<void> _search(String value) async {
    final query = value.trim();
    if (query.length < 2) {
      setState(() {
        _hits = const [];
        _error = null;
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await searchScryfallCardsResult(query, limit: 20);
      if (!mounted) return;
      if (!result.ok) {
        setState(() {
          _error = result.errorMessage;
          _loading = false;
          _hits = const [];
        });
        return;
      }
      final cards = result.value ?? [];
      setState(() {
        _hits = [
          for (final card in cards)
            _CardHit(
              name: card.displayName,
              mana: card.manaCost,
              typeLine: card.typeLine,
              oracle: card.effectText,
              image: card.imageUrl,
              legal: card.legalLabel.isEmpty
                  ? tt('s_legalite_non_precisee_07c52f'): card.legalLabel,
              price: card.priceLabel,
              oracleEn: card.oracleText,
              power: card.power,
              toughness: card.toughness,
              rarity: card.rarity,
              setName: card.setName,
              artist: card.artist,
              releasedAt: card.releasedAt,
              keywords: card.keywords,
              collectorNumber: card.collectorNumber,
              rulingsUri: card.rulingsUri,
            ),
        ];
        _loading = false;
        _error = cards.isEmpty ? tt('s_aucune_carte_1b7319'): null;
      });
    } on Object catch (error, stack) {
      AppLog.error('cardSearch', error, stack);
      if (!mounted) return;
      setState(() {
        _error = tt('s_pas_de_reseau_ou_scryfall_ne_repond_pas_4_es_115277');
        _loading = false;
      });
    }
  }

  Future<void> _random() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final body = await withFourTries(() async {
        final uri = Uri.https('api.scryfall.com', '/cards/random', {
          'q': 't:${_types[_type]} mv=$_mv',
        });
        final response = await scryfallGetOnce(uri);
        if (response.statusCode != 200) {
          throw HttpRetryException(response.statusCode);
        }
        final decoded = jsonDecode(response.body);
        if (decoded is! Map) {
          throw StateError(tt('s_reponse_invalide_3a2e1f'));
        }
        return Map<String, dynamic>.from(decoded);
      });
      if (!mounted) return;
      setState(() {
        _hits = [_CardHit.fromJson(body)];
        _loading = false;
      });
    } on Object catch (error, stack) {
      AppLog.error('cardRandom', error, stack);
      if (!mounted) return;
      setState(() {
        _error = tt('s_pas_de_reseau_ou_scryfall_ne_repond_pas_4_es_115277');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tt('tools_title')),
          bottom: TabBar(
            tabs: [
              Tab(text: tt('setup_cards')),
              Tab(text: tt('s_hasard_6c953e')),
              Tab(text: tt('s_memo_e36fa1')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: TextField(
                    controller: _query,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: tt('s_nom_type_texte_e2dacd'),
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: _schedule,
                    onSubmitted: _search,
                  ),
                ),
                if (_loading) const LinearProgressIndicator(),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(_error!),
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _hits.length,
                    itemBuilder: (context, index) =>
                        _CardTile(hit: _hits[index]),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(tt('s_donnees_de_cartes_scryfall_d4b5f2')),
                ),
              ],
            ),
            ListView(
              padding: EdgeInsets.all(16),
              children: [
                Text(
                  tt('s_une_carte_au_hasard_facon_momir_ou_jhoira_ch_b803c2'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < _typeLabels.length; i++)
                      ChoiceChip(
                        label: Text(_typeLabels[i]),
                        selected: _type == i,
                        onSelected: (_) => setState(() => _type = i),
                      ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Text(tt('s_cout_de_mana_c7aa46')),
                    IconButton(
                      onPressed: _mv > 0 ? () => setState(() => _mv--) : null,
                      icon: Icon(Icons.remove),
                    ),
                    Text(
                      '$_mv',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    IconButton(
                      onPressed: _mv < 15 ? () => setState(() => _mv++) : null,
                      icon: Icon(Icons.add),
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: _loading ? null : _random,
                  child: Text('Tirer'),
                ),
                if (_error != null) ...[
                  SizedBox(height: 12),
                  Text(_error!),
                ],
                for (final hit in _hits) _CardTile(hit: hit),
              ],
            ),
            ListView(
              padding: EdgeInsets.all(16),
              children: [
                _Memo(
                  title: tt('setup_default_commander'),
                  body:
                      tt('s_chacun_commence_a_40_points_de_vie_un_joueur_593bb1'),
                ),
                _Memo(
                  title: tt('s_plusieurs_commandants_eb0944'),
                  body:
                      tt('s_partenaire_partenaire_de_amis_pour_la_vie_un_918a2b'),
                ),
                _Memo(
                  title: tt('format_duel_label'),
                  body:
                      tt('s_20_points_de_vie_avec_la_taxe_de_commandant_792782'),
                ),
                _Memo(
                  title: tt('s_autres_departs_884f66'),
                  body:
                      tt('s_bagarre_25_points_de_vie_briseur_de_serment_a11034'),
                ),
                _Memo(
                  title: tt('s_poison_monarque_initiative_882801'),
                  body:
                      tt('s_dix_marqueurs_poison_font_perdre_la_partie_l_f3a946'),
                ),
                _Memo(
                  title: tt('s_jour_nuit_de_planaire_3c78c3'),
                  body:
                      tt('s_la_partie_passe_en_nuit_si_le_joueur_dont_c_b8f484'),
                ),
                _Memo(
                  title: tt('end_turn'),
                  body:
                      tt('s_quand_vous_passez_au_joueur_suivant_le_mana_6cebaf'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Memo extends StatelessWidget {
  const _Memo({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(body),
        ],
      ),
    );
  }
}

class _CardHit {
  _CardHit({
    required this.name,
    required this.mana,
    required this.typeLine,
    required this.oracle,
    required this.image,
    required this.legal,
    required this.price,
    this.oracleEn = '',
    this.power,
    this.toughness,
    this.rarity,
    this.setName,
    this.artist,
    this.releasedAt,
    this.keywords = const [],
    this.collectorNumber,
    this.rulingsUri,
  });

  final String name;
  final String mana;
  final String typeLine;
  final String oracle;
  final String? image;
  final String legal;
  final String price;
  final String oracleEn;
  final String? power;
  final String? toughness;
  final String? rarity;
  final String? setName;
  final String? artist;
  final String? releasedAt;
  final List<String> keywords;
  final String? collectorNumber;
  final String? rulingsUri;

  factory _CardHit.fromJson(Map<String, dynamic> json) {
    final faces = json['card_faces'];
    var oracle = json['oracle_text'] as String? ?? '';
    String? image;
    final uris = json['image_uris'];
    if (uris is Map && uris['normal'] is String) {
      image = uris['normal'] as String;
    }
    if (oracle.isEmpty && faces is List) {
      oracle = [
        for (final face in faces)
          if (face is Map)
            '${face['name'] ?? ''}\n${face['oracle_text'] ?? ''}',
      ].join('\n\n');
    }
    if (image == null &&
        faces is List &&
        faces.isNotEmpty &&
        faces.first is Map) {
      final faceUris = faces.first['image_uris'];
      if (faceUris is Map && faceUris['normal'] is String) {
        image = faceUris['normal'] as String;
      }
    }
    final legalities = json['legalities'];
    final legalBits = <String>[];
    if (legalities is Map) {
      for (final format in const [
        'commander',
        'standard',
        'modern',
        'pioneer',
        'legacy',
        'pauper',
        'brawl',
      ]) {
        final state = legalities[format];
        if (state == 'legal') {
          legalBits.add(format);
        }
        if (state == 'restricted') {
          legalBits.add(tt('d_restreint_7db4c7', {'v0': format}));
        }
      }
    }
    final prices = json['prices'];
    var price = '';
    if (prices is Map) {
      if (prices['eur'] != null) price = '${prices['eur']} €';
      if (prices['usd'] != null) {
        price = price.isEmpty
            ? '${prices['usd']} \$'
            : '$price · ${prices['usd']} \$';
      }
    }
    return _CardHit(
      name: json['name'] as String? ?? tt('s_carte_a2ce94'),
      mana: json['mana_cost'] as String? ?? '',
      typeLine: json['type_line'] as String? ?? '',
      oracle: oracle,
      image: image,
      legal: legalBits.isEmpty ? tt('s_legalite_non_precisee_07c52f'): legalBits.join(', '),
      price: price,
    );
  }
}

class _CardTile extends StatefulWidget {
  const _CardTile({required this.hit});

  final _CardHit hit;

  @override
  State<_CardTile> createState() => _CardTileState();
}

class _CardTileState extends State<_CardTile> {
  List<String>? _rulings;
  bool _rulingsLoading = false;

  Future<void> _loadRulings() async {
    final uri = widget.hit.rulingsUri;
    if (uri == null || uri.isEmpty || _rulings != null || _rulingsLoading) return;
    setState(() => _rulingsLoading = true);
    try {
      final rulings = await fetchCardRulings(uri);
      if (!mounted) return;
      setState(() {
        _rulings = rulings;
        _rulingsLoading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _rulings = const [];
        _rulingsLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hit = widget.hit;
    final meta = <String>[
      if (hit.power != null && hit.toughness != null)
        tt('d_pt_label', {'v0': hit.power!, 'v1': hit.toughness!}),
      if (hit.rarity != null && hit.rarity!.isNotEmpty)
        tt('d_rarity', {'v0': hit.rarity!}),
      if (hit.setName != null && hit.setName!.isNotEmpty)
        tt('d_set', {'v0': hit.setName!}),
      if (hit.artist != null && hit.artist!.isNotEmpty)
        tt('d_artist', {'v0': hit.artist!}),
      if (hit.releasedAt != null && hit.releasedAt!.isNotEmpty)
        tt('d_released', {'v0': hit.releasedAt!}),
      if (hit.collectorNumber != null && hit.collectorNumber!.isNotEmpty)
        tt('d_collector', {'v0': hit.collectorNumber!}),
      if (hit.keywords.isNotEmpty) tt('d_keywords', {'v0': hit.keywords.join(', ')}),
    ];
    return ExpansionTile(
      onExpansionChanged: (open) {
        if (open) _loadRulings();
      },
      title: Text(
        hit.name,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      subtitle: Text(
        [
          hit.mana,
          hit.typeLine,
          if (hit.price.isNotEmpty) hit.price,
        ].where((s) => s.trim().isNotEmpty).join(' · '),
      ),
      children: [
        if (hit.image != null)
          Padding(
            padding: EdgeInsets.all(12),
            child: SafeNetworkImage(
              url: hit.image,
              height: 280,
              errorBuilder: (_, _, _) => Text(tt('s_image_indisponible_cfd06b')),
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              [
                if (meta.isNotEmpty) '${tt('d_card_details')} :\n${meta.join('\n')}',
                if (hit.oracle.isNotEmpty)
                  '${tt('d_oracle_fr')} :\\n${hit.oracle}',
                if (hit.oracleEn.trim().isNotEmpty &&
                    hit.oracleEn.trim() != hit.oracle.trim())
                  '${tt('d_oracle_en')} :\\n${hit.oracleEn}',
                hit.oracle,
                if (hit.legal.isNotEmpty) tt('d_legal', {'legal': hit.legal}),
                if (hit.price.isNotEmpty) 'Prix : ${hit.price}',
              ].where((s) => s.trim().isNotEmpty).join('\n\n'),
            ),
          ),
        ),
        if (hit.rulingsUri != null && hit.rulingsUri!.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tt('d_card_rulings'),
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                if (_rulingsLoading)
                  Text(tt('s_lecture_304d18')),
                if (_rulings != null)
                  if (_rulings!.isEmpty)
                    Text(tt('s_rulings_none'))
                  else
                    for (final r in _rulings!) Text('• $r'),
              ],
            ),
          ),
      ],
    );
  }
}
