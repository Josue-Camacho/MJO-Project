class_name StarCatcherStory
extends RefCounted
## Story mode campaign definitions: 4 galaxies x 10 independent, distinct levels, boss stats, and themes.

const MECHANIC_LABELS := {
	"normal": "SECTOR ESTÁNDAR",
	"narrow": "CORREDOR ESTRECHO",
	"no_shield": "SIN ESCUDOS",
	"bonus_stars": "BONIFICACIÓN: SOLO ESTRELLAS",
	"fog": "NEBLINA CÓSMICA",
	"meteor_rain": "LLUVIA DE METEORITOS",
	"fast_wind": "VIENTO SOLAR",
	"hyper_speed": "HIPERVELOCIDAD",
	"gold_rush": "FIEBRE DORADA",
	"boss": "COMBATE DE JEFE",
}

const GALAXIES: Array[Dictionary] = [
	{
		"index": 0,
		"roman": "I",
		"name": "Nebulosa Solara",
		"boss_id": "asteroid_titan",
		"boss_name": "TITÁN ASTEROIDE",
		"boss_subtitle": "COLOSO DE MAGMA Y ROCA",
		"boss_hp": 36,
		"reward_first": 12,
		"reward_repeat": 4,
		"briefing": "¡Comandante Nova listo! Elige un sector en el mapa estelar y avanza hasta el Titán Asteroide.",
		"victory": "¡Nebulosa despejada! Rumbo al Cúmulo Carmesí.",
		"bg_top": Color("070a1c"),
		"bg_mid": Color("0f1433"),
		"bg_bot": Color("171c42"),
		"nebula_1": Color(0.24, 0.18, 0.56, 0.18),
		"nebula_2": Color(0.12, 0.36, 0.62, 0.14),
		"nebula_3": Color(0.38, 0.16, 0.48, 0.12),
		"accent": Color("38bdf8"),
		"levels": [
			{"name": "Órbita de Entrada", "goal": 35, "mechanic": "normal", "desc": "Sector inicial equilibrado para calentar motores."},
			{"name": "Cinturón de Polvo", "goal": 40, "mechanic": "fast_wind", "desc": "Vientos solares desvían la trayectoria lateral."},
			{"name": "Paso de los Cráteres", "goal": 42, "mechanic": "narrow", "desc": "Murallas de asteroides estrechan el corredor."},
			{"name": "Lluvia de Estrellas", "goal": 50, "mechanic": "bonus_stars", "desc": "¡Sin rocas! Atrapa una lluvia pura de estrellas."},
			{"name": "Banco de Bruma", "goal": 45, "mechanic": "fog", "desc": "La neblina cósmica oculta la zona superior."},
			{"name": "Sector Desprotegido", "goal": 48, "mechanic": "no_shield", "desc": "Los escudos no aparecen en este sector."},
			{"name": "Frente de Meteoros", "goal": 52, "mechanic": "meteor_rain", "desc": "Oleada densa y rápida de meteoritos."},
			{"name": "Pulso Dorado", "goal": 58, "mechanic": "gold_rush", "desc": "Abundan las estrellas doradas entre rocas veloces."},
			{"name": "Corredor Turbo", "goal": 55, "mechanic": "hyper_speed", "desc": "Caída acelerada antes de llegar al jefe."},
			{"name": "Trono del Titán", "goal": 22, "mechanic": "boss", "desc": "El Titán Asteroide custodia la salida."},
		],
	},
	{
		"index": 1,
		"roman": "II",
		"name": "Cúmulo Carmesí",
		"boss_id": "solar_dragon",
		"boss_name": "DRAGÓN SOLAR",
		"boss_subtitle": "BESTIA DE FUEGO ESTELAR",
		"boss_hp": 46,
		"reward_first": 16,
		"reward_repeat": 5,
		"briefing": "Calor extremo en 10 sectores ardientes. El Dragón Solar aguarda en el núcleo del cúmulo.",
		"victory": "¡Excelente vuelo! El sector carmesí es seguro.",
		"bg_top": Color("1a060b"),
		"bg_mid": Color("2e0b14"),
		"bg_bot": Color("47151c"),
		"nebula_1": Color(0.75, 0.16, 0.18, 0.18),
		"nebula_2": Color(0.82, 0.38, 0.08, 0.14),
		"nebula_3": Color(0.48, 0.09, 0.24, 0.14),
		"accent": Color("fb7185"),
		"levels": [
			{"name": "Puerta Carmesí", "goal": 40, "mechanic": "normal", "desc": "Adéntrate en el cúmulo rojo."},
			{"name": "Corriente Térmica", "goal": 45, "mechanic": "fast_wind", "desc": "Ráfagas solares cruzan el sector."},
			{"name": "Desfiladero Ígneo", "goal": 48, "mechanic": "narrow", "desc": "Pasillo angosto entre rocas ardientes."},
			{"name": "Humo Volcánico", "goal": 50, "mechanic": "fog", "desc": "Ceniza y neblina cubren el radar."},
			{"name": "Fulgor Dorado", "goal": 60, "mechanic": "bonus_stars", "desc": "¡Bonificación de estrellas sin meteoritos!"},
			{"name": "Zona de Chispas", "goal": 52, "mechanic": "no_shield", "desc": "Escudos desactivados por radiación."},
			{"name": "Avalancha Roja", "goal": 56, "mechanic": "meteor_rain", "desc": "Oleada densa de meteoritos."},
			{"name": "LLamarada Veloz", "goal": 58, "mechanic": "hyper_speed", "desc": "Velocidad extrema en caída libre."},
			{"name": "Tesoro de Brasas", "goal": 62, "mechanic": "gold_rush", "desc": "Estrellas doradas de alto valor."},
			{"name": "Nido del Dragón", "goal": 25, "mechanic": "boss", "desc": "Enfrenta al Dragón Solar."},
		],
	},
	{
		"index": 2,
		"roman": "III",
		"name": "Abismo Esmeralda",
		"boss_id": "quantum_sentinel",
		"boss_name": "CENTINELA CUÁNTICO",
		"boss_subtitle": "ARQUITECTO DEL HIPERESPACIO",
		"boss_hp": 56,
		"reward_first": 20,
		"reward_repeat": 6,
		"briefing": "Anomalías cuánticas en los 10 sectores del abismo. Prepárate para el Centinela Cuántico.",
		"victory": "¡Núcleo neutralizado! Ya casi llegamos al Imperio.",
		"bg_top": Color("041714"),
		"bg_mid": Color("082b24"),
		"bg_bot": Color("0d4237"),
		"nebula_1": Color(0.06, 0.62, 0.45, 0.18),
		"nebula_2": Color(0.08, 0.48, 0.56, 0.14),
		"nebula_3": Color(0.20, 0.68, 0.38, 0.11),
		"accent": Color("34d399"),
		"levels": [
			{"name": "Umbral Cuántico", "goal": 45, "mechanic": "normal", "desc": "Estabilidad inicial en el abismo."},
			{"name": "Niebla de Plasma", "goal": 50, "mechanic": "fog", "desc": "Nubes verdes ocultan la caída."},
			{"name": "Brecha Estrecha", "goal": 52, "mechanic": "narrow", "desc": "Barreras de energía reducen el ancho."},
			{"name": "Vórtice de Luz", "goal": 65, "mechanic": "bonus_stars", "desc": "¡Sector de bonificación estelar!"},
			{"name": "Deriva Magnética", "goal": 55, "mechanic": "fast_wind", "desc": "Fuerte deriva lateral en el campo."},
			{"name": "Falla Sin Escudo", "goal": 58, "mechanic": "no_shield", "desc": "Sin escudos disponibles."},
			{"name": "Enjambre Lítico", "goal": 60, "mechanic": "meteor_rain", "desc": "Lluvia continua de asteroides."},
			{"name": "Salto Cuántico", "goal": 62, "mechanic": "hyper_speed", "desc": "Objetos a hipervelocidad."},
			{"name": "Prisma Dorado", "goal": 68, "mechanic": "gold_rush", "desc": "Destellos dorados entre meteoros."},
			{"name": "Cámara del Centinela", "goal": 28, "mechanic": "boss", "desc": "El Centinela Cuántico activa sus anillos."},
		],
	},
	{
		"index": 3,
		"roman": "IV",
		"name": "Imperio Nébula",
		"boss_id": "void_emperor",
		"boss_name": "EMPERADOR VACÍO",
		"boss_subtitle": "SOBERANO DE LA OSCURIDAD",
		"boss_hp": 70,
		"reward_first": 30,
		"reward_repeat": 8,
		"briefing": "La campaña final, Comandante Nova. Conquista los 10 sectores imperiales y derrota al Emperador Vacío.",
		"victory": "¡La galaxia es libre gracias a ti, Comandante Nova!",
		"bg_top": Color("0b0517"),
		"bg_mid": Color("1b0b33"),
		"bg_bot": Color("2a114a"),
		"nebula_1": Color(0.58, 0.18, 0.85, 0.20),
		"nebula_2": Color(0.85, 0.58, 0.10, 0.13),
		"nebula_3": Color(0.32, 0.12, 0.58, 0.16),
		"accent": Color("c084fc"),
		"levels": [
			{"name": "Frontera Imperial", "goal": 50, "mechanic": "normal", "desc": "Entrando en territorio del Imperio."},
			{"name": "Tormenta del Vacío", "goal": 55, "mechanic": "meteor_rain", "desc": "Bombardeo pesado de meteoritos."},
			{"name": "Pasillo de Obsidiana", "goal": 58, "mechanic": "narrow", "desc": "Murallas espaciales cierran los lados."},
			{"name": "Bruma Oscura", "goal": 60, "mechanic": "fog", "desc": "Neblina densa en todo el sector."},
			{"name": "Tesoro Imperial", "goal": 75, "mechanic": "bonus_stars", "desc": "¡Lluvia dorada de bonificación!"},
			{"name": "Sector Anulado", "goal": 62, "mechanic": "no_shield", "desc": "Sin escudos: pura precisión."},
			{"name": "Vientos del Abismo", "goal": 65, "mechanic": "fast_wind", "desc": "Fuertes ráfagas laterales."},
			{"name": "Velocidad Luz", "goal": 68, "mechanic": "hyper_speed", "desc": "Caída a máxima velocidad."},
			{"name": "Corona Estelar", "goal": 72, "mechanic": "gold_rush", "desc": "Estrellas doradas antes del trono."},
			{"name": "Salón del Emperador", "goal": 30, "mechanic": "boss", "desc": "Batalla final contra el Emperador Vacío."},
		],
	},
]


static func get_galaxy(index: int) -> Dictionary:
	return GALAXIES[clampi(index, 0, GALAXIES.size() - 1)]


static func get_level_count(galaxy_index: int) -> int:
	return get_galaxy(galaxy_index)["levels"].size()


static func get_level(galaxy_index: int, level_index: int) -> Dictionary:
	var levels: Array = get_galaxy(galaxy_index)["levels"]
	return levels[clampi(level_index, 0, levels.size() - 1)]


static func get_mechanic_label(mechanic: String) -> String:
	return str(MECHANIC_LABELS.get(mechanic, "SECTOR"))


static func count() -> int:
	return GALAXIES.size()
