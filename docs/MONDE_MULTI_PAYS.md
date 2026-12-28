# AFRICA LIFE — monde multi-pays et mobilité

## Principe non négociable
Le Burkina Faso est le point de départ du joueur, pas la frontière du jeu. AFRICA LIFE vise quinze pays africains, avec plusieurs villes par pays. Le monde sera étendu par régions sans charger toutes les zones 3D en même temps.

## Pays prévus
Burkina Faso, Côte d’Ivoire, Ghana, Sénégal, Mali, Bénin, Togo, Nigeria, Cameroun, Gabon, Kenya, Rwanda, Afrique du Sud, Maroc et Égypte.

## Continuité de la vie
Le joueur conserve une seule sauvegarde. Un déménagement ou un voyage ne recrée pas son personnage : identité, dossiers scolaires, diplômes, CV, argent, inventaire, relations et événements de vie restent attachés au même profil. Le pays, la ville et la monnaie locale deviennent des informations de localisation.

## Mobilité
- Cars interurbains et internationaux pour les corridors routiers.
- Vols entre les grandes villes et les régions éloignées.
- Billets, budget, durée de trajet et historique des déplacements.
- Passeport et conditions d'entrée représentés dans le jeu.
- Possibilité future de louer ou acheter un logement, étudier, travailler et créer une activité dans une autre ville ou un autre pays.

## Architecture technique
- data/africa_world.json décrit les pays, villes, monnaies et règles globales.
- scripts/travel_systems.gd fournit un registre de pays, des itinéraires de prototype et une fonction de déplacement qui modifie le profil existant.
- Les itinéraires et tarifs présents sont des données de démonstration, pas des prix réels.
- Les règles de visa et de frontière devront être documentées et vérifiées avant d'être présentées comme réalistes.
- Les scènes 3D devront être chargées à la demande par ville/quartier pour rester adaptées aux téléphones Android modestes.

## État
Cette étape pose les données et la logique de base du voyage. Elle ne signifie pas que les quinze pays disposent déjà de cartes 3D jouables, ni que le menu de voyage est déjà branché à l'interface.
