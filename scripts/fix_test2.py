# -*- coding: utf-8 -*-
f = 'test/undo_clone_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = """  test('la bénédiction ne se retire pas (CR 702.153)', () {
    final c = pod();
    final a = c.game.players[0];
    c.toggleBlessing(a.id);
    expect(c.playerById(a.id).blessing, isTrue);
    c.toggleBlessing(a.id);
    expect(c.playerById(a.id).blessing, isTrue);
  });"""
new = """  test('la bénédiction se met et se retire (toggle)', () {
    final c = pod();
    final a = c.game.players[0];
    c.toggleBlessing(a.id);
    expect(c.playerById(a.id).blessing, isTrue);
    c.toggleBlessing(a.id);
    expect(c.playerById(a.id).blessing, isFalse);
  });"""
assert old in txt
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok')
