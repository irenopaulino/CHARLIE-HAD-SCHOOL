extends RefCounted
# Independent procedural SVG modules. Dimensions are physical height in metres,
# source aspect ratio and native raster import size. No concept-sheet crops.
const DATA = {"grass_ground":[0.9,3.2,1536,480],"earth":[1.6,1.6,1536,960],"cliff":[5,0.4117647058823529,632,1536],"stone":[1.6,1.6,1536,960],"brick":[1.5,1.8,1536,853],"house":[5.4,1.0975609756097562,1536,1399],"school":[8,2.3076923076923075,1536,666],"barn":[6,1.1097560975609757,1536,1384],"silo":[8,0.5434782608695652,835,1536],"water_tower":[11,0.5434782608695652,835,1536],"windpump":[7,0.6329113924050633,972,1536],"fence":[1.3,2.727272727272727,1536,563],"lamp":[4.2,0.2689655172413793,413,1536],"hydrant":[0.85,0.7058823529411765,1084,1536],"bench":[0.9,2.433333333333333,1536,631],"utility_pole":[5.8,0.47191011235955055,725,1536],"oak":[5.8,0.9052631578947369,1390,1536],"autumn_tree":[5.3,0.9120879120879121,1401,1536],"bare_tree":[5.2,0.8571428571428571,1317,1536],"shrub":[1,2.1153846153846154,1536,726],"grass":[0.55,2.7906976744186047,1536,550],"rock":[1.4,1.875,1536,819],"log":[0.85,2.5925925925925926,1536,592],"cloud":[15,2.75,1536,559],"hills":[23,3.3333333333333335,1536,461],"forest_line":[12,3,1536,512],"factory":[9,1.5853658536585367,1536,969],"pipe_bank":[4,1.5789473684210527,1536,973],"gantry":[6,1.125,1536,1365],"metal_panel":[2.1,1.6363636363636365,1536,939]}
const ROOT="res://assets/procedural_environment/"
const UNIT_PER_METRE: float=44.0/1.30
var textures: Dictionary={}
func texture(id: String) -> Texture2D:
	if not DATA.has(id): return null
	if not textures.has(id):
		textures[id]=load(ROOT+id+".svg") as Texture2D
	return textures[id]
func size_for(id: String,depth: float=1.0,variation: float=1.0) -> Vector2:
	var h: float=float(DATA[id][0])*UNIT_PER_METRE*depth*variation
	return Vector2(h*float(DATA[id][1]),h)
