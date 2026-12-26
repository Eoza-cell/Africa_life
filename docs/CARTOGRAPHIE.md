# Cartographie — Ouagadougou et extension africaine

## Objectif

Construire un monde de jeu inspiré de la géographie réelle : quartiers, routes, carrefours, marchés, établissements, espaces publics et repères urbains.

## Source cartographique

Le projet privilégiera les données ouvertes d'**OpenStreetMap (OSM)** pour les routes et les éléments géographiques. Les données OSM sont disponibles sous licence ODbL et nécessitent une attribution visible. La mention prévue dans le jeu est :

"© les contributeurs OpenStreetMap"

La carte et l'interface 3D seront dessinées dans le style propre à AFRICA LIFE. Le projet ne copie pas les tuiles, les styles graphiques ou l'habillage de Google Maps.

## Méthode de production

1. Définir les limites de la première zone jouable de Ouagadougou.
2. Extraire les données OSM nécessaires pour cette zone en respectant les conditions d'utilisation.
3. Convertir les routes et points d'intérêt en données de jeu.
4. Construire les routes, trottoirs, parcelles et bâtiments comme éléments 3D optimisés.
5. Vérifier et corriger les lieux importants avec des références locales.
6. Charger les quartiers séparément pour limiter la mémoire utilisée sur Android.

## Important

Les données cartographiques ne donnent pas automatiquement des bâtiments 3D réalistes ou leurs intérieurs. Les façades, commerces, logements et lieux visitables devront être créés ou modélisés pour le jeu.

Les tuiles de cartes en ligne ne doivent pas être téléchargées en masse ni intégrées au jeu sans respecter les conditions du fournisseur. Le prototype actuel utilise encore une scène de quartier fictive et simplifiée ; ce n'est pas encore la carte réelle de Ouagadougou.
