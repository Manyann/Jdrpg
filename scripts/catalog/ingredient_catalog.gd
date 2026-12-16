extends RefCounted
class_name IngredientCatalog

# ============================================================
# ingredient_catalog.gd — matières premières du jeu.
#
# Deux familles, toutes stockées dans WorldManager.party_ingredients
# ({id: quantité}) :
#  - ITEMS : ingrédients de monstres/plantes (issus de ingredients_data.ts).
#    Chaque ingrédient a une zone d'origine ("zone") et la liste des objets
#    qu'il sert à fabriquer ("uses" : potions, flèches, anneaux, capes...).
#  - GEMS  : métaux et gemmes (issus de gemmes_data.ts) pour la forge et
#    l'orfèvrerie (pas encore utilisés par une recette).
#
# Les "uses" qui ne sont pas des potions servent aux futurs métiers
# (forge, tannerie, orfèvrerie, trappeur) : voir recipe_for_result().
# ============================================================

const ITEMS: Array = [
	{"id": "croc_de_chien_sauvage", "name": "Croc de chien sauvage", "price": 3, "zone": "Nouveau Monde", "uses": ["Petite potion de vie", "Potion de vie", "Énorme potion de vie", "Tisane du Lion Silencieux", "Flèche de base", "Carreau de base"]},
	{"id": "griffe_de_kallikantzaroi", "name": "Griffe de Kallikantzaroi", "price": 5, "zone": "Nouveau Monde", "uses": ["Intaille de témérité"]},
	{"id": "venin_de_tizheruk", "name": "Venin de Tizheruk", "price": 8, "zone": "Nouveau Monde", "uses": ["Distillat de Sang Guerrier", "Potion d'embrumement"]},
	{"id": "ongle_gele_de_mahaha", "name": "Ongle gelé de Mahaha", "price": 10, "zone": "Nouveau Monde", "uses": ["Flèche glacée"]},
	{"id": "plume_d_aigle_electrique", "name": "Plume d'aigle électrique", "price": 12, "zone": "Nouveau Monde", "uses": ["Nectar de Grâce Divine"]},
	{"id": "peau_tannee_d_ogre_bleu", "name": "Peau tannée d'ogre bleu", "price": 20, "zone": "Nouveau Monde", "uses": ["Infusion de Défense Éclair", "Baume de Peau de Fer"]},
	{"id": "croc_d_olsklul", "name": "Croc d'Olsklül", "price": 25, "zone": "Nouveau Monde", "uses": ["Distillat de Sang Guerrier"]},
	{"id": "fourrure_d_amarok", "name": "Fourrure d'Amarok", "price": 25, "zone": "Nouveau Monde", "uses": ["Serti de cuirasse"]},
	{"id": "toison_de_yeti", "name": "Toison de Yeti", "price": 35, "zone": "Nouveau Monde", "uses": ["Potion de Contre-Parade", "Élixir de Défense Pure", "Liqueur de Mithril"]},
	{"id": "larme_gelee_de_yukionna", "name": "Larme gelée de Yukionna", "price": 50, "zone": "Nouveau Monde", "uses": ["Flèche glacée"]},
	{"id": "sable_somnifere", "name": "Sable somnifère", "price": 0.5, "zone": "Désert", "uses": ["Anneau de fortune", "Potion d'embrumement"]},
	{"id": "carapace_de_scarabee_du_desert", "name": "Carapace de scarabée du désert", "price": 3, "zone": "Désert", "uses": ["Serti de riposte"]},
	{"id": "dard_de_scorpion", "name": "Dard de scorpion", "price": 3, "zone": "Désert", "uses": ["Distillat de Sang Guerrier", "Infusion du Corps et de l'Esprit", "Carreau de guerre"]},
	{"id": "fourrure_de_fennec", "name": "Fourrure de fennec", "price": 5, "zone": "Désert", "uses": ["Philtre de Voix d'Argent", "Élixir des Cours Royales", "Élixir du Héros des Légendes", "Liqueur de la Fortune", "Potion de Protection Totale"]},
	{"id": "venin_de_cobra_cracheur", "name": "Venin de cobra cracheur", "price": 5, "zone": "Désert", "uses": ["Flèche incapacitante"]},
	{"id": "bandelette_de_momie", "name": "Bandelette de momie", "price": 8, "zone": "Désert", "uses": ["Philtre de Voix d'Argent", "Élixir des Cours Royales", "Potion de purge"]},
	{"id": "plume_de_vautour", "name": "Plume de vautour", "price": 8, "zone": "Désert", "uses": ["Intaille d'éloquence"]},
	{"id": "sable_vivant", "name": "Sable vivant", "price": 8, "zone": "Désert", "uses": ["Potion de purge"]},
	{"id": "poil_de_dromadaire_enrage", "name": "Poil de dromadaire enragé", "price": 10, "zone": "Désert", "uses": ["Potion de territoire"]},
	{"id": "crane_de_chacal", "name": "Crâne de chacal", "price": 10, "zone": "Désert", "uses": ["Flèche de chasse"]},
	{"id": "croc_de_tigre_a_dents_de_sabre", "name": "Croc de tigre à dents de sabre", "price": 10, "zone": "Désert", "uses": ["Flèche barbelée"]},
	{"id": "fragment_de_pierre_sacree", "name": "Fragment de pierre sacrée", "price": 12, "zone": "Désert", "uses": ["Talisman d'énergie", "Petite potion de mana", "Potion de mana", "Liqueur de l'Essence Bleue", "Café Arcanique Triple Shot", "Essence de Clairvoyance", "Distillat du Sphinx", "Infusion des Savoirs Anciens", "Liqueur du Dé Béni", "Potion du Hasard Heureux", "Essence du Six-Face", "Potion de purge complète", "Flèche bénite"]},
	{"id": "glande_de_babai", "name": "Glande de Babai", "price": 20, "zone": "Désert", "uses": ["Potion de territoire"]},
	{"id": "ivoire_d_oliphant", "name": "Ivoire d'Oliphant", "price": 25, "zone": "Désert", "uses": ["Gant de crocheteur", "Gant de sécurité", "Gant de provocation"]},
	{"id": "mandibule_de_ver_des_sables", "name": "Mandibule de ver des sables", "price": 40, "zone": "Désert", "uses": ["Serti d'offensive", "Liqueur de Mithril"]},
	{"id": "essence_de_jhin", "name": "Essence de Jhin", "price": 50, "zone": "Désert", "uses": ["Anneau de charisme", "Serti de prestance", "Perle d'énergie", "Café Arcanique Triple Shot", "Nectar de Grâce Divine"]},
	{"id": "ecaille_de_sphinx", "name": "Écaille de Sphinx", "price": 70, "zone": "Désert", "uses": ["Anneau de charisme", "Anneau d'intelligence", "Anneau de fortune", "Serti de prestance", "Intaille d'éloquence", "Liqueur de l'Essence Bleue", "Café Arcanique Triple Shot", "Infusion des Deux Mondes", "Distillat du Sphinx", "Potion du Hasard Heureux", "Essence du Six-Face", "Élixir du Héros des Légendes", "Infusion du Corps et de l'Esprit", "Liqueur de la Fortune", "Potion de Protection Totale"]},
	{"id": "c_ur_de_pharaon", "name": "Cœur de Pharaon", "price": 100, "zone": "Désert", "uses": ["Flèche bénite", "Carreau béni"]},
	{"id": "soie_d_araignee", "name": "Soie d'araignée", "price": 8, "zone": "Forêt", "uses": ["Capuchon", "Onguent"]},
	{"id": "croc_de_loup", "name": "Croc de loup", "price": 8, "zone": "Forêt", "uses": ["Tisane du Lion Silencieux", "Bravoure en bouteille", "Essence de Maximus", "Élixir du Disciple Parfait", "Flèche de chasse", "Carreau de guerre", "Carreau de chasse"]},
	{"id": "ecaille_givree_de_kobold", "name": "Écaille givrée de kobold", "price": 8, "zone": "Forêt", "uses": ["Infusion de Défense Éclair", "Potion de Contre-Parade", "Baume de Peau de Fer", "Élixir de Carapace Minérale"]},
	{"id": "defense_de_sanglier", "name": "Défense de sanglier", "price": 12, "zone": "Forêt", "uses": ["Petite potion de vie", "Extrait de Poigne de Fer", "Liqueur de la Fortune", "Potion de Protection Totale", "Flèche de guerre"]},
	{"id": "sang_de_troll_berserk_debile", "name": "Sang de troll berserk débile", "price": 20, "zone": "Forêt", "uses": ["Potion de vie", "Élixir de Vitalis", "Baume du tigre"]},
	{"id": "carapace_de_millepattes_monstrueux", "name": "Carapace de millepattes monstrueux", "price": 50, "zone": "Forêt", "uses": ["Élixir de Défense Pure", "Élixir de Carapace Minérale"]},
	{"id": "ecorce_d_ent", "name": "Écorce d'Ent", "price": 50, "zone": "Forêt", "uses": ["Perle de vie", "Onguent"]},
	{"id": "graisse_d_ogre_mutant_aguerri", "name": "Graisse d'ogre mutant aguerri", "price": 70, "zone": "Forêt", "uses": ["Serti de vigueur", "Intaille de puissance"]},
	{"id": "ecaille_de_dragonne_des_cimes", "name": "Écaille de Dragonne des cimes", "price": 70, "zone": "Forêt", "uses": ["Anneau de précision", "Anneau d'adresse", "Anneau de solidité", "Serti de visée", "Serti de dextérité", "Serti de cuirasse", "Intaille de ciblage", "Intaille de virtuosité", "Élixir d'agilité", "Essence de Voile Arcanique", "Distillat de Bouclier Astral", "Potion de Mur de Savoir"]},
	{"id": "sang_de_troll_berserk_veteran", "name": "Sang de troll berserk vétéran", "price": 80, "zone": "Forêt", "uses": ["Anneau de force", "Talisman de vie", "Perle de vie", "Intaille de vie", "Énorme potion de vie", "Potion de Résilience Grand-Mère™", "Giga potion de vie", "Essence de Titan", "Distillat des Sphères Jumelles", "Nectar d'Éloquence", "Élixir du Disciple Parfait", "Larmes d'Éclipse"]},
	{"id": "venin_de_mere_des_araignees", "name": "Venin de Mère des araignées", "price": 100, "zone": "Forêt", "uses": ["Poison de paralysie", "Potion d'embrumement"]},
	{"id": "branche_d_yggdrasil", "name": "Branche d'Yggdrasil", "price": 150, "zone": "Forêt", "uses": ["Intaille de lucidité"]},
	{"id": "essence_d_elfe_gardien_primordial", "name": "Essence d'Elfe Gardien / Primordial", "price": 200, "zone": "Forêt", "uses": ["Anneau d'intelligence", "Serti de discernement", "Intaille de lucidité", "Infusion des Savoirs Anciens", "Élixir du Disciple Parfait", "Larmes d'Éclipse"]},
	{"id": "pied_inverse_de_curupira", "name": "Pied inversé de Curupira", "price": 1, "zone": "Jungle", "uses": ["Distillat des Sphères Jumelles", "Nectar d'Éloquence", "Essence de Maximus", "Infusion du Corps et de l'Esprit"]},
	{"id": "poil_de_petit_singe", "name": "Poil de petit singe", "price": 5, "zone": "Jungle", "uses": ["Anneau de précision", "Élixir d'agilité", "Flèche rapide", "Carreau rapide"]},
	{"id": "peau_de_grand_singe", "name": "Peau de grand singe", "price": 12, "zone": "Jungle", "uses": ["Gant de tireur", "Potion du Chat de Minuit"]},
	{"id": "croc_de_jaguar", "name": "Croc de jaguar", "price": 20, "zone": "Jungle", "uses": ["Gant de crocheteur", "Gant de sécurité", "Gant de provocation", "Gant de goofy"]},
	{"id": "peau_de_mapinguari", "name": "Peau de Mapinguari", "price": 25, "zone": "Jungle", "uses": ["Capuchon", "Cape de nuit", "Cape de ruse", "Cape passe-partout", "Cape de détournement d'attention"]},
	{"id": "sang_de_chupacabra", "name": "Sang de Chupacabra", "price": 30, "zone": "Jungle", "uses": ["Intaille de vie"]},
	{"id": "venin_de_boiuna", "name": "Venin de Boiúna", "price": 50, "zone": "Jungle", "uses": ["La mort en bouteille"]},
	{"id": "dent_de_requin", "name": "Dent de requin", "price": 10, "zone": "Mer", "uses": ["Anneau d'attaque"]},
	{"id": "ecaille_de_sirene", "name": "Écaille de sirène", "price": 10, "zone": "Mer", "uses": ["Nectar de Grâce Divine"]},
	{"id": "c_ur_de_kraken", "name": "Cœur de kraken", "price": 500, "zone": "Mer", "uses": ["Anneau de fortune", "La mort en bouteille"]},
	{"id": "corne_de_bouc", "name": "Corne de bouc", "price": 2, "zone": "Montagne", "uses": ["Potion de Résilience Grand-Mère™", "Liqueur du Dé Béni", "Potion du Hasard Heureux", "Essence du Six-Face"]},
	{"id": "oreille_de_gobelin_boiteux", "name": "Oreille de gobelin boiteux", "price": 2, "zone": "Montagne", "uses": ["Gant de tireur"]},
	{"id": "venin_d_araignee_geante", "name": "Venin d'araignée géante", "price": 3, "zone": "Montagne", "uses": ["Flèche incapacitante", "Carreau incapacitant"]},
	{"id": "plume_d_aigle", "name": "Plume d'aigle", "price": 8, "zone": "Montagne", "uses": ["Carreau rapide"]},
	{"id": "corne_de_belier_costaud", "name": "Corne de bélier costaud", "price": 10, "zone": "Montagne", "uses": ["Tisane du Lion Silencieux"]},
	{"id": "griffe_de_harpie", "name": "Griffe de harpie", "price": 12, "zone": "Montagne", "uses": ["Flèche grappin", "Flèche jumelle", "Carreau triple"]},
	{"id": "graisse_d_ogre_debile_montagne", "name": "Graisse d'ogre débile (Montagne)", "price": 15, "zone": "Montagne", "uses": ["Anneau de force", "Essence de Titan"]},
	{"id": "sang_de_troll_des_montagnes", "name": "Sang de troll des montagnes", "price": 20, "zone": "Montagne", "uses": ["Perle de vie"]},
	{"id": "griffe_d_ours", "name": "Griffe d'ours", "price": 25, "zone": "Montagne", "uses": ["Anneau de courage", "Intaille de témérité", "Bravoure en bouteille", "Infusion avec une goutte de sueur de Sam", "Baume du tigre", "Carreau barbelé"]},
	{"id": "griffe_de_wendigo", "name": "Griffe de Wendigo", "price": 60, "zone": "Montagne", "uses": ["Anneau de courage", "Serti de bravoure", "Intaille de témérité", "Infusion avec une goutte de sueur de Sam", "Concoction de l'assassin", "Essence de berserk", "Carreau triple"]},
	{"id": "ecaille_de_dragon_des_cimes_montagne", "name": "Écaille de dragon des cimes (Montagne)", "price": 60, "zone": "Montagne", "uses": ["Anneau de parade"]},
	{"id": "noyau_de_golem_de_pierre_puissant", "name": "Noyau de Golem de pierre puissant", "price": 150, "zone": "Montagne", "uses": ["Anneau de parade", "Serti de vigueur", "Serti de riposte", "Intaille de puissance"]},
	{"id": "fragment_de_pierre_elementaire", "name": "Fragment de pierre élémentaire", "price": 200, "zone": "Montagne", "uses": ["Talisman d'énergie", "Intaille d'énergie", "Collier de critique"]},
	{"id": "ecaille_de_vouivre", "name": "Écaille de Vouivre", "price": 250, "zone": "Montagne", "uses": ["Anneau de force", "Serti de vigueur", "Intaille de puissance", "Collier de critique", "Collier d'intensité"]},
	{"id": "croc_de_coyote_affame", "name": "Croc de coyote affamé", "price": 2, "zone": "Plaine", "uses": ["Essence de berserk"]},
	{"id": "dard_de_scorpion_des_plaines", "name": "Dard de scorpion des plaines", "price": 3, "zone": "Plaine", "uses": ["Potion de combattant"]},
	{"id": "defense_de_cochon_mutant", "name": "Défense de cochon mutant", "price": 12, "zone": "Plaine", "uses": ["Serti de vigueur"]},
	{"id": "corne_d_aurochs", "name": "Corne d'aurochs", "price": 15, "zone": "Plaine", "uses": ["Anneau de force"]},
	{"id": "graisse_d_ogre_debile_plaine", "name": "Graisse d'ogre débile (Plaine)", "price": 20, "zone": "Plaine", "uses": ["Extrait de Poigne de Fer"]},
	{"id": "sang_de_troll_berserk_debile_plaine", "name": "Sang de troll berserk débile (Plaine)", "price": 25, "zone": "Plaine", "uses": ["Élixir de Vitalis", "Énorme potion de vie", "Extrait de Poigne de Fer", "Potion de Popeye", "Essence de Titan"]},
	{"id": "chair_d_ogre_mutant_debile", "name": "Chair d'ogre mutant débile", "price": 25, "zone": "Plaine", "uses": ["Giga potion de vie"]},
	{"id": "laine_de_brebiphant", "name": "Laine de brebiphant", "price": 25, "zone": "Plaine", "uses": ["Anneau de charisme"]},
	{"id": "peau_de_troll_geant_maladroit", "name": "Peau de troll géant maladroit", "price": 30, "zone": "Plaine", "uses": ["Capuchon de clochard", "Cape de ruse", "Cape passe-partout", "Cape de détournement d'attention"]},
	{"id": "chair_necrophage", "name": "Chair nécrophage", "price": 30, "zone": "Plaine", "uses": ["Poison de paralysie"]},
	{"id": "fragment_d_armure_maudite_plaine", "name": "Fragment d'armure maudite (Plaine)", "price": 35, "zone": "Plaine", "uses": ["Anneau de solidité"]},
	{"id": "plume_d_hippopogriffe", "name": "Plume d'Hippopogriffe", "price": 35, "zone": "Plaine", "uses": ["Serti de prestance"]},
	{"id": "dard_de_scorpion_geant", "name": "Dard de scorpion géant", "price": 35, "zone": "Plaine", "uses": ["Potion de combattant", "Flèche barbelée"]},
	{"id": "soie_de_tarentule_des_cavernes", "name": "Soie de tarentule des cavernes", "price": 40, "zone": "Plaine", "uses": ["Capuchon de clochard", "Gant de tireur", "Gant de goofy"]},
	{"id": "carapace_de_millepattes_monstrueux_plaine", "name": "Carapace de millepattes monstrueux (Plaine)", "price": 60, "zone": "Plaine", "uses": ["Anneau de parade", "Élixir de Défense Pure"]},
	{"id": "residu_electrique_de_bruleur", "name": "Résidu électrique de Brûleur", "price": 120, "zone": "Plaine", "uses": ["Intaille d'énergie"]},
	{"id": "ecaille_de_dragon_de_banlieue", "name": "Écaille de Dragon de banlieue", "price": 150, "zone": "Plaine", "uses": ["Anneau de solidité", "Serti de cuirasse"]},
	{"id": "queue_de_rat", "name": "Queue de rat", "price": 2, "zone": "Grotte", "uses": ["Flèche de base", "Carreau de base"]},
	{"id": "aile_de_chauve_souris", "name": "Aile de chauve-souris", "price": 2, "zone": "Grotte", "uses": ["Flèche rapide", "Carreau rapide"]},
	{"id": "venin_d_arachne_des_cavernes", "name": "Venin d'Arachné des cavernes", "price": 3, "zone": "Grotte", "uses": ["Capuchon"]},
	{"id": "oreille_de_gobelin_des_trefonds", "name": "Oreille de Gobelin des tréfonds", "price": 3, "zone": "Grotte", "uses": ["Capuchon de clochard"]},
	{"id": "eclat_d_argile_enchantee", "name": "Éclat d'argile enchantée", "price": 5, "zone": "Grotte", "uses": ["Talisman d'énergie", "Petite potion de mana", "Potion de mana", "Liqueur de l'Essence Bleue", "Distillat du Sphinx", "Infusion des Savoirs Anciens", "Potion de purge", "Flèche éthérée", "Carreau éthéré"]},
	{"id": "os_de_squelette_d_aventurier", "name": "Os de squelette d'aventurier", "price": 12, "zone": "Grotte", "uses": ["Carreau béni"]},
	{"id": "griffe_paralysante_de_goule", "name": "Griffe paralysante de Goule", "price": 12, "zone": "Grotte", "uses": ["Poison de paralysie", "Carreau incapacitant"]},
	{"id": "fragment_d_armure_maudite_grotte", "name": "Fragment d'armure maudite (Grotte)", "price": 20, "zone": "Grotte", "uses": ["Liqueur de Mithril"]},
	{"id": "eclat_de_golem_de_cristal", "name": "Éclat de Golem de cristal", "price": 35, "zone": "Grotte", "uses": ["Potion de mana", "Distillat de Bouclier Astral", "Potion de Mur de Savoir", "Potion de frappe fantôme", "Potion de rappel", "Carreau électrique"]},
	{"id": "sang_de_troll_des_trefonds", "name": "Sang de Troll des Tréfonds", "price": 70, "zone": "Grotte", "uses": ["Talisman de vie", "Perle de vie", "Giga potion de vie"]},
	{"id": "ecaille_de_serpent_infini", "name": "Écaille de Serpent infini", "price": 70, "zone": "Grotte", "uses": ["Serti de riposte"]},
	{"id": "il_de_gorgone", "name": "Œil de Gorgone", "price": 100, "zone": "Grotte", "uses": ["Anneau d'intelligence", "Serti de discernement", "Intaille de lucidité", "Distillat des Sphères Jumelles", "Nectar d'Éloquence", "Essence de Maximus", "La mort en bouteille"]},
	{"id": "acide_de_ver_dragon", "name": "Acide de Ver-Dragon", "price": 200, "zone": "Grotte", "uses": ["Anneau d'attaque", "Serti d'offensive", "La mort en bouteille"]},
	{"id": "braise_de_balrog", "name": "Braise de Balrog", "price": 250, "zone": "Grotte", "uses": ["Anneau d'attaque", "Serti d'offensive", "Perle d'énergie", "Intaille d'énergie"]},
]

const GEMS: Array = [
	{"id": "fer_brut", "name": "Fer brut", "price": 2, "base_percentage": 100, "info": "Métal basique pour la forge"},
	{"id": "cuivre", "name": "Cuivre", "price": 5, "base_percentage": 98, "info": "Utilisé pour alliages et petits objets"},
	{"id": "etain", "name": "Étain", "price": 8, "base_percentage": 97, "info": "Entre souvent dans la composition du bronze"},
	{"id": "bronze", "name": "Bronze", "price": 12, "base_percentage": 95, "info": "Alliage résistant, prisé des soldats"},
	{"id": "acier_simple", "name": "Acier simple", "price": 20, "base_percentage": 92, "info": "Base de la majorité des armes"},
	{"id": "argent_brut", "name": "Argent brut", "price": 30, "base_percentage": 91, "info": "Souvent travaillé en bijoux et vaisselle"},
	{"id": "or_brut", "name": "Or brut", "price": 50, "base_percentage": 85, "info": "Métal précieux, sert en forge et orfèvrerie"},
	{"id": "quartz_taille", "name": "Quartz taillé", "price": 70, "base_percentage": 78, "info": "Pierre décorative courante"},
	{"id": "amethyste", "name": "Améthyste", "price": 100, "base_percentage": 71, "info": "Gemmes violettes recherchées"},
	{"id": "emeraude", "name": "Émeraude", "price": 150, "base_percentage": 67, "info": "Pierre verte très appréciée des nobles"},
	{"id": "saphir", "name": "Saphir", "price": 200, "base_percentage": 64, "info": "Gemmes bleues rares"},
	{"id": "rubis", "name": "Rubis", "price": 300, "base_percentage": 62, "info": "Très prisé dans les bijoux royaux"},
	{"id": "perle_blanche", "name": "Perle blanche", "price": 400, "base_percentage": 60, "info": "Symbole de pureté, tirée des coquillages"},
	{"id": "opale", "name": "Opale", "price": 500, "base_percentage": 58, "info": "Pierre précieuse aux reflets changeants"},
	{"id": "topaze_doree", "name": "Topaze dorée", "price": 600, "base_percentage": 56, "info": "Pierre jaune étincelante"},
	{"id": "diamant_brut", "name": "Diamant brut", "price": 700, "base_percentage": 54, "info": "Très recherché, difficile à tailler"},
	{"id": "platine", "name": "Platine", "price": 800, "base_percentage": 50, "info": "Métal blanc dense et précieux"},
	{"id": "diamant_taille", "name": "Diamant taillé", "price": 900, "base_percentage": 48, "info": "Symbole ultime de richesse"},
	{"id": "or_pur_raffine", "name": "Or pur raffiné", "price": 950, "base_percentage": 46, "info": "Or travaillé à la perfection"},
	{"id": "mithril", "name": "Mithril", "price": 1000, "base_percentage": 44, "info": "Métal quasi indestructible, très rare"},
	{"id": "gemme_legendaire", "name": "Gemme Légendaire", "price": 0, "base_percentage": 40, "info": "Effet au choix du MJ"},
]

# ---------- Accès ----------

static func get_all() -> Array:
	return ITEMS

static func get_gems() -> Array:
	return GEMS

static func get_data(id: String) -> Dictionary:
	for item in ITEMS:
		if item["id"] == id:
			return item
	for gem in GEMS:
		if gem["id"] == id:
			return gem
	return {}

static func name_of(id: String) -> String:
	return get_data(id).get("name", id)

static func is_gem(id: String) -> bool:
	for gem in GEMS:
		if gem["id"] == id:
			return true
	return false

# Prix unitaire (peut être décimal dans les données, ex. 0.5).
static func price_of(id: String) -> float:
	return float(get_data(id).get("price", 0))

# ---------- Recettes (déduites des "uses") ----------

# Normalise un nom pour comparer les données entre elles (apostrophes
# typographiques, casse, variantes d'orthographe de la source).
static func _norm(text: String) -> String:
	var result := text.replace("\u2019", "'").to_lower().replace("berserk", "berzerk").strip_edges()
	# Accents ignorés (« Fleche » / « Flèche ») et accord de « éthérée ».
	for accent in {"é": "e", "è": "e", "ê": "e", "à": "a", "ù": "u", "ô": "o", "î": "i", "ï": "i", "ç": "c"}.keys():
		result = result.replace(accent, {"é": "e", "è": "e", "ê": "e", "à": "a", "ù": "u", "ô": "o", "î": "i", "ï": "i", "ç": "c"}[accent])
	return result.replace("etheree", "ethere")

# Recette d'un objet : {id d'ingrédient: 1} pour chaque ingrédient dont la
# liste "uses" contient l'objet. Les quantités ne sont pas dans les données :
# 1 de chaque pour l'instant. Vide si aucun ingrédient ne le cite.
static func recipe_for_result(result_name: String) -> Dictionary:
	var wanted = _norm(result_name)
	var recipe: Dictionary = {}
	for item in ITEMS:
		for use in item["uses"]:
			if _norm(use) == wanted:
				recipe[item["id"]] = 1
				break
	return recipe

# ---------- Boutique de l'alchimiste ----------

# L'alchimiste ne vend que les ingrédients courants (prix <= ce seuil) ;
# les rares ne s'obtiennent qu'en butin. Il rachète tout à moitié prix.
const SHOP_MAX_PRICE := 12.0

static func shop_items() -> Array:
	var result: Array = []
	for item in ITEMS:
		if float(item["price"]) <= SHOP_MAX_PRICE:
			result.append(item)
	return result

static func buy_price(id: String, amount: int = 1) -> int:
	return int(ceil(price_of(id) * amount))

static func sell_price(id: String, amount: int = 1) -> int:
	return int(floor(price_of(id) * amount / 2.0))

# ---------- Butin de combat ----------

# Par ennemi vaincu : chance (en %) de lâcher un ingrédient de la zone du
# combat, et chance (en %) de lâcher un métal / une gemme. Le choix est
# pondéré par la rareté : plus c'est cher, plus c'est rare.
const INGREDIENT_DROP_CHANCE := 55
const GEM_DROP_CHANCE := 8

# Noms de zones du jeu -> noms de zones des données.
const ZONE_ALIASES: Dictionary = {"Foret": "Forêt"}

static func ingredients_of_zone(zone_name: String) -> Array:
	var zone = ZONE_ALIASES.get(zone_name, zone_name)
	var result: Array = []
	for item in ITEMS:
		if item["zone"] == zone:
			result.append(item)
	return result

# Pioche un élément dans `pool` avec un poids 1/(prix + offset).
static func _weighted_pick(pool: Array, offset: float) -> Dictionary:
	var total := 0.0
	for entry in pool:
		total += 1.0 / (float(entry["price"]) + offset)
	var roll = randf() * total
	for entry in pool:
		roll -= 1.0 / (float(entry["price"]) + offset)
		if roll <= 0.0:
			return entry
	return pool[pool.size() - 1]

# Tire le butin d'une liste d'ennemis vaincus dans `zone_name`.
# Renvoie {id: quantité}. `bonus_percent` s'ajoute aux deux chances.
static func roll_loot(enemy_names: Array, zone_name: String, bonus_percent: int = 0) -> Dictionary:
	var loot: Dictionary = {}
	var zone_pool = ingredients_of_zone(zone_name)
	var gem_pool: Array = []
	for gem in GEMS:
		if gem["price"] > 0:  # Prix 0 = gemme légendaire, jamais en butin aléatoire.
			gem_pool.append(gem)
	for _enemy in enemy_names:
		if not zone_pool.is_empty() and randi() % 100 < INGREDIENT_DROP_CHANCE + bonus_percent:
			var picked = _weighted_pick(zone_pool, 2.0)
			loot[picked["id"]] = loot.get(picked["id"], 0) + 1
		if randi() % 100 < GEM_DROP_CHANCE + bonus_percent / 2:
			var gem = _weighted_pick(gem_pool, 5.0)
			loot[gem["id"]] = loot.get(gem["id"], 0) + 1
	return loot

# Texte lisible : "2x Croc de loup, 1x Cuivre".
static func loot_text(loot: Dictionary) -> String:
	var parts: Array = []
	for id in loot.keys():
		parts.append("%dx %s" % [loot[id], name_of(id)])
	return ", ".join(parts)
