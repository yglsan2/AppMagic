# -*- coding: utf-8 -*-
"""Fiche carte : détails complets + rulings chargés à l'ouverture + libellé menu."""
import re

def edit(f, old, new, count=1):
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    if old not in txt:
        print('SKIP', f, repr(old[:70])); return False
    txt = txt.replace(old, new) if count == 0 else txt.replace(old, new, count)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok', f, repr(old[:50]))
    return True

def set_value(catalog, key, value):
    raw = open(catalog, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    pat = re.compile(r"('" + re.escape(key) + r"': ')(?:[^'\\]|\\.)*(')")
    assert pat.search(txt), key
    txt = pat.sub(lambda m: m.group(1) + value.replace('\\', '\\\\').replace("'", "\\'") + m.group(2), txt, count=1)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(catalog, 'w', encoding='utf-8', newline='').write(txt)
    print('ok value', catalog, key)

# libellé du menu : « Recherche d'infos »
set_value('lib/l10n/catalog_fr.dart', 'menu_card_search', "Recherche d'infos carte")
set_value('lib/l10n/catalog_en.dart', 'menu_card_search', "Card info lookup")
set_value('lib/l10n/catalog_lv.dart', 'menu_card_search', "Kartes informācijas meklēšana")

f = 'lib/ui/tools/card_search_screen.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# _CardHit : champs méta + rulingsUri
old_hit = """class _CardHit {
  _CardHit({
    required this.name,
    required this.mana,
    required this.typeLine,
    required this.oracle,
    required this.image,
    required this.legal,
    required this.price,
  });

  final String name;
  final String mana;
  final String typeLine;
  final String oracle;
  final String? image;
  final String legal;
  final String price;"""
new_hit = """class _CardHit {
  _CardHit({
    required this.name,
    required this.mana,
    required this.typeLine,
    required this.oracle,
    required this.image,
    required this.legal,
    required this.price,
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
  final String? power;
  final String? toughness;
  final String? rarity;
  final String? setName;
  final String? artist;
  final String? releasedAt;
  final List<String> keywords;
  final String? collectorNumber;
  final String? rulingsUri;"""
assert old_hit in txt, 'hit'
txt = txt.replace(old_hit, new_hit)

# mapping depuis ScryfallCard dans _search
old_map = """            _CardHit(
              name: card.displayName,
              mana: card.manaCost,
              typeLine: card.typeLine,
              oracle: card.effectText,
              image: card.imageUrl,
              legal: card.legalLabel.isEmpty
                  ? tt('s_legalite_non_precisee_07c52f'): card.legalLabel,
              price: card.priceLabel,
            ),"""
new_map = """            _CardHit(
              name: card.displayName,
              mana: card.manaCost,
              typeLine: card.typeLine,
              oracle: card.effectText,
              image: card.imageUrl,
              legal: card.legalLabel.isEmpty
                  ? tt('s_legalite_non_precisee_07c52f'): card.legalLabel,
              price: card.priceLabel,
              power: card.power,
              toughness: card.toughness,
              rarity: card.rarity,
              setName: card.setName,
              artist: card.artist,
              releasedAt: card.releasedAt,
              keywords: card.keywords,
              collectorNumber: card.collectorNumber,
              rulingsUri: card.rulingsUri,
            ),"""
assert old_map in txt, 'map'
txt = txt.replace(old_map, new_map)

# _CardTile -> StatefulWidget avec chargement des rulings à l'ouverture
old_tile = txt[txt.find('class _CardTile extends StatelessWidget {'):]
old_tile = old_tile[:old_tile.find('\n}\n') + 3]
new_tile = """class _CardTile extends StatefulWidget {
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
                if (meta.isNotEmpty) '${tt('d_card_details')} :\\n${meta.join('\\n')}',
                hit.oracle,
                if (hit.legal.isNotEmpty) tt('d_legal', {'legal': hit.legal}),
                if (hit.price.isNotEmpty) 'Prix : ${hit.price}',
              ].where((s) => s.trim().isNotEmpty).join('\\n\\n'),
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
                  Text(tt('s_chargement_0a3b8e')),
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
"""
txt = txt.replace(old_tile, new_tile)

# import du client pour fetchCardRulings
if 'scryfall_client.dart' not in txt:
    lines = txt.split('\n')
    idxs = [i for i, l in enumerate(lines) if l.startswith('import ')]
    lines.insert(idxs[-1] + 1, "import 'package:mtg_table/data/scryfall_client.dart';")
    txt = '\n'.join(lines)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok tile')
