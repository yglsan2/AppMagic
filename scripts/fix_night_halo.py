# -*- coding: utf-8 -*-
"""Mode nuit : le joueur actif garde un voile allégé (0.82) et un halo discret
(bord fin + ombre douce) qui ne masque plus ses boutons."""
f = 'lib/ui/widgets/danger_life.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

old1 = """        final dimmed = TweenAnimationBuilder<double>(
          tween: Tween(end: night ? SkyVeil.warmNight : 1),"""
new1 = """        // La nuit, le joueur actif reste lisible : voile allégé (0.82 au lieu
        // de 0.45), pour que ses boutons restent bien visibles.
        final activeLit = night && widget.active && !widget.defeated;
        final dimmed = TweenAnimationBuilder<double>(
          tween: Tween(
            end: night ? (activeLit ? 0.82 : SkyVeil.warmNight) : 1,
          ),"""
assert old1 in txt
txt = txt.replace(old1, new1)

old2 = """        // La nuit, le joueur actif garde un halo lumineux, hors voile sombre.
        if (night && widget.active && !widget.defeated) {
          return Stack(
            children: [
              dimmed,
              IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.playerTint.withValues(alpha: 0.9),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.playerTint.withValues(alpha: 0.45),
                        blurRadius: 22,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        return dimmed;"""
new2 = """        // La nuit, le joueur actif garde un liseré lumineux discret, hors voile
        // sombre : bord fin + ombre douce, sans recouvrir les boutons.
        if (activeLit) {
          return Stack(
            children: [
              dimmed,
              IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.playerTint.withValues(alpha: 0.75),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.playerTint.withValues(alpha: 0.22),
                        blurRadius: 10,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        return dimmed;"""
assert old2 in txt
txt = txt.replace(old2, new2)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok halo nuit allégé')
