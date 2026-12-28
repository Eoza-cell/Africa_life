# Cartographie réelle — AFRICA LIFE

## Vision géographique

AFRICA LIFE se déroule dans l'Afrique de l'Ouest contemporaine. Le monde doit reprendre la géographie réelle, et non une carte inventée : frontières nationales, côtes, fleuves, routes, villes, quartiers, localités et principaux lieux publics.

Le périmètre initial de conception comprend les 16 pays généralement classés en Afrique de l'Ouest :
- Bénin
- Burkina Faso
- Cabo Verde
- Côte d'Ivoire
- Gambie
- Ghana
- Guinée
- Guinée-Bissau
- Liberia
- Mali
- Mauritanie
- Niger
- Nigeria
- Sénégal
- Sierra Leone
- Togo

La première zone de production sera Ouagadougou et ses environs. L'extension se fera ensuite pays par pays, sans prétendre que toute la région est déjà construite.

## Source des données et précision

La référence géographique sera OpenStreetMap (OSM), et non une copie des images ou des tuiles Google Maps. Les données OSM permettent de travailler avec les géométries géographiques des routes, limites administratives, cours d'eau, bâtiments et lieux cartographiés. Les données disponibles et leur niveau de détail varient selon les secteurs : chaque zone devra être vérifiée et complétée.

Google Maps peut servir à l'utilisateur comme outil de repérage visuel indépendant, mais ses images, tuiles et données ne seront pas copiées, extraites en masse ou retracées dans les fichiers du jeu. Il ne faut pas mélanger des données Google protégées dans une base dérivée OSM.

Données à intégrer progressivement :
1. Limites des pays et divisions administratives.
2. Réseau routier et chemins, avec leur classification.
3. Villes, communes, quartiers et villages.
4. Fleuves, lacs, relief et littoral.
5. Bâtiments et emprises cartographiées lorsqu'elles existent.
6. Points d'intérêt vérifiés : établissements, marchés, hôpitaux, gares, aéroports et administrations.

## Conversion en monde 3D

- Conserver les coordonnées géographiques d'origine dans les fichiers source.
- Définir une projection métrique adaptée à chaque zone afin de convertir latitude/longitude en coordonnées de jeu.
- Construire les routes à partir des géométries réelles, en conservant leur hiérarchie et leurs intersections.
- Utiliser les empreintes OSM disponibles pour placer les bâtiments ; ne pas inventer une précision de façade ou d'intérieur que la source ne fournit pas.
- Créer les intérieurs et les détails non cartographiés comme contenu original du jeu.
- Conserver les identifiants de source et la date d'extraction pour pouvoir mettre les données à jour.

## Monde ouvert multi-pays

Le joueur pourra choisir sa ville de départ et se déplacer librement dans les zones ouvertes. Les frontières seront représentées à leur emplacement réel. Les passages entre pays, contrôles, transports et formalités seront des systèmes de jeu distincts, sans transformer les frontières en simples téléportations.

La carte complète ne sera pas chargée en permanence sur Android. Le monde sera découpé en régions et quartiers :
- chargement de la zone proche du joueur ;
- déchargement des cellules éloignées ;
- niveaux de détail selon la distance ;
- collisions simplifiées ;
- limitation des objets actifs et des PNJ simulés hors écran.

## Attribution et licence

Les données OSM sont publiées sous Open Database License (ODbL). Le jeu affichera une attribution lisible, par exemple « Données cartographiques © les contributeurs OpenStreetMap », avec un accès à https://www.openstreetmap.org/copyright. Les obligations applicables aux bases dérivées et à leur redistribution devront être respectées.

## État réel du prototype

Le quartier 3D actuel est encore une maquette provisoire générée par primitives. Il ne correspond pas à la géographie exacte de Ouagadougou. Aucun pays, réseau routier régional ni ensemble de frontières n'est encore intégré dans la scène jouable. Cette documentation fixe la direction technique ; elle ne signifie pas que la carte régionale est déjà réalisée.
