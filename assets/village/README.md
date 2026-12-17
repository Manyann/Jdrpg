# Images du village

Planches générées (fond magenta retiré, découpées une à une, ordre de lecture) :

| Dossier | Contenu | Utilisé |
|---|---|---|
| `terrain/` | 30 tuiles de sol isométriques (0-3 herbe, 4-7 pavés, 8-11 terre, 12-17 bords herbe/pavés, 18-20 places, 21-23 murets, 24-25 eau, 26-29 rochers/buissons) | 0-7 (sol du village) |
| `vegetation/` | arbres 0-9, buissons 10-18, fleurs/herbes 19-29, champignons 30-31, rochers 33-40, souche/troncs 41-43 | oui |
| `mobilier/` | bancs, étals 3-5, lampadaires 6-8, jardinières 9-13, caisses 14-15, tonneaux 16-18, sacs 19-20, charrettes 21-22, puits 30, fontaine 31, panneaux 32-35... | oui |
| `cloture/` | clôtures, murets, arches | pas encore |
| `interactifs/` | panneaux, portes, marqueurs (!, ?), bulles, icônes d'actions | pas encore |

Les planches « fx », « murs », « terrain_b/c » et les accessoires d'intérieur (armurerie, alchimie, caserne) sont découpés
dans `sprites_decoupes_extra.zip` (livré à part), pas encore branchés.

Les bâtiments sont dans `assets/buildings/<nom>_closed.png` / `_open.png` ; les PNJ dans `assets/sprites/npcs/`
(8 lignes = directions S, SE, E, NE, N, NO, O, SO ; colonnes 1-4 repos, 5-8 parole) ; les icônes dans `assets/icons/`.
