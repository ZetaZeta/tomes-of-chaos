class_name BookNames
extends RefCounted
## Names for generated spell books.  A name is built from a title pattern, the book's form (by top level), and words drawn
## from what the book contains (its dominant themes) or, failing that, its school.  Patterns are grouped by feel so a
## run of offers does not read as "X of Y" over and over; two books never share a topic word while one is owned or offered.

# ------------------------------------------------------------------ forms: what kind of book it is, humbler to grander
const FORMS := {
	1: ["Scrap", "Primer", "Pamphlet", "Jottings", "Notes", "Crib Sheet", "Chapbook", "Leaflet", "Sampler", "Broadsheet",
		"Hornbook", "Scribbles", "Workbook", "Pocket Notes", "Cheat Sheet", "Penny Dreadful", "Lesson Book", "Starter"],
	2: ["Handbook", "Folio", "Notebook", "Manual", "Pocket Guide", "Almanac", "Field Guide", "Journal", "Ledger", "Casebook",
		"Miscellany", "Commonplace Book", "Practicum", "Vade Mecum", "Companion", "Digest", "Reader", "Workshop Notes"],
	3: ["Codex", "Treatise", "Grimoire", "Compendium", "Lexicon", "Anthology", "Formulary", "Gazetteer", "Canon", "Concordance",
		"Principia", "Dissertation", "Syllabus", "Collection", "Atlas", "Bestiary", "Chronicle", "Register"],
	4: ["Grand Codex", "Great Grimoire", "Tome", "Opus", "Archive", "Atlas Maior", "Summa", "Thesaurus", "Library", "Folio Maximum",
		"Encyclopedia", "Testament", "Cyclopedia", "Heptateuch", "Reliquary", "Great Work"],
	5: ["Forbidden Tome", "Arcanum", "Apocrypha", "Black Grimoire", "Magnum Opus", "Last Testament", "Sealed Codex", "Unholy Folio",
		"Grand Arcanum", "Book Without End", "Chained Tome", "Dread Compendium", "Lost Principia", "Final Word", "Oubliette Codex"],
}

# ------------------------------------------------------------------ adjectives by standing of the book
const ADJ_TIER := {
	1: ["Dog-Eared", "Water-Stained", "Hasty", "Borrowed", "Well-Thumbed", "Scribbled", "Student's", "Cheap", "Crumpled",
		"Ink-Blotted", "Torn", "Pocket-Sized", "Cheerful", "Rushed", "Secondhand", "Humble"],
	2: ["Practical", "Handy", "Annotated", "Weathered", "Working", "Plain", "Sensible", "Travelling", "Trusty", "Marked-Up",
		"Field-Tested", "Wire-Bound", "Patched", "Familiar", "Folded"],
	3: ["Illuminated", "Leather-Bound", "Collected", "Curious", "Learned", "Esoteric", "Careful", "Cross-Referenced", "Ornate",
		"Scholarly", "Detailed", "Gilt-Edged", "Peculiar", "Bound"],
	4: ["Gilded", "Venerable", "Unabridged", "Hallowed", "Great", "Grand", "Exhaustive", "Eminent", "Lauded", "Weighty",
		"Storied", "Imperial", "Peerless", "Mighty"],
	5: ["Forbidden", "Black", "Sealed", "Chained", "Last", "Unholy", "Blood-Inked", "Lost", "Nameless", "Accursed", "Hidden",
		"Unspeakable", "Final", "Dread", "Buried"],
}

# ------------------------------------------------------------------ topics: nouns, by theme of the contents
const THEME_TOPICS := {
	"fire": ["Embers", "Cinders", "Flame", "Brimstone", "the Pyre", "Ash", "Kindling", "Sparks", "Smoke", "the Furnace", "Wildfire",
		"Scorch Marks", "the Bonfire", "Searing Things", "Soot", "Molten Things"],
	"cold": ["Frost", "Rime", "Winter", "Hoarfrost", "the Long Night", "Icicles", "Snowfall", "Stillness", "Glaciers", "the Thaw",
		"Chill", "Frozen Breath", "Sleet", "Ice and Silence", "Numbness"],
	"elec": ["Thunder", "Lightning", "Static", "Tempests", "Storm-Fronts", "Sparks and Wires", "the Squall", "Thunderheads",
		"Bright Fury", "Arcing Light", "the Grounded", "Forked Light"],
	"force": ["Force", "Impact", "Raw Power", "Havoc", "Blunt Truths", "Hammers", "Shockwaves", "Momentum", "Breaking Things",
		"Concussion", "Hard Knocks", "Pressure", "Collisions"],
	"acid": ["Acids", "Vials", "Corrosion", "Residue", "Solvents", "Etching", "Bitter Draughts", "Slow Dissolving", "Reagents",
		"Eaten Metal", "Sour Chemistry", "Fumes"],
	"poison": ["Poisons", "Venom", "Rot", "Toxins", "Blight", "Nightshade", "Fangs", "Slow Deaths", "Bitter Roots", "Foul Air",
		"Antidotes and Otherwise", "Spoilage", "Mould"],
	"necro": ["Graves", "Dread", "the Cold Dead", "Last Breaths", "Bones", "the Ossuary", "Wakes", "Funeral Rites", "Shrouds",
		"Marrow", "Hollow Things", "the Undying", "Crypts", "Grave-Dirt"],
	"holy": ["Light", "Mercy", "Judgement", "Blessings", "Sanctity", "Vows", "Dawn", "Clean Hands", "Absolution", "Radiance",
		"the Faithful", "Candlelight", "Grace", "Penance"],
	"summon": ["Servants", "Summoning", "Bound Things", "the Menagerie", "Pacts", "Visitors", "Calling", "Familiars", "Retainers",
		"Strange Company", "Contracts", "the Kennel", "Borrowed Hands", "Guests From Elsewhere", "Companions"],
	"heal": ["Mending", "Recovery", "Vigour", "Bandages", "Convalescence", "Salves", "Second Wind", "Knitting Bone", "Restoration",
		"Tonics", "Gentle Remedies", "the Infirmary", "Rest"],
	"move": ["Distance", "Thresholds", "Elsewhere", "Waypoints", "Short Roads", "Doors", "Crossings", "Leaps", "Wayfinding",
		"Vanishing", "Swift Feet", "Shortcuts", "Departures", "Places Between"],
	"terrain": ["Stone and Water", "Ground", "Barriers", "Shifting Places", "Walls", "Earthworks", "Landscapes", "Foundations",
		"Rubble", "the Lay of the Land", "Floors and Ceilings", "Fortifications", "Mud and Masonry"],
	"hex": ["Hexes", "Wills", "Compulsion", "Snares", "Curses", "Fetters", "Bad Luck", "Small Cruelties", "Spite", "Binding Words",
		"Obedience", "Whispers", "Tangled Minds", "Doubts", "Ill Wishes"],
	"ward": ["Wards", "Aegis", "Seals", "Sanctuary", "Shields", "Safe Rooms", "Bulwarks", "Protection", "Sigils", "Held Doors",
		"the Hardened", "Guards and Glyphs", "Turned Blows", "Refuge"],
}

# stems for compounds ("Cinder Codex")
const THEME_STEMS := {
	"fire": ["Ember", "Cinder", "Ash", "Pyre", "Flame", "Brimstone", "Blaze", "Scorch"],
	"cold": ["Frost", "Rime", "Winter", "Glacier", "Hoar", "Sleet", "Icicle"],
	"elec": ["Thunder", "Storm", "Bolt", "Spark", "Gale", "Tempest"],
	"force": ["Hammer", "Impact", "Quake", "Havoc", "Anvil", "Fist"],
	"acid": ["Vitriol", "Etch", "Reagent", "Solvent", "Corrode"],
	"poison": ["Venom", "Nightshade", "Fang", "Blight", "Rot", "Toxin"],
	"necro": ["Grave", "Bone", "Crypt", "Shroud", "Marrow", "Ossuary", "Wake"],
	"holy": ["Dawn", "Halo", "Vow", "Candle", "Grace", "Censer"],
	"summon": ["Familiar", "Pact", "Leash", "Kennel", "Servant", "Menagerie"],
	"heal": ["Salve", "Tonic", "Mend", "Balm", "Stitch"],
	"move": ["Waypoint", "Threshold", "Leap", "Vanish", "Crossing", "Doorway"],
	"terrain": ["Stone", "Mortar", "Rampart", "Bedrock", "Quarry", "Foundation"],
	"hex": ["Hex", "Snare", "Fetter", "Curse", "Spite", "Thorn"],
	"ward": ["Ward", "Seal", "Aegis", "Bulwark", "Glyph", "Sanctum"],
}

const THEME_ADJ := {
	"fire": ["Smouldering", "Kindled", "Scorched", "Ember-Bound", "Blazing", "Charred", "Ashen", "Infernal", "Singed"],
	"cold": ["Frostbitten", "Glacial", "Rimed", "Wintry", "Numbing", "Frozen", "Bitter", "Pale"],
	"elec": ["Crackling", "Thunderous", "Static-Charged", "Stormborn", "Humming", "Sparking"],
	"force": ["Crushing", "Resounding", "Brutal", "Heavy", "Unyielding", "Percussive"],
	"acid": ["Caustic", "Etched", "Pitted", "Sour", "Corrosive", "Stained"],
	"poison": ["Venomous", "Bitter", "Noxious", "Blighted", "Fanged", "Rotten"],
	"necro": ["Grave-Cold", "Hollow", "Bone-White", "Mortuary", "Shrouded", "Sepulchral", "Undying"],
	"holy": ["Radiant", "Blessed", "Consecrated", "Gentle", "Anointed", "Candle-Lit"],
	"summon": ["Crowded", "Restless", "Bound", "Conjured", "Teeming", "Obedient"],
	"heal": ["Soothing", "Restorative", "Gentle", "Warm", "Balmy", "Stitched"],
	"move": ["Fleeting", "Swift", "Wandering", "Slipping", "Roaming", "Far-Travelled"],
	"terrain": ["Rooted", "Weathered", "Granite", "Mortared", "Earthen", "Steady"],
	"hex": ["Spiteful", "Twisted", "Whispering", "Malicious", "Tangled", "Sly"],
	"ward": ["Warded", "Stalwart", "Sealed", "Unbroken", "Vigilant", "Shielded"],
}

# ------------------------------------------------------------------ fallback topics by school
const SCHOOL_TOPICS := {
	"evocation": ["Force", "Invocation", "Arcane Might", "Raw Power", "Blasting", "Radiance", "Impact", "Pure Energy", "Havoc",
		"Wild Magic", "Bright Fury", "Commanded Light", "Directed Will", "Bolts and Beams"],
	"pyromancy": ["Embers", "Cinders", "Flame", "Ash", "Smoke", "Brimstone", "Sparks", "Kindling", "the Pyre", "Heat", "the Hearth",
		"Wildfire", "Burning Questions", "Char"],
	"cryomancy": ["Frost", "Rime", "Winter", "Glaciers", "Hoarfrost", "Stillness", "Icicles", "the Long Night", "Snowfall", "Chill",
		"Frozen Hours", "the Thaw", "White Silence", "Cold Comfort"],
	"storm": ["Thunder", "Gales", "Tempests", "Lightning", "the Squall", "Static", "Stormfronts", "Cloudbreak", "Whirlwinds",
		"High Winds", "Rain and Ruin", "Skyfall", "Weathering"],
	"necromancy": ["Graves", "Bones", "Dread", "the Ossuary", "Whispers", "Rot", "Shades", "the Cold Dead", "Last Breaths",
		"Wakes", "Hollow Rites", "the Undying", "Shrouds", "Dust"],
	"conjuration": ["Servants", "Summoning", "Gates", "Calling", "Bound Things", "the Menagerie", "Visitors", "Contracts", "Pacts",
		"Strange Company", "Arrivals", "Borrowed Hands", "Doorways"],
	"abjuration": ["Wards", "Barriers", "Sigils", "Seals", "Aegis", "Warding", "Shields", "Banishment", "Sanctuary", "Refusal",
		"Safe Passage", "Locked Doors", "Turned Blows", "Bulwarks"],
	"illusion": ["Mirrors", "Shadows", "Smoke", "Glamours", "Phantasms", "Mirage", "Veils", "Masks", "Deceit", "Half-Truths",
		"Doubles", "Misdirection", "Fancies", "Things Not There"],
	"enchantment": ["Wills", "Whispers", "Charm", "Dominion", "Puppets", "Compulsion", "Silver Tongues", "Obedience", "Moods",
		"Suggestion", "Gentle Coercion", "Borrowed Minds", "Favours"],
	"divination": ["Omens", "Secrets", "Foresight", "Oracles", "Far Sight", "Fate", "Auspices", "Hidden Things", "Stars", "Portents",
		"Second Sight", "What Comes Next", "Lost Knowledge", "Bones and Entrails"],
	"transmutation": ["Change", "Becoming", "Shapes", "Alteration", "Quicksilver", "Metamorphosis", "Flux", "Substance",
		"Transformation", "Other Bodies", "Gold and Lead", "Reshaping", "Second Skins"],
	"nature": ["Thorns", "the Wild", "Roots", "the Hunt", "Beasts", "Greenwood", "Seasons", "Moss", "Claws", "Tooth and Claw",
		"Old Growth", "the Understory", "Bramble", "Hedgerows"],
}

# ------------------------------------------------------------------ who wrote it
const OWNERS := ["Maldrec", "Old Hessa", "Orsolya the Grey", "Brother Calloway", "Vexil", "Thessaly", "Idris Marl", "Quill",
	"Ambrose Voll", "Mother Ketteridge", "Dunmore", "Sister Ilvane", "The Hollow Abbot", "Corvane", "Yselde", "Fenwick Pale",
	"Baldric the Unlucky", "Nimue Ashgrove", "Tolliver Crane", "Lady Marrowgast", "Grimsby", "Pettibone", "Aurelian Kest",
	"Odalys", "Wren the Tinker", "Sorrel Dray", "The Third Archivist", "Magister Ombra", "Halloran", "Bess Quickfinger",
	"Ulric Vane", "Dame Hargrove", "Peregrine Thorne", "Zephyra", "Master Oakes", "Isolde Fenn", "Gorvald", "The Drowned Scholar",
	"Tamsin Reed", "Cassimir", "Lord Everdeep", "Marigold Finch", "Brannoch", "Hespera"]

const AUDIENCES := ["Beginners", "the Careless", "the Desperate", "Apprentices", "the Impatient", "the Unwise", "Fools",
	"the Overconfident", "Idle Hands", "Students", "the Hurried", "Cowards", "Heroes in a Hurry", "the Curious"]

const NUMBERS := ["Three", "Five", "Seven", "Nine", "Twelve", "Thirteen", "Twenty", "Forty", "One Hundred"]

# ------------------------------------------------------------------ patterns: [id, min tier, max tier, template]
# {F} form  {T} topic  {T2} second topic  {S} stem  {A} adjective  {O} owner  {Z} audience  {N} number
const PATTERNS := [
	["of", 1, 5, "{F} of {T}"],
	["of2", 2, 5, "{F} of {T} and {T2}"],
	["adj", 1, 5, "The {A} {F}"],
	["adjt", 1, 5, "{A} {T}"],
	["adjft", 2, 5, "The {A} {F} of {T}"],
	["owner", 1, 5, "{O}'s {F}"],
	["ownert", 2, 5, "{O}'s {F} of {T}"],
	["ownerm", 1, 3, "{O}'s Marginalia on {T}"],
	["stem", 1, 5, "{S} {F}"],
	["stemo", 3, 5, "The {S} {F}"],
	["on", 1, 3, "{F} on {T}"],
	["for", 1, 2, "{T} for {Z}"],
	["lessons", 1, 2, "{N} Lessons in {T}"],
	["rules", 2, 3, "{N} Rules of {T}"],
	["short", 2, 4, "A Short Treatise on {T}"],
	["art", 3, 5, "The Art of {T}"],
	["secrets", 3, 5, "Secrets of {T}"],
	["conc", 3, 4, "Concerning {T}"],
	["collected", 2, 4, "Collected {T}"],
	["praise", 2, 4, "In Praise of {T}"],
	["against", 3, 5, "Against {T}"],
	["unabr", 4, 5, "{T}, Unabridged"],
	["last", 4, 5, "The Last Word on {T}"],
	["hymns", 3, 5, "Hymns to {T}"],
	["fall", 5, 5, "The Fall of {T}"],
	["dial", 3, 4, "Dialogues on {T}"],
	["taming", 3, 5, "The Taming of {T}"],
	["unspoken", 5, 5, "{T}, and Other Unspoken Things"],
	["idle", 1, 2, "Idle Thoughts on {T}"],
	["practical", 1, 3, "Practical {T}"],
	["advanced", 4, 5, "Advanced {T}"],
	["comp", 2, 5, "{F}: {A} {T}"],
	["ruin", 4, 5, "{T} and Ruin"],
	["tale", 1, 3, "{a} {A} Little {F}"],
]

static func _merge(a: Dictionary, b: Dictionary, key) -> Array:
	return a.get(key, []) + b.get(key, [])

## An invented place or person name, "Vael", "Kessmere".
static func _proper(rng: RandomNumberGenerator) -> String:
	return str(_pick(BookNamesX.NAME_START, rng)) + str(_pick(BookNamesX.NAME_END, rng))

static func _cap(s: String) -> String:
	if s.begins_with("the "):
		return "The " + s.substr(4)
	return s.substr(0, 1).to_upper() + s.substr(1)

static func _pick(a: Array, rng: RandomNumberGenerator):
	return a[rng.randi() % a.size()]

## Does any word of `w` (a candidate topic/stem/owner) already appear in a name that is owned or on offer?
static func _taken(w: String, used: Dictionary) -> bool:
	var lw := w.to_lower().replace("the ", "")
	for nm in used:
		var key := str(nm)
		if key == key.to_lower():
			continue          # spell ids and pattern markers are not names
		if key.to_lower().contains(lw):
			return true
	return false

## Adds a subtitle to a finished name in one of several typographic styles.
static func _subtitled(nm: String, tier: int, rng: RandomNumberGenerator) -> String:
	var pool: Array = BookNamesX.SUBS_LOW if tier <= 2 else (BookNamesX.SUBS_MID if tier <= 3 else BookNamesX.SUBS_HIGH)
	if tier == 4 and rng.randf() < 0.5:
		pool = BookNamesX.SUBS_MID
	var sub: String = _pick(pool, rng)
	var r := rng.randf()
	if r < 0.34:
		return "%s (%s)" % [nm, sub]
	if r < 0.54 and not sub.contains(","):
		return "%s, %s" % [nm, sub[0].to_lower() + sub.substr(1) if sub.begins_with("A ") or sub.begins_with("An ") or sub.begins_with("Being") or sub.begins_with("With") or sub.begins_with("Together") else sub]
	if r < 0.74:
		return "%s \u2014 %s" % [nm, sub]
	if r < 0.88 and tier >= 2:
		return "%s; or, %s" % [nm, _pick(BookNamesX.ALT_TITLES, rng)]
	return "%s: %s" % [nm, sub]

## tally: theme -> count in the book's spells.  used: names owned or on offer (plus "tpl:<id>" markers).  Returns {"nm", "tpl"}.
static func make(school: String, tier: int, tally: Dictionary, used: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	tier = clampi(tier, 1, 5)
	var themes: Array = tally.keys()
	themes.sort_custom(func(a, b): return tally[a] > tally[b])
	var strong: Array = themes.filter(func(t): return tally[t] >= 2)
	var school_topics: Array = SCHOOL_TOPICS.get(school, BookDefs.TOPICS.get(school, ["Magic"])) + BookNamesX.SCHOOL_TOPICS.get(school, [])
	var pats: Array = (PATTERNS + BookNamesX.PATTERNS).filter(func(p): return tier >= p[1] and tier <= p[2])
	for attempt in range(80):
		var soft: bool = attempt < 40         # first pass: also avoid a pattern already on offer
		var pat: Array = _pick(pats, rng)
		if soft and used.has("tpl:" + pat[0]):
			continue
		var theme := ""
		if not themes.is_empty():
			theme = strong[0] if (not strong.is_empty() and rng.randf() < 0.8) else _pick(themes, rng)
		# topics: drawn from the dominant theme most of the time, the school otherwise
		var tpool: Array = _merge(THEME_TOPICS, BookNamesX.THEME_TOPICS, theme) if (theme != "" and rng.randf() < 0.75) else school_topics
		var t1: String = _pick(tpool, rng)
		var t2 := ""
		var t2pool: Array = school_topics
		if themes.size() > 1 and rng.randf() < 0.7:
			var th2: String = themes[1] if themes[0] == theme else themes[0]
			t2pool = _merge(THEME_TOPICS, BookNamesX.THEME_TOPICS, th2)
		t2 = _pick(t2pool, rng)
		if t2 == t1 or _taken(t1, used) or (pat[3].contains("{T2}") and _taken(t2, used)):
			continue
		var forms: Array = FORMS[tier] + BookNamesX.FORMS[tier]
		var adj_pool: Array = ADJ_TIER[tier] + BookNamesX.ADJ_TIER[tier]
		if theme != "" and rng.randf() < 0.55:
			adj_pool = THEME_ADJ[theme]
		var stems: Array = THEME_STEMS[theme] if theme != "" else [school.capitalize()]
		var owner: String = _pick(OWNERS + BookNamesX.OWNERS, rng)
		var stem: String = _pick(stems, rng)
		if pat[3].contains("{O}") and _taken(owner, used):
			continue
		if pat[3].contains("{S}") and _taken(stem, used):
			continue
		var nm: String = pat[3]
		nm = nm.replace("{F}", _pick(forms, rng)).replace("{T2}", t2).replace("{T}", t1).replace("{S}", stem)
		nm = nm.replace("{A}", _pick(adj_pool, rng)).replace("{O}", owner).replace("{Z}", _pick(AUDIENCES + BookNamesX.AUDIENCES, rng))
		nm = nm.replace("{N}", _pick(NUMBERS + BookNamesX.NUMBERS, rng))
		nm = nm.replace("{L}", _pick(BookNamesX.LATIN.get(theme, BookNamesX.GENERIC_LATIN), rng)).replace("{LG}", _pick(BookNamesX.TONGUES, rng))
		nm = nm.replace("{PL}", _pick(BookNamesX.PLACES, rng)).replace("{WHO}", _pick(BookNamesX.WHO, rng))
		while nm.contains("{P}"):
			var at := nm.find("{P}")
			nm = nm.substr(0, at) + _proper(rng) + nm.substr(at + 3)
		if nm.contains("{a}"):
			var after := nm.get_slice("{a} ", 1)
			nm = nm.replace("{a}", "An" if after.substr(0, 1).to_upper() in ["A", "E", "I", "O", "U"] else "A")
		for lead in ["Pocket", "Quick", "Practical", "Collected", "Advanced", "Thy"]:
			nm = nm.replace(lead + " the ", lead + " ")
		nm = _cap(nm)
		if used.has(nm):
			continue
		# now and then a subtitle (rare), set the way real books set theirs: in parentheses (editions, notes), after a comma,
		# after a dash, as an "or, ..." alternative title, and only occasionally after a colon
		if rng.randf() < 0.09 and not nm.contains(":") and not nm.contains(",") and nm.length() < 40:
			nm = _subtitled(nm, tier, rng)
		return {"nm": nm, "tpl": pat[0]}
	return {"nm": "%s of %s %d" % [FORMS[tier][0], DB.SCHOOLS[school].nm, used.size() + 1], "tpl": "of"}
