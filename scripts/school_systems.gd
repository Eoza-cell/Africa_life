class_name SchoolSystems
extends RefCounted

const SUBJECTS := ["Français", "Mathématiques", "Anglais", "Histoire-Géographie", "Philosophie", "Sciences"]
const TEACHERS := {
	"Français":"Mme Sawadogo",
	"Mathématiques":"M. Kaboré",
	"Anglais":"Mr. Johnson",
	"Histoire-Géographie":"M. Ouédraogo",
	"Philosophie":"Mme Traoré",
	"Sciences":"M. Zongo"
}
const TIMETABLE := [
	{"time":"07:30 – 08:30","subject":"Français","room":"Salle A1"},
	{"time":"08:30 – 09:30","subject":"Mathématiques","room":"Salle A1"},
	{"time":"09:45 – 10:45","subject":"Anglais","room":"Salle B2"},
	{"time":"10:45 – 11:45","subject":"Histoire-Géographie","room":"Salle B2"},
	{"time":"13:00 – 14:00","subject":"Philosophie","room":"Salle A1"},
	{"time":"14:00 – 15:00","subject":"Sciences","room":"Laboratoire"}
]
const QUESTIONS := [
	{"subject":"Français","question":"Dans une phrase, le verbe s'accorde généralement avec…","choices":["Le sujet","Le complément","L'adjectif","Le déterminant"],"answer":0,"explanation":"Le verbe conjugué s'accorde généralement avec son sujet."},
	{"subject":"Français","question":"Quel est un synonyme de « persévérer » ?","choices":["Abandonner","Continuer malgré les difficultés","Oublier","Hésiter"],"answer":1,"explanation":"Persévérer signifie poursuivre un effort malgré les obstacles."},
	{"subject":"Mathématiques","question":"Résous : 3x + 5 = 20.","choices":["x = 3","x = 5","x = 7","x = 10"],"answer":1,"explanation":"3x = 15, donc x = 5."},
	{"subject":"Mathématiques","question":"Combien vaut 15 % de 200 ?","choices":["15","20","30","45"],"answer":2,"explanation":"0,15 × 200 = 30."},
	{"subject":"Anglais","question":"Choose the correct sentence.","choices":["She go to school.","She goes to school.","She going school.","She gone to school."],"answer":1,"explanation":"Au présent simple, « she » prend la forme « goes »."},
	{"subject":"Anglais","question":"What is the opposite of « expensive »?","choices":["Cheap","Large","Difficult","Beautiful"],"answer":0,"explanation":"« Cheap » signifie peu coûteux."},
	{"subject":"Histoire-Géographie","question":"Quelle est la capitale du Burkina Faso ?","choices":["Bobo-Dioulasso","Koudougou","Ouagadougou","Banfora"],"answer":2,"explanation":"Ouagadougou est la capitale du Burkina Faso."},
	{"subject":"Histoire-Géographie","question":"Le Sahel est principalement une zone…","choices":["Polaire","De transition semi-aride","Tropicale humide","Glaciaire"],"answer":1,"explanation":"Le Sahel est une zone de transition semi-aride au sud du Sahara."},
	{"subject":"Philosophie","question":"Pour Socrate, la réflexion commence notamment par…","choices":["La certitude absolue","La reconnaissance de son ignorance","Le refus du dialogue","La richesse"],"answer":1,"explanation":"La démarche socratique invite à reconnaître ce que l'on ne sait pas."},
	{"subject":"Philosophie","question":"Une argumentation cherche principalement à…","choices":["Insulter l'adversaire","Justifier une thèse par des raisons","Éviter toute preuve","Répéter une opinion"],"answer":1,"explanation":"Argumenter consiste à soutenir une thèse par des raisons."},
	{"subject":"Sciences","question":"Quelle unité mesure une intensité électrique ?","choices":["Le volt","Le watt","L'ampère","Le kilogramme"],"answer":2,"explanation":"L'intensité électrique se mesure en ampères."},
	{"subject":"Sciences","question":"Quel organe assure principalement les échanges gazeux ?","choices":["Le foie","Les poumons","L'estomac","Les reins"],"answer":1,"explanation":"Les échanges gazeux se déroulent principalement dans les alvéoles pulmonaires."}
]

static func ensure_record(character: Dictionary) -> void:
	if not character.has("school_record") or not character["school_record"] is Dictionary:
		character["school_record"] = {}
	var record: Dictionary = character["school_record"]
	var defaults := {"school":"Lycée du quartier","class":"Terminale","enrolled":false,"study_points":0,"exam_attempted":false,"bac_average":0.0,"subjects":{},"orientation":"","transcript_issued":false,"attended_classes":0,"exam_active":false,"exam_index":0,"exam_correct":0,"exam_answers":[]}
	for key in defaults:
		if not record.has(key):
			record[key] = defaults[key]
	if not record["subjects"] is Dictionary:
		record["subjects"] = {}
	for subject in SUBJECTS:
		if not record["subjects"].has(subject):
			record["subjects"][subject] = 0.0
	character["school_record"] = record

static func enroll(character: Dictionary) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if record["enrolled"]:
		return {"ok":false,"message":"Tu es déjà inscrit au lycée."}
	record["enrolled"] = true
	character["school_record"] = record
	return {"ok":true,"message":"Inscription confirmée au Lycée du quartier. Ton dossier scolaire est ouvert."}

static func timetable_text() -> String:
	var output := "EMPLOI DU TEMPS — TERMINALE\n"
	for lesson in TIMETABLE:
		output += "\n%s  |  %s\n%s — %s" % [lesson["time"],lesson["subject"],TEACHERS[lesson["subject"]],lesson["room"]]
	return output

static func attend_class(character: Dictionary) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if not record["enrolled"]:
		return {"ok":false,"message":"Inscris-toi d'abord au lycée."}
	var result: Dictionary = LifeSystems.perform_action(character,"study")
	if not result.get("ok",false):
		return result
	record["study_points"] = mini(100,int(record["study_points"])+8)
	record["attended_classes"] = int(record["attended_classes"])+1
	character["school_record"] = record
	return {"ok":true,"message":"Cours suivi. Le professeur a validé ta présence. Préparation : %s/100." % str(record["study_points"])}

static func revise(character: Dictionary) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if not record["enrolled"]:
		return {"ok":false,"message":"Inscris-toi d'abord au lycée."}
	if record["exam_attempted"]:
		return {"ok":false,"message":"Le BAC a déjà été enregistré pour cette partie."}
	var result: Dictionary = LifeSystems.perform_action(character,"study")
	if not result.get("ok",false):
		return result
	record["study_points"] = mini(100,int(record["study_points"])+10)
	character["school_record"] = record
	return {"ok":true,"message":"Séance de révision terminée. Préparation : %s/100." % str(record["study_points"])}

static func begin_exam(character: Dictionary) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if not record["enrolled"]:
		return {"ok":false,"message":"Tu dois être inscrit au lycée."}
	if int(record["study_points"]) < 60:
		return {"ok":false,"message":"Préparation insuffisante : 60 points sont nécessaires."}
	if record["exam_attempted"] or record["exam_active"]:
		return {"ok":false,"message":"Une session du BAC a déjà été lancée ou terminée."}
	record["exam_active"] = true
	record["exam_index"] = 0
	record["exam_correct"] = 0
	record["exam_answers"] = []
	character["school_record"] = record
	return {"ok":true,"message":"Épreuve commencée. Réponds aux 12 questions sans quitter la session."}

static func current_question(character: Dictionary) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if not record["exam_active"]:
		return {}
	var index := int(record["exam_index"])
	if index < 0 or index >= QUESTIONS.size():
		return {}
	return QUESTIONS[index].duplicate(true)

static func answer_question(character: Dictionary, choice: int) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if not record["exam_active"]:
		return {"ok":false,"message":"Aucune épreuve n'est en cours."}
	var question := current_question(character)
	if question.is_empty():
		return {"ok":false,"message":"Session d'examen invalide."}
	var correct := choice == int(question["answer"])
	if correct:
		record["exam_correct"] = int(record["exam_correct"])+1
	var answers: Array = record["exam_answers"]
	answers.append({"subject":question["subject"],"correct":correct})
	record["exam_answers"] = answers
	record["exam_index"] = int(record["exam_index"])+1
	character["school_record"] = record
	return {"ok":true,"correct":correct,"explanation":question["explanation"],"finished":int(record["exam_index"]) >= QUESTIONS.size(),"progress":int(record["exam_index"]),"total":QUESTIONS.size()}

static func finish_exam(character: Dictionary) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if not record["exam_active"] or int(record["exam_index"]) < QUESTIONS.size():
		return {"ok":false,"message":"L'épreuve n'est pas terminée."}
	var subject_correct := {}
	for subject in SUBJECTS:
		subject_correct[subject] = 0
	for answer in record["exam_answers"]:
		if answer["correct"]:
			subject_correct[answer["subject"]] = int(subject_correct[answer["subject"]])+1
	var scores := {}
	var total := 0.0
	for subject in SUBJECTS:
		var score := float(subject_correct[subject]) * 10.0
		scores[subject] = score
		total += score
	var average := snappedf(total / float(SUBJECTS.size()),0.01)
	record["subjects"] = scores
	record["bac_average"] = average
	record["exam_attempted"] = true
	record["exam_active"] = false
	record["transcript_issued"] = true
	character["bac_result"] = "Admis" if average >= 10.0 else "Non admis"
	character["education_level"] = "Bachelier" if average >= 10.0 else "Terminale — BAC non obtenu"
	character["school_record"] = record
	return {"ok":true,"message":"BAC terminé : %s/20 — %s." % [str(average),character["bac_result"]]}

static func choose_orientation(character: Dictionary, branch_name: String) -> Dictionary:
	ensure_record(character)
	var record: Dictionary = character["school_record"]
	if str(character.get("bac_result","")) != "Admis":
		return {"ok":false,"message":"L'orientation universitaire est disponible après l'obtention du BAC."}
	var found := false
	for branch in ["Sciences et technologies","Économie et gestion","Lettres et sciences humaines","Arts et communication"]:
		if branch == branch_name:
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
	var output := "Établissement : %s\nClasse : %s\nInscription : %s\nCours suivis : %s\nPréparation : %s/100" % [str(record["school"]),str(record["class"]),"Oui" if record["enrolled"] else "Non",str(record["attended_classes"]),str(record["study_points"])]
	if record["transcript_issued"]:
		output += "\n\nRELEVÉ DU BAC\nMoyenne : %s/20\nRésultat : %s" % [str(record["bac_average"]),str(character.get("bac_result",""))]
		for subject in SUBJECTS:
			output += "\n%s : %s/20" % [subject,str(record["subjects"].get(subject,0))]
	if not str(record["orientation"]).is_empty():
		output += "\n\nOrientation : " + str(record["orientation"])
	return output
