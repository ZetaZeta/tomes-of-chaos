class_name BookNamesX
extends RefCounted
## More words for the spellbook name generator (see BookNames).  Tone: dry, scholarly, a little bureaucratic, occasionally ominous.

const FORMS := {
	1: ["Exercise Book", "Cram Notes", "Doodle Pad", "Hand-Me-Down", "Recipe Cards", "Beginner's Folio", "Pamphlet of Doubtful Value",
		"Margin Scrawls", "Almanack Fragment", "Rough Draft", "Tract", "Sheaf of Notes", "Study Aid", "Scratch Pad"],
	2: ["Herbal", "Bestiary", "Breviary", "Lectionary", "Primer Maior", "Reckoner", "Daybook", "Pattern Book", "Gloss", "Workbook",
		"Traveller's Notes", "Sketchbook", "Quarto", "Memorandum", "Cookbook", "Field Notes", "Practitioner's Guide"],
	3: ["Liturgy", "Psalter", "Octavo", "Orrery", "Commentary", "Miscellanea", "Pandect", "Method Folio", "Treatise Maior",
		"Cartulary", "Ephemeris", "Inventory", "Manuscript", "Index Arcanum", "Palimpsest", "Hexaglot", "Divers Works"],
	4: ["Grand Liturgy", "Imperial Folio", "Encyclopaedia", "Corpus", "Great Octavo", "Magisterium", "Omnibus", "Vast Compendium",
		"Illuminated Corpus", "Complete Works", "Atlas Universalis", "Master Ledger", "Chronicle Maior", "Hierophant's Folio"],
	5: ["Black Liturgy", "Apocalypse", "Hours Unnumbered", "Unwritten Codex", "Last Liturgy", "Screaming Folio",
		"Ending-Book", "Oath-Bound Tome", "Cursed Ledger", "Whispering Codex", "Hollow Hour Tome", "Unspoken Canon"],
}

const ADJ_TIER := {
	1: ["Doodled", "Grubby", "Cheery", "Dog-Eared and Proud", "Coffee-Stained", "Lopsided", "Unsure", "Hand-Copied", "Smudged",
		"Optimistic", "Inexpert", "Home-Made", "Thumb-Printed", "Half-Finished"],
	2: ["Dependable", "Pocketable", "Thumbed", "Well-Used", "Cross-Hatched", "Honest", "Utilitarian", "Bookmarked", "Spiral-Bound",
		"Twice-Mended", "Tea-Ringed", "Reliable", "Candid", "Field-Worn"],
	3: ["Erudite", "Vellum-Bound", "Rubricated", "Diligent", "Meticulous", "Pedantic", "Footnoted", "Gold-Tooled", "Considered",
		"Peer-Reviewed", "Exacting", "Marbled", "Lucid", "Unflinching"],
	4: ["Resplendent", "Ancestral", "Monumental", "Magisterial", "Canonical", "Illustrious", "Definitive", "Triumphant", "Sovereign",
		"Encyclopaedic", "Colossal", "Revered", "Unrivalled", "Cathedral-Sized"],
	5: ["Screaming", "Heretical", "Void-Touched", "Wept-Over", "Oath-Breaking", "Starless", "Ruinous", "Gravebound", "Unnameable",
		"Whispering", "Marrow-Inked", "Abyssal", "Excommunicated", "Hungry"],
}

const THEME_TOPICS := {
	"fire": ["Hearthstones", "the Last Match", "Burnt Offerings", "Dragon's Breath", "Controlled Burns", "Red Weather", "Heat Haze",
		"Pyres and Pilgrimages", "the Forge-Fire", "Candle-Ends", "Sulphur and Sorrow"],
	"cold": ["Black Ice", "the Frozen Lake", "Winter's Ledger", "Breath on Glass", "Snow-Blindness", "Long Frosts", "the Hearthless Hours",
		"White Mountains", "Bitten Fingers", "Cold Storage"],
	"elec": ["Lightning Rods", "the Thunder-Road", "Wet Wires", "Charged Air", "Ball Lightning", "Cloudburst", "Storm-Callers",
		"Crackling Things", "Bright Teeth", "Sky Rivers"],
	"force": ["Battering Rams", "Brute Method", "Hard Lessons", "Gravity's Grudge", "Pushing Things", "Sudden Walls", "Broken Doors",
		"the Heavy Hand", "Blunt Instruments"],
	"acid": ["Green Smoke", "Eaten Stone", "Bubbling Things", "Laboratory Accidents", "Unwise Mixtures", "Spilled Flasks", "Pitted Iron",
		"Burning Rain"],
	"poison": ["Dinner Parties", "Pale Cups", "Wolfsbane", "Cellar Mushrooms", "Quiet Murders", "Inconvenient Heirs", "Hemlock and Honey",
		"Snake-Oil", "Drops in the Wine"],
	"necro": ["Unquiet Graves", "Midnight Exhumations", "the Bone-Cart", "Reanimated Opinions", "Funeral Arithmetic", "Skull Candles",
		"Tombs and Taxes", "Cold Hands", "the Long Sleep", "Revenants", "Embalmers' Secrets"],
	"holy": ["Small Miracles", "the Dawn Office", "Saints and Their Habits", "Pilgrim Roads", "Sacred Hours", "Bells and Candles",
		"Quiet Prayers", "Righteous Fury", "the Last Rites", "Altars"],
	"summon": ["Unlikely Guests", "the Hired Help", "Midnight Callers", "Things With Many Legs", "the Waiting Room", "Hellish Interns",
		"Contractual Obligations", "Borrowed Beasts", "the Back Door of the World", "Uninvited Company"],
	"heal": ["Bruises and Bone-Setting", "Patient Hands", "Bedside Manner", "Poultices", "the Sickroom", "Bandage Economics",
		"Convalescent Verse", "Mending Songs", "Aftercare"],
	"move": ["Back Alleys", "Short Cuts", "the Quick Step", "Here and Not Here", "Hasty Exits", "Hidden Stairs", "Long Strides",
		"the Open Road", "Nearly Arriving"],
	"terrain": ["Moats and Masonry", "Landslides", "Sudden Hills", "Where Walls Should Be", "Pits and Pillars", "Awkward Corridors",
		"Quarrymen's Wisdom", "Foundation Stones", "Cellars"],
	"hex": ["Ill Omens", "Sour Milk", "Cursed Cutlery", "the Evil Eye", "Grudges", "Stubborn Knots", "Whispering Campaigns", "Bad Dreams",
		"Mean Little Spells", "Jinxes"],
	"ward": ["Locked Rooms", "Salt Lines", "Guardian Knots", "Held Breath", "Closed Doors", "Chalk Circles", "Thick Walls",
		"Quiet Corners", "the Last Line"],
}

const SCHOOL_TOPICS := {
	"evocation": ["Loud Magic", "Unsubtle Methods", "Spectacular Mistakes", "Lights and Noises", "the Direct Approach"],
	"pyromancy": ["Fires Both Wise and Foolish", "the Burning Question", "Hot Tempers", "Candles and Catastrophes"],
	"cryomancy": ["Cold Reception", "Bitter Weather", "Icy Politeness", "Slow Winters"],
	"storm": ["Weather Magic", "Clouds and Consequences", "Bad Weather", "Rolling Thunder"],
	"necromancy": ["Dead Reckoning", "Unquiet Rest", "Matters Concerning the Deceased", "Morbid Curiosity"],
	"conjuration": ["Things That Arrive", "Unexpected Visitors", "Summons and Subpoenas", "Rifts and Tenants"],
	"abjuration": ["Firm Refusals", "No Entry", "Closed Doors", "Polite Prohibitions"],
	"illusion": ["Pretty Lies", "Smoke and Mirrors", "Things Almost Seen", "Convincing Nonsense"],
	"enchantment": ["Silver Words", "Persuasion", "Other People's Opinions", "Sweet Nothings"],
	"divination": ["Tomorrow's Weather", "Nosy Questions", "Tea Leaves and Entrails", "Knowing Better"],
	"transmutation": ["Lead into Gold, Mostly", "Unexpected Frogs", "Awkward Transformations", "Changes of Heart"],
	"nature": ["Thicket Law", "the Wild Hunt", "Mushrooms and Mercy", "Hedge-Magic", "Branch and Burrow"],
}

const OWNERS := ["Aldous Quillfeather", "Magda Pell", "Ser Rutherford", "The Late Mr. Crumb", "Vesper Thorn", "Archmage Bumbleby", "Dread Lord Percy",
	"Phoebe Wrenwright", "Hob the Hedge-Witch", "Cornelius Dray", "Auntie Marrow", "Belisar", "Tuppence", "Professor Ostler", "Lysandra Vex",
	"Mad Quentin", "Ingrith the Frugal", "Septimus Hale", "Lady Nettlebane", "Old Gaffer Moss", "Rosamund Tallow", "Morwenna Black",
	"Egbert the Meticulous", "Ysolt", "Brother Pim", "Dame Cobweb", "Filbert Gunn", "Saffron Quill", "Thaddeus Nix", "Cecily Hearn",
	"Wilhelmina Grue", "Baron Ashdown", "Mortimer Stoat", "Ravenna Tolle", "Kestrel Vane", "Doctor Hemlock", "Silas Pickering", "Ottoline Frey",
	"The Unlicensed Magus", "Madame Zoltarine", "Dunstan Pike", "Gwendolyn Fairweather", "Abbot Cuthbert", "Lorcan Dree"]

const AUDIENCES := ["Idiots", "Optimists", "the Lazy", "the Terminally Curious", "Poor Students", "Night-Shift Wizards", "Busy Necromancers",
	"the Ill-Prepared", "Reluctant Heroes", "Tired Adventurers", "the Recently Dead", "Landlords", "Cats", "Aspiring Tyrants", "the Underpaid",
	"Second Sons", "Nervous Initiates"]

const NUMBERS := ["Four", "Six", "Eight", "Ten", "Fifteen", "Thirty", "Sixty", "Three Hundred", "One Thousand", "Nineteen", "Eleven"]

# alternative titles for the "X; or, Y" style
const ALT_TITLES := ["The Apprentice's Folly", "A Wizard's Misfortune", "What the Candle Showed", "The Cellar Lessons", "How the Tower Fell",
	"The Unlikely Student", "A Short Way With Dragons", "The Cautious Path", "Everything the Master Forgot", "Notes Towards a Better End",
	"The Last Honest Spell", "Wisdom, Dearly Bought", "A Practical Disappointment", "What Was Learned Underground",
	"The Quiet Method", "A Treatise Upon Trouble"]

# subtitles, appended now and then.  By tier band: humble, middling, grand/ominous.
const SUBS_LOW := ["Second Edition", "Now With Diagrams", "Mostly Correct", "Water Damage Notwithstanding", "Do Not Lend", "Property of Someone Else",
	"Annotated by a Friend", "Pages Missing", "Some Assembly Required", "Probably Safe", "Revised, Slightly", "As Overheard", "A Rough Guide",
	"Sticky in Places", "Please Return"]
const SUBS_MID := ["Revised and Corrected", "With Commentary", "Third Edition", "A Practitioner's View", "Illustrated", "Being a Complete Account",
	"With an Appendix on Mishaps", "Abridged for Travellers", "Together With Several Warnings", "With Notes in Another Hand", "As Taught in the Guild",
	"Errata Included", "Volume the First", "Foreword by a Rival"]
const SUBS_HIGH := ["Do Not Read Aloud", "Handle With Gloves", "Not For the Living", "Burn After Reading", "Sealed by Order", "Whispered, Not Written",
	"Lest the Stars Hear", "Do Not Open After Dark", "As Dictated by the Dead", "Chained to the Lectern", "Seven Seals Remain", "The Fourth Volume Is Missing",
	"By Order of No One Living", "Penned in a Single Night"]

# invented proper nouns ("Vael", "Kessmere"): prefix + suffix
const NAME_START := ["Vael", "Kess", "Mor", "Thal", "Ys", "Quor", "Dun", "Ael", "Brax", "Ilv", "Sorn", "Ket", "Nym", "Haz", "Ur", "Ost", "Var", "Cael", "Drem", "Zan"]
const NAME_END := ["mere", "gard", "ath", "ora", "wyn", "dal", "heim", "ix", "an", "oth", "ene", "ul", "ar", "ia", "esh", "mont", "ven", "orn"]
const PLACES := ["the Hollow Library", "the Drowned Abbey", "the Salt Archive", "the Third Tower", "the Ashen Cloister", "the Sunken Scriptorium",
	"the Gilded Cage", "the Grey Lectern", "the Last Lighthouse", "the Wandering Monastery", "the Unfinished Cathedral", "the Cold Reading Room",
	"the Broken Orrery", "the Forgotten Annex"]
const WHO := ["the Unburied", "the Hooded Scribe", "Nobody in Particular", "a Disgraced Archmage", "the Dead Librarian", "an Anxious Apprentice",
	"a Very Old Cat", "the Last Monk", "a Reformed Lich", "Three Arguing Wizards", "a Sleepless Cartographer", "the Candle-Maker's Widow"]

# Latinised words for the grimoire-style titles ("Ars Ignis", "Clavicula Mortis"), by theme; GENERIC_LATIN when there is none
const LATIN := {
	"fire": ["Ignis", "Flammae", "Cineris"], "cold": ["Glaciei", "Hiemis", "Frigoris"], "elec": ["Fulminis", "Tonitrui"],
	"force": ["Virtutis", "Impetus"], "acid": ["Acidi", "Corrosionis"], "poison": ["Veneni", "Toxici"],
	"necro": ["Mortis", "Sepulchri", "Umbrarum"], "holy": ["Lucis", "Gratiae", "Sanctitatis"], "summon": ["Vocationis", "Conjurationis"],
	"heal": ["Sanationis", "Medicinae"], "move": ["Transitus", "Viarum"], "terrain": ["Terrae", "Lapidum"],
	"hex": ["Maleficii", "Vinculorum"], "ward": ["Custodiae", "Sigillorum"]}
const GENERIC_LATIN := ["Arcanorum", "Magiae", "Secretorum", "Artis", "Veritatis", "Mysteriorum"]
# "translated from ..." for the title-page style
const TONGUES := ["the Elvish", "the Old Tongue", "the Draconic", "the Infernal", "the Dwarvish", "the Sylvan", "the Abyssal", "a Lost Dialect",
	"the Celestial", "the Hebrew Language", "the Original Gibberish"]

# extra title patterns: [id, min tier, max tier, template]; {P} invented name, {PL} place, {WHO} author
const PATTERNS := [
	# after the old grimoires: Greater/Lesser/True/Little Keys, Latin titles, Sworn and Veritable books (Key of Solomon, Lemegeton,
	# Grimorium Verum, Heptameron), and the long descriptive title pages of the 1600s ("wherein", "being", "together with")
	["lesser", 1, 3, "The Lesser {F} of {T}"],
	["greater", 4, 5, "The Greater {F} of {T}"],
	["little", 1, 3, "The Little {F} of {T}"],
	["true", 2, 5, "The True {F} of {T}"],
	["veritable", 3, 5, "The Veritable {F} of {T}"],
	["key", 3, 5, "The Key of {T}"],
	["lkey", 2, 4, "The Lesser Key of {T}"],
	["sworn", 4, 5, "The Sworn Book of {T}"],
	["ars", 2, 5, "Ars {L}"],
	["liber", 3, 5, "Liber {L}"],
	["clav", 3, 5, "Clavicula {L}"],
	["wherein", 3, 5, "{F} of {T}, Wherein Are Set Forth the Secrets of {T2}"],
	["being", 2, 4, "{F} of {T}, Being a Complete Account of {T2}"],
	["together", 2, 4, "{F} of {T}, Together With Observations on {T2}"],
	["translated", 3, 5, "The {A} {F}, Translated From {LG}"],
	["compleat", 2, 3, "The Compleat {F} of {T}"],
	["papers", 2, 4, "From the Papers of {O}, on {T}"],
	["days", 1, 2, "{T} in {N} Days"],
	["book", 2, 5, "The Book of {T}"],
	["guide", 1, 3, "{O}'s Guide to {T}"],
	["caution", 1, 3, "{T}: A Cautionary Tale"],
	["howto", 1, 2, "How to Survive {T}"],
	["faq", 1, 2, "Frequently Asked Questions About {T}"],
	["pocket", 1, 2, "The Pocket {T}"],
	["beginner", 1, 2, "{T} Without Tears"],
	["made", 1, 2, "{T} Made Simple"],
	["quick", 1, 2, "Quick {T}"],
	["errata", 2, 4, "Errata and Addenda on {T}"],
	["memoir", 2, 4, "Memoirs of a {A} Practitioner of {T}"],
	["letters", 2, 4, "Letters Concerning {T}"],
	["notes", 2, 4, "Notes Toward a Theory of {T}"],
	["inventory", 2, 4, "An Inventory of {T}"],
	["lexicon", 3, 5, "A Lexicon of {T}"],
	["proper", 3, 5, "{F} of {P}"],
	["propadj", 3, 5, "The {A} {F} of {P}"],
	["place", 3, 5, "{F} of {PL}"],
	["from", 3, 5, "{F} Recovered From {PL}"],
	["who", 3, 5, "{T}, as Written by {WHO}"],
	["tempt", 3, 5, "The Temptation of {T}"],
	["twelve", 2, 4, "{N} Ways to Master {T}"],
	["hours", 3, 5, "The Hours of {T}"],
	["day", 2, 4, "A Year and a Day of {T}"],
	["thy", 3, 5, "Thy {T}, Thy Kingdom"],
	["witness", 3, 5, "Witness to {T}"],
	["sorrow", 4, 5, "The Sorrows of {T}"],
	["liturgy", 4, 5, "{A} {F} of {P}"],
	["blood", 5, 5, "{T}, Written in Blood"],
	["ending", 5, 5, "The End of {T}"],
	["whisper", 5, 5, "What {PL} Whispers of {T}"],
	["vow", 4, 5, "Vows of {T}"],
	["rite", 3, 5, "Rites of {T}"],
	["ledger", 2, 4, "A Ledger of {T}"],
	["apology", 3, 4, "An Apology for {T}"],
	["unreliable", 1, 3, "An Unreliable Account of {T}"],
	["tales", 1, 3, "Tall Tales of {T}"],
]
