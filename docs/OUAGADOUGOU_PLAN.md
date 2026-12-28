# Cartographie de Ouagadougou — plan de production

## Règle de priorité

Ouagadougou doit être construite et rendue jouable dans son ensemble avant l'ouverture du développement des autres villes et pays. Les autres pays restent une extension future ; ils ne doivent pas détourner les ressources de cette phase.

## Référentiel de secteurs

Le fichier `data/ouagadougou.json` constitue le référentiel initial des secteurs, de leur identité urbaine et de leurs connexions. Il recense 18 secteurs de production : Centre-ville, Dapoya, Samandin, Gounghin, Pissy, Cissin, Patte d'Oie, Ouaga 2000, Nagrin, Balkuy, Zogona, Wemtenga, Dassasgho, Wayalghin, Tampouy, Kossodo, Zone du Bois et Kilwin.

Les positions dans ce fichier sont des coordonnées abstraites de carte de jeu. Elles ne prétendent pas être des coordonnées GPS ni une reproduction cadastrale. Les routes et les distances devront être ajustées pendant la construction de la carte.

## Ordre de réalisation

1. **Réseau urbain** : routes principales, voies secondaires, carrefours, ruelles, trottoirs, passages piétons et liaisons entre les 18 secteurs.
2. **Repères et bâtiments** : lieux publics, administrations, marchés, établissements scolaires, universités, centres de santé, commerces, ateliers, logements et espaces de loisirs.
3. **Mobilité** : circulation routière, taxis, bus, motos, voitures, arrêts, déplacements piétons et règles simples de circulation.
4. **Vie quotidienne** : achats, restauration, études, travail, démarches administratives, logement et loisirs.
5. **Population** : PNJ identifiables, métiers, horaires, destinations, familles, relations et événements quotidiens.
6. **Économie locale** : prix par secteur, revenus, loyers, entreprises, marchés et opportunités.
7. **Dossiers** : relier identité, scolarité, université, finances, logement, santé, relations et historique aux interactions réelles.
8. **Optimisation** : chargement par cellules, limitation des objets visibles, collisions simples et tests sur Android modeste.

## Définition de « Ouaga terminée »

La ville ne sera pas considérée comme terminée lorsqu'elle sera seulement grande visuellement. Chaque secteur devra être accessible, relié au réseau routier et proposer des lieux ou services cohérents. Les activités essentielles devront être jouables et les PNJ devront avoir des routines crédibles. Les secteurs pourront être livrés progressivement, mais aucun nouveau pays ne devient une priorité avant que cette base urbaine soit fonctionnelle.

## État réel du prototype

La scène actuelle contient un quartier central stylisé, quelques bâtiments provisoires, cinq lieux interactifs et six passants qui suivent des itinéraires fixes. Le référentiel de 18 secteurs est une base de production ; il n'ajoute pas encore ces secteurs dans la scène 3D. Les bâtiments, les transports, les services et les routines décrits ci-dessus restent à implémenter et à tester.
