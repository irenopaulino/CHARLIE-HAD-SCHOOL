extends "res://scripts/runtime/world_runtime.gd"
# A INOCENCIA. Authored narrative campaign; the player power engine is independent.
const LENGTH: float = 343125.0
# Scale convention: 44 world units approximate Charlie's neutral height of 1.30 m.
const HOME_LEFT: float=785.0
const HOME_RIGHT: float=1005.0
const HOME_HEIGHT: float=104.0
const HEIGHT: float = 34000.0
const FLOOR_Y: float = 33000.0
const CHUNK: float = 5625.0
const CHUNK_COUNT: int = 61
const BOUNDS = [0,22500,56250,106875,157500,208125,258750,309375,343125]
const NAMES = ["CASA","BAIRRO","FLORESTA","FERROVIA","FABRICA","PROFUNDEZAS","COMPLEXO","COLOSSO"]
const CUES = [
	[870,"home","O quarto de Charlie"],
	[1015,"watch","Um ruido metalico na janela"],
	[1200,"exit_home","A maquina fugiu"],
	[4300,"flight","Siga a maquina"],
	[9000,"trail","Ela esta indo para o bairro"],
	[24125,"street","Algo se move entre as casas"],
	[29975,"network","Tres vigias estao trocando sinais"],
	[36125,"recover","Uma unidade veio recuperar os vigias"],
	[43325,"triangulate","De onde vem o sinal?"],
	[52625,"pickup","A transportadora esta fugindo"],
	[58625,"canopy","A floresta esconde uma rota"],
	[69125,"forest_attack","Maquinas entre as arvores"],
	[79625,"slide","A encosta esta cedendo"],
	[91625,"floodgate","A passagem esta inundada"],
	[101625,"spider","Sentinela aracnidea"],
	[109125,"train_start","O trem esta partindo"],
	[118125,"train_fight","A escolta protege os vagoes"],
	[128625,"bridge","A composicao atravessa o desfiladeiro"],
	[138625,"cargo","As maquinas estao acordando"],
	[149125,"rail_boss","Interceptor ferroviario"],
	[160625,"assembly","A fabrica ainda funciona"],
	[171125,"repair","As maquinas defendem a producao"],
	[181625,"press","Prensas em operacao"],
	[192625,"power","Energia insuficiente para os tres circuitos"],
	[203125,"factory_failure","A fabrica entrou em emergencia"],
	[211125,"descent","A instalacao continua abaixo da fabrica"],
	[221625,"old_robots","Estas maquinas parecem abandonadas"],
	[232125,"hydraulic","Tres reservatorios ligados"],
	[242125,"inundation","A agua esta subindo"],
	[252125,"capture","Unidades de captura nos dutos"],
	[261125,"archive","Charlie reconhece sua casa nas imagens"],
	[272125,"chronology","Os registros perderam a ordem"],
	[283125,"identify","Identificacao confirmada. Charlie."],
	[293125,"contain","Protocolo de contencao ativado"],
	[303625,"jailer","Carcereiro"],
	[311625,"wake","Algo gigantesco esta acordando"],
	[320625,"boss","Colosso"],
	[326625,"dismantle","As partes do Colosso podem falhar"],
	[332125,"transform","A estrutura esta se rompendo"],
	[340125,"truth","O registro de Charlie"]
]
# Intermediate operations authored between the principal story beats. Each
# has an actor or physical process with a real objective and persistent outcome.
const ROUTE_OPERATIONS = [
	[12225,"survey","Um vigia examina as marcas deixadas por Charlie"],
	[16025,"relay","Um aparelho tenta retransmitir a rota de Charlie"],
	[19625,"survey","A vigilancia se estende para alem da casa"],
	[26125,"relay","Os vigias trocam dados entre os telhados"],
	[32375,"recovery","Uma unidade avariada esta sendo retirada"],
	[39375,"convoy","Um transporte leva os registros do bairro"],
	[48625,"intercept","Uma escolta fecha a rota do transporte"],
	[54975,"relay","O ultimo vigia envia o sinal para a floresta"],
	[61625,"survey","Uma maquina se esconde sob a copa"],
	[65375,"recovery","Um rastreador avariado atrai a manutencao"],
	[73625,"intercept","Interceptadores saem das arvores"],
	[84125,"fall","A sustentacao de uma carga ficou exposta"],
	[87625,"convoy","Uma carga passa entre as rochas"],
	[96625,"relay","A sentinela recebe dados de reconhecimento"],
	[104625,"intercept","A defesa da ferrovia procura Charlie"],
	[112625,"rail","A escolta segue o trem em movimento"],
	[122625,"rail","O transporte libera unidades de protecao"],
	[132625,"fall","Uma carga suspensa ameaca a passagem"],
	[144625,"rail","A escolta tenta manter Charlie longe dos vagoes"],
	[154625,"convoy","A carga segue para a entrada da fabrica"],
	[164125,"assembly","Unidades de producao levam pecas para montagem"],
	[167625,"recovery","Um tecnico tenta restaurar uma unidade avariada"],
	[175625,"convoy","Um modulo energetico cruza a fabrica"],
	[186125,"fall","Uma plataforma carregada perdeu estabilidade"],
	[198125,"assembly","Uma linha auxiliar ainda fabrica unidades"],
	[206125,"intercept","A seguranca procura bloquear a descida"],
	[215125,"survey","Maquinas antigas ainda patrulham os dutos"],
	[226125,"recovery","Um tecnico tenta recuperar uma unidade antiga"],
	[238125,"fall","Uma estrutura hidraulica esta cedendo"],
	[247125,"capture","Um par de captura se posiciona nos dutos"],
	[256125,"relay","O complexo recebe o alerta de invasao"],
	[265125,"survey","Uma unidade guarda os arquivos de vigilancia"],
	[276625,"convoy","Equipamentos de registro estao sendo retirados"],
	[287625,"capture","Unidades de contencao coordenam a interceptacao"],
	[297125,"recovery","O apoio tenta reparar a defesa do complexo"],
	[307625,"capture","A ultima defesa protege a torre"],
	[315125,"fall","A estrutura vibra com a movimentacao do Colosso"],
	[323625,"intercept","Unidades auxiliares defendem o Colosso"],
	[329125,"fall","Uma estrutura cede durante o confronto"],
	[336125,"capture","A ultima unidade tenta proteger os registros"]
]
# A sector is not completed merely by crossing its coordinates.
const MISSION_NAMES = ["RASTREADOR NA JANELA","REDE DE VIGILANCIA","SENTINELA ARACNIDEA","INTERCEPTOR FERROVIARIO","REDE DE ENERGIA","RESERVATORIOS","ARQUIVOS E CARCEREIRO","COLOSSO E REGISTRO"]
const MISSION_RESULTS = ["Sinal do rastreador descoberto","Origem do sinal localizada","Sentinela neutralizada","Protecao ferroviaria neutralizada","Rota subterranea liberada","Reservatorios estabilizados","Arquivos recuperados e Carcereiro derrotado","Registro recuperado do Colosso"]
# Authored secondary set pieces. The fourth column is the consequence of
# intervention, not a subtitle that alone completes an encounter.
const FIELD_SITES = [
	[5500,"trace","Marcas sob a antena","O vigia estava ligado a uma antena externa."],
	[13725,"cache","Caixa de vigilancia no jardim","O aparelho registrava a janela de Charlie."],
	[17875,"trace","Percurso do vigia","As marcas apontam para outras casas."],
	[21275,"cache","Repetidor camuflado","Um segundo endereco consta na memoria."],
	[28125,"cargo","Transporte sobre os telhados","Os registros nao chegarao ao repetidor."],
	[34225,"duel","Interceptador da rua","A unidade de recuperacao perdeu sua escolta."],
	[40625,"trace","Rastro do sinal interrompido","O sinal foi desviado para o posto de observacao."],
	[45625,"junction","Posto clandestino","A antena de vigilancia perdeu alimentacao."],
	[50625,"crossfire","Defesa entre duas garagens","As proprias maquinas romperam a defesa local."],
	[55625,"swarm","Escolta que protege a floresta","A formacao perdeu sua capacidade de perseguicao."],
	[60125,"trace","Rastro entre as copas","Os rastreadores utilizam as arvores como cobertura."],
	[67125,"duel","Predador do desfiladeiro","A maquina que patrulhava o desfiladeiro caiu."],
	[75625,"crossfire","Demolidoras na encosta","A defesa pesada da floresta foi neutralizada."],
	[85625,"fall","Carga sobre o leito do rio","A estrutura suspensa perdeu sua sustentacao."],
	[95125,"cache","Camara de observacao antiga","A floresta era monitorada antes da chegada das maquinas atuais."],
	[106125,"swarm","Vanguarda da ferrovia","A escolta nao pode alertar a composicao."],
	[110875,"cargo","Carga auxiliar da composicao","Um transporte ferroviario perdeu sua carga."],
	[115625,"duel","Intercepcao sobre os trilhos","O interceptador nao pode retornar ao trem."],
	[125625,"fall","Estrutura de manutencao da ponte","O suporte da estrutura foi removido."],
	[135625,"crossfire","Maquinas no desvio ferroviario","A defesa do desvio foi desmantelada."],
	[146625,"swarm","Formacao aerea de escolta","A escolta aerea foi desorganizada."],
	[152625,"cargo","Remessa de componentes","Os componentes nao serao entregues a fabrica."],
	[162375,"junction","Alimentacao auxiliar da montagem","A linha auxiliar perdeu o circuito de producao."],
	[169375,"crossfire","Defesa da area de montagem","As maquinas de defesa deixaram de proteger a linha."],
	[178125,"press","Prensa da linha de componentes","A passagem pela prensa foi aberta."],
	[188125,"cargo","Transporte de celulas energeticas","Uma remessa de energia foi interceptada."],
	[195625,"junction","Distribuidor de refrigeracao","O circuito auxiliar foi isolado."],
	[205125,"fall","Plataforma de emergencia","A plataforma caiu e liberou a rota de manutencao."],
	[213125,"trace","Rastros na descida","As marcas revelam que o subsolo continua em atividade."],
	[224125,"cache","Memoria de uma maquina antiga","As unidades antigas receberam ordem de observar, nao atacar."],
	[230125,"press","Valvula de pressao oscilante","A passagem pelo mecanismo foi conquistada."],
	[235125,"junction","Bomba de drenagem auxiliar","A bomba auxiliar foi isolada do circuito de contenção."],
	[244625,"fall","Estrutura sob pressao da agua","A sustentacao da estrutura inundada foi removida."],
	[254625,"duel","Unidade de captura nos dutos","A unidade de captura nao pode seguir Charlie."],
	[263125,"trace","Monitores da residencia","Dois registros confirmam a vigilancia da casa."],
	[269625,"cache","Arquivo de uma operacao anterior","A contencao ja foi planejada antes."],
	[279625,"cargo","Evacuacao dos arquivos","A unidade de retirada perdeu os arquivos."],
	[289625,"crossfire","Defesa do centro de comando","A defesa do centro de comando foi quebrada."],
	[300625,"junction","Energia do sistema de contencao","Um circuito de apoio ao Colosso foi interrompido."],
	[306125,"duel","Ultimo interceptador","A defesa rapida do complexo caiu."],
	[313375,"fall","Estrutura deslocada pelo Colosso","A estrutura deixou de bloquear a passagem."],
	[318125,"swarm","Defesa aerea da torre","A formacao de apoio foi neutralizada."],
	[325625,"crossfire","Maquinas de suporte do Colosso","As unidades de apoio foram neutralizadas."],
	[333625,"cache","Registro entre os destrocos","O Colosso nao foi a primeira tentativa de contencao."],
	[4600,"balance","Portao do jardim","O portao cedeu e revelou o caminho do vigia."],
	[14375,"circuit","Antena de emergencia","A antena deixou de transmitir imagens."],
	[25125,"horde","Cerco entre as casas","A primeira unidade de captura perdeu seus reforcos."],
	[37625,"horde","Ataque aos interceptadores","A rede perdeu sua defesa aerea."],
	[53625,"horde","Perseguicao na avenida","A coluna de vigilancia foi destruida."],
	[28925,"balance","Garagem de manutencao","A abertura revelou uma garagem clandestina."],
	[47525,"circuit","Distribuidor dos telhados","O retransmissor perdeu o circuito de vigilancia."],
	[63375,"horde","Emboscada sob as copas","A horda da floresta foi neutralizada."],
	[80625,"horde","Cerco do desfiladeiro","O desfiladeiro ficou livre."],
	[98375,"horde","Defesa do ninho aracnideo","A sentinela perdeu a escolta."],
	[70625,"balance","Ponte de manutencao","O contrapeso abriu a ponte."],
	[89625,"flow","Desvio do riacho","A agua voltou ao leito inferior."],
	[113875,"horde","Ataque sobre a composicao","Os reforcos ferroviarios foram neutralizados."],
	[131125,"horde","Batalha sobre a ponte","A ponte ficou sem cobertura aerea inimiga."],
	[150875,"horde","Defesa da locomotiva","A ultima escolta do trem foi derrotada."],
	[124125,"balance","Guincho ferroviario","O guincho abriu a passagem de carga."],
	[140625,"circuit","Distribuicao do desvio","O sinal ferroviario perdeu energia."],
	[159375,"horde","Defesa da linha de montagem","As unidades de producao perderam a defesa."],
	[177125,"horde","Batalha das prensas","Os robos de assalto foram neutralizados."],
	[201125,"horde","Emergencia na fabrica","A ultima horda industrial caiu."],
	[165375,"balance","Elevador de componentes","O elevador abriu uma rota de manutencao."],
	[184625,"circuit","Conversor industrial","A alimentacao de apoio foi redirecionada."],
	[198875,"flow","Refrigeracao das fornalhas","O fluxo de refrigeracao foi estabilizado."],
	[218125,"horde","Emboscada nos niveis inferiores","A horda subterranea foi neutralizada."],
	[239625,"horde","Defesa dos reservatorios","A escolta dos reservatorios caiu."],
	[250125,"horde","Cerco na tubulacao","As unidades de captura foram derrotadas."],
	[228625,"flow","Camara de compensacao","O fluxo entre as camaras foi equilibrado."],
	[245875,"balance","Comporta de emergencia","O contrapeso levantou a comporta."],
	[266625,"horde","Defesa dos arquivos","A defesa dos registros foi derrotada."],
	[285625,"horde","Protocolo de captura","A coluna de captura perdeu seus reforcos."],
	[305125,"horde","Ultima defesa do complexo","A ultima horda antes do Colosso caiu."],
	[273875,"circuit","Rede do arquivo secundario","O circuito dos arquivos foi aberto."],
	[295125,"flow","Refrigeracao do campo de contencao","A pressao do campo foi reduzida."],
	[310875,"horde","Guarnicao da torre","O Colosso perdeu a guarnicao."],
	[317125,"horde","Reforcos do Colosso","A horda de apoio foi derrotada."],
	[330625,"horde","Batalha entre os destrocos","A ultima formacao de apoio caiu."],
	[314625,"balance","Plataforma deslocada","A plataforma revelou uma abertura."],
	[337125,"circuit","Alimentacao do terminal final","O terminal auxiliar recuperou energia."],
	[127625,"cache","Manifesto no posto ferroviario","A remessa foi registrada com o nome de Charlie."],
	[190125,"trace","Projetos da linha industrial","Os dois projetos mostram adaptacoes especificas para conter Charlie."]
]
const FIELD_FIXED = ["trace","cache","junction","press","fall","balance","flow","circuit"]
const PHYSICAL_BEATS = [12,13,14,15,16,17,18,19,20,22,23,24,25,27,28,30,31,34,36,38,39]
const SECRET_X = [3100,47125,84375,142625,197625,236625,298625,335625]
const SECRET_TEXT = ["Foto antiga: uma figura ao lado de sua mae.","Registros de toda a rotina de Charlie.","Filmagens de Charlie quando menor.","Etiqueta: CHARLIE / sujeito 07.","Projeto de contencao de capacidades.","Audio: monitorar a crianca, nao intervir.","Gravacao incompleta de uma chegada.","O Colosso nao foi a primeira tentativa."]
const HORDE_MAX_ALIVE: int=14
const HORDE_NEAR_LIMIT: int=28
const FlightCamera=preload("res://scripts/runtime/flight_camera.gd")
var flight_camera=FlightCamera.new()
const ParallaxArt=preload("res://scripts/runtime/parallax_art.gd")
var parallax_art=ParallaxArt.new()
var rig_height: float=44.0
var product_ready: bool = false
var completed_missions: Dictionary = {}
var mission_checkpoint_pending: bool=false
var home_scan: float=0.0
var home_trace: bool=false
var factory_access: bool=false
var sector_warning: int=-1
var act: int = 0
var max_act: int = 0
var chunk_walls: Dictionary = {}
var chunk_actors: Dictionary = {}
var loaded: Dictionary = {}
var marks: Dictionary = {}
var mechanisms: Dictionary = {}
var seen_events: Dictionary = {}
var known_secrets: Dictionary = {}
var operations: Dictionary = {}
var components: Dictionary = {}
var boss_state: Dictionary = {}
var watch_phase: int = 0
var watch_route: Array[Vector2] = []
var train_x: float = 109525.0
var train_started: bool = false
var train_parts: Array[Dictionary] = []
var train_speed: float = 1780.0
var alert_level: int = 0
var factory_clock: float = 0.0
var factory_produced: int = 0
var flood_height: float = 0.0
var flood_active: bool = false
var flood_origin: float = 242450.0
var flood_depth: float = 0.0
var boss_won: bool = false
var record_read: bool = false
var progress_saved: bool = false
var story_text: String = ""
var story_left: float = 0.0
var actor_counter: int = 0
var saved_state: Dictionary = {}
var chapter_music: AudioStreamPlayer
var ambient_track: int = -1
var stream_guard: bool = false

func zone(x: float) -> int:
	for i in range(8):
		if x<float(BOUNDS[i+1]): return i
	return 7

func chunk_index(x: float) -> int:
	return clampi(floori(x/CHUNK),0,CHUNK_COUNT-1)

static func compact_x(x: float) -> float:
	return x if x<=11250.0 else 11250.0+(x-11250.0)*0.5

static func authored_x(x: float) -> float:
	return x if x<=11250.0 else 11250.0+(x-11250.0)*2.0

func terrain_y(x: float) -> float:
	var z: int=zone(x)
	x=authored_x(x)
	match z:
		0: return 6600.0+sin(x/8000.0)*110.0
		1: return 6500.0+sin(x/6300.0)*180.0
		2: return 6500.0+sin(x/5200.0)*760.0+sin(x/1730.0)*230.0
		3: return 7000.0+sin(x/6500.0)*420.0
		4: return 7600.0+sin(x/9000.0)*150.0
		5: return 8700.0+clampf((x-405000.0)/101250.0,0.0,1.0)*11200.0+sin(x/4900.0)*480.0
		6: return 20000.0+sin(x/6900.0)*400.0
		_: return lerpf(20200.0,7000.0,clampf((x-607500.0)/67500.0,0.0,1.0))
		
func ceiling_y(x: float) -> float:
	var z: int=zone(x)
	if z<4: return 0.0
	if z==4: return terrain_y(x)-3300.0
	if z==5: return terrain_y(x)-2200.0-sin(x/3900.0)*480.0
	if z==6: return terrain_y(x)-3600.0
	return maxf(0.0,terrain_y(x)-5900.0)

func flight_y(x: float) -> float:
	var z: int=zone(x)
	return terrain_y(x)-([650.0,730.0,1000.0,1050.0,1200.0,1050.0,1500.0,2300.0][z])

func point(x: float, dy: float=0.0) -> Vector2:
	return Vector2(x,clampf(flight_y(x)+dy,ceiling_y(x)+160.0,terrain_y(x)-130.0))

func say(value: String, duration: float=4.0) -> void:
	story_text=value
	story_left=duration
	announce(value)

func wall(rect: Rect2, material: int=1, fixed: bool=false, movable: bool=false, label: String="") -> Dictionary:
	var hp: float=[65.0,130.0,235.0][material]
	return {"rect":rect,"hp":hp,"max":hp,"material":material,"alive":true,"movable":movable,"vel":Vector2.ZERO,"flying":false,"heat":0.0,"heat_pos":rect.get_center(),"fixed":fixed,"uid":label}

func add_geo(list: Array, rect: Rect2, material: int=1, fixed: bool=false, movable: bool=false, label: String="") -> Dictionary:
	var w: Dictionary=wall(rect,material,fixed,movable,label)
	list.append(w)
	if label!="": marks[label]=w
	return w

func solid_ground_at(x: float) -> float:
	var slab: float=CHUNK/5.0
	return terrain_y((floorf(x/slab)+0.5)*slab)

func home_ground() -> float:
	return solid_ground_at(870.0)

func make_chunk(c: int) -> void:
	if chunk_walls.has(c): return
	var a: Array=[]
	var x: float=float(c)*CHUNK
	var z: int=zone(x+100.0)
	for j in range(5):
		var q: float=x+float(j)*CHUNK/5.0
		var y: float=terrain_y(q+CHUNK/10.0)
		add_geo(a,Rect2(q,y,CHUNK/5.0+1.0,FLOOR_Y-y),2,true)
		var top: float=ceiling_y(q+CHUNK/10.0)
		if top>0.0: add_geo(a,Rect2(q,0,CHUNK/5.0+1.0,top),2,true)
	match z:
		0:
			if c==0:
				var y: float=home_ground()
				# Window opening: 48 units, larger than the 30-unit collision diameter.
				add_geo(a,Rect2(HOME_LEFT,y-HOME_HEIGHT-10.0,HOME_RIGHT-HOME_LEFT+10.0,10),2,false,false,"home_roof")
				add_geo(a,Rect2(HOME_LEFT,y-HOME_HEIGHT,10,HOME_HEIGHT),1,false,false,"home_left")
				add_geo(a,Rect2(HOME_RIGHT,y-HOME_HEIGHT,10,16),1,false,false,"home_window_top")
				add_geo(a,Rect2(HOME_RIGHT,y-40,10,40),1,false,false,"home_window_sill")
				add_geo(a,Rect2(802,y-20,62,20),1,false,true,"home_bed")
				add_geo(a,Rect2(925,y-27,43,27),1,false,true,"home_desk")
				add_geo(a,Rect2(980,y-17,15,17),0,false,true,"home_crate")
			else:
				var y: float=solid_ground_at(x+1500)
				add_geo(a,Rect2(x+1500,y-118,10,118),1,false,false,"garden_wall_%d"%c)
				add_geo(a,Rect2(x+2050,solid_ground_at(x+2050)-148,9,148),0,false,false,"street_pole_%d"%c)
				add_geo(a,Rect2(x+3400,solid_ground_at(x+3400)-31,49,31),0,false,true)
		1:
			for q in [x+500,x+3100]:
				var y: float=solid_ground_at(q)
				var h: float=100.0+float(c%4)*19.0
				var key: String="street_%d_%d"%[c,int(q)]
				add_geo(a,Rect2(q,y-h,220,12),1,false,false,key+"_roof")
				add_geo(a,Rect2(q,y-h+12,10,h-12),1,false,false,key+"_wall")
				add_geo(a,Rect2(q+210,y-h+12,10,h-82),1,false,false,key+"_lintel")
				add_geo(a,Rect2(q+80,y-28,35,28),1,false,true)
			add_geo(a,Rect2(x+2500,solid_ground_at(x+2500)-150,9,150),1,false,false,"street_pole_%d"%c)
		2:
			for q in [x+400,x+2300,x+4200]:
				var y: float=solid_ground_at(q)
				var h: float=145.0+float((c+int(q))%5)*20.0
				var key: String="forest_%d_%d"%[c,int(q)]
				add_geo(a,Rect2(q,y-h,18,h),1,false,false,key+"_trunk")
				add_geo(a,Rect2(q-28,y-h+36,74,10),0,false,false,key+"_branch")
			var q: float=x+1900
			add_geo(a,Rect2(q,solid_ground_at(q)-55,85,55),2,false,false,"forest_rock_%d"%c)
		3:
			var y: float=flight_y(x+2700)+360.0
			add_geo(a,Rect2(x,y,CHUNK,75),2,true)
			if c%4==1:
				add_geo(a,Rect2(x+800,y-1450,3600,110),2,true)
			elif c%4==3:
				add_geo(a,Rect2(x+1800,y+75,95,terrain_y(x+1800)-y-75),2,true)
		4:
			var y: float=flight_y(x+1800)
			add_geo(a,Rect2(x+450,y+420,1900,95),2,true)
			add_geo(a,Rect2(x+3100,y-600,1600,80),2,true)
			add_geo(a,Rect2(x+2700,y+380,110,75),2,false,true)
			add_geo(a,Rect2(x+4200,y+160,90,75),1,false,true)
		5:
			var y: float=flight_y(x+2500)
			add_geo(a,Rect2(x+1250,y-710,620,170),2,true)
			add_geo(a,Rect2(x+3500,y+590,760,160),2,true)
			if c%3==0: add_geo(a,Rect2(x+2500,y-100,95,350),1)
		6:
			var y: float=flight_y(x+2300)
			add_geo(a,Rect2(x+450,y+560,1550,85),2,true)
			add_geo(a,Rect2(x+3200,y-950,1600,85),2,true)
			add_geo(a,Rect2(x+2700,y+260,80,340),1)
		7:
			var y: float=flight_y(x+2300)
			add_geo(a,Rect2(x+1200,y+950,1050,130),2)
			add_geo(a,Rect2(x+3700,y-1200,650,100),2)
			add_geo(a,Rect2(x+2600,y+500,180,130),2,false,true)
	for i in range(CUES.size()):
		var event: Array=CUES[i]
		if chunk_index(float(event[0]))==c: build_feature(a,i)
	for i in range(FIELD_SITES.size()):
		var spec: Array=FIELD_SITES[i]
		if chunk_index(float(spec[0]))==c and str(spec[1]) in FIELD_FIXED:
			build_field_site(a,i)
	for i in range(SECRET_X.size()):
		if chunk_index(float(SECRET_X[i]))==c:
			var p: Vector2=point(float(SECRET_X[i]),-500.0 if i!=0 else -360.0)
			add_geo(a,Rect2(p+Vector2(-130,-120),Vector2(55,250)),0,false,false,"secret_cover_%d"%i)
	chunk_walls[c]=a

func field_key(i: int) -> String:
	return "field_%d"%i

func field_origin(i: int) -> Vector2:
	var x: float=float(FIELD_SITES[i][0])
	# Railway auxiliary switchgear is in an overhead maintenance bay.
	# Its optional circuit must not obstruct the main aerial travel lane.
	if zone(x)==3 and str(FIELD_SITES[i][1])=="circuit":
		return point(x,-860.0)
	return point(x,-140.0)

func new_field(i: int,p: Vector2) -> Dictionary:
	return {"index":i,"kind":str(FIELD_SITES[i][1]),"origin":p,"result":"unvisited","roles":[],"dead":[],"clock":0.0,"observations":[false,false],"entry":0,"last":p,"run":0.0,"ram_hit":false}

func field_prop(a: Array,key: String,suffix: String,rect: Rect2,material: int=1,fixed: bool=false,movable: bool=false) -> Dictionary:
	return add_geo(a,rect,material,fixed,movable,key+"_"+suffix)

func build_field_site(a: Array,i: int) -> void:
	var key: String=field_key(i)
	if operations.has(key): return
	var p: Vector2=field_origin(i)
	var op: Dictionary=new_field(i,p)
	operations[key]=op
	match str(op.kind):
		"balance":
			# Two loads on one mechanism: the right-hand carriage must
			# outweigh the left. Remove a load or use the alternate service latch.
			var left: Vector2=p+Vector2(-250,-160)
			var right: Vector2=p+Vector2(250,-160)
			for j in range(3):
				var q: Vector2=left+Vector2(float(j-1)*90,0)
				var weight: Dictionary=field_prop(a,key,"weight%d"%j,Rect2(q-Vector2(40,40),Vector2(80,80)),2,false,true)
				weight["home"]=q
			for j in range(2):
				var q: Vector2=right+Vector2(float(j)*90-45,0)
				var weight: Dictionary=field_prop(a,key,"counter%d"%j,Rect2(q-Vector2(40,40),Vector2(80,80)),2,false,true)
				weight["home"]=q
			field_prop(a,key,"gate",Rect2(p+Vector2(470,-300),Vector2(80,570)),2,true)
			field_prop(a,key,"latch",Rect2(p+Vector2(-50,-330),Vector2(100,65)),1)
			op["height"]=0.0
			op["left"]=3
			op["right"]=2
		"flow":
			# The feed continuously fills A; transfer moves A into B, and the
			# outlet drains B. Blocking a feed and releasing transfer/outlet
			# produces a stable low-water state, not a proximity completion.
			for j in range(2):
				var q: Vector2=p+Vector2(-205.0 if j==0 else 205.0,230.0)
				field_prop(a,key,"tankfloor%d"%j,Rect2(q+Vector2(-155,100),Vector2(310,55)),2,true)
				field_prop(a,key,"tankwall%d"%j,Rect2(q+Vector2(-180,-280),Vector2(30,435)),2,true)
				field_prop(a,key,"tankend%d"%j,Rect2(q+Vector2(155,-280),Vector2(30,435)),2,true)
			for j in range(3):
				var q: Vector2=p+Vector2(float(j-1)*210,-330)
				var valve: Dictionary=field_prop(a,key,"valve%d"%j,Rect2(q-Vector2(40,40),Vector2(80,80)),1,false,true)
				valve["home"]=q
			field_prop(a,key,"gate",Rect2(p+Vector2(475,-260),Vector2(80,500)),2,true)
			op["levels"]=[0.85,0.45]
			op["open"]=[false,false,false]
		"circuit":
			# Three consumers, two must remain on; exact supply is the
			# sum of access and cooling. Wrong disconnection is recoverable
			# through a separate breakable emergency release.
			var costs: Array=[4,2+int(i%3),3]
			op["costs"]=costs
			op["supply"]=int(costs[1])+int(costs[2])
			op["on"]=[true,true,true]
			for j in range(3):
				var q: Vector2=p+Vector2(float(j-1)*220,-190)
				var fuse: Dictionary=field_prop(a,key,"link%d"%j,Rect2(q-Vector2(42,42),Vector2(84,84)),1,false,true)
				fuse["home"]=q
			field_prop(a,key,"gate",Rect2(p+Vector2(460,-280),Vector2(80,540)),2,true)
			field_prop(a,key,"emergency",Rect2(p+Vector2(-50,200),Vector2(100,65)),2)
		"trace":
			# Two distinct pieces of physical evidence, read in either order.
			for j in range(2):
				var q: Vector2=p+Vector2(-250.0 if j==0 else 250.0,70.0 if j==0 else -180.0)
				field_prop(a,key,"trace%d"%j,Rect2(q+Vector2(-75,75),Vector2(150,35)),0)
		"cache":
			# An actual destructible enclosure. The record is inaccessible
			# until its cover is broken or physically displaced.
			field_prop(a,key,"floor",Rect2(p+Vector2(-155,150),Vector2(310,60)),2)
			field_prop(a,key,"roof",Rect2(p+Vector2(-155,-210),Vector2(310,55)),2)
			field_prop(a,key,"back",Rect2(p+Vector2(100,-155),Vector2(55,305)),2)
			var cover: Dictionary=field_prop(a,key,"cover",Rect2(p+Vector2(-155,-155),Vector2(60,305)),1,false,true)
			cover["home"]=cover.rect.get_center()
		"junction":
			for j in range(2):
				var q: Vector2=p+Vector2(-240.0 if j==0 else 240.0,-170.0)
				var fuse: Dictionary=field_prop(a,key,"fuse%d"%j,Rect2(q-Vector2(45,45),Vector2(90,90)),1,false,true)
				fuse["home"]=q
			field_prop(a,key,"door",Rect2(p+Vector2(410,-250),Vector2(85,500)),2,true)
			field_prop(a,key,"bypass",Rect2(p+Vector2(-50,180),Vector2(100,75)),2)
			op["stable"]=false
		"press":
			field_prop(a,key,"head",Rect2(p+Vector2(-110,-520),Vector2(220,450)),2,true)
			field_prop(a,key,"bed",Rect2(p+Vector2(-310,330),Vector2(620,70)),2,true)
			field_prop(a,key,"motor",Rect2(p+Vector2(-305,-290),Vector2(100,110)),1)
			op["stopped"]=false
		"fall":
			field_prop(a,key,"support",Rect2(p+Vector2(-24,-520),Vector2(48,230)),1)
			field_prop(a,key,"load",Rect2(p+Vector2(-180,-290),Vector2(360,100)),2,true,false)
			field_prop(a,key,"cover",Rect2(p+Vector2(-180,380),Vector2(360,70)),1)
			op["released"]=false
			op["landing"]=p.y+345.0

func build_feature(a: Array, i: int) -> void:
	var p: Vector2=point(float(CUES[i][0])+650.0)
	match str(CUES[i][1]):
		"slide","factory_failure","transform":
			var w: Dictionary=add_geo(a,Rect2(p+Vector2(-260,-740),Vector2(520,120)),2,true,false,"fall_%d"%i)
			add_geo(a,Rect2(p+Vector2(-20,-1050),Vector2(40,310)),1,false,false,"support_%d"%i)
			mechanisms["collapse_%d"%i]={"type":"collapse","p":p,"load":w.uid,"support":"support_%d"%i,"armed":false,"released":false,"clock":0.0}
		"floodgate","hydraulic":
			var key: String="water1" if i==13 else "water2"
			for j in range(3):
				var q: Vector2=p+Vector2(float(j-1)*470.0,300.0)
				add_geo(a,Rect2(q+Vector2(-170,100),Vector2(340,60)),2,true)
				add_geo(a,Rect2(q+Vector2(-210,-450),Vector2(40,610)),2,true)
				add_geo(a,Rect2(q+Vector2(170,-450),Vector2(40,610)),2,true)
			for j in range(3):
				var q: Vector2=p+Vector2(float(j-1)*470.0,-560.0)
				var valve: Dictionary=add_geo(a,Rect2(q-Vector2(45,45),Vector2(90,90)),1,false,true,key+"_valve_%d"%j)
				valve["home"]=q
			add_geo(a,Rect2(p+Vector2(1100,-580),Vector2(110,1160)),2,true,false,key+"_door")
			mechanisms[key]={"type":"water","p":p,"levels":[0.85,0.23,0.47] if i==13 else [0.84,0.22,0.61],"open":[false,false,false],"done":false,"warning":false}
		"power":
			for j in range(3):
				var q: Vector2=p+Vector2(float(j-1)*480.0,-320.0)
				var connector: Dictionary=add_geo(a,Rect2(q-Vector2(55,55),Vector2(110,110)),1,false,true,"power_%d"%j)
				connector["home"]=q
			add_geo(a,Rect2(p+Vector2(1080,-500),Vector2(100,1000)),2,true,false,"power_door")
			mechanisms["power"]={"type":"power","p":p,"on":[true,true,true],"done":false}
		"press":
			for j in range(3):
				var q: Vector2=p+Vector2(float(j)*550.0,-1000.0)
				add_geo(a,Rect2(q,Vector2(180,800)),2,true,false,"press_%d"%j)
			mechanisms["press"]={"type":"press","p":p}
		"triangulate":
			mechanisms["signal"]={"type":"signal","p":p,"target":p+Vector2(300,-560),"done":false,"observed":[false,false,false]}
		"chronology":
			mechanisms["records"]={"type":"records","p":p,"read":[],"order":[],"done":false,"contact":-1}
		"assembly":
			mechanisms["assembly"]={"type":"assembly","p":p,"active":true}
			add_geo(a,Rect2(p+Vector2(400,320),Vector2(700,70)),2,true)
			add_geo(a,Rect2(p+Vector2(150,-600),Vector2(100,100)),1,false,false,"assembly_feed")
		"archive":
			for j in range(3):
				add_geo(a,Rect2(p+Vector2(float(j)*280,-800),Vector2(200,90)),1)
		"descent":
			add_geo(a,Rect2(p+Vector2(-350,-450),Vector2(95,900)),2,true)
			add_geo(a,Rect2(p+Vector2(400,400),Vector2(620,95)),2,true)

func stream(center: int, force: bool=false) -> void:
	if stream_guard: return
	stream_guard=true
	var desired: Dictionary={}
	for c in range(maxi(0,center-1),mini(CHUNK_COUNT-1,center+2)+1):
		desired[c]=true
	if loaded==desired and not force:
		stream_guard=false
		return
	var held_ref: Dictionary={}
	if held_wall>=0 and held_wall<walls.size(): held_ref=walls[held_wall]
	# Move active carried/ballistic objects to the chunk they now occupy.
	for c in loaded.keys():
		var items: Array=chunk_walls[c]
		for j in range(items.size()-1,-1,-1):
			var w: Dictionary=items[j]
			if not w.alive or not w.movable: continue
			var dest: int=chunk_index(w.rect.get_center().x)
			if dest!=int(c):
				make_chunk(dest)
				chunk_walls[dest].append(w)
				items.remove_at(j)
		var actors: Array=chunk_actors.get(c,[])
		for j in range(actors.size()-1,-1,-1):
			var e=actors[j]
			if not e.alive: continue
			var dest: int=chunk_index(e.pos.x)
			if dest!=int(c):
				if not chunk_actors.has(dest): chunk_actors[dest]=[]
				chunk_actors[dest].append(e)
				actors.remove_at(j)
	for c in desired:
		make_chunk(int(c))
		if not chunk_actors.has(c): chunk_actors[c]=[]
	walls.clear()
	enemies.clear()
	for c in desired:
		walls.append_array(chunk_walls[c])
		enemies.append_array(chunk_actors[c])
	if train_started and zone(pos.x)==3:
		for w in train_parts:
			if not w.get("detached",false): walls.append(w)
	if held!=null and held.alive and not enemies.has(held): enemies.append(held)
	held_wall=-1
	if not held_ref.is_empty():
		for i in range(walls.size()):
			if is_same(walls[i],held_ref): held_wall=i; break
		if held_wall<0 and held_ref.alive:
			walls.append(held_ref)
			held_wall=walls.size()-1
	sf.smash_wall_contacts.clear()
	loaded=desired
	stream_guard=false

func presentation_apply() -> void:
	super.presentation_apply()
	if not presentation_camera_chosen:
		presentation_camera=1
		presentation_zoom=1.0

func campaign_zoom() -> float:
	return flight_camera.zoom(screen_size(),rig_height,presentation_zoom)

func presentation_visible_size() -> Vector2:
	return screen_size()/campaign_zoom()

func local_floor() -> float:
	var ground: float=world_floor
	for w in walls:
		if not w.alive or w.flying: continue
		var r: Rect2=w.rect
		if r.size.x<36.0: continue
		if pos.x>=r.position.x and pos.x<=r.end.x and r.position.y>=pos.y+PLAYER_R-2.0:
			ground=minf(ground,r.position.y)
	return ground

func presentation_origin() -> Vector2:
	return flight_camera.fit(cam,pos,presentation_visible_size(),world_size)

func presentation_attack_visible(at: Vector2) -> bool:
	return Rect2(presentation_origin(),presentation_visible_size()).grow(-8.0).has_point(at)

func sd_draw_scale() -> float:
	if sd_state==2: return sd_zoom
	return lerpf(campaign_zoom(),sd_zoom,sd_mix)

func articulated_power_origins() -> bool:
	return true

func update_camera(dt: float) -> void:
	cam=flight_camera.tick(dt,pos,vel,hover_input,visual_flight_side(),presentation_visible_size(),world_size,local_floor(),rig_height,hover_speed,boost or sd_state in [1,3])
	shake=move_toward(shake,0.0,dt*72.0)
	camera_kick*=exp(-dt*20.0)
	shake_offset=(camera_kick+Vector2(sin(time*89.0),cos(time*113.0))*shake*0.35).limit_length(14.0)*camera_fx_scale

func player_visual_ground_offset(bounds: Rect2) -> Vector2:
	# Blend alignment near collision floor rather than snapping when firing.
	var clearance: float=local_floor()-pos.y
	var blend: float=1.0-smoothstep(PLAYER_R+2.0,PLAYER_R+16.0,clearance)
	return Vector2(0,(PLAYER_R-bounds.end.y)*blend)

func reset() -> void:
	product_ready=false
	flight_camera.reset()
	parallax_art.warm(0)
	parallax_art.warm(1)
	completed_missions.clear()
	mission_checkpoint_pending=false
	home_scan=0.0
	home_trace=false
	factory_access=false
	sector_warning=-1
	super.reset()
	world_size=Vector2(LENGTH,HEIGHT)
	world_floor=FLOOR_Y
	stage=1
	act=0
	max_act=0
	chunk_walls.clear()
	chunk_actors.clear()
	loaded.clear()
	marks.clear()
	mechanisms.clear()
	seen_events.clear()
	known_secrets.clear()
	operations.clear()
	components.clear()
	boss_state.clear()
	train_parts.clear()
	watch_phase=0
	watch_route.assign([point(2000.0,-650.0),point(4300.0,-300.0),point(9000.0,-400.0),point(15375.0,-400.0),point(20375.0,-750.0),point(23275.0,-200.0)])
	train_x=109525.0
	train_started=false
	alert_level=0
	factory_clock=0.0
	factory_produced=0
	flood_height=0.0
	flood_active=false
	flood_origin=242450.0
	flood_depth=0.0
	boss_won=false
	record_read=false
	progress_saved=false
	story_left=0.0
	actor_counter=0
	pos=Vector2(950.0,home_ground()-62.0)
	stream(0)
	rig_height=maxf(1.0,charlie_visual.standing_bounds().size.y)
	update_camera(0.0)
	product_ready=true
	add_actor(Vector2(1042.0,home_ground()-64.0),3,"watcher",65,18,18000.0)
	say("CHARLIE HAD SCHOOL | A INOCENCIA",5.0)
	save_checkpoint()

func _ready() -> void:
	super._ready()
	if audio_output_enabled:
		chapter_music=AudioStreamPlayer.new()
		add_child(chapter_music)
		chapter_music.volume_db=-28.0

func score(z: int) -> AudioStreamWAV:
	var rate: int=16000
	var count: int=rate*8
	var data:=PackedByteArray()
	data.resize(count*2)
	var root: float=[130.81,110.0,98.0,73.42,55.0,49.0,65.41,41.2][z]
	for i in range(count):
		var t: float=float(i)/rate
		var pulse: float=exp(-fmod(t,0.5 if z in [3,4,7] else 1.0)*7.0)
		var v: float=sin(TAU*root*t)*0.25+sin(TAU*root*1.5*t)*0.13+sin(TAU*root*2.0*t)*0.05
		v+=sin(TAU*44.0*t)*pulse*(0.23 if z in [3,4,7] else 0.07)
		data.encode_s16(i*2,roundi(v*minf(1.0,minf(t,8.0-t)*3.0)*14000.0))
	var s:=AudioStreamWAV.new()
	s.format=AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate=rate
	s.data=data
	s.loop_mode=AudioStreamWAV.LOOP_FORWARD
	s.loop_end=count
	return s

func add_actor(p: Vector2, kind: int, role: String, hp: float=0.0, r: float=0.0, span: float=2600.0):
	var e=Alvo.new(p,kind)
	e.role=role
	e.encounter=actor_counter
	actor_counter+=1
	if hp>0.0: e.hp=hp; e.max_hp=hp
	if r>0.0: e.radius=r
	e.mass=maxf(e.mass,e.radius/20.0)
	e.region=Rect2(Vector2(maxf(0.0,p.x-span),0.0),Vector2(minf(LENGTH,p.x+span)-maxf(0.0,p.x-span),FLOOR_Y))
	if not spawn_clear(p,e.radius):
		var found: bool=false
		for ring_index in range(1,7):
			for k in range(12):
				var q: Vector2=p+Vector2.from_angle(float(k)*TAU/12.0)*float(ring_index)*65.0
				if q.x<0.0 or q.x>LENGTH or q.y<e.radius or q.y>FLOOR_Y-e.radius: continue
				if spawn_clear(q,e.radius):
					e.pos=q
					found=true
					break
			if found: break
	var c: int=chunk_index(e.pos.x)
	if not chunk_actors.has(c): chunk_actors[c]=[]
	chunk_actors[c].append(e)
	if loaded.has(c): enemies.append(e)
	return e

func get_actor(role: String):
	for e in enemies:
		if e.alive and e.role==role: return e
	return null

func family(e, name: String) -> bool:
	return e.role.begins_with(name)

func group_at(p: Vector2, label: String, count: int, spread: float=140.0) -> void:
	var view: Rect2=Rect2(presentation_origin(),presentation_visible_size())
	for j in range(count):
		var q: Vector2=p+Vector2(float(j%3-1)*spread,float(floori(float(j)/3.0))*spread-100.0)
		if view.grow(180.0).has_point(p) and not label.begins_with("train_") and not label.begins_with("cargo_"):
			q=encounter_point(q,30.0)
		add_actor(q,3 if j%2==0 else 0,label+"_%d"%j)

func event_at(i: int) -> Vector2:
	return point(float(CUES[i][0])+650.0)

func encounter_point(preferred: Vector2, radius: float=35.0) -> Vector2:
	# Use the actual flight lane and the real screen bounds. In open air,
	# meeting a machine is possible at any altitude, not just near the floor.
	var view: Rect2=Rect2(presentation_origin(),presentation_visible_size())
	var low: Vector2=view.position+Vector2.ONE*(radius+30.0)
	var high: Vector2=view.end-Vector2.ONE*(radius+30.0)
	if high.x<low.x or high.y<low.y: return pos+Vector2(220,0)
	var forward: float=-1.0 if vel.x< -80.0 else 1.0
	var start: Vector2=(pos+Vector2(forward*340.0,0)).clamp(low,high)
	if view.grow(-radius-22.0).has_point(preferred) and preferred.distance_to(pos)>150.0 and encounter_clear(preferred,radius): return preferred
	for dx in [0.0,-110.0,110.0,-220.0,220.0]:
		for dy in [0.0,-105.0,105.0,-210.0,210.0]:
			var q: Vector2=(start+Vector2(dx,dy)).clamp(low,high)
			if q.distance_to(pos)>145.0 and encounter_clear(q,radius): return q
	return start

func encounter_clear(p: Vector2,radius: float) -> bool:
	if not spawn_clear(p,radius): return false
	for e in enemies:
		if e.alive and p.distance_to(e.pos)<radius+e.radius+18.0: return false
	return true

func beat_ready(i: int, before: Vector2) -> bool:
	var x: float=float(CUES[i][0])
	if i in PHYSICAL_BEATS:
		var p: Vector2=event_at(i)
		if i in [15,16,17,18] and train_started:
			if i!=15 and train_x<x-900.0: return false
			p=Vector2(train_x,train_y(train_x)-220.0)
		if i==39 and not boss_won: return false
		var view: Rect2=Rect2(presentation_origin(),presentation_visible_size()).grow(220.0)
		return view.has_point(p) and pos.distance_to(p)<950.0
	return absf(pos.x-x)<260.0 or (before.x<x and pos.x>=x)

func activate(i: int) -> void:
	if seen_events.has(i): return
	seen_events[i]=true
	var kind: String=str(CUES[i][1])
	var p: Vector2=event_at(i)
	if i not in PHYSICAL_BEATS and kind not in ["home","watch","exit_home","flight","trail","truth"]:
		p=encounter_point(p,65.0 if kind in ["spider","rail_boss","jailer"] else 35.0)
	say(str(CUES[i][2]))
	match kind:
		"home":
			say("Charlie ouve a televisao no outro comodo.",4.0)
		"exit_home","flight","trail":
			operations["trail"]={"p":p,"left":12.0}
		"street":
			add_actor(encounter_point(p+Vector2(80,-80)),3,"relay_street",70,22)
		"canopy":
			add_actor(encounter_point(p+Vector2(80,100)),3,"old_forest",80,20)
		"descent":
			say("O elevador atravessa uma camada de rocha. Ha uma abertura lateral.",5.0)
		"archive":
			operations["archive"]={"p":p,"shown":false}
		"truth":
			pass
		"watch":
			watch_phase=maxi(watch_phase,1)
			sound(zap_sound,-16.0,1.3)
			say("Charlie: O que era aquilo?",3.0)
		"network":
			for j in range(3): add_actor(p+Vector2(float(j)*200,-float(j%2)*250),0,"relay_%d"%j,85)
			operations["network"]={"p":p,"sent":false,"time":0.0}
		"recover":
			add_actor(p+Vector2(120,0),3,"recoverer",200,38)
			group_at(p+Vector2(-300,-180),"guard_net",3)
		"triangulate":
			pass
		"pickup":
			add_actor(p+Vector2(200,-150),3,"transport_bairro",320,80,6500)
			group_at(p+Vector2(0,-100),"escort_bairro",4)
		"forest_attack":
			add_actor(p+Vector2(0,280),1,"crawler_a",150,30)
			add_actor(p+Vector2(430,200),2,"forest_heavy",330,50)
			group_at(p+Vector2(-250,-250),"ambush",4)
		"slide","factory_failure","transform":
			var m: Dictionary=mechanisms.get("collapse_%d"%i,{})
			if not m.is_empty(): m.armed=true
			group_at(p+Vector2(320,200),"collapse_guard_%d"%i,3)
		"floodgate","hydraulic","power":
			pass
		"spider":
			spawn_machine("spider",p,140.0,760.0,["leg_a","leg_b","sensor"])
		"train_start":
			start_train()
		"train_fight","cargo":
			# These units ride the actual moving composition.
			if train_started:
				var q: Vector2=Vector2(train_x,train_y(train_x)-220.0)
				group_at(q,"train_guard_%d"%i,5)
				if kind=="cargo": group_at(q+Vector2(400,-100),"cargo_awake",4)
		"bridge":
			if train_started:
				train_speed=2150.0
				operations["bridge"]={"p":p,"time":1.0,"done":false}
		"rail_boss":
			spawn_machine("rail",p,108.0,640.0,["drive","clamp"])
		"assembly":
			group_at(p+Vector2(300,-250),"factory_def",3)
			add_actor(p+Vector2(-300,200),3,"worker_assembly",140)
		"repair":
			add_actor(p+Vector2(120,-140),3,"maintenance_a",120)
			add_actor(p+Vector2(-150,90),3,"haul_a",150,34)
			add_actor(p+Vector2(450,80),2,"factory_guard",310,48)
			group_at(p+Vector2(-300,-300),"factory_attack",3)
		"press":
			add_actor(p+Vector2(400,220),2,"press_guard",320,45)
			group_at(p+Vector2(-200,150),"press_attack",3)
		"old_robots":
			for j in range(4): add_actor(p+Vector2(float(j)*230,-float(j%2)*200),3,"old_%d"%j,100)
		"inundation":
			flood_active=true
			flood_origin=p.x
			flood_depth=120.0
			flood_height=terrain_y(p.x)-flood_depth
		"capture","contain":
			add_actor(p+Vector2(200,0),3,"captor_%d"%i,240,42)
			add_actor(p+Vector2(500,-180),3,"shield_%d"%i,220,48)
			group_at(p+Vector2(-100,150),"contain_%d"%i,4+mini(2,alert_level))
		"chronology":
			pass
		"identify":
			say("Sistema: Identificacao confirmada. Charlie.",4.0)
			operations["name"]={"time":2.5}
		"jailer":
			spawn_machine("jailer",p,155.0,860.0,["field","arm","relay"])
		"wake":
			shake=maxf(shake,11.0)
			say("Protocolo final. O COLOSSO.",5.0)
		"boss":
			start_boss()
		"dismantle":
			pass

func start_train() -> void:
	if train_started: return
	train_started=true
	train_x=maxf(109525.0,pos.x+500.0)
	for j in range(5):
		var q: Vector2=Vector2(train_x-float(j)*620.0,train_y(train_x))
		var w: Dictionary=wall(Rect2(q+Vector2(-280,-75),Vector2(560,75)),2,false,false,"train_floor_%d"%j)
		train_parts.append(w)
		var roof: Dictionary=wall(Rect2(q+Vector2(-280,-410),Vector2(560,65)),1,false,false,"train_roof_%d"%j)
		train_parts.append(roof)
		var end: Dictionary=wall(Rect2(q+Vector2(-280,-345),Vector2(65,270)),1,false,false,"train_end_%d"%j)
		train_parts.append(end)
		var cargo: Dictionary=wall(Rect2(q+Vector2(40,-155),Vector2(100,80)),1,false,true,"train_cargo_%d"%j)
		train_parts.append(cargo)
	stream(chunk_index(pos.x),true)

func train_y(x: float) -> float:
	return flight_y(x)+220.0

func update_train(dt: float) -> void:
	if not train_started: return
	var old: float=train_x
	train_x=minf(157175.0,train_x+train_speed*dt)
	var dx: float=train_x-old
	for j in range(train_parts.size()):
		var w: Dictionary=train_parts[j]
		if not w.alive or w.get("detached",false): continue
		if w.flying and w.movable:
			w["detached"]=true
			var dest: int=chunk_index(w.rect.get_center().x)
			make_chunk(dest)
			chunk_walls[dest].append(w)
			continue
		if w.flying: continue
		var q: Rect2=w.rect
		var old_rect: Rect2=q
		var wagon: int=floori(float(j)/4.0)
		var target_x: float=train_x-float(wagon)*620.0
		var target_y: float=train_y(target_x)
		var target: Vector2
		match j%4:
			0: target=Vector2(target_x-280.0,target_y-75.0)
			1: target=Vector2(target_x-280.0,target_y-410.0)
			2: target=Vector2(target_x-280.0,target_y-345.0)
			_: target=Vector2(target_x+40.0,target_y-155.0)
		if pos.x>=old_rect.position.x-15 and pos.x<=old_rect.end.x+15 and absf(pos.y+PLAYER_R-old_rect.position.y)<24.0:
			pos+=target-q.position
		q.position=target
		w.rect=q
	for e in enemies:
		if e.alive and (family(e,"train_guard") or family(e,"cargo_awake")):
			e.region.position.x+=dx
			e.pos.x+=dx

func spawn_machine(id: String,p: Vector2,r: float,hp: float,parts: Array) -> void:
	if boss_state.has(id): return
	var e=add_actor(p,3,"machine_"+id,hp,r,18000.0 if id=="colossus" else 5000.0)
	e.mass=30.0
	var state: Dictionary={"role":e.role,"parts":[],"phase":0.0,"wind":0.0,"attack":"","aim":Vector2.RIGHT,"cooldown":0.9,"run":0.0,"dead":false,"last":e.pos,"hp":hp}
	for j in range(parts.size()):
		var name: String=id+"_"+str(parts[j])
		var angle: float=float(j)*TAU/float(parts.size())+0.4
		var offset: Vector2=Vector2.from_angle(angle)*(r+55.0)
		var a=add_actor(p+offset,3,"part_"+name,235.0 if id=="colossus" else 150.0,48.0 if id=="colossus" else 36.0,5000.0)
		a.mass=10.0
		components[a.role]={"owner":id,"offset":offset,"destroyed":false}
		state.parts.append(a.role)
	boss_state[id]=state

func start_boss() -> void:
	var p: Vector2=encounter_point(pos+Vector2(450,0),220.0)
	var parts: Array=["arm_left","arm_right","drive","shield","core"]
	if mechanisms.has("power") and mechanisms["power"].get("stable",false): parts.erase("shield")
	if mechanisms.has("records") and mechanisms["records"].done: say("Os registros revelam a estrutura do Colosso.",4.0)
	spawn_machine("colossus",p,220.0,1550.0,parts)
	stage=5
	save_checkpoint()

func combat_accepts(_e,_source: String) -> bool:
	return true

func dash_reflects(_e) -> bool:
	return false

func can_grab_target(e) -> bool:
	return not family(e,"machine_") and not family(e,"part_") and not family(e,"transport_")

func static_environment_actor(e) -> bool:
	return family(e,"part_") or family(e,"machine_") or absf(e.pos.x-pos.x)>4200.0

func enemy_profile(e) -> Dictionary:
	var p: Dictionary=super.enemy_profile(e).duplicate()
	var op: Dictionary=field_active_role(e)
	if not op.is_empty():
		if e.role.ends_with("_cargo") or op.result=="resolved":
			p.range=0.0
		elif op.kind=="horde":
			# Large groups, not large projectile counts. Light bodies rush
			# into close-range combos; only heavies use ranged fire.
			p.range=690.0 if e.role.contains("_heavy_") else 135.0
			p.windup=0.9 if e.role.contains("_heavy_") else 0.52
			p.recovery=3.1 if e.role.contains("_heavy_") else 1.75
			p.damage=5.0
		elif op.kind=="duel":
			p.range=760.0
			p.windup=0.7
			p.recovery=2.4
		elif op.kind=="crossfire":
			p.range=850.0
			p.windup=1.05
			p.recovery=3.0
		elif op.kind=="swarm":
			p.windup=0.85
			p.recovery=3.0
			p.damage=3.0
		return p
	if family(e,"route_survey") or family(e,"route_relay") or family(e,"route_cargo") or family(e,"route_tech") or family(e,"route_disabled"):
		p.range=0.0
		return p
	if family(e,"route_intercept") or family(e,"route_capture"):
		p.range=650.0
		p.windup=0.65
		p.recovery=2.2
		return p
	if family(e,"watcher") or family(e,"relay_") or family(e,"old_") or family(e,"maintenance") or family(e,"haul") or family(e,"worker") or family(e,"transport") or family(e,"recoverer"):
		p.range=0.0
	elif family(e,"captor"):
		p.range=420.0
		p.windup=0.85
		p.recovery=2.4
	elif family(e,"shield"):
		p.range=520.0
		p.recovery=2.8
	elif family(e,"ambush"):
		p.windup=0.65
		p.recovery=2.0
	return p

func nearest_role(e,role: String):
	var target=null
	var d: float=INF
	for a in enemies:
		if a==e or not a.alive or not family(a,role): continue
		var q: float=a.pos.distance_to(e.pos)
		if q<d: d=q; target=a
	return target

func enemy_motion_goal(e) -> Vector2:
	var field: Dictionary=field_active_role(e)
	if not field.is_empty():
		var p: Vector2=field.origin
		if field.result=="resolved":
			return Vector2(650.0,-210.0)
		match str(field.kind):
			"horde":
				var radial: Vector2=(pos-e.pos).normalized()
				var distance: float=260.0 if e.role.contains("_heavy_") else 58.0
				var offset: Vector2=Vector2.from_angle(e.phase+time*0.55)*distance
				var speed: float=240.0 if e.role.contains("_heavy_") else (830.0 if e.role.contains("_striker_") else 490.0)
				if e.attack_windup>0.0: return Vector2.ZERO
				if e.role.contains("_striker_"): offset+=vel.limit_length(650.0)*0.25
				return (pos+offset-radial*35.0-e.pos).limit_length(speed)
			"duel":
				if float(field.run)>0.0 or e.attack_windup>0.0: return Vector2.ZERO
				var radial: Vector2=(pos-e.pos).normalized()
				return (pos-radial*310.0+radial.orthogonal()*sin(time*1.8)*200.0-e.pos).limit_length(1300.0)
			"crossfire":
				if e.attack_windup>0.0: return Vector2.ZERO
				var side: float=-1.0 if e.role.ends_with("_a") else 1.0
				return (pos+Vector2(side*330.0,sin(time*0.6+e.phase)*190.0)-e.pos).limit_length(360.0)
			"cargo":
				if e.role.ends_with("_cargo"):
					return (Vector2(field.destination)-e.pos).limit_length(990.0)
				var carrier=get_actor(str(field.get("primary","")))
				if carrier!=null: return (carrier.pos+Vector2.from_angle(time+e.phase)*145.0-e.pos).limit_length(720.0)
			"swarm":
				var leader=get_actor(str(field.get("primary","")))
				if leader!=null and e!=leader:
					return (leader.pos+Vector2.from_angle(e.phase+time*0.9)*165.0-e.pos).limit_length(600.0)
				return (pos-e.pos).limit_length(460.0)
			"fall":
				return (pos-e.pos).limit_length(390.0)
	if family(e,"route_"):
		var route_key: String=route_key_for(e.role)
		if operations.has(route_key):
			var op: Dictionary=operations[route_key]
			var q: Vector2=op.origin
			var target=get_actor(str(op.get("primary","")))
			if family(e,"route_survey") or family(e,"route_relay"):
				return (q+Vector2(180.0+sin(time*1.5)*120.0,cos(time*1.2)*130.0)-e.pos).limit_length(520.0)
			if family(e,"route_cargo"):
				return (Vector2(q.x+3200.0,q.y+sin(time*1.2)*110.0)-e.pos).limit_length(1050.0)
			if family(e,"route_disabled"): return Vector2.ZERO
			if family(e,"route_tech"):
				if target!=null:
					if target.pos.distance_to(e.pos)<105.0: target.hp=minf(target.max_hp,target.hp+0.5)
					return (target.pos-e.pos).limit_length(560.0)
				return Vector2.ZERO
			if family(e,"route_guard"):
				if target!=null: return (target.pos+(pos-target.pos).normalized()*125.0-e.pos).limit_length(680.0)
			if family(e,"route_intercept"):
				return (pos+vel.limit_length(900.0)*0.32+Vector2.from_angle(time*2.0+e.phase)*120.0-e.pos).limit_length(1350.0)
			if family(e,"route_capture"):
				return (pos+Vector2(0,sin(e.phase+time)*150.0)-e.pos).limit_length(720.0)
	if family(e,"watcher"):
		if watch_phase==0 and pos.distance_to(e.pos)>390.0: return Vector2.ZERO
		if watch_phase==0:
			watch_phase=1
			sound(zap_sound,-16.0,1.3)
			say("Charlie: O que e aquilo?",3.0)
		var target: Vector2=watch_route[mini(watch_phase-1,watch_route.size()-1)]
		if e.pos.distance_to(target)<200.0 and watch_phase<watch_route.size(): watch_phase+=1
		return (target-e.pos).limit_length(1450.0)
	if family(e,"transport"):
		return (Vector2(e.region.end.x-100.0,flight_y(e.pos.x)-250.0)-e.pos).limit_length(1450.0)
	if family(e,"relay_"):
		var target: Vector2=Vector2(e.region.end.x-180.0,flight_y(e.pos.x)-280.0)
		return (target-e.pos).limit_length(410.0)
	if family(e,"old_"):
		return (Vector2(e.region.get_center().x+sin(time*0.5+e.phase)*420.0,flight_y(e.pos.x)+200.0)-e.pos).limit_length(105.0)
	if family(e,"maintenance") or family(e,"worker"):
		var damaged=null
		var best: float=1100.0
		for a in enemies:
			if a==e or not a.alive or a.hp>=a.max_hp or family(a,"part_"): continue
			var d: float=a.pos.distance_to(e.pos)
			if d<best: best=d; damaged=a
		if damaged!=null:
			if best<105.0: damaged.hp=minf(damaged.max_hp,damaged.hp+12.0/60.0)
			return (damaged.pos-e.pos).limit_length(350.0)
		return Vector2.ZERO
	if family(e,"recoverer") or family(e,"haul"):
		var a=nearest_role(e,"relay_")
		if a!=null:
			if e.pos.distance_to(a.pos)<90.0:
				a.vel=Vector2(600,-120)
				return Vector2(640,-120)
			return (a.pos-e.pos).limit_length(500.0)
		return Vector2(340,-80)
	if family(e,"escort"):
		var a=nearest_role(e,"transport")
		if a!=null: return (a.pos+Vector2.from_angle(time+e.phase)*180.0-e.pos).limit_length(800.0)
	if family(e,"shield"):
		var a=nearest_role(e,"captor")
		if a!=null: return (a.pos+(pos-a.pos).normalized()*100.0-e.pos).limit_length(420.0)
	if family(e,"captor"):
		return (pos+vel.limit_length(500.0)*0.35-e.pos).limit_length(550.0)
	if family(e,"train_guard") or family(e,"cargo_awake"):
		return (Vector2(train_x-450.0,train_y(train_x)-220.0)+Vector2.from_angle(time+e.phase)*300.0-e.pos).limit_length(680.0)
	return super.enemy_motion_goal(e)

func enemy_fire_profile(e, profile: Dictionary) -> void:
	var op: Dictionary=field_active_role(e)
	if not op.is_empty() and op.kind=="horde" and not e.role.contains("_heavy_"):
		if e.pos.distance_to(pos)<135.0 and not dash_travel_protected:
			damage_player(7.0 if e.role.contains("_striker_") else 4.0,"hazard",e.pos,pos)
		e.attack=1.8
		e.attack_wait=0.0
		e.attack_windup=0.0
		return
	if not op.is_empty() and op.kind in ["duel","crossfire"]:
		if op.kind=="duel":
			op["aim"]=e.attack_aim
			op.run=0.43
			op.ram_hit=false
			for key in op.keys():
				if str(key).begins_with("hit_"): op.erase(key)
		else:
			var target: Vector2=e.pos+e.attack_aim*330.0
			impact_area(target,245.0,125.0,e)
		e.attack=float(profile.recovery)
		e.attack_wait=0.0
		e.attack_windup=0.0
		return
	if family(e,"captor") or family(e,"route_capture"):
		if e.pos.distance_to(pos)<420.0 and not dash_travel_protected:
			damage_player(10.0,"hazard",e.pos,pos)
		ring(e.pos,420.0,BLUE)
		e.attack=2.4
		e.attack_wait=0.0
		e.attack_windup=0.0
		return
	super.enemy_fire_profile(e,profile)

func update_enemies(dt: float) -> void:
	for e in enemies:
		if e.alive and static_environment_actor(e) and e.attack_windup>0.0: enemy_cancel_attack(e)
	super.update_enemies(dt)

func hurt(e,amount: float,impulse: Vector2=Vector2.ZERO,from_laser: bool=false,source: String="generic") -> void:
	var was: bool=e.alive
	super.hurt(e,amount,impulse,from_laser,source)
	if was and not e.alive:
		var field: Dictionary=field_active_role(e)
		if not field.is_empty() and not field.dead.has(e.role):
			field.dead.append(e.role)
			field.last=e.pos
			if field.kind=="cargo" and e.role==field.get("primary",""):
				ring(e.pos,130.0,GOLD)
				say("Carga abatida. Recupere o registro entre os destrocos.",3.0)
	if was and not e.alive and family(e,"route_"):
		var key: String=route_key_for(e.role)
		if operations.has(key):
			var op: Dictionary=operations[key]
			if e.role==op.get("primary",""):
				op.result="interrupted"
				if op.kind=="relay": alert_level=maxi(0,alert_level-1)
				if op.kind=="convoy" or op.kind=="assembly":
					impact_area(e.pos,140.0,70.0,e)
					if op.kind=="assembly": factory_produced=maxi(0,factory_produced-1)
				if op.kind=="recovery": say("A unidade avariada nao sera recuperada.",2.0)
	if was and not e.alive and family(e,"machine_"):
		var id: String=e.role.trim_prefix("machine_")
		if boss_state.has(id):
			boss_state[id]["destroyed"]=true
			boss_state[id]["last"]=e.pos
	if was and not e.alive and components.has(e.role):
		components[e.role].destroyed=true
		var b: Dictionary=boss_state[components[e.role].owner]
		var core=get_actor(str(b.role))
		if core!=null: core.hp=maxf(1.0,core.hp-95.0)
		say("Componente destruido: "+str(e.role).replace("part_",""),2.0)
	if was and not e.alive and family(e,"watcher"):
		home_trace=true
		complete_mission(0)
		say("O aparelho aponta para o bairro. Charlie continua a investigar.",5.0)
	if was and not e.alive and family(e,"relay_"):
		alert_level=maxi(0,alert_level-1)

func impact_area(p: Vector2,r: float,damage: float,owner=null) -> void:
	ring(p,r,GOLD)
	juice_event(p,Vector2.DOWN,"monument",0.9,150.0,2,false)
	for w in walls:
		if w.alive and not w.fixed and w.rect.grow(r).has_point(p):
			w.hp-=damage
			if w.hp<=0.0: break_wall(w,(w.rect.get_center()-p).normalized(),1100.0,false)
	for e in enemies:
		if e==owner or not e.alive or family(e,"part_") or e.pos.distance_to(p)>r+e.radius: continue
		hurt(e,damage,(e.pos-p).normalized()*400.0,false,"environment")
	if pos.distance_to(p)<r and not dash_travel_protected: damage_player(18.0,"hazard",p,pos)

func update_machines(dt: float) -> void:
	for id in boss_state:
		var b: Dictionary=boss_state[id]
		if b.dead: continue
		var e=get_actor(str(b.role))
		if e==null:
			# Only a real death event may conclude a machine encounter.
			if not b.get("destroyed",false): continue
			b.dead=true
			for part in b.parts:
				var a=get_actor(str(part))
				if a!=null: a.alive=false
			impact_area(Vector2(b.last),290.0,120.0,null)
			say("Unidade neutralizada: "+str(id),3.0)
			if id=="colossus": boss_won=true; stage=6; save_checkpoint()
			continue
		b.last=e.pos
		var live: int=0
		for part in b.parts:
			var a=get_actor(str(part))
			if a==null: continue
			live+=1
			a.pos=e.pos+Vector2(components[part].offset)
			a.impact_lock=maxf(0.0,a.impact_lock-dt)
			a.hit_pause=0.0
			a.flash=maxf(0.0,a.flash-dt)
			a.stun=maxf(0.0,a.stun-dt)
			electric_tick_recovery(a,dt)
		e.impact_lock=maxf(0.0,e.impact_lock-dt)
		e.flash=maxf(0.0,e.flash-dt)
		e.hit_pause=0.0
		e.stun=maxf(0.0,e.stun-dt)
		electric_tick_recovery(e,dt)
		var near: bool=e.pos.distance_to(pos)<3600.0
		if not near: continue
		var speed: float=(480.0 if id=="colossus" else 550.0)*maxf(0.36,float(live)/float(b.parts.size()))
		if id=="rail": speed=1200.0 if part_alive(id,"drive") else 490.0
		if id=="spider": speed=820.0 if part_alive(id,"leg_a") and part_alive(id,"leg_b") else 290.0
		if id=="colossus" and not part_alive(id,"drive"): speed*=0.44
		if e.stun>0.0: speed*=0.35
		var desired: Vector2=(pos+Vector2.from_angle(time*0.8)*260.0-e.pos).limit_length(speed)
		if id=="spider":
			var floor: float=terrain_y(e.pos.x)-e.radius-30.0
			var target_y: float=floor if not part_alive(id,"leg_a") or sin(time*0.7)>0.0 else minf(floor,flight_y(e.pos.x)-430.0)
			desired=Vector2(clampf(pos.x-e.pos.x,-speed,speed),clampf(target_y-e.pos.y,-speed,speed))
		elif id=="rail" and train_started and part_alive(id,"clamp") and absf(train_x-e.pos.x)<3500.0 and int(b.phase)%2==0:
			desired=(Vector2(train_x-200.0,train_y(train_x)-420.0)-e.pos).limit_length(speed)
		elif id=="jailer" and part_alive(id,"field"):
			var radial: Vector2=(pos-e.pos).normalized()
			desired=(pos-radial*340.0-e.pos).limit_length(speed)
		if float(b.run)>0.0:
			b.run=maxf(0.0,float(b.run)-dt)
			desired=Vector2(b.aim)*1900.0
		var before: Vector2=e.pos
		e.vel=desired
		move_actor(e,dt)
		if float(b.run)>0.0 and segment_distance(before,e.pos,pos)<e.radius+PLAYER_R and not dash_travel_protected:
			damage_player(22.0,"hazard",e.pos,pos)
		if float(b.wind)>0.0:
			b.wind=maxf(0.0,float(b.wind)-dt)
			if float(b.wind)<=0.0:
				match str(b.attack):
					"ram": b.run=0.55
					"clamp":
						var tip: Vector2=e.pos+Vector2(b.aim)*450.0
						for w in train_parts:
							if w.alive and not w.get("detached",false) and w.rect.grow(220.0).has_point(tip): break_wall(w,Vector2(b.aim),1300.0,false)
						impact_area(tip,220.0,125.0,e)
					"field":
						if pos.distance_to(e.pos)<520.0 and not dash_travel_protected: damage_player(17.0,"hazard",e.pos,pos)
						ring(e.pos,520.0,BLUE)
					"slam": impact_area(e.pos+Vector2(b.aim)*350.0,300.0,170.0,e)
					"beam":
						var end: Vector2=e.pos+Vector2(b.aim)*1100.0
						if segment_distance(e.pos,end,pos)<70.0 and not dash_travel_protected: damage_player(20.0,"hazard",e.pos,pos)
						impact_area(end,160.0,100.0,e)
				b.cooldown=1.3+float(b.parts.size()-live)*0.15
		else:
			b.cooldown=maxf(0.0,float(b.cooldown)-dt)
			if float(b.cooldown)<=0.0 and e.pos.distance_to(pos)<1200.0 and presentation_attack_visible(e.pos):
				var attacks: Array=[]
				match str(id):
					"spider":
						attacks=["slam"]
						if part_alive(id,"leg_a") and part_alive(id,"leg_b"): attacks.append("ram")
					"rail":
						attacks=["ram"]
						if part_alive(id,"clamp"): attacks.append("clamp")
					"jailer":
						attacks=["slam"]
						if part_alive(id,"field"): attacks.append("field")
						if part_alive(id,"relay"): attacks.append("beam")
					"colossus":
						if part_alive(id,"drive"): attacks.append("ram")
						if part_alive(id,"arm_left") or part_alive(id,"arm_right"): attacks.append("slam")
						if part_alive(id,"shield"): attacks.append("field")
						if part_alive(id,"core"): attacks.append("beam")
				if attacks.is_empty(): attacks.append("slam")
				b.attack=attacks[int(b.phase)%attacks.size()]
				b.phase=float(b.phase)+1.0
				b.aim=(pos-e.pos).normalized()
				b.wind=1.05 if b.attack=="slam" else 0.85

func part_alive(id: String,part: String) -> bool:
	var data: Dictionary=components.get("part_"+id+"_"+part,{})
	return not data.is_empty() and not bool(data.destroyed)

func mark_alive(name: String) -> bool:
	return marks.has(name) and bool(marks[name].alive)

func update_mechanisms(dt: float) -> void:
	for id in mechanisms:
		var m: Dictionary=mechanisms[id]
		var p: Vector2=m.p
		if not loaded.has(chunk_index(p.x)): continue
		match str(m.type):
			"collapse":
				if m.armed and not m.released:
					m.clock=float(m.clock)+dt
					if float(m.clock)>2.0 and mark_alive(str(m.support)): break_wall(marks[m.support],Vector2.DOWN,1200.0,false)
				if not m.released and not mark_alive(str(m.support)):
					m.released=true
					var w: Dictionary=marks[m.load]
					w.fixed=false
					w.movable=true
					w.flying=true
					w.vel=Vector2.DOWN*220.0
			"press":
				for j in range(3):
					var w: Dictionary=marks["press_%d"%j]
					var rect: Rect2=w.rect
					rect.position.y=p.y-1000.0+maxf(0.0,sin(time*1.7+float(j)*1.4))*1050.0
					w.rect=rect
					if rect.grow(PLAYER_R).has_point(pos) and not dash_travel_protected: damage_player(22.0,"hazard",rect.get_center(),pos)
					for e in enemies:
						if e.alive and rect.has_point(e.pos): hurt(e,160.0*dt,Vector2.DOWN*30.0,false,"environment")
			"water":
				update_water(str(id),m,dt)
			"power":
				update_power_grid(m)
			"signal":
				update_signal(m)
			"records":
				update_records(m)
			"assembly":
				m.active=mark_alive("assembly_feed") and not (mechanisms.has("power") and not mechanisms["power"].on[0])
				if m.active and pos.distance_to(p)<1600.0:
					factory_clock+=dt
					if factory_clock>=4.0 and factory_produced<6:
						factory_clock=0.0
						factory_produced+=1
						add_actor(p+Vector2(500,240),3,"produced_%d"%factory_produced,85)

func disconnected(id: String) -> bool:
	if not mark_alive(id): return true
	var w: Dictionary=marks[id]
	return w.rect.get_center().distance_to(Vector2(w.get("home",w.rect.get_center())))>95.0

func update_water(id: String,m: Dictionary,dt: float) -> void:
	# Reservoir network: valve 0 links A to B, valve 1 B to C, valve 2 drains C.
	for j in range(3): m.open[j]=disconnected(id+"_valve_%d"%j)
	var l: Array=m.levels
	if m.open[0]:
		var f: float=(float(l[0])-float(l[1]))*dt*0.7
		l[0]=float(l[0])-f; l[1]=float(l[1])+f
	if m.open[1]:
		var f: float=(float(l[1])-float(l[2]))*dt*0.7
		l[1]=float(l[1])-f; l[2]=float(l[2])+f
	if m.open[2]: l[2]=maxf(0.0,float(l[2])-0.35*dt)
	if float(l[1])>0.60:
		if not m.warning: say("O compartimento intermediario esta enchendo. Abra a drenagem.")
		m.warning=true
	elif float(l[1])<0.48:
		m.warning=false
	if not m.done and float(l[0])<0.38 and float(l[1])<0.42 and float(l[2])<0.45:
		m.done=true
		marks[id+"_door"].alive=false
		say("Pressao estabilizada. Passagem inferior aberta.")

func update_power_grid(m: Dictionary) -> void:
	for j in range(3): m.on[j]=not disconnected("power_%d"%j)
	# Supply 6; assembly 4, cooling 3, lift 3. Shed production, keep cooling and lift.
	var demand: int=(4 if m.on[0] else 0)+(3 if m.on[1] else 0)+(3 if m.on[2] else 0)
	if demand<=6 and m.on[1] and m.on[2] and not m.get("stable",false):
		m.done=true
		m["stable"]=true
		marks["power_door"].alive=false
		say("Refrigeracao e elevador alimentados. Producao interrompida.")
	elif not m.done and not m.on[1]:
		m.done=true
		flood_active=true
		flood_origin=242450.0
		flood_depth=120.0
		marks["power_door"].alive=false
		say("Refrigeracao perdida. A rota tecnica foi liberada em emergencia.")
	elif not m.done and not m.on[2]:
		# The lift is broken; the physical service passage is the recoverable alternative.
		m.done=true
		marks["power_door"].alive=false
		say("Elevador sem energia. Use a abertura de manutencao.")

func signal_point(m: Dictionary,j: int) -> Vector2:
	return Vector2(m.p)+[Vector2(-780,350),Vector2(650,300),Vector2(-200,-950)][j]

func update_signal(m: Dictionary) -> void:
	for j in range(3):
		if pos.distance_to(signal_point(m,j))<380.0: m.observed[j]=true
	if not m.done and pos.distance_to(Vector2(m.target))<140.0 and m.observed.count(true)>=2:
		m.done=true
		alert_level=maxi(0,alert_level-1)
		say("O sinal converge para a estrada da floresta.")

func record_point(m: Dictionary,j: int) -> Vector2:
	return Vector2(m.p)+Vector2(float(j-1)*360.0,-520.0)

func update_records(m: Dictionary) -> void:
	var contact: int=-1
	for j in range(3):
		if pos.distance_to(record_point(m,j))<100.0: contact=j
	if contact>=0 and contact!=int(m.contact) and not m.done:
		if not m.read.has(contact):
			m.read.append(contact)
			say(["Arquivo B: o relatorio de chegada ja foi aberto; a residencia ainda esta vazia.","Arquivo C: a vigilancia da residencia foi instalada depois da transferencia.","Arquivo A: a transferencia ainda nao aconteceu."][contact],4.0)
		elif m.read.size()==3:
			if not m.order.has(contact):
				m.order.append(contact)
				say("Sequencia reconstruida: %d de 3 registros"%m.order.size(),2.5)
			if m.order.size()==3:
				if m.order==[2,0,1]:
					m.done=true
					say("O primeiro registro antecede o nascimento de Charlie.",5.0)
				else:
					m.order.clear()
					say("Ordem inconsistente. Observe chegada e ocupacao.")
	m.contact=contact

func route_key_for(role: String) -> String:
	var bits: PackedStringArray=role.split("_")
	return "route_"+bits[2] if bits.size()>=3 else ""

func route_actor(q: Vector2, prefix: String, index: int, hp: float, radius: float=28.0, suffix: String=""):
	var e=add_actor(encounter_point(q,radius),3,"route_"+prefix+"_%d"%index+suffix,hp,radius,5500.0)
	e.attack=0.65+float(index%3)*0.25
	return e

func start_route_operation(i: int) -> void:
	var key: String="route_%d"%i
	if operations.has(key): return
	var spec: Array=ROUTE_OPERATIONS[i]
	var kind: String=str(spec[1])
	if boss_won and float(spec[0])>309375.0:
		operations[key]={"kind":kind,"origin":pos,"result":"abandoned","primary":"","clock":0.0}
		return
	var q: Vector2=encounter_point(pos+Vector2(350,0),45.0)
	var op: Dictionary={"kind":kind,"origin":q,"result":"pending","primary":"","clock":0.0}
	operations[key]=op
	say(str(spec[2]),3.0)
	sound(zap_sound,-21.0,1.3)
	var a=null
	match kind:
		"survey":
			a=route_actor(q,"survey",i,80,23)
		"relay":
			a=route_actor(q,"relay",i,110,30)
			route_actor(q+Vector2(-160,-125),"guard",i,100,23,"_a")
		"convoy","assembly":
			a=route_actor(q,"cargo",i,280,65)
			route_actor(q+Vector2(-160,-140),"guard",i,125,27,"_a")
			route_actor(q+Vector2(160,140),"guard",i,125,27,"_b")
		"recovery":
			a=route_actor(q,"disabled",i,140,33)
			a.hp=35.0
			route_actor(q+Vector2(-190,-100),"tech",i,100,25)
			route_actor(q+Vector2(120,120),"guard",i,125,27)
		"intercept","rail":
			a=route_actor(q,"intercept",i,160,29)
			route_actor(q+Vector2(-155,-110),"intercept",i,120,23,"_a")
		"capture":
			a=route_actor(q,"capture",i,210,36)
			route_actor(q+Vector2(140,-130),"guard",i,170,32)
		"fall":
			# Physical suspended load: cut the support early, or let the
			# structural failure release it. The inherited throw physics owns it.
			var load_point: Vector2=q+Vector2(0,-125)
			var load: Dictionary=wall(Rect2(load_point-Vector2(105,35),Vector2(210,70)),2,false,true,key+"_load")
			var support: Dictionary=wall(Rect2(load_point+Vector2(-18,-105),Vector2(36,70)),1,false,false,key+"_support")
			if spawn_clear(load_point,115.0):
				var ci: int=chunk_index(load_point.x)
				make_chunk(ci)
				chunk_walls[ci].append(load)
				chunk_walls[ci].append(support)
				marks[load.uid]=load
				marks[support.uid]=support
				if loaded.has(ci):
					walls.append(load)
					walls.append(support)
				op["load"]=load.uid
				op["support"]=support.uid
			a=route_actor(q+Vector2(0,100),"guard",i,160,34)
	if a!=null: op.primary=a.role
	ring(q,80.0,Color("d4b77f"))

func update_route_operations(dt: float) -> void:
	for key in operations:
		if not str(key).begins_with("route_"): continue
		var op: Dictionary=operations[key]
		if op.result!="pending": continue
		var q: Vector2=op.origin
		if absf(q.x-pos.x)>4400.0:
			# The operation does not wait for Charlie to return. Only its lightweight
			# result is advanced outside the active collision window.
			if pos.x>q.x+4400.0:
				match str(op.kind):
					"relay":
						op.result="transmitted"
						alert_level=mini(8,alert_level+1)
					"survey": op.result="observed"
					"convoy","assembly":
						op.result="bypassed"
						alert_level=mini(8,alert_level+1)
					_: pass
			continue
		op.clock=float(op.clock)+dt
		var a=get_actor(str(op.primary))
		match str(op.kind):
			"relay":
				if a!=null and float(op.clock)>4.5:
					op.result="transmitted"
					alert_level=mini(8,alert_level+1)
					ring(a.pos,130.0,BLUE)
					say("O sinal chegou a proxima defesa.",2.0)
			"convoy","assembly":
				if a!=null and a.pos.x>q.x+2800.0:
					op.result="delivered"
					a.alive=false
					alert_level=mini(8,alert_level+1)
			"recovery":
				if a!=null and a.hp>=a.max_hp*0.95:
					op.result="repaired"
					a.role="recovered_%s"%str(key)
					say("A unidade foi reparada e voltou a operar.",2.0)
			"survey":
				if a!=null and float(op.clock)>5.0:
					op.result="observed"
					ring(a.pos,130.0,BLUE)
			"fall":
				if op.has("load") and mark_alive(str(op.load)):
					if float(op.clock)>2.0 or not mark_alive(str(op.support)):
						var w: Dictionary=marks[op.load]
						if mark_alive(str(op.support)): break_wall(marks[op.support],Vector2.DOWN,750.0,false)
						w.flying=true
						w.vel=Vector2.DOWN*350.0
						op.result="released"
						ring(w.rect.get_center(),85.0,GOLD)
				elif not op.has("load"):
					op.result="unavailable"
			_:
				pass

func update_story(dt: float) -> void:
	story_left=maxf(0.0,story_left-dt)
	if operations.has("trail"):
		var op: Dictionary=operations["trail"]
		op.left=maxf(0.0,float(op.left)-dt)
	if operations.has("archive"):
		var op: Dictionary=operations["archive"]
		if not op.shown and pos.distance_to(Vector2(op.p))<800.0:
			op.shown=true
			say("Charlie: Essa e a minha casa. Por que eles tem essas imagens?",5.0)
	if operations.has("bridge"):
		var op: Dictionary=operations["bridge"]
		if not op.done:
			op.time=float(op.time)-dt
			if float(op.time)<=0.0:
				op.done=true
				var p: Vector2=Vector2(train_x-1200.0,train_y(train_x)-250.0)
				if pos.distance_to(p)<2200.0: impact_area(p,210.0,150.0,null)
	if operations.has("network"):
		var op: Dictionary=operations["network"]
		if not op.sent:
			var n: int=0
			for e in enemies:
				if e.alive and family(e,"relay_"): n+=1
			if n>=2:
				op.time=float(op.time)+dt
				if float(op.time)>5.0: op.sent=true; alert_level+=1; say("O sinal foi retransmitido.")
	if operations.has("name"):
		var op: Dictionary=operations["name"]
		op.time=float(op.time)-dt
		if float(op.time)<=0.0:
			operations.erase("name")
			say("Charlie: Como voce sabe meu nome?",4.0)
	for i in range(SECRET_X.size()):
		if known_secrets.has(i): continue
		var p: Vector2=point(float(SECRET_X[i]),-500.0 if i!=0 else -360.0)
		if marks.has("secret_cover_%d"%i) and pos.distance_to(p)<120.0 and not mark_alive("secret_cover_%d"%i):
			known_secrets[i]=true
			discovered["secret_%d"%i]=true
			say(SECRET_TEXT[i],5.0)
			ring(p,120.0,GOLD)
	if flood_active and act==5 and absf(pos.x-flood_origin)<6500.0:
		flood_depth=minf(terrain_y(pos.x)-ceiling_y(pos.x)-420.0,flood_depth+130.0*dt)
		flood_height=terrain_y(pos.x)-flood_depth
		if pos.y>flood_height and not dash_travel_protected and fmod(time,1.5)<dt:
			damage_player(7.0,"hazard",Vector2(pos.x,flood_height),pos)

func _physics_process(dt: float) -> void:
	if product_ready and not presentation_open and death_timer<0.0 and not finished:
		update_train(sd_world_dt(dt))
	super._physics_process(dt)

func complete_mission(id: int) -> void:
	if completed_missions.has(id): return
	completed_missions[id]=true
	mission_checkpoint_pending=true
	say("OPERACAO CONCLUIDA | "+str(MISSION_RESULTS[id]),4.5)

func home_trace_point() -> Vector2:
	return Vector2(1048.0,home_ground()-64.0)

func machine_defeated(id: String) -> bool:
	return boss_state.has(id) and bool(boss_state[id].dead)

func mechanism_done(id: String) -> bool:
	return mechanisms.has(id) and bool(mechanisms[id].get("done",false))

func update_missions(dt: float) -> void:
	# The scout is a genuine observation target. Its signal remains on the
	# window frame if it flees, so exploration never loses the only clue.
	if not completed_missions.has(0) and act==0:
		var watcher=get_actor("watcher")
		if watch_phase>0: home_trace=true
		if watcher!=null and watcher.pos.distance_to(pos)<200.0:
			home_trace=true
			home_scan+=dt
		elif pos.distance_to(home_trace_point())<145.0:
			home_trace=true
			home_scan+=dt
		else:
			home_scan=maxf(0.0,home_scan-dt*2.0)
		if home_trace and home_scan>=0.45: complete_mission(0)
	if mechanism_done("signal"): complete_mission(1)
	if machine_defeated("spider"): complete_mission(2)
	if machine_defeated("rail"): complete_mission(3)
	if mechanism_done("power"):
		var m: Dictionary=mechanisms["power"]
		# Correct load shedding or a genuine emergency service exit.
		# No credit for blindly cutting a circuit and leaving the area.
		var access: Vector2=Vector2(m.p)+Vector2(1400,0)
		if pos.distance_to(access)<220.0 and not mark_alive("power_door"):
			factory_access=true
		if factory_access: complete_mission(4)
	if mechanism_done("water2"): complete_mission(5)
	if mechanism_done("records") and machine_defeated("jailer"): complete_mission(6)
	if boss_won and record_read: complete_mission(7)

func next_mission() -> int:
	for i in range(8):
		if not completed_missions.has(i): return i
	return -1

func mission_target(id: int) -> Vector2:
	match id:
		0: return home_trace_point()
		1: return event_at(8)
		2,3:
			var machine: String="spider" if id==2 else "rail"
			if boss_state.has(machine):
				var b: Dictionary=boss_state[machine]
				var e=get_actor(str(b.role))
				if e!=null: return e.pos
				return Vector2(b.last)
			return event_at(14 if id==2 else 19)
		4:
			if mechanism_done("power"):
				return Vector2(mechanisms["power"].p)+Vector2(1400,0)
			return event_at(23)
		5:
			if mechanisms.has("water2"):
				for j in [2,1,0]:
					var valve_id: String="water2_valve_%d"%j
					if not disconnected(valve_id): return marks[valve_id].rect.get_center()
			return event_at(27)
		6:
			if not mechanism_done("records"): return event_at(31)
			if boss_state.has("jailer"):
				var b: Dictionary=boss_state["jailer"]
				var e=get_actor(str(b.role))
				if e!=null: return e.pos
				return Vector2(b.last)
			return event_at(34)
		7:
			if boss_won: return point(340450.0) if not record_read else exit_marker()
			if boss_state.has("colossus"):
				var b: Dictionary=boss_state["colossus"]
				var e=get_actor(str(b.role))
				if e!=null: return e.pos
				return Vector2(b.last)
			return event_at(36)
	return exit_marker()

func mission_instruction(id: int) -> String:
	match id:
		0: return "INVESTIGUE O RASTREADOR NA JANELA"
		1: return "LOCALIZE A ORIGEM DOS SINAIS"
		2: return "ENFRENTE A SENTINELA ARACNIDEA"
		3: return "INTERCEPTE A PROTECAO FERROVIARIA"
		4: return "ALCANCE A SAIDA TECNICA" if mechanism_done("power") else "DISTRIBUA A ENERGIA DA FABRICA"
		5: return "ESTABILIZE OS TRES RESERVATORIOS"
		6: return "ENFRENTE O CARCEREIRO" if mechanism_done("records") else "RECONSTRUA OS REGISTROS"
		7: return "INVESTIGUE O TERMINAL" if boss_won else "NEUTRALIZE O COLOSSO"
	return "ALCANCE A SUPERFICIE"

func field_actor_index(role: String) -> int:
	var bits: PackedStringArray=role.split("_")
	if bits.size()<3 or bits[0]!="field" or not bits[1].is_valid_int(): return -1
	return int(bits[1])

func field_actor(i: int,op: Dictionary,role: String,preferred: Vector2,hp: float,r: float=30.0):
	var at: Vector2=encounter_point(preferred,r)
	var e=add_actor(at,3,"field_%d_"%i+role,hp,r,5500.0)
	op.roles.append(e.role)
	e.attack=0.85+float(op.roles.size())*0.2
	return e

func field_complete(op: Dictionary,outcome: String="resolved") -> void:
	if op.result!="active": return
	op.result=outcome
	var i: int=int(op.index)
	if outcome=="resolved":
		if op.kind in ["trace","cache","junction","cargo"]:
			alert_level=maxi(0,alert_level-1)
		say(str(FIELD_SITES[i][3]),3.5)
		ring(Vector2(op.last),90.0,Color("a9d4b7"))
	elif outcome=="escaped":
		alert_level=mini(8,alert_level+1)
		say("A carga escapou. A defesa recebeu os recursos.",3.0)

func begin_field(i: int) -> void:
	var key: String=field_key(i)
	var kind: String=str(FIELD_SITES[i][1])
	var fixed: bool=kind in FIELD_FIXED
	if not operations.has(key):
		if fixed: return
		operations[key]=new_field(i,encounter_point(pos+Vector2(350,0),45.0))
	var op: Dictionary=operations[key]
	if op.result!="unvisited": return
	op.result="active"
	var p: Vector2=op.origin
	say(str(FIELD_SITES[i][2]),3.0)
	if kind=="horde":
		var z: int=zone(float(FIELD_SITES[i][0]))
		op["wave"]=0
		op["waves"]=3 if z>=3 else 2
		op["budget"]=12 if z>=4 else 10
		op["spawned"]=0
		op["delay"]=0.0
		op["cleared"]=0
		update_horde(op,0.0)
	elif kind=="duel":
		field_actor(i,op,"duel",p,320.0,37.0)
	elif kind=="crossfire":
		field_actor(i,op,"heavy_a",p,440.0,72.0)
		field_actor(i,op,"heavy_b",p+Vector2(-230,-160),390.0,65.0)
		# These machines can destroy cover and one another with their attacks.
		var q: Vector2=encounter_point(p+Vector2(120,150),60.0)
		if spawn_clear(q,70.0):
			var ci: int=chunk_index(q.x)
			var crate: Dictionary=wall(Rect2(q-Vector2(52,40),Vector2(104,80)),2,false,true,key+"_debris")
			make_chunk(ci)
			chunk_walls[ci].append(crate)
			marks[crate.uid]=crate
			if loaded.has(ci): walls.append(crate)
	elif kind=="cargo":
		var carrier=field_actor(i,op,"cargo",p,360.0,68.0)
		op["primary"]=carrier.role
		op["destination"]=p+Vector2(2600.0,0)
		field_actor(i,op,"guard_a",p+Vector2(-170,-150),115.0,27.0)
		field_actor(i,op,"guard_b",p+Vector2(160,130),115.0,27.0)
	elif kind=="swarm":
		var leader=field_actor(i,op,"leader",p,220.0,36.0)
		op["primary"]=leader.role
		for j in range(4):
			field_actor(i,op,"wing_%d"%j,p+Vector2.from_angle(float(j)*TAU/4.0)*170.0,85.0,22.0)
	elif kind=="fall":
		# Guards only in already hostile sectors, never at Charlie's home.
		if zone(p.x)>=2:
			field_actor(i,op,"guard_a",p+Vector2(100,170),130.0,28.0)
			field_actor(i,op,"guard_b",p+Vector2(-170,180),130.0,28.0)

func field_trace_point(op: Dictionary,j: int) -> Vector2:
	return Vector2(op.origin)+Vector2(-250.0 if j==0 else 250.0,70.0 if j==0 else -180.0)

func field_objective(op: Dictionary) -> String:
	match str(op.kind):
		"horde": return "HORDA %d/%d | %d neutralizados"%[int(op.wave)+1,int(op.waves),op.dead.size()]
		"balance": return "Equilibre as cargas ou libere a trava de emergencia"
		"flow": return "Isole a entrada; abra a transferencia e a drenagem"
		"circuit": return "Mantenha acesso e refrigeracao dentro da capacidade"
		"trace": return "Examine os dois vestigios (%d/2)"%op.observations.count(true)
		"cache": return "Abra a protecao e examine a memoria"
		"junction":
			return "Atravesse a passagem liberada" if not mark_alive(field_key(int(op.index))+"_door") else "Fonte 4: preserve o acesso 3, isole a defesa 3"
		"press": return "Atravesse a prensa ou interrompa o motor"
		"fall": return "Liberte a carga e atravesse a abertura"
		"duel": return "Enfrente as investidas do interceptador"
		"crossfire": return "Destrua as demolidoras ou provoque fogo cruzado"
		"cargo": return "Intercepte a carga; a escolta pode ser ignorada"
		"swarm": return "Desorganize a formacao de escolta"
	return ""

func field_ready(i: int,before: Vector2) -> bool:
	var x: float=float(FIELD_SITES[i][0])
	var kind: String=str(FIELD_SITES[i][1])
	if kind in FIELD_FIXED:
		var p: Vector2=field_origin(i)
		return absf(pos.x-p.x)<850.0 and absf(pos.y-p.y)<650.0
	return absf(pos.x-x)<380.0 or (before.x<x and pos.x>=x)

func update_fields(dt: float) -> void:
	for i in range(FIELD_SITES.size()):
		var key: String=field_key(i)
		if not operations.has(key) or operations[key].result=="unvisited":
			if field_ready(i,player_before_tick): begin_field(i)
		if not operations.has(key): continue
		var op: Dictionary=operations[key]
		if op.result!="active": continue
		var p: Vector2=op.origin
		if absf(pos.x-p.x)>5100.0:
			if op.kind=="cargo" and pos.x>p.x+5100.0 and not op.dead.has(str(op.get("primary",""))):
				var carrier=get_actor(str(op.get("primary","")))
				if carrier!=null: carrier.alive=false
				field_complete(op,"escaped")
			continue
		op.clock=float(op.clock)+dt
		match str(op.kind):
			"horde":
				update_horde(op,dt)
			"balance","flow","circuit":
				update_field_puzzle(key,op,dt)
			"trace":
				for j in range(2):
					if pos.distance_to(field_trace_point(op,j))<105.0: op.observations[j]=true
				if op.observations.count(true)==2:
					op.last=pos
					field_complete(op)
			"cache":
				if disconnected(key+"_cover") and pos.distance_to(p)<120.0:
					op.last=p
					field_complete(op)
			"junction":
				var defense_off: bool=disconnected(key+"_fuse0")
				var access_off: bool=disconnected(key+"_fuse1")
				if defense_off and not access_off:
					op.stable=true
					marks[key+"_door"].alive=false
				elif not mark_alive(key+"_bypass"):
					# A destructive service route still works after an incorrect
					# irreversible choice, but leaves the defense online.
					marks[key+"_door"].alive=false
				if not mark_alive(key+"_door") and pos.distance_to(p+Vector2(560,0))<145.0:
					op.last=pos
					field_complete(op)
			"press":
				var w: Dictionary=marks[key+"_head"]
				var rect: Rect2=w.rect
				op.stopped=not mark_alive(key+"_motor")
				var goal: float=p.y-560.0 if op.stopped else p.y-560.0+maxf(0.0,sin(float(op.clock)*1.65))*610.0
				rect.position.y=move_toward(rect.position.y,goal,1250.0*dt)
				w.rect=rect
				if rect.grow(PLAYER_R).has_point(pos) and not dash_travel_protected:
					damage_player(14.0,"hazard",rect.get_center(),pos)
				for e in enemies:
					if e.alive and rect.has_point(e.pos): hurt(e,110.0*dt,Vector2.DOWN*30.0,false,"environment")
				if absf(pos.y-p.y)<290.0:
					if int(op.entry)==0 and absf(pos.x-p.x)>230.0 and absf(pos.x-p.x)<430.0:
						op.entry=1 if pos.x>p.x else -1
					if int(op.entry)!=0 and (pos.x-p.x)*float(op.entry)<-240.0:
						op.last=pos
						field_complete(op)
			"fall":
				if not op.released and (not mark_alive(key+"_support") or float(op.clock)>5.0):
					op.released=true
					if mark_alive(key+"_support"): break_wall(marks[key+"_support"],Vector2.DOWN,1000.0,false)
					var w: Dictionary=marks[key+"_load"]
					w.fixed=false
					w.movable=true
					w.flying=true
					w.vel=Vector2.DOWN*450.0
					ring(w.rect.get_center(),100.0,GOLD)
				if op.released and pos.distance_to(p+Vector2(0,-260))<170.0:
					op.last=pos
					field_complete(op)
			"duel":
				update_field_duel(op,dt)
				if op.dead.size()>=1: field_complete(op)
			"crossfire":
				if op.dead.size()>=op.roles.size(): field_complete(op)
			"cargo":
				var carrier=get_actor(str(op.get("primary","")))
				if carrier!=null:
					op.last=carrier.pos
					if carrier.pos.x>Vector2(op.destination).x-170.0:
						carrier.alive=false
						field_complete(op,"escaped")
				elif op.dead.has(str(op.get("primary",""))):
					# A crashed carrier leaves a tangible record to recover.
					if pos.distance_to(Vector2(op.last))<180.0: field_complete(op)
			"swarm":
				if op.dead.has(str(op.get("primary",""))) or op.dead.size()>=op.roles.size(): field_complete(op)

func horde_spawn_point(preferred: Vector2,radius: float) -> Vector2:
	# A single clamped spawn point was reused in the tighter flight camera.
	# Search the full visible lane, then the near-screen reinforcement fringe.
	var view: Rect2=Rect2(presentation_origin(),presentation_visible_size())
	var clear_dist: float=PLAYER_R+radius+38.0
	var best:=Vector2.INF
	var best_cost: float=INF
	for margin in [0.0,70.0,140.0]:
		var area: Rect2=view.grow(float(margin)).grow(-radius-8.0)
		if not area.has_area(): continue
		for row in range(5):
			for col in range(9):
				var q: Vector2=area.position+area.size*Vector2(float(col)/8.0,float(row)/4.0)
				if q.x<radius or q.x>LENGTH-radius or q.y<radius or q.y>FLOOR_Y-radius: continue
				if q.distance_to(pos)<clear_dist or not encounter_clear(q,radius): continue
				var cost: float=q.distance_squared_to(preferred)
				if cost<best_cost:
					best=q
					best_cost=cost
		if best!=Vector2.INF: return best
	return Vector2.INF

func update_horde(op: Dictionary,dt: float) -> void:
	if op.result!="active": return
	var i: int=int(op.index)
	var local_alive: int=0
	var all_alive: int=0
	for e in enemies:
		if not e.alive: continue
		if e.pos.distance_to(pos)<1800.0: all_alive+=1
		if field_actor_index(e.role)==i: local_alive+=1
	# Each authored wave has a finite roster. No enemy is replaced just
	# because it moved outside the camera or the loaded sector.
	if int(op.spawned)>=int(op.budget) and op.dead.size()>=op.roles.size():
		if int(op.wave)+1>=int(op.waves):
			field_complete(op)
			return
		op.wave=int(op.wave)+1
		op.spawned=0
		op.delay=1.4
		say("REFORCOS | LEVA %d DE %d"%[int(op.wave)+1,int(op.waves)],2.0)
	op.delay=maxf(0.0,float(op.delay)-dt)
	if float(op.delay)>0.0 or int(op.spawned)>=int(op.budget): return
	if local_alive>=HORDE_MAX_ALIVE or all_alive>=HORDE_NEAR_LIMIT: return
	var count: int=mini(7,mini(int(op.budget)-int(op.spawned),mini(HORDE_MAX_ALIVE-local_alive,HORDE_NEAR_LIMIT-all_alive)))
	for j in range(count):
		var slot: int=int(op.spawned)
		var wave: int=int(op.wave)
		var side: float=-1.0 if slot%2==0 else 1.0
		var preferred: Vector2=pos+Vector2(side*(230.0+float(slot%3)*100.0),float(slot%4-2)*120.0)
		var role: String="grunt"
		var hp: float=72.0
		var radius: float=20.0
		if slot%6==5:
			role="heavy"
			hp=260.0
			radius=48.0
		elif slot%4==3:
			role="striker"
			hp=115.0
			radius=27.0
		var q: Vector2=horde_spawn_point(preferred,radius)
		if q==Vector2.INF: break
		var e=add_actor(q,3,"field_%d_%s_%d_%d"%[i,role,wave,slot],hp,radius,5500.0)
		op.roles.append(e.role)
		e.phase=float(slot)*TAU/float(op.budget)
		e.attack=1.1+float(slot%5)*0.28
		op.spawned=int(op.spawned)+1
	op.delay=0.55

func update_field_puzzle(key: String,op: Dictionary,dt: float) -> void:
	var p: Vector2=op.origin
	var gate: Dictionary=marks[key+"_gate"]
	match str(op.kind):
		"balance":
			var left: int=0
			var right: int=0
			for j in range(3):
				if not disconnected(key+"_weight%d"%j): left+=1
			for j in range(2):
				if not disconnected(key+"_counter%d"%j): right+=1
			op.left=left
			op.right=right
			var open: bool=right>left or not mark_alive(key+"_latch")
			if open: op["unlocked"]=true
			op.height=move_toward(float(op.height),650.0 if op.get("unlocked",false) else 0.0,380.0*dt)
			var rect: Rect2=gate.rect
			rect.position.y=p.y-300.0-float(op.height)
			gate.rect=rect
			gate.alive=float(op.height)<540.0
			if op.get("unlocked",false) and not gate.alive and pos.distance_to(p+Vector2(620,0))<150.0:
				op.last=pos
				field_complete(op)
		"flow":
			for j in range(3): op.open[j]=disconnected(key+"_valve%d"%j)
			var levels: Array=op.levels
			if not op.open[0]: levels[0]=minf(1.0,float(levels[0])+0.22*dt)
			if op.open[1]:
				var volume: float=(float(levels[0])-float(levels[1]))*dt*0.85
				levels[0]=float(levels[0])-volume
				levels[1]=float(levels[1])+volume
			if op.open[2]: levels[1]=maxf(0.0,float(levels[1])-0.4*dt)
			var safe: bool=op.open[0] and float(levels[0])<0.35 and float(levels[1])<0.32
			if safe: op["unlocked"]=true
			gate.alive=not op.get("unlocked",false)
			if not gate.alive and pos.distance_to(p+Vector2(625,0))<155.0:
				op.last=pos
				field_complete(op)
		"circuit":
			var demand: int=0
			for j in range(3):
				op.on[j]=not disconnected(key+"_link%d"%j)
				if op.on[j]: demand+=int(op.costs[j])
			var safe: bool=demand<=int(op.supply) and op.on[1] and op.on[2]
			if safe or not mark_alive(key+"_emergency"): op["unlocked"]=true
			gate.alive=not op.get("unlocked",false)
			if not gate.alive and pos.distance_to(p+Vector2(610,0))<155.0:
				op.last=pos
				field_complete(op)

func field_active_role(e) -> Dictionary:
	var i: int=field_actor_index(e.role)
	if i<0: return {}
	return operations.get(field_key(i),{})

func update_field_duel(op: Dictionary,dt: float) -> void:
	if float(op.run)<=0.0: return
	var e=get_actor(str(op.roles[0]))
	if e==null or e.stun>0.0 or e==held or e.throw_active:
		op.run=0.0
		return
	var old: Vector2=e.pos
	var axis: Vector2=op.get("aim",Vector2.RIGHT)
	e.vel=axis*2450.0
	move_actor(e,dt)
	if not op.ram_hit and segment_distance(old,e.pos,pos)<e.radius+PLAYER_R:
		op.ram_hit=true
		if not dash_travel_protected: damage_player(17.0,"hazard",e.pos,pos)
	for other in enemies:
		if other!=e and other.alive and segment_distance(old,e.pos,other.pos)<e.radius+other.radius and not op.get("hit_"+str(other.encounter),false):
			op["hit_"+str(other.encounter)]=true
			hurt(other,105.0,axis*450.0,false,"environment")
	for w in walls:
		if w.alive and not w.fixed and w.rect.grow(e.radius).has_point(e.pos): break_wall(w,axis,1700.0,false)
	op.run=maxf(0.0,float(op.run)-dt)
	if old.distance_to(e.pos)<0.5: op.run=0.0

func field_focus() -> int:
	var best: float=4400.0
	var result: int=-1
	for i in range(FIELD_SITES.size()):
		var spec: Array=FIELD_SITES[i]
		if zone(float(spec[0]))!=act: continue
		var op: Dictionary=operations.get(field_key(i),{})
		if not op.is_empty() and op.result not in ["unvisited","active"]: continue
		var q: Vector2=Vector2(op.get("origin",field_origin(i)))
		var d: float=absf(q.x-pos.x)+absf(q.y-pos.y)*0.35
		if not op.is_empty() and op.result=="active" and op.kind=="horde": d*=0.35
		if d<best:
			best=d
			result=i
	return result

func field_focus_point(i: int) -> Vector2:
	var op: Dictionary=operations.get(field_key(i),{})
	if op.is_empty():
		return field_origin(i) if str(FIELD_SITES[i][1]) in FIELD_FIXED else Vector2(float(FIELD_SITES[i][0]),pos.y)
	if op.kind=="horde":
		var target=null
		var distance: float=INF
		for role in op.roles:
			var e=get_actor(str(role))
			if e!=null and e.pos.distance_to(pos)<distance:
				target=e
				distance=e.pos.distance_to(pos)
		if target!=null: return target.pos
	if op.kind=="trace":
		for j in range(2):
			if not op.observations[j]: return field_trace_point(op,j)
	if op.kind=="cargo":
		var e=get_actor(str(op.get("primary","")))
		if e!=null: return e.pos
		return op.last
	return op.origin

func advance_stage(dt: float) -> void:
	if not product_ready: return
	act=zone(pos.x)
	stream(chunk_index(pos.x))
	if act<7 and float(BOUNDS[act+1])-pos.x<2400.0: parallax_art.warm(act+1)
	if act>0 and pos.x-float(BOUNDS[act])<2400.0: parallax_art.warm(act-1)
	if act==3 and not train_started: start_train()
	for i in range(CUES.size()):
		if not seen_events.has(i) and beat_ready(i,player_before_tick):
			activate(i)
	# Route operations are triggered in the player's actual travel lane.
	for i in range(ROUTE_OPERATIONS.size()):
		var x: float=float(ROUTE_OPERATIONS[i][0])
		if not operations.has("route_%d"%i) and (absf(pos.x-x)<260.0 or (player_before_tick.x<x and pos.x>=x)):
			start_route_operation(i)
	update_route_operations(dt)
	update_fields(dt)
	update_mechanisms(dt)
	update_machines(dt)
	update_story(dt)
	update_missions(dt)
	if act>max_act:
		max_act=act
		save_checkpoint()
	if act>0 and not completed_missions.has(act-1) and sector_warning!=act:
		sector_warning=act
		say("A operacao de "+str(NAMES[act-1])+" ainda esta aberta.",4.0)
	if boss_won and pos.distance_to(point(340450.0))<200.0 and not record_read:
		record_read=true
		complete_mission(7)
		say("Charlie: Mas eu nem tinha nascido...",5.0)
		operations["ending"]={"time":7.0}
		save_checkpoint()
	if operations.has("ending"):
		var op: Dictionary=operations["ending"]
		op.time=float(op.time)-dt
		if float(op.time)<=3.5 and float(op.time)>3.5-dt:
			say("Transferencia concluida. Contencao malsucedida. Coordenadas: 02.",4.0)
	if mission_checkpoint_pending: save_checkpoint()
	if record_read and completed_missions.size()==8 and pos.distance_to(exit_marker())<650.0:
		finished=true
		announce("FASE 02 | A INVESTIGACAO")
		save_campaign_progress()
	if chapter_music!=null and act!=ambient_track:
		ambient_track=act
		chapter_music.stream=score(act)
		chapter_music.play()

func save_campaign_progress() -> void:
	if progress_saved: return
	var cfg:=ConfigFile.new()
	cfg.load("user://campaign_progress.cfg")
	cfg.set_value("campaign","phase_01_completed",true)
	cfg.set_value("campaign","unlocked_phase",2)
	cfg.set_value("campaign","phase_01_secrets",known_secrets.keys())
	cfg.set_value("campaign","phase_01_time_seconds",level_seconds)
	progress_saved=cfg.save("user://campaign_progress.cfg")==OK

func home_exit_pending() -> bool:
	var y: float=home_ground()
	return completed_missions.has(0) and pos.x>=HOME_LEFT-PLAYER_R and pos.x<=HOME_RIGHT+50.0 and pos.y>=y-HOME_HEIGHT-PLAYER_R and pos.y<=y+PLAYER_R

func home_exit_target() -> Vector2:
	# Center of the actual 48-unit opening. Align first, then cross horizontally.
	var y: float=home_ground()-64.0
	if absf(pos.y-y)>3.8 and pos.x<HOME_RIGHT-PLAYER_R:
		return Vector2(clampf(pos.x,HOME_LEFT+30.0,HOME_RIGHT-PLAYER_R-12.0),y)
	return Vector2(HOME_RIGHT+75.0,y)

func objective_text() -> String:
	if finished: return "FASE 02 | A INVESTIGACAO"
	if home_exit_pending(): return "SAIA PELA JANELA"
	var id: int=next_mission()
	return mission_instruction(id)

func objective_detail() -> String:
	return "%s | OPERACOES %d/8 | SEGREDOS %d/8"%[NAMES[act],completed_missions.size(),known_secrets.size()]

func objective_hint() -> String:
	if home_exit_pending(): return "Alinhe-se com a abertura e voe para fora."
	if story_left>0.0: return story_text
	var focus: int=field_focus()
	if focus>=0:
		var op: Dictionary=operations.get(field_key(focus),{})
		if not op.is_empty() and op.result=="active":
			return str(FIELD_SITES[focus][2])+" | "+field_objective(op)
		return "OPORTUNIDADE PROXIMA: "+str(FIELD_SITES[focus][2])
	var id: int=next_mission()
	if id>=0 and id<act: return "PENDENCIA: "+str(NAMES[id])
	if id==0: return "Observe a maquina ou examine o sinal na janela."
	if id==1: return "Compare as direcoes de pelo menos dois transmissores."
	if id==4: return "Fonte 6: producao 4, refrigeracao 3, elevador 3."
	if id==5: return "Abra o dreno C e as ligacoes A > B e B > C; aguarde baixar os niveis."
	if id==6 and not mechanism_done("records"): return "Leia os registros; depois reconstrua a ordem."
	return ""

func objective_target() -> Vector2:
	if home_exit_pending(): return home_exit_target()
	return mission_target(next_mission())

func exit_marker() -> Vector2:
	return point(342725.0,-450.0)

func boss_cue() -> Dictionary:
	return {}

func map_region() -> Rect2:
	return Rect2(Vector2(clampf(pos.x-3000.0,0,LENGTH-6000.0),clampf(pos.y-1800.0,0,HEIGHT-3600.0)),Vector2(6000,3600))

func actor_snapshot(e) -> Dictionary:
	return {"p":e.pos,"kind":e.kind,"role":e.role,"hp":e.hp,"max":e.max_hp,"radius":e.radius,"mass":e.mass,"region":e.region,"encounter":e.encounter,"alive":e.alive,"phase":e.phase}

func save_checkpoint() -> void:
	if not product_ready: return
	mission_checkpoint_pending=false
	stream(chunk_index(pos.x),true)
	super.save_checkpoint()
	var all_actors: Dictionary={}
	for c in chunk_actors:
		var a: Array=[]
		for e in chunk_actors[c]: a.append(actor_snapshot(e))
		all_actors[c]=a
	saved_state={"walls":chunk_walls.duplicate(true),"actors":all_actors,"mechanisms":mechanisms.duplicate(true),"seen":seen_events.duplicate(true),"secrets":known_secrets.duplicate(true),"ops":operations.duplicate(true),"components":components.duplicate(true),"boss":boss_state.duplicate(true),"train":train_parts.duplicate(true),"train_x":train_x,"train_started":train_started,"train_speed":train_speed,"alert":alert_level,"produced":factory_produced,"flood":flood_active,"height":flood_height,"flood_origin":flood_origin,"flood_depth":flood_depth,"won":boss_won,"record":record_read,"act":act,"max_act":max_act,"counter":actor_counter,"watch_phase":watch_phase,"factory_clock":factory_clock,"missions":completed_missions.duplicate(true),"home_scan":home_scan,"home_trace":home_trace,"factory_access":factory_access,"sector_warning":sector_warning}

func restore_checkpoint() -> void:
	if saved_state.is_empty(): reset(); return
	var s: Dictionary=saved_state
	chunk_walls=s.walls.duplicate(true)
	chunk_actors.clear()
	for c in s.actors:
		var a: Array=[]
		for d in s.actors[c]:
			var e=Alvo.new(d.p,d.kind)
			e.role=d.role; e.hp=d.hp; e.max_hp=d.max; e.radius=d.radius; e.mass=d.mass; e.region=d.region; e.encounter=d.encounter; e.alive=d.alive; e.phase=d.phase
			a.append(e)
		chunk_actors[c]=a
	mechanisms=s.mechanisms.duplicate(true)
	seen_events=s.seen.duplicate(true)
	known_secrets=s.secrets.duplicate(true)
	discovered.clear()
	for i in known_secrets: discovered["secret_%d"%i]=true
	operations=s.ops.duplicate(true)
	completed_missions=s.get("missions",{}).duplicate(true)
	mission_checkpoint_pending=false
	home_scan=float(s.get("home_scan",0.0))
	home_trace=bool(s.get("home_trace",false))
	factory_access=bool(s.get("factory_access",false))
	sector_warning=int(s.get("sector_warning",-1))
	components=s.components.duplicate(true)
	boss_state=s.boss.duplicate(true)
	train_parts.assign(s.train.duplicate(true))
	train_x=s.train_x; train_started=s.train_started; train_speed=s.train_speed
	alert_level=s.alert; factory_produced=s.produced; flood_active=s.flood; flood_height=s.height
	flood_origin=float(s.get("flood_origin",242450.0)); flood_depth=float(s.get("flood_depth",0.0))
	boss_won=s.won; record_read=s.record; act=s.act; max_act=s.max_act; actor_counter=s.counter
	watch_phase=int(s.get("watch_phase",0)); factory_clock=float(s.get("factory_clock",0.0))
	marks.clear()
	for c in chunk_walls:
		for w in chunk_walls[c]:
			if w.uid!="": marks[w.uid]=w
	loaded.clear()
	super.restore_checkpoint()
	walls.clear()
	enemies.clear()
	stream(chunk_index(pos.x))
	flight_camera.reset()
	update_camera(0.0)

func draw_environment_wall(w: Dictionary,visible: Rect2) -> bool:
	parallax_art.draw_wall(self,w,visible,zone(w.rect.get_center().x))
	return true

func scenery_ground_at(x: float) -> float:
	# Blend the visual reference across boundaries; never modify physical terrain.
	for i in range(1,BOUNDS.size()-1):
		var edge: float=float(BOUNDS[i])
		var half: float=ParallaxArt.TRANSITION
		if absf(x-edge)<=half:
			return lerpf(terrain_y(edge-half),terrain_y(edge+half),smoothstep(edge-half,edge+half,x))
	return terrain_y(clampf(x,0.0,LENGTH))

func draw_environment_foreground() -> void:
	parallax_art.draw_foreground(self,BOUNDS,flight_y(pos.x),scenery_ground_at(pos.x))

func draw_environment_backdrop(visible: Rect2) -> void:
	# Art reference follows terrain continuously, not a movable platform.
	parallax_art.draw_background(self,BOUNDS,flight_y(pos.x),scenery_ground_at(pos.x))
	if visible.position.x<HOME_RIGHT and visible.end.x>HOME_LEFT:
		parallax_art.draw_home(self,visible,home_ground(),HOME_LEFT,HOME_RIGHT,HOME_HEIGHT)
	for id in mechanisms:
		var m: Dictionary=mechanisms[id]
		var p: Vector2=m.p
		if not visible.grow(1400.0).has_point(p): continue
		match str(m.type):
			"water":
				for j in range(3):
					var q: Vector2=p+Vector2(float(j-1)*470.0,300.0)
					var h: float=float(m.levels[j])*550.0
					draw_rect(Rect2(q+Vector2(-170,100-h),Vector2(340,h)),Color(0.22,0.55,0.69,0.73))
					var valve_id: String=str(id)+"_valve_%d"%j
					var valve: Vector2=Vector2(m.p)+Vector2(float(j-1)*470.0,-560.0)
					var hue: Color=Color("78c3b1") if m.open[j] else Color("d1a77c")
					draw_line(valve,q,hue.darkened(0.22),10)
					draw_arc(valve,58.0,0,TAU,40,hue,3.0,true)
					draw_string(ThemeDB.fallback_font,valve+Vector2(-75,-68),["A > B","B > C","DRENO C"][j],HORIZONTAL_ALIGNMENT_LEFT,-1,20,hue)
					draw_string(ThemeDB.fallback_font,q+Vector2(-48,140),"%d%%"%roundi(float(m.levels[j])*100.0),HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("c4e3e3"))
					if marks.has(valve_id) and mark_alive(valve_id):
						draw_line(valve-Vector2(18,0),valve+Vector2(18,0),hue,3.0,true)
				draw_line(p+Vector2(-470,-560),p+Vector2(470,-560),Color("8da7b1"),12)
			"power":
				for j in range(3):
					var q: Vector2=p+Vector2(float(j-1)*480,-320)
					draw_line(p+Vector2(0,-900),q,Color("a1d5b9") if m.on[j] else Color("585d62"),11)
					draw_string(ThemeDB.fallback_font,q+Vector2(-120,-90),["PRODUCAO 4","REFRIGERACAO 3","ELEVADOR 3"][j],HORIZONTAL_ALIGNMENT_LEFT,-1,24)
				draw_string(ThemeDB.fallback_font,p+Vector2(-100,-950),"FONTE 6",HORIZONTAL_ALIGNMENT_LEFT,-1,32)
			"signal":
				for j in range(3):
					var q: Vector2=signal_point(m,j)
					draw_circle(q,38,Color("cfb57c"))
					var direction: Vector2=(Vector2(m.target)-q).normalized()
					draw_line(q,q+direction*maxf(80.0,900.0-pos.distance_to(q)*0.25),Color(0.9,0.76,0.37,0.7),5)
					draw_arc(q,80+sin(time*3.0+j)*15.0,0,TAU,32,Color("e6c47f"),3)
			"records":
				for j in range(3):
					var q: Vector2=record_point(m,j)
					draw_rect(Rect2(q-Vector2(95,75),Vector2(190,150)),Color("23333d"))
					if m.read.has(j): draw_rect(Rect2(q-Vector2(95,75),Vector2(190,150)),Color("9ab5b1"),false,3)
					if m.order.has(j): draw_string(ThemeDB.fallback_font,q+Vector2(-20,55),str(m.order.find(j)+1),HORIZONTAL_ALIGNMENT_LEFT,-1,24,GOLD)
					draw_string(ThemeDB.fallback_font,q+Vector2(-85,8),["REG. 17 / 08","REG. ?? / 11","REG. ?? / ??"][j],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("c5dad9"))
			"assembly":
				var q: Vector2=p+Vector2(400,-260)
				draw_line(q,q+Vector2(sin(time*2.0)*190,420),Color("c2a47c"),32)
				draw_line(q+Vector2(0,580),q+Vector2(850,580),Color("819099"),35)
	if flood_active and act==5 and absf(pos.x-flood_origin)<6500.0:
		draw_rect(Rect2(visible.position.x,flood_height,visible.size.x,maxf(0.0,visible.end.y-flood_height)),Color(0.18,0.42,0.56,0.35))

func draw_enemy(e) -> void:
	if family(e,"machine_") or family(e,"part_"):
		var p: Vector2=e.pos
		var r: float=e.radius
		var c: Color=Color("c1b6ab") if e.flash>0.0 else Color("8498a2")
		if family(e,"machine_"):
			draw_rect(Rect2(p-Vector2(r*0.7,r*0.65),Vector2(r*1.4,r*1.3)),c)
			draw_circle(p,r*0.42,Color("27343b"))
			draw_arc(p,r+10.0,0,TAU*clampf(e.hp/e.max_hp,0,1),48,GOLD,6)
			var id: String=e.role.trim_prefix("machine_")
			var b: Dictionary=boss_state.get(id,{})
			if not b.is_empty():
				for part in b.parts:
					var a=get_actor(str(part))
					if a!=null: draw_line(p,a.pos,c.darkened(0.1),28)
				if float(b.wind)>0.0:
					if b.attack=="field": draw_arc(p,520,0,TAU,64,BLUE,5)
					else: draw_line(p,p+Vector2(b.aim)*1100.0,Color(1,0.4,0.2,0.35),90)
		else:
			draw_circle(p,r,c)
			draw_circle(p,r*0.4,Color("e4a472"))
		return
	super.draw_enemy(e)
	var field: Dictionary=field_active_role(e)
	if not field.is_empty() and field.kind in ["duel","crossfire"] and e.attack_windup>0.0:
		var reach: float=850.0 if field.kind=="duel" else 330.0
		draw_line(e.pos,e.pos+e.attack_aim*reach,Color(1.0,0.54,0.32,0.42),34.0)
		if field.kind=="crossfire":
			draw_arc(e.pos+e.attack_aim*reach,245.0,0,TAU,40,Color("e7a07d"),3.0)
	if family(e,"route_relay") or family(e,"route_survey"):
		draw_arc(e.pos,70.0+sin(time*6.0)*15.0,0,TAU,32,Color(0.48,0.83,0.92,0.6),3)
	elif family(e,"route_cargo"):
		draw_rect(Rect2(e.pos+Vector2(-42,24),Vector2(84,48)),Color("b69e76"))
	elif family(e,"route_tech"):
		var key: String=route_key_for(e.role)
		if operations.has(key):
			var target=get_actor(str(operations[key].primary))
			if target!=null and target.pos.distance_to(e.pos)<160.0:
				draw_line(e.pos,target.pos,Color("9ad9be"),5)

func draw_field_sites(visible: Rect2) -> void:
	for i in range(FIELD_SITES.size()):
		var key: String=field_key(i)
		var op: Dictionary=operations.get(key,{})
		if op.is_empty() or op.result not in ["unvisited","active"]: continue
		var p: Vector2=op.origin
		if not visible.grow(500.0).has_point(p) and not (op.kind=="cargo" and visible.grow(500.0).has_point(Vector2(op.last))): continue
		var tint:=Color("86c4cc")
		if op.kind=="balance":
			var angle: float=clampf((float(op.left)-float(op.right))*0.11,-0.25,0.25)
			var span: Vector2=Vector2(310,0).rotated(angle)
			draw_line(p-span,p+span,Color("97a3ac"),12)
			draw_line(p+Vector2(0,-320),p,Color("9caab1"),9)
			draw_string(ThemeDB.fallback_font,p+Vector2(-300,-245),"CARGA %d"%int(op.left),HORIZONTAL_ALIGNMENT_LEFT,-1,24,tint)
			draw_string(ThemeDB.fallback_font,p+Vector2(160,-245),"CONTRAPESO %d"%int(op.right),HORIZONTAL_ALIGNMENT_LEFT,-1,24,tint)
		elif op.kind=="flow":
			for j in range(2):
				var q: Vector2=p+Vector2(-205.0 if j==0 else 205.0,230.0)
				var level: float=float(op.levels[j])*380.0
				draw_rect(Rect2(q+Vector2(-155,100-level),Vector2(310,level)),Color(0.2,0.54,0.68,0.75))
				draw_line(q+Vector2(-155,100-125),q+Vector2(155,100-125),Color("b0d9dc"),3)
			for j in range(3):
				var q: Vector2=p+Vector2(float(j-1)*210,-330)
				draw_line(q,q+Vector2(0,430),BLUE if op.open[j] else Color("647986"),7)
				draw_string(ThemeDB.fallback_font,q+Vector2(-70,-65),["ENTRADA","TRANSFERENCIA","DRENO"][j],HORIZONTAL_ALIGNMENT_LEFT,-1,20,tint)
		elif op.kind=="circuit":
			for j in range(3):
				var q: Vector2=p+Vector2(float(j-1)*220,-190)
				var hue: Color=Color("b9da9c") if op.on[j] else Color("697783")
				draw_line(p+Vector2(0,-390),q,hue,8)
				draw_string(ThemeDB.fallback_font,q+Vector2(-75,-65),["DEFESA","ACESSO","FRIO"][j]+" "+str(op.costs[j]),HORIZONTAL_ALIGNMENT_LEFT,-1,20,hue)
			draw_string(ThemeDB.fallback_font,p+Vector2(-80,-420),"FONTE "+str(op.supply),HORIZONTAL_ALIGNMENT_LEFT,-1,25,tint)
			if marks.has(key+"_emergency"):
				var emergency: Rect2=marks[key+"_emergency"].rect
				if marks[key+"_emergency"].alive:
					draw_string(ThemeDB.fallback_font,emergency.position+Vector2(-30,-12),"EMERGENCIA",HORIZONTAL_ALIGNMENT_LEFT,-1,18,GOLD)
			if zone(p.x)==3:
				draw_string(ThemeDB.fallback_font,p+Vector2(-180,-455),"MANUTENCAO | DESVIO AUXILIAR",HORIZONTAL_ALIGNMENT_LEFT,-1,20,tint)
		elif op.kind=="trace":
			for j in range(2):
				var q: Vector2=field_trace_point(op,j)
				var color: Color=Color("6fbb8d") if op.observations[j] else tint
				draw_rect(Rect2(q-Vector2(36,24),Vector2(72,48)),Color("25343d"))
				draw_arc(q,44.0+sin(time*3.0+j)*6.0,0,TAU,30,color,4)
		elif op.kind=="cache":
			draw_rect(Rect2(p-Vector2(65,50),Vector2(130,100)),Color("293942"))
			draw_rect(Rect2(p-Vector2(55,40),Vector2(110,80)),tint,false,3)
			draw_line(p+Vector2(-40,-12),p+Vector2(40,-12),tint,3)
		elif op.kind=="junction":
			for j in range(2):
				var q: Vector2=p+Vector2(-240.0 if j==0 else 240.0,-170.0)
				var color: Color=Color("5f646b") if disconnected(key+"_fuse%d"%j) else Color("c0d68d")
				draw_line(p+Vector2(0,-380),q,color,8)
				draw_string(ThemeDB.fallback_font,q+Vector2(-82,-65),["DEFESA 3","ACESSO 3"][j],HORIZONTAL_ALIGNMENT_LEFT,-1,21,color)
			draw_string(ThemeDB.fallback_font,p+Vector2(-60,-405),"FONTE 4",HORIZONTAL_ALIGNMENT_LEFT,-1,25,tint)
			draw_string(ThemeDB.fallback_font,p+Vector2(-95,285),"DESVIO TECNICO",HORIZONTAL_ALIGNMENT_LEFT,-1,17,tint)
		elif op.kind=="press":
			draw_string(ThemeDB.fallback_font,p+Vector2(-350,-420),"MOTOR",HORIZONTAL_ALIGNMENT_LEFT,-1,19,tint)
			draw_line(p+Vector2(-305,-260),p+Vector2(-110,-310),tint,6)
		elif op.kind=="fall" and not op.released:
			draw_line(p+Vector2(0,-650),p+Vector2(0,-520),Color("9ca4ae"),8)
		elif op.kind=="cargo" and op.dead.has(str(op.get("primary",""))):
			var q: Vector2=op.last
			draw_rect(Rect2(q-Vector2(28,20),Vector2(56,40)),Color("33434d"))
			draw_arc(q,54.0+sin(time*4.0)*7.0,0,TAU,32,GOLD,4)

func _draw() -> void:
	super._draw()
	if not product_ready: return
	draw_set_transform(sd_draw_offset(),0,Vector2.ONE*sd_draw_scale())
	draw_field_sites(render_world_bounds())
	if not completed_missions.has(0):
		var trace: Vector2=home_trace_point()
		if render_world_bounds().grow(120.0).has_point(trace):
			draw_circle(trace,16,Color("91cbd6"))
			draw_arc(trace,35.0+sin(time*5.0)*8.0,0,TAU,32,Color("bce3e7"),3)
			draw_string(ThemeDB.fallback_font,trace+Vector2(-45,60),"SINAL",HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("bce3e7"))
	if act==4 and mechanism_done("power") and not factory_access:
		var access: Vector2=Vector2(mechanisms["power"].p)+Vector2(1400,0)
		if render_world_bounds().grow(100.0).has_point(access):
			draw_arc(access,90.0,0,TAU,40,Color("8bc8a6"),5)
			draw_string(ThemeDB.fallback_font,access+Vector2(-100,-105),"SAIDA TECNICA",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("b5d8c3"))
	if act==7 and boss_won:
		var terminal: Vector2=point(340450.0)
		if render_world_bounds().grow(200).has_point(terminal):
			draw_rect(Rect2(terminal-Vector2(150,110),Vector2(300,220)),Color("223641"))
			draw_rect(Rect2(terminal-Vector2(135,95),Vector2(270,190)),Color("8db5ad"),false,5)
			draw_string(ThemeDB.fallback_font,terminal+Vector2(-110,-30),"CHARLIE / 07",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("ddeae1"))
			draw_string(ThemeDB.fallback_font,terminal+Vector2(-110,10),"DATA: ANTES DO NASCIMENTO",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ddeae1"))
			draw_string(ThemeDB.fallback_font,terminal+Vector2(-110,45),"DESTINO: INSTALACAO 02",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("ddeae1"))
	if operations.has("trail") and float(operations["trail"].left)>0.0:
		var p: Vector2=operations["trail"].p
		if render_world_bounds().grow(400.0).has_point(p):
			for j in range(3): draw_line(p+Vector2(-160+j*95,-20),p+Vector2(-100+j*95,0),Color("e9c57d"),4)
	for i in range(SECRET_X.size()):
		if known_secrets.has(i): continue
		var p: Vector2=point(float(SECRET_X[i]),-500.0 if i!=0 else -360.0)
		if render_world_bounds().has_point(p): draw_circle(p,14,Color("e6c888"))
	draw_set_transform(Vector2.ZERO)
	if not finished:
		var target: Vector2=objective_target()
		var screen_target: Vector2=sd_world_to_screen(target)
		var size: Vector2=screen_size()
		var safe: Rect2=Rect2(Vector2(35,155),Vector2(maxf(1.0,size.x-70),maxf(1.0,size.y-300)))
		if safe.has_point(screen_target) and target.distance_to(pos)>95.0:
			var hue:=Color(0.9,0.78,0.55,0.8)
			draw_arc(screen_target,20.0+sin(time*3.0)*3.0,0,TAU,32,hue,2.0)
		elif not safe.has_point(screen_target):
			var at: Vector2=screen_target.clamp(safe.position,safe.end)
			var direction: Vector2=(screen_target-at).normalized()
			draw_line(at-direction*15.0,at+direction*8.0,Color("e4c88e"),3)
			draw_circle(at,5,Color("e4c88e"))
			draw_string(ThemeDB.fallback_font,at+Vector2(-36,-12),"%d u"%roundi(pos.distance_to(target)),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e4c88e"))
	if not finished:
		var focus: int=field_focus()
		if focus>=0:
			var q: Vector2=sd_world_to_screen(field_focus_point(focus))
			var screen: Vector2=screen_size()
			var margin: Rect2=Rect2(Vector2(42,120),Vector2(maxf(1.0,screen.x-84),maxf(1.0,screen.y-240)))
			var at: Vector2=q.clamp(margin.position,margin.end)
			draw_arc(at,13.0,0,TAU,24,Color("86c4cc"),3)
			if not margin.has_point(q):
				draw_line(at,at+(q-at).normalized()*13.0,Color("86c4cc"),3)
			draw_string(ThemeDB.fallback_font,at+Vector2(-32,-20),"ATIVIDADE",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("86c4cc"))
	if story_left>0.0 and not finished:
		var s: Vector2=screen_size()
		draw_rect(Rect2(s.x*0.15,s.y*0.69,s.x*0.70,43),Color(0.03,0.06,0.09,0.80))
		draw_string(ThemeDB.fallback_font,Vector2(s.x*0.17,s.y*0.69+28),story_text,HORIZONTAL_ALIGNMENT_LEFT,s.x*0.66,19,Color("e5e6de"))
