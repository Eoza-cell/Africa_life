# AFRICA LIFE — Unity Edition

Simulateur de vie 3D en monde ouvert situé en Afrique contemporaine. Le développement commence par Ouagadougou, Burkina Faso.

## Moteur officiel
- Unity 2022.3 LTS (URP)
- C# ; cible Android ARM64
- Contrôles tactiles et clavier
- Architecture mobile : chargement par secteurs, pooling des PNJ, LOD, collisions simples
- Godot est abandonné pour le développement actif. Les anciens fichiers Godot sont historiques et ne sont plus utilisés.

## Priorité absolue : Ouagadougou
Construire les 18 secteurs référencés avant toute extension géographique : Centre-ville, Dapoya, Samandin, Gounghin, Pissy, Cissin, Patte d’Oie, Ouaga 2000, Nagrin, Balkuy, Zogona, Wemtenga, Dassasgho, Wayalghin, Tampouy, Kossodo, Zone du Bois et Kilwin.

La ville doit devenir jouable : réseau routier, ruelles, bâtiments visitables, logements, écoles, universités, marchés, administrations, centres de santé, transports, commerces, emplois, économie, activités quotidiennes et PNJ avec routines.

## Dossiers du joueur
Identité et documents, scolarité/BAC, orientation et université, profession, finances, logement, santé, relations, inventaire et historique. Les événements du jeu doivent mettre ces dossiers à jour.

## Architecture Unity
- `Assets/Scenes/Bootstrap.unity` : scène d'entrée
- `Assets/Scripts/Bootstrap.cs` : création et initialisation du monde
- `Assets/Scripts/World/OuagaWorldBuilder.cs` : génération de la base urbaine
- `Assets/Scripts/Player/ThirdPersonController.cs` : contrôleur joueur
- `Assets/Scripts/Camera/ThirdPersonCamera.cs` : caméra de poursuite
- `Assets/Scripts/World/DistrictRegistry.cs` : registre des 18 secteurs
- `Assets/Scripts/Systems/SaveSystem.cs` : sauvegarde JSON locale
- `Assets/Settings/URP` : rendu mobile

## Importer
Ouvrir le dossier du dépôt dans Unity Hub avec Unity 2022.3 LTS ou une version LTS compatible. Ouvrir ensuite la scène Bootstrap.

## Android
Le workflow Android nécessite une licence Unity configurée dans les secrets GitHub du dépôt (UNITY_LICENSE, UNITY_EMAIL, UNITY_PASSWORD) et les modules Android Build Support, SDK/NDK et OpenJDK. Aucun APK n'est considéré prêt tant qu'un build réel n'a pas réussi et que l'artefact n'a pas été vérifié.

## État
La migration Unity commence. Le code de base Unity est en cours de mise en place ; les anciennes scènes Godot ne sont pas compatibles et ne doivent pas être utilisées comme scènes du jeu.
