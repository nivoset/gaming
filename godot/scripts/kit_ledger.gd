extends RefCounted

# The ledger is Kit's recollection. A Gazette edition belongs to one attempt.
# Story order never changes the job IDs used in saves, demo builds or translations.
const Mission := preload("res://scripts/mission.gd")
const ORDER := [Mission.Job.MAPLEWOOD, Mission.Job.COLLEGE, Mission.Job.GALLERY,
	Mission.Job.CONSERVATORY, Mission.Job.MUSEUM, Mission.Job.BANK]
const DATES := ["SEPTEMBER 1960", "JUNE 1968", "MARCH 1969", "JULY 1970", "OCTOBER 1972", "DECEMBER 1972"]
const AGES := [10, 18, 19, 20, 22, 22]
const TITLES := ["The dog had an alibi", "Higher education", "A professional interest",
	"The price of an orchid", "One for the paper", "The first dollar"]

const PAGES := [
	[
		"Mrs Whitmore said the dog had taken her cherry pie. Mr Bennett wanted to know how the dog had carried it over two fences without spilling a cherry.",
		"“He couldn’t have,” said Officer Collins. “He was in the car with me.”",
		"I was ten, sitting on a crate at Arthur’s Market with the pie in a hatbox. I’d also pinched a comic from the Bennetts and a little green book from the empty house. There was a picture of the bank’s very first dollar inside the cover. Every other page was blank.",
		"I got as far as writing “a gang of boys” before I started laughing too hard to hold the pencil. I’d been sitting there an hour. I hadn’t even cut the pie.",
	],
	[
		"At Bellwether my roommate Ruth kept a photograph of her fellow tucked in the mirror. I kept the bit of the Gazette where the dean said it would have taken six students to get that cardboard owl onto his platform.",
		"I did have a little help. Somebody in a yellow cardigan held the stage door. I could feel my pulse in my teeth. Reading the paper brought it all back. Ruth caught me cutting it out. “You’d think you’d won something, Kit.”",
		"At breakfast a boy from the rowing club described how he’d done it. By lunch he’d acquired two accomplices and a van. I bought him a piece of pie and asked him to go through it again.",
		"That evening I got as far as “Actually, Ruth, it was…” She looked up from her book. I said it was getting late. I still remember how badly I wanted to finish that sentence.",
	],
	[
		"The Glass Moth was the first thing I took that had a price in the catalogue. For three days I had it on my dresser in a saucer with my hairpins. By the fourth I was itching to get back into the papers.",
		"I posted it back wrapped in the cutting about the owl. Collins, now a detective, came to the gallery to hear the public’s suggestions.",
		"“A collector,” said a lady in a mink hat. “Somebody who loves beautiful things.”",
		"“Possibly,” said Collins. “Although I think what they collect is newspaper cuttings.”",
		"My bus came and went. I was still standing there, waiting for him to say what else he knew about me.",
	],
	[
		"Ruth got a job at the conservatory. She’d bring home paper bags full of the little brass tags they tied to the plants, and we’d sit on the carpet straightening them out.",
		"The morning after I took the Moon Orchid they sent her home on half pay. She’d signed for the case. I’d heard people guess wrong a hundred times. This time the wrong guess was sitting on my carpet, adding up the rent.",
		"I sent the orchid to the Gazette. The head grower had initialled the tag at six. Ruth had gone home at four. They paid her the balance on Friday.",
		"Collins had a line in the paper. “You could have sent it to us, you know.”",
		"“You look relieved,” said Ruth. I broke a tag clean in two.",
	],
	[
		"Ruth asked me to come to the museum. Her aunt Ada had painted the canvas they called LC 38. The museum had managed to put somebody else’s name under it.",
		"“I need somebody who likes making a scene,” she said. I took a deep breath. “Ruth, that owl at Bellwether…”",
		"“Kit. Whose yellow cardigan did you think that was?”",
		"By closing time I’d heard a stranger say Ada Vale out loud. Ruth squeezed my hand under the programme. For once I had somebody to stand beside when the talking started.",
		"On the back was an advertisement for Union Mercantile. Their first dollar, on public display for one day only. I knew every crease in that bill. I’d been looking at it for twelve years.",
		"“Oh, Kit,” said Ruth. “You’ve got that look again.”",
	],
	[
		"For one glorious second I stood in Union Mercantile with a dollar in each hand and Detective Collins close enough to ask me the time.",
		"Which he did.",
		"The bank counted its money three times. It came out right three times. I’d left a dollar of my own in the frame.",
		"A nine-year-old with a souvenir bankbook had spotted the wrong serial number. The original fitted neatly over its picture in the front of this book.",
		"By breakfast half of Linden was outside Arthur’s. A man said it was the work of a syndicate. Mrs Whitmore, who had come in for eggs, said it sounded like boys to her.",
		"Collins put a ten on the counter. “Give everybody here a paper. I’d like to buy the thief a copy.”",
		"“Which one is the thief?” Arthur asked.",
		"“Haven’t the foggiest. But do you honestly think they’d miss this?”",
		"I took my copy. Then I went round to the back of the queue. I wanted one for Ruth.",
	],
]
