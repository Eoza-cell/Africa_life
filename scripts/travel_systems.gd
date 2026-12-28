class_name TravelSystems
extends RefCounted

# Tarifs et durees fictifs du prototype, non contractuels.
const ROUTES := [
	{"id":"ouaga_bobo_bus","from_country":"BF","from_city":"Ouagadougou","to_country":"BF","to_city":"Bobo-Dioulasso","mode":"bus","fare_xof":8000,"hours":5.5,"label":"Car interurbain"},
	{"id":"ouaga_koudougou_bus","from_country":"BF","from_city":"Ouagadougou","to_country":"BF","to_city":"Koudougou","mode":"bus","fare_xof":3000,"hours":2.0,"label":"Car interurbain"},
	{"id":"ouaga_abidjan_bus","from_country":"BF","from_city":"Ouagadougou","to_country":"CI","to_city":"Abidjan","mode":"bus","fare_xof":25000,"hours":18.0,"label":"Car international"},
	{"id":"ouaga_accra_bus","from_country":"BF","from_city":"Ouagadougou","to_country":"GH","to_city":"Accra","mode":"bus","fare_xof":30000,"hours":20.0,"label":"Car international"},
	{"id":"ouaga_lome_bus","from_country":"BF","from_city":"Ouagadougou","to_country":"TG","to_city":"Lomé","mode":"bus","fare_xof":22000,"hours":16.0,"label":"Car international"},
	{"id":"abidjan_accra_bus","from_country":"CI","from_city":"Abidjan","to_country":"GH","to_city":"Accra","mode":"bus","fare_xof":18000,"hours":9.0,"label":"Car international"},
	{"id":"abidjan_dakar_flight","from_country":"CI","from_city":"Abidjan","to_country":"SN","to_city":"Dakar","mode":"flight","fare_xof":145000,"hours":3.0,"label":"Vol"},
	{"id":"accra_lagos_flight","from_country":"GH","from_city":"Accra","to_country":"NG","to_city":"Lagos","mode":"flight","fare_xof":120000,"hours":1.5,"label":"Vol"},
	{"id":"dakar_casablanca_flight","from_country":"SN","from_city":"Dakar","to_country":"MA","to_city":"Casablanca","mode":"flight","fare_xof":190000,"hours":4.0,"label":"Vol"},
	{"id":"nairobi_kigali_flight","from_country":"KE","from_city":"Nairobi","to_country":"RW","to_city":"Kigali","mode":"flight","fare_xof":160000,"hours":1.5,"label":"Vol"}
]
const COUNTRIES := {
	"BF":{"name":"Burkina Faso","currency":"XOF","cities":["Ouagadougou","Bobo-Dioulasso","Koudougou"]},
	"CI":{"name":"Côte d’Ivoire","currency":"XOF","cities":["Abidjan","Bouaké","Yamoussoukro"]},
	"GH":{"name":"Ghana","currency":"GHS","cities":["Accra","Kumasi","Tamale"]},
	"SN":{"name":"Sénégal","currency":"XOF","cities":["Dakar","Thiès","Saint-Louis"]},
	"ML":{"name":"Mali","currency":"XOF","cities":["Bamako","Ségou","Sikasso"]},
	"BJ":{"name":"Bénin","currency":"XOF","cities":["Cotonou","Porto-Novo","Parakou"]},
	"TG":{"name":"Togo","currency":"XOF","cities":["Lomé","Kara","Sokodé"]},
	"NG":{"name":"Nigeria","currency":"NGN","cities":["Lagos","Abuja","Kano"]},
	"CM":{"name":"Cameroun","currency":"XAF","cities":["Douala","Yaoundé","Garoua"]},
	"GA":{"name":"Gabon","currency":"XAF","cities":["Libreville","Port-Gentil","Franceville"]},
	"KE":{"name":"Kenya","currency":"KES","cities":["Nairobi","Mombasa","Kisumu"]},
	"RW":{"name":"Rwanda","currency":"RWF","cities":["Kigali","Musanze","Rubavu"]},
	"ZA":{"name":"Afrique du Sud","currency":"ZAR","cities":["Johannesburg","Le Cap","Durban"]},
	"MA":{"name":"Maroc","currency":"MAD","cities":["Casablanca","Rabat","Marrakech"]},
	"EG":{"name":"Égypte","currency":"EGP","cities":["Le Caire","Alexandrie","Gizeh"]}
}

static func get_countries() -> Dictionary:
	return COUNTRIES.duplicate(true)

static func get_routes(country_code: String, city: String) -> Array:
	var available: Array = []
	for route in ROUTES:
		if route["from_country"] == country_code and route["from_city"] == city:
			available.append(route.duplicate(true))
	return available

static func get_route(route_id: String) -> Dictionary:
	for route in ROUTES:
		if route["id"] == route_id:
			return route.duplicate(true)
	return {}

static func travel(character: Dictionary, route_id: String) -> Dictionary:
	var route := get_route(route_id)
	if route.is_empty():
		return {"ok":false,"message":"Trajet indisponible."}
	var country := str(character.get("country_code","BF"))
	var city := str(character.get("current_city","Ouagadougou"))
	if country != str(route["from_country"]) or city != str(route["from_city"]):
		return {"ok":false,"message":"Tu dois être à %s pour prendre ce trajet." % route["from_city"]}
	if str(route["from_country"]) != str(route["to_country"]):
		var docs: Array = character.get("documents", [])
		var has_passport := false
		for document in docs:
			if typeof(document) == TYPE_DICTIONARY and str(document.get("type","")).to_lower() == "passport" and str(document.get("status","valid")).to_lower() == "valid":
				has_passport = true
				break
		if not has_passport:
			return {"ok":false,"message":"Un passeport valide est nécessaire dans cette simulation pour ce trajet international."}
	var fare := int(route["fare_xof"])
	if int(character.get("balance",0)) < fare:
		return {"ok":false,"message":"Budget insuffisant. Billet : %s XOF." % fare}
	character["balance"] = int(character.get("balance",0)) - fare
	character["country_code"] = str(route["to_country"])
	character["current_city"] = str(route["to_city"])
	character["currency"] = str(COUNTRIES.get(str(route["to_country"]),{}).get("currency","XOF"))
	var history: Array = character.get("travel_history", [])
	history.append({"from":route["from_city"],"to":route["to_city"],"from_country":route["from_country"],"to_country":route["to_country"],"mode":route["mode"],"day":int(character.get("day",1)),"fare_xof":fare})
	character["travel_history"] = history
	return {"ok":true,"message":"Voyage terminé : %s → %s. Moyen : %s. Dépense : %s XOF." % [route["from_city"],route["to_city"],route["label"],fare],"route":route}
