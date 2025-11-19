extends Node


var savePath = "user://highscore.json"
var score = 0
func saveScore(data) :
	var scoreWrite = FileAccess.open(savePath,FileAccess.WRITE)
	if scoreWrite :
		scoreWrite.store_string(JSON.stringify(data))
		scoreWrite.close()

func loadScore() :
	if not FileAccess.file_exists(savePath) :
		print("No File Found")
		score = 0
		return score
	var scoreRead = FileAccess.open(savePath,FileAccess.READ)
	if scoreRead :
		var content  =  scoreRead.get_as_text()
		score = JSON.parse_string(content)
		scoreRead.close()
		return score
	
	
