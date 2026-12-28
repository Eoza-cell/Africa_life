class_name DistrictLocations
extends RefCounted

const PLACES := [
	{"id":"market","name":"Marché du quartier","position":Vector3(-17,0,-5),"radius":7.0,"description":"Étals de produits frais et petits commerces.","activities":["Acheter un repas","Discuter avec les commerçants"]},
	{"id":"cafe","name":"Café – espace de vie","position":Vector3(18,0,-22),"radius":7.0,"description":"Un lieu pour se poser, étudier et rencontrer des habitants.","activities":["Prendre un repas","Rencontrer des habitants"]},
	{"id":"clinic","name":"Centre de santé","position":Vector3(29,0,13),"radius":8.0,"description":"Un service de proximité pour prendre soin de soi.","activities":["Se reposer"]},
	{"id":"school","name":"Lycée du quartier","position":Vector3(-29,0,13),"radius":8.0,"description":"Un établissement scolaire. Les activités pédagogiques seront développées progressivement.","activities":["Étudier"]},
	{"id":"bus","name":"Arrêt de bus","position":Vector3(13,0,-3.2),"radius":5.0,"description":"Un point de départ pour les déplacements urbains.","activities":["Consulter les destinations"]}
]

static func nearest_place(world_position: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_distance := INF
	for place in PLACES:
		var target: Vector3 = place["position"]
		var distance := Vector2(world_position.x - target.x, world_position.z - target.z).length()
		if distance <= float(place["radius"]) and distance < best_distance:
			best = place
			best_distance = distance
	return best
