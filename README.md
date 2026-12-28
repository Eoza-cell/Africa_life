# AFRICA LIFE

**Simulateur de vie 3D — prototype jouable en évolution**

AFRICA LIFE est un simulateur de vie situé dans l'Afrique contemporaine. Le développement commence dans un quartier fictif inspiré de Ouagadougou, au Burkina Faso. Le joueur construit son parcours à travers ses choix, ses études, ses relations, son travail, ses finances et les conséquences de ses décisions.

## État actuel

La branche `main` contient maintenant une première fondation de jeu améliorée :

- Projet Godot 4 configuré pour Android et le rendu mobile GL Compatibility.
- Quartier 3D de prototype inspiré d'un quartier urbain sahélien : route marquée, traversée piétonne, place ombragée, bancs, marché, café, centre de santé, lycée et arrêt de bus.
- Premiers passants 3D animés qui suivent des itinéraires piétonniers légers pour donner de la vie au quartier.
- Personnage 3D contrôlable au clavier et par commandes tactiles.
- Menu principal avec reprise d'une partie ou création d'une nouvelle vie.
- Création de personnage avec prénom, nom et âge.
- Sauvegarde locale JSON dans le stockage privé du jeu (`user://africa_life_save.json`).
- Dossier personnel affichant identité, études, finances et parcours.
- Interface de pause et sauvegarde manuelle.
- Schéma de dossier extensible : identité, scolarité, université, profession, finances, judiciaire, santé, relations, logement, inventaire et historique.

## Limites connues

Cette version est une fondation jouable, pas encore le simulateur complet. Les bâtiments, le personnage et les passants utilisent encore des formes 3D provisoires. Les passants suivent des itinéraires visuels simples : ils ne disposent pas encore d'une intelligence autonome, d'une mémoire, d'un emploi simulé ni de relations persistantes. Le quartier n'est pas une carte géographique fidèle. Le BAC interactif, les admissions universitaires, les PNJ autonomes, les métiers, les relations approfondies, les activités économiques et les déplacements entre villes/pays restent à construire. Les données affichées dans le dossier sont des premières valeurs de départ, pas encore des systèmes économiques ou scolaires complets.

## Contrôles

- Clavier : WASD ou flèches directionnelles.
- Android : pavé directionnel tactile à l'écran.
- Boutons à l'écran : dossier, sauvegarde et pause.

## Lancer le projet

1. Ouvrir le dépôt avec Godot 4.3 ou une version 4.x compatible.
2. Importer le dossier contenant `project.godot`.
3. Lancer la scène principale.

## Compilation Android

Le workflow GitHub Actions `.github/workflows/android-apk.yml` prépare une compilation Android à chaque push sur `main`, ou manuellement depuis l'onglet Actions.

- Moteur : Godot 4.3.0
- Cible : Android arm64
- Type : APK de débogage signé avec une clé temporaire CI
- Identifiant : `com.eoza.africalife`

Une exécution verte et un artefact téléchargeable sont nécessaires avant de considérer une nouvelle version APK comme prête.

## Feuille de route

1. Consolider la création de personnage, les sauvegardes et les contrôles.
2. BAC interactif : épreuves, résultats, relevé et orientation.
3. Dossiers réellement reliés aux événements et systèmes du jeu.
4. Universités, inscriptions, cours, examens et vie étudiante.
5. PNJ avec routines, objectifs, mémoire limitée et relations (au-delà des passants visuels actuels).
6. Travail, entreprises, logement, achats, revenus et dépenses.
7. Quartiers détaillés de Ouagadougou, puis autres villes.
8. Déplacements et extension progressive vers plusieurs pays africains.

## Performance et attribution

La cible initiale est un téléphone Android modeste avec environ 4 Go de RAM. Les zones seront conçues en petites cellules, avec des ressources optimisées et chargées à la demande. Si des données cartographiques OpenStreetMap sont intégrées ultérieurement, l'attribution `© les contributeurs OpenStreetMap` sera affichée conformément à leur licence.

