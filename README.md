# AFRICA LIFE

**Simulateur de vie 3D — première version de développement**

AFRICA LIFE est un projet de simulateur de vie situé en Afrique contemporaine. Le développement commence par une petite zone jouable à Ouagadougou, au Burkina Faso, avant l'ajout progressif des études, des métiers, des relations, des déplacements et d'autres pays.

## État du projet

Cette première base contient :
- un projet **Godot 4** configuré pour Android ;
- une petite scène 3D construite avec des formes simples pour faciliter les performances ;
- un personnage contrôlable au clavier et avec des boutons tactiles ;
- un premier panneau de dossiers personnels (identité, études, finances et parcours) ;
- une structure prévue pour intégrer ensuite la séquence du BAC.

Les éléments visuels sont provisoires : ils servent à rendre le prototype jouable avant la création de modèles 3D optimisés.

## Ouvrir le projet

1. Installer Godot 4 sur un ordinateur compatible.
2. Cloner ou télécharger ce dépôt.
3. Dans Godot, importer le dossier contenant `project.godot`.
4. Lancer le projet avec **F6** ou **F5**.

## Commandes

- Clavier : WASD ou flèches directionnelles.
- Android : boutons tactiles affichés à l'écran.
- Le bouton **DOSSIERS** ouvre le dossier du personnage.

## Feuille de route

1. Prototype 3D jouable à Ouagadougou.
2. Création du personnage et contexte familial.
3. Scène du BAC avec épreuve interactive et relevé de notes.
4. Orientation universitaire et inscription.
5. Dossiers évolutifs et sauvegarde.
6. PNJ autonomes, vie sociale, travail, logement et économie.
7. Extension progressive à d'autres régions et pays.

> Le monde complet de 15 pays est un objectif à long terme. Il sera construit par zones séparées et optimisées pour les téléphones Android modestes.


## Compilation Android

Le workflow GitHub Actions `.github/workflows/android-apk.yml` prépare une compilation APK à chaque push sur `main`. L'APK sera publié comme artefact de la tâche GitHub Actions après une compilation réussie.

- Version moteur : Godot 4.3.0
- Cible initiale : Android arm64
- Type : APK de débogage, signé avec une clé temporaire CI
- Nom du paquet : `com.eoza.africalife`

Cette première compilation sert à vérifier la chaîne technique. Elle ne signifie pas encore que toutes les fonctionnalités du jeu sont terminées.
