class_name SchoolSystems
extends RefCounted

const SUBJECTS := ["Français", "Mathématiques", "Anglais", "Histoire-Géographie", "Philosophie", "Sciences"]
const BRANCHES := [
	{"name":"Sciences et technologies","minimum":12.0,"subjects":["Mathématiques","Sciences"]},
	{"name":"Économie et gestion","minimum":10.0,"subjects":["Mathématiques","Anglais"]},
	{"name":"Lettres et sciences humaines","minimum":10.0,"subjects":["Français","Philosophie","Histoire-Géographie"]},
	{"name":"Arts et communication","minimum":10.0,"subjects":["Français","Anglais"]}
]

static func ensure_record(character: Dictionary) -> void:
	if not character.has("school_record"):
		character["school_record"] = {
			"school":"Lycée du quartier",
			"class":"Terminale",
			"enrolled":false,
			"study_points":0,
			"exam_attempted":false,
			"bac_average":0.0,
			"subjects":{},
			"orientation":"",
			"transcript_issued":false
		}
	var record: Dictionary = character["school_record"]
	if not record.has("subjects"):
		record["subjects"] = {}
	for subject in SUBJECTS:
		if not record["subjects"].has(subject):
			record["subjects"][subject] = 0.0

static func enroll(character: Dictionary) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if bool(record["enrolled"]):
		return {"ok":false,"message":"Tu es déjà inscrit au lycée."}
	record["enrolled"] = true
	character["school_record"] = record
	return {"ok":true,"message":"Inscription confirmée au Lycée du quartier. Ton dossier scolaire est ouvert."}

static func revise(character: Dictionary) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if not bool(record["enrolled"]):
		return {"ok":false,"message":"Inscris-toi d'abord au lycée."}
	if bool(record["exam_attempted"]):
		return {"ok":false,"message":"L'épreuve du BAC a déjà été enregistrée pour cette partie."}
	var result: Dictionary = LifeSystems.perform_action(character,"study")
	if not bool(result.get("ok",false)):
		return result
	record["study_points"] = mini(100,int(record["study_points"])+12)
	character["school_record"] = record
	return {"ok":true,"message":"Révision terminée. Progression scolaire : %s/100." % str(record["study_points"])}

static func take_bac(character: Dictionary) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if not bool(record["enrolled"]):
		return {"ok":false,"message":"Tu dois d'abord t'inscrire au lycée."}
	if int(record["study_points"]) < 60:
		return {"ok":false,"message":"Préparation insuffisante. Continue les révisions avant de passer le BAC."}
	if bool(record["exam_attempted"]):
		return {"ok":false,"message":"Résultat du BAC déjà enregistré."}
	var preparation := float(record["study_points"])
	var scores: Dictionary = {}
	var total := 0.0
	for index in range(SUBJECTS.size()):
		var subject: String = SUBJECTS[index]
		var variation := float(((index * 7 + int(preparation)) % 5) - 2)
		var score := clampf(8.0 + preparation * 0.075 + variation, 0.0, 20.0)
		scores[subject] = snappedf(score,0.5)
		total += score
	var average := snappedf(total / float(SUBJECTS.size()),0.01)
	record["subjects"] = scores
	record["bac_average"] = average
	record["exam_attempted"] = true
	record["transcript_issued"] = true
	character["bac_result"] = "Admis" if average >= 10.0 else "Non admis"
	character["education_level"] = "Bachelier" if average >= 10.0 else "Terminale — BAC non obtenu"
	character["school_record"] = record
	return {"ok":true,"message":"Résultat enregistré : %s/20 — %s." % [str(average),character["bac_result"]]}

static func choose_orientation(character: Dictionary, branch_name: String) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if str(character.get("bac_result","")) != "Admis":
		return {"ok":false,"message":"L'orientation universitaire est disponible après l'obtention du BAC."}
	var found := false
	for branch in BRANCHES:
		if branch["name"] == branch_name:
			found = true
	if not found:
		return {"ok":false,"message":"Cette filière n'est pas disponible."}
	record["orientation"] = branch_name
	character["school_record"] = record
	character["university"] = "Orientation choisie : " + branch_name
	return {"ok":true,"message":"Projet d'orientation enregistré : " + branch_name + ". L'inscription universitaire sera une étape distincte."}

static func report(character: Dictionary) -> String:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	var output := "Établissement : %s\nClasse : %s\nInscription : %s\nPréparation : %s/100" % [
		str(record["school"]),str(record["class"]),"Oui" if record["enrolled"] else "Non",str(record["study_points"])]
	if bool(record["transcript_issued"]):
		output += "\n\nRELEVÉ DU BAC\nMoyenne : %s/20\nRésultat : %s" % [str(record["bac_average"]),str(character.get("bac_result",""))]
		var subjects: Dictionary = record["subjects"]
		for subject in SUBJECTS:
			output += "\n%s : %s/20" % [subject,str(subjects.get(subject,0))]
	if not str(record["orientation"]).is_empty():
		output += "\n\nOrientation : " + str(record["orientation"])
	return output
