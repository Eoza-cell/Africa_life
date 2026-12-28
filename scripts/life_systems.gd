class_name LifeSystems
extends RefCounted

const ACTIONS := {
	"meal": {"hours": 0.5, "cost": 1500, "energy": 4, "hunger": 38, "hydration": 8, "social": 0, "study": 0, "work": 0, "message": "Tu prends un repas dans le quartier."},
	"water": {"hours": 0.1, "cost": 200, "energy": 0, "hunger": 0, "hydration": 32, "social": 0, "study": 0, "work": 0, "message": "Tu achètes de l'eau et prends quelques minutes pour boire."},
	"rest": {"hours": 1.5, "cost": 0, "energy": 30, "hunger": -4, "hydration": -4, "social": 0, "study": 0, "work": 0, "message": "Tu fais une pause et récupères un peu d'énergie."},
	"study": {"hours": 2.0, "cost": 0, "energy": -18, "hunger": -12, "hydration": -10, "social": -3, "study": 12, "work": 0, "message": "Tu avances dans tes révisions."},
	"work": {"hours": 4.0, "cost": 0, "energy": -24, "hunger": -18, "hydration": -15, "social": 2, "study": 0, "work": 3500, "message": "Tu termines une mission ponctuelle et reçois ta rémunération."},
	"social": {"hours": 1.5, "cost": 1000, "energy": -8, "hunger": -6, "hydration": -5, "social": 28, "study": 0, "work": 0, "message": "Tu échanges avec des habitants et développes ton réseau."}
}

static func format_hour(value: float) -> String:
	var hour := int(floor(value)) % 24
	var minute := int(round((value - floor(value)) * 60.0)) % 60
	return "%02d:%02d" % [hour, minute]

static func _clamp_need(value: int) -> int:
	return clampi(value, 0, 100)

static func advance_time(character: Dictionary, hours: float) -> void:
	var total := float(character.get("hour", 7.0)) + hours
	var days_passed := int(floor(total / 24.0))
	character["hour"] = fposmod(total, 24.0)
	character["day"] = int(character.get("day", 1)) + days_passed
	var needs: Dictionary = character.get("needs", {})
	needs["hunger"] = _clamp_need(int(needs.get("hunger", 80)) - int(ceil(hours * 2.0)))
	needs["hydration"] = _clamp_need(int(needs.get("hydration", 80)) - int(ceil(hours * 2.5)))
	needs["energy"] = _clamp_need(int(needs.get("energy", 85)) - int(ceil(hours * 1.2)))
	character["needs"] = needs

static func perform_action(character: Dictionary, action_id: String) -> Dictionary:
	if not ACTIONS.has(action_id):
		return {"ok": false, "message": "Action inconnue."}
	var action: Dictionary = ACTIONS[action_id]
	_roll_daily_work_state(character)
	if action_id == "work" and int(character.get("daily_work_count", 0)) >= 2:
		return {"ok": false, "message": "Tu as déjà effectué tes deux missions du jour. Repose-toi et reviens demain."}
	var balance := int(character.get("balance", 0))
	var cost := int(action.get("cost", 0))
	if balance < cost:
		return {"ok": false, "message": "Fonds insuffisants : il te faut %s XOF." % str(cost)}
	var needs: Dictionary = character.get("needs", {"energy": 85, "hunger": 80, "hydration": 80, "social": 45})
	advance_time(character, float(action.get("hours", 0.0)))
	needs = character.get("needs", needs)
	for key in ["energy", "hunger", "hydration", "social"]:
		needs[key] = _clamp_need(int(needs.get(key, 50)) + int(action.get(key, 0)))
	character["needs"] = needs
	character["balance"] = balance - cost + int(action.get("work", 0))
	if action_id == "work":
		character["daily_work_count"] = int(character.get("daily_work_count", 0)) + 1
		character["daily_work_income"] = int(character.get("daily_work_income", 0)) + int(action.get("work", 0))
	character["study_progress"] = int(character.get("study_progress", 0)) + int(action.get("study", 0))
	character["work_experience"] = int(character.get("work_experience", 0)) + (1 if int(action.get("work", 0)) > 0 else 0)
	if int(character.get("work_experience", 0)) > 0:
		character["employment"] = "Missions ponctuelles"
	return {
		"ok": true,
		"message": "%s  •  %s" % [str(action.get("message", "Action terminée.")), format_hour(float(character.get("hour", 7.0)))],
		"history": str(action.get("message", "Action terminée."))
	}

static func _roll_daily_work_state(character: Dictionary) -> void:
	var current_day := int(character.get("day", 1))
	var work_day := int(character.get("work_record_day", current_day))
	if work_day != current_day:
		character["work_record_day"] = current_day
		character["daily_work_count"] = 0
		character["daily_work_income"] = 0
