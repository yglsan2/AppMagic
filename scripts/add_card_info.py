# -*- coding: utf-8 -*-
"""Fiche carte enrichie : métadonnées + rulings Scryfall + libellé « Recherche d'infos »."""

def edit(f, old, new, count=1):
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    if old not in txt:
        print('SKIP', f, repr(old[:70])); return
    txt = txt.replace(old, new) if count == 0 else txt.replace(old, new, count)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok', f, repr(old[:50]))

# 1) ScryfallCard : nouveaux champs
edit('lib/data/scryfall_card.dart',
     """    this.power,
    this.toughness,
    this.priceEur,
    this.priceUsd,
    this.legalFormats = const [],
  });""",
     """    this.power,
    this.toughness,
    this.priceEur,
    this.priceUsd,
    this.legalFormats = const [],
    this.rarity,
    this.setName,
    this.artist,
    this.releasedAt,
    this.keywords = const [],
    this.collectorNumber,
    this.rulingsUri,
  });""")
edit('lib/data/scryfall_card.dart',
     """  final String? power;
  final String? toughness;
  final String? priceEur;
  final String? priceUsd;
  final List<String> legalFormats;""",
     """  final String? power;
  final String? toughness;
  final String? priceEur;
  final String? priceUsd;
  final List<String> legalFormats;
  final String? rarity;
  final String? setName;
  final String? artist;
  final String? releasedAt;
  final List<String> keywords;
  final String? collectorNumber;
  final String? rulingsUri;""")
edit('lib/data/scryfall_card.dart',
     """      priceEur: eur,
      priceUsd: usd,
      legalFormats: legal,
    );
  }""",
     """      priceEur: eur,
      priceUsd: usd,
      legalFormats: legal,
      rarity: json['rarity'] as String?,
      setName: json['set_name'] as String?,
      artist: json['artist'] as String?,
      releasedAt: json['released_at'] as String?,
      keywords: [
        for (final k in (json['keywords'] as List? ?? []))
          if (k is String) k,
      ],
      collectorNumber: json['collector_number'] as String?,
      rulingsUri: json['rulings_uri'] as String?,
    );
  }""")

# 2) client : fetchCardRulings
edit('lib/data/scryfall_client.dart',
     """Future<List<ScryfallCard>> searchScryfallCards(""",
     """/// Rulings officiels d'une carte (uri `rulings_uri` Scryfall) :
/// liste « date · commentaire », explications de règles détaillées.
Future<List<String>> fetchCardRulings(String rulingsUri) async {
  final trimmed = rulingsUri.trim();
  if (trimmed.isEmpty) return const [];
  final response = await withFourTriesOrNull(
    () => scryfallGetOnce(Uri.parse(trimmed)),
  );
  if (response == null || response.statusCode != 200) return const [];
  final body = _decodeMap(response.body);
  final data = body?['data'];
  if (data is! List) return const [];
  return [
    for (final raw in data)
      if (raw is Map && raw['oracle'] is String)
        '${raw['published_at'] ?? ''} · ${raw['oracle']}'.trim(),
  ];
}

Future<List<ScryfallCard>> searchScryfallCards(""")
print('done')
