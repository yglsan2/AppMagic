# -*- coding: utf-8 -*-
"""Scan final: libellés FR restés en dur dans lib/ (hors l10n, logs, regex)."""
import re, os

W = ['joueur', 'partie', 'victoire', 'manche', 'tirage', 'hasard', 'réserve', 'seuil', 'taxe',
     'annuler', 'fermer', 'ouvrir', 'ajouter', 'supprimer', 'enregistrer', 'charger', 'profil',
     'montant', 'compteur', 'handicap', 'commandant', 'initiative', 'pioche', 'mélanger',
     'terrain', 'donjon', 'arène', 'trône', 'journal', 'échec', 'erreur', 'introuvable',
     'injoignable', 'indisponible', 'interrompu', 'reconnexion', 'déconnecté', 'vainqueur',
     'perte', 'actuel', 'noter', 'combat', 'retour', 'quitter', 'activer', 'automatique',
     'cercle', 'outils', 'énergie', 'expérience', 'trésor', 'tempête', 'indice', 'nourriture',
     'monarque', 'radiation', 'vitesse', 'anneau', 'champion', 'personnalisé', 'limité',
     'géant', 'traîtrise', 'scellé', 'draft', 'préfabriqué', 'préparé', 'vide', 'plein',
     'ouvert', 'fermé', 'prêt', 'terminé', 'commencé', 'revanche', 'copier', 'partager',
     'inviter', 'rejoindre', 'héberger', 'écran', 'affichage', 'défaut', 'classique', 'rapide',
     'lent', 'haut', 'bas', 'gauche', 'droite', 'centre', 'milieu', 'bord', 'couleur', 'fond',
     'taille', 'prénom', 'siège', 'alerte', 'actif', 'aide', 'bulle', 'thème', 'nuit', 'jour',
     'sombre', 'animation', 'animations', 'léger', 'lourd', 'choisir', 'changer', 'trouver',
     'perdre', 'subir', 'infliger', 'poser', 'distribuer', 'terminer', 'rester', 'partir',
     'entrer', 'sortir', 'monter', 'descendre', 'avancer', 'tourner', 'échanger', 'donner',
     'prendre', 'rendre', 'payer', 'mourir', 'vivre', 'attendre', 'regarder', 'écouter',
     'parler', 'dire', 'montrer', 'cacher', 'bloquer', 'deux', 'trois', 'quatre', 'cinq',
     'six', 'sept', 'huit', 'neuf', 'onze', 'douze', 'vingt', 'trente', 'cent', 'premier',
     'dernier', 'suivant', 'prochain', 'chaque', 'plusieurs', 'aucun', 'tous', 'tout', 'rien',
     'autre', 'même', 'joueurs', 'abandonner', 'reprendre', 'lancer', 'commencer', 'options',
     'historique', 'salon', 'jouer', 'valider', 'score', 'format', 'formats', 'poison',
     'dés', 'carte', 'cartes', 'deck', 'recherche', 'chercher', 'impossible', 'invalide',
     'corrompu', 'trouvé', 'connecté', 'relié', 'hôte', 'récap', 'durée', 'classement',
     'soirée', 'équipe', 'blessures', 'dégâts', 'créature', 'artefact', 'permanent', 'niveau',
     'chaos', 'phénomène', 'salle', 'piège', 'effet', 'tentative', 'essais', 'perdu', 'gagné',
     'places', 'libre', 'liste', 'gros', 'focus', 'manuel', 'perso', 'fort', 'faible',
     'police', 'gras', 'nom', 'vie', 'point', 'points', 'animer', 'désactiver']

wre = re.compile(r'\b(' + '|'.join(W) + r')\b', re.IGNORECASE)
acc = re.compile(r'[àâäéèêëîïôöùûüçÀÂÄÉÈÊËÎÏÔÖÙÛÜÇ]')
pat = re.compile(r"'([^'\n]{2,90})'")

for dirpath, dirnames, filenames in os.walk('lib'):
    if 'l10n' in dirpath.split(os.sep):
        continue
    for fn in sorted(filenames):
        if not fn.endswith('.dart'):
            continue
        path = os.path.join(dirpath, fn)
        for i, line in enumerate(open(path, encoding='utf-8'), 1):
            s = line.strip()
            if s.startswith('//') or s.startswith('*') or s.startswith('///'):
                continue
            if 'tt(' in line or 'context.t(' in line or 'AppLog' in line:
                continue
            for m in pat.finditer(line):
                h = m.group(1)
                if h.startswith('package:'):
                    continue
                if re.match(r'^[a-z_0-9\-\$\{\}\(\)\[\]\.,;:/ ]+$', h):
                    continue  # ids, chemins, clés techniques
                if wre.search(h) or acc.search(h):
                    print(f'{path}:{i}: {h[:100]}')
