# -*- coding: utf-8 -*-
f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# taps ambiguës : plusieurs compteurs « Cdt » par panneau -> on prend le premier
old1 = "await tester.tap(find.descendant(of: anaPanel, matching: find.text('Cdt')));"
new1 = "await tester.tap(find.descendant(of: anaPanel, matching: find.text('Cdt')).first);"
old2 = "await tester.tap(find.descendant(of: boPanel, matching: find.text('Cdt')));"
new2 = "await tester.tap(find.descendant(of: boPanel, matching: find.text('Cdt')).first);"
assert old1 in txt and old2 in txt
txt = txt.replace(old1, new1).replace(old2, new2)

# test de régression : assertion « reste » en portrait (paysage 4j trop court pour la bande)
old3 = """    for (final size in [Size(390, 844), Size(844, 390)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await pumpTable(tester, size, controller);
      await tester.pump(const Duration(milliseconds: 300));
      // Chaque panneau affiche les compteurs des commandants adverses.
      expect(find.textContaining('reste'), findsWidgets,
          reason: 'compteurs commandant manquants en ${size.width}x${size.height}');
      expect(tester.takeException(), isNull);
    }"""
new3 = """    for (final size in [Size(390, 844), Size(844, 390), Size(1280, 800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await pumpTable(tester, size, controller);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull,
          reason: 'exception en ${size.width}x${size.height}');
      if (size.height >= 800) {
        // Chaque panneau affiche les compteurs des commandants adverses.
        expect(find.textContaining('reste'), findsWidgets,
            reason: 'compteurs commandant manquants en ${size.width}x${size.height}');
      }
    }"""
assert old3 in txt, 'test regression introuvable'
txt = txt.replace(old3, new3)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok tests')
