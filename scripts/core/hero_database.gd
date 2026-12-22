extends Node

## HeroDatabase (Autoload)
## Contains all 15 Myanmar-inspired Heroes and 6 legendary Battle Items.
## Each hero has unique base stats, level scaling, Passive, Skill 1, Skill 2, and Ultimate.
## Skill types:
##   "projectile"   - fires a skillshot/homing bolt
##   "aoe_self"     - bursts around the caster
##   "aoe_target"   - blasts at target direction/range
##   "dash_strike"  - dashes forward and damages nearby enemies on arrival/path
##   "heal_shield"  - heals/shields caster & nearby allies
##   "buff"         - empowers movement speed / attack damage / attack speed
##   "cone_slash"   - wide frontal cleave arc

const ROLE_COLORS := {
	"Fighter": Color("#e06d3b"),
	"Tank": Color("#4da3d4"),
	"Marksman": Color("#d9b44a"),
	"Assassin": Color("#b05ce6"),
	"Mage": Color("#49c6e5"),
	"Support": Color("#55d68a"),
}

const ROLE_NAMES_MM := {
	"Fighter": "တိုက်ခိုက်ရေးသမား",
	"Tank": "ကာကွယ်သူ",
	"Marksman": "လေးသည်တော်",
	"Assassin": "လုပ်ကြံသူ",
	"Mage": "မှော်ဆရာ",
	"Support": "အထောက်အပံ့",
}

var heroes: Array[Dictionary] = []
var items: Array[Dictionary] = []


func _ready() -> void:
	_init_heroes()
	_init_items()


func get_hero(hero_id: String) -> Dictionary:
	for h in heroes:
		if h["id"] == hero_id:
			return h
	return heroes[0]


func get_heroes_by_role(role: String) -> Array[Dictionary]:
	if role == "All":
		return heroes
	var result: Array[Dictionary] = []
	for h in heroes:
		if h["role"] == role:
			result.append(h)
	return result


func get_random_hero_ids(count: int, exclude_ids: Array[String] = []) -> Array[String]:
	var pool: Array[String] = []
	for h in heroes:
		if not exclude_ids.has(h["id"]):
			pool.append(h["id"])
	pool.shuffle()
	var picked: Array[String] = []
	for i in range(min(count, pool.size())):
		picked.append(pool[i])
	return picked


func _init_heroes() -> void:
	heroes = [
		{
			"id": "kyansittha",
			"name_mm": "ကျန်စစ်သား",
			"name_en": "Kyansittha",
			"title_mm": "ပုဂံ၏ လှံတော်သခင်",
			"role": "Fighter",
			"weapon": "spear",
			"primary_color": Color("#d99a29"),
			"secondary_color": Color("#7c1f25"),
			"emblem": "လှံ",
			"stats": {
				"hp": 960.0, "hp_growth": 95.0,
				"mana": 340.0, "mana_growth": 25.0,
				"atk": 68.0, "atk_growth": 8.0,
				"armor": 22.0, "armor_growth": 3.0,
				"speed": 235.0, "range": 95.0, "atk_rate": 1.05,
			},
			"passive": {"name": "တော်ဝင်သတ္တိ", "desc": "HP 40% အောက်ရောက်လျှင် ATK +25% နှင့် Armor +15"},
			"skills": [
				{"name": "လှံထိုးချက်", "type": "cone_slash", "mana": 45.0, "cd": 4.5, "dmg": 145.0, "scale": 1.1, "range": 170.0, "radius": 110.0, "slow": 0.25, "slow_dur": 1.5, "color": Color("#ffbf47"), "desc": "ရှေ့တည့်တည့် လှံဖြင့် အပြင်းအထန် ထိုးနှက်ပြီး နှေးကွေးစေသည်။"},
				{"name": "ရာဇဝင်ခုန်ပေါက်", "type": "dash_strike", "mana": 55.0, "cd": 7.0, "dmg": 120.0, "scale": 0.85, "range": 220.0, "radius": 100.0, "shield": 140.0, "color": Color("#f5d76e"), "desc": "ရှေ့သို့ ခုန်ဝင်ပြီး အနီးနားရန်သူများကို ထိခိုက်စေကာ ဒိုင်းရရှိသည်။"},
				{"name": "ပုဂံစစ်ကြွေးကြော်သံ", "type": "aoe_self", "mana": 95.0, "cd": 22.0, "dmg": 290.0, "scale": 1.4, "range": 0.0, "radius": 200.0, "stun": 1.2, "shield": 220.0, "color": Color("#ff9900"), "desc": "ပတ်ဝန်းကျင်ရန်သူများကို 1.2s မူးဝေစေပြီး အကြီးအကျယ် တိုက်ခိုက်သည်။"},
			],
		},
		{
			"id": "bayinnaung",
			"name_mm": "ဘုရင့်နောင်",
			"name_en": "Bayinnaung",
			"title_mm": "အောင်မြင်မှု၏ ဘုရင်",
			"role": "Fighter",
			"weapon": "sword",
			"primary_color": Color("#c92a2a"),
			"secondary_color": Color("#f0b429"),
			"emblem": "ဓား",
			"stats": {
				"hp": 1020.0, "hp_growth": 105.0,
				"mana": 320.0, "mana_growth": 20.0,
				"atk": 72.0, "atk_growth": 8.5,
				"armor": 25.0, "armor_growth": 3.5,
				"speed": 230.0, "range": 90.0, "atk_rate": 0.95,
			},
			"passive": {"name": "အောင်စည်တော်", "desc": "Kill/Assist ရတိုင်း HP 15% ပြန်ဖြည့်ပြီး Speed +20% (3s)"},
			"skills": [
				{"name": "ရွှေဓားခုတ်ချက်", "type": "cone_slash", "mana": 40.0, "cd": 4.0, "dmg": 165.0, "scale": 1.2, "range": 155.0, "radius": 120.0, "color": Color("#ff5e3a"), "desc": "ရွှေဓားကြီးဖြင့် အကျယ်အဝန်း ခုတ်ဖြတ်တိုက်ခိုက်သည်။"},
				{"name": "ဖောင်ဖျက်ချီတက်", "type": "buff", "mana": 50.0, "cd": 9.0, "speed_mult": 1.38, "atk_mult": 1.3, "duration": 4.0, "shield": 160.0, "color": Color("#ffd43b"), "desc": "4s အတွင်း ပြေးနှုန်း၊ တိုက်ခိုက်အားနှင့် ဒိုင်း တိုးမြှင့်သည်။"},
				{"name": "ဟံသာဝတီမုန်တိုင်း", "type": "aoe_self", "mana": 90.0, "cd": 24.0, "dmg": 340.0, "scale": 1.5, "range": 0.0, "radius": 220.0, "stun": 1.0, "color": Color("#ff3b30"), "desc": "အနီးနားရန်သူအားလုံးကို ရွှေမီးလှိုင်းဖြင့် ရိုက်နှက်သည်။"},
			],
		},
		{
			"id": "maha_bandula",
			"name_mm": "မဟာဗန္ဓုလ",
			"name_en": "Maha Bandula",
			"title_mm": "ရွှေထီးအောက်မှ သူရဲကောင်း",
			"role": "Tank",
			"weapon": "shield",
			"primary_color": Color("#e6b800"),
			"secondary_color": Color("#1b4332"),
			"emblem": "ထီး",
			"stats": {
				"hp": 1180.0, "hp_growth": 120.0,
				"mana": 340.0, "mana_growth": 26.0,
				"atk": 56.0, "atk_growth": 6.0,
				"armor": 32.0, "armor_growth": 4.5,
				"speed": 222.0, "range": 85.0, "atk_rate": 0.9,
			},
			"passive": {"name": "မယိမ်းယိုင်သောထီး", "desc": "တိုက်ခိုက်ခံရမှု 15% လျှော့ချပေးသည်။"},
			"skills": [
				{"name": "ဒိုင်းကာရိုက်ချက်", "type": "dash_strike", "mana": 45.0, "cd": 6.0, "dmg": 110.0, "scale": 0.8, "range": 180.0, "radius": 110.0, "stun": 0.8, "color": Color("#ffd166"), "desc": "ရှေ့သို့ ပြေးဝင်တိုက်ခိုက်ပြီး 0.8s မူးဝေစေသည်။"},
				{"name": "ရွှေထီးကာကွယ်", "type": "heal_shield", "mana": 60.0, "cd": 10.0, "heal": 140.0, "shield": 260.0, "radius": 200.0, "color": Color("#80ed99"), "desc": "မိမိနှင့် အနီးနားမဟာမိတ်များကို ဒိုင်းနှင့် HP ဖြည့်ပေးသည်။"},
				{"name": "စစ်ဦးစီးအာဏာ", "type": "aoe_self", "mana": 90.0, "cd": 25.0, "dmg": 240.0, "scale": 1.0, "radius": 240.0, "stun": 1.5, "slow": 0.4, "slow_dur": 2.5, "color": Color("#f4a261"), "desc": "မြေပြင်ကို ရိုက်ခွဲပြီး ရန်သူများကို 1.5s မူးဝေစေသည်။"},
			],
		},
		{
			"id": "anawrahta",
			"name_mm": "အနော်ရထာ",
			"name_en": "Anawrahta",
			"title_mm": "ပထမမြန်မာနိုင်ငံတော်သခင်",
			"role": "Tank",
			"weapon": "sword",
			"primary_color": Color("#3b82f6"),
			"secondary_color": Color("#f59e0b"),
			"emblem": "စေတီ",
			"stats": {
				"hp": 1140.0, "hp_growth": 115.0,
				"mana": 360.0, "mana_growth": 30.0,
				"atk": 58.0, "atk_growth": 6.5,
				"armor": 30.0, "armor_growth": 4.2,
				"speed": 225.0, "range": 90.0, "atk_rate": 0.92,
			},
			"passive": {"name": "ရွှေစည်းခုံအကာ", "desc": "8s တိုင်း အလိုအလျောက် Shield ရရှိသည်။"},
			"skills": [
				{"name": "အလင်းလှိုင်း", "type": "projectile", "mana": 45.0, "cd": 5.0, "dmg": 125.0, "scale": 0.85, "range": 340.0, "radius": 26.0, "speed": 520.0, "slow": 0.3, "slow_dur": 1.5, "color": Color("#60a5fa"), "desc": "ရန်သူကို နှေးကွေးစေသော ရွှေအလင်းလှိုင်း ပစ်လွှတ်သည်။"},
				{"name": "နိုင်ငံတော်အကာ", "type": "heal_shield", "mana": 65.0, "cd": 10.5, "heal": 110.0, "shield": 280.0, "radius": 220.0, "color": Color("#fde047"), "desc": "မဟာမိတ်များအတွက် ကြီးမားသော ရွှေဒိုင်းဖန်တီးသည်။"},
				{"name": "စည်းလုံးခြင်းစွမ်းအား", "type": "aoe_self", "mana": 95.0, "cd": 24.0, "dmg": 260.0, "scale": 1.1, "radius": 250.0, "stun": 1.4, "heal": 160.0, "color": Color("#38bdf8"), "desc": "ရန်သူများကို မူးဝေစေပြီး မိမိ HP ကို ပြန်ဖြည့်သည်။"},
			],
		},
		{
			"id": "pyusawhti",
			"name_mm": "ပျူစောထီး",
			"name_en": "Pyusawhti",
			"title_mm": "နတ်လေးသခင်",
			"role": "Marksman",
			"weapon": "bow",
			"primary_color": Color("#2a9d8f"),
			"secondary_color": Color("#e9c46a"),
			"emblem": "လေး",
			"stats": {
				"hp": 720.0, "hp_growth": 68.0,
				"mana": 340.0, "mana_growth": 28.0,
				"atk": 76.0, "atk_growth": 10.0,
				"armor": 14.0, "armor_growth": 2.0,
				"speed": 245.0, "range": 340.0, "atk_rate": 1.25,
			},
			"passive": {"name": "တိကျသောမျက်လုံး", "desc": "တိုက်ခိုက်မှုတိုင်းတွင် Critical Hit 20% ဖြစ်နိုင်သည်။"},
			"skills": [
				{"name": "လေးမြားသုံးချက်", "type": "projectile", "mana": 45.0, "cd": 4.2, "dmg": 150.0, "scale": 1.15, "range": 420.0, "radius": 22.0, "speed": 680.0, "count": 3, "spread": 0.16, "color": Color("#f4d35e"), "desc": "အတူတကွ မြား ၃ ချောင်း ပစ်လွှတ်တိုက်ခိုက်သည်။"},
				{"name": "လေဟုန်ရှောင်တိမ်း", "type": "dash_strike", "mana": 40.0, "cd": 7.5, "dmg": 80.0, "scale": 0.6, "range": 190.0, "radius": 80.0, "color": Color("#64dfdf"), "desc": "လျင်မြန်စွာ နေရာရွှေ့ပြီး အနီးနားရန်သူကို ပစ်ခတ်သည်။"},
				{"name": "မိုးကြိုးမြားမိုး", "type": "aoe_target", "mana": 90.0, "cd": 22.0, "dmg": 340.0, "scale": 1.55, "range": 420.0, "radius": 170.0, "slow": 0.4, "slow_dur": 2.0, "color": Color("#ffe066"), "desc": "ပစ်မှတ်နေရာသို့ မြားမိုးရွာချပြီး အကြီးအကျယ် ထိခိုက်စေသည်။"},
			],
		},
		{
			"id": "shin_sawbu",
			"name_mm": "ရှင်စောပု",
			"name_en": "Shin Sawbu",
			"title_mm": "ရွှေပဒုမ္မာဘုရင်မ",
			"role": "Support",
			"weapon": "lotus",
			"primary_color": Color("#f472b6"),
			"secondary_color": Color("#fbbf24"),
			"emblem": "ကြာ",
			"stats": {
				"hp": 800.0, "hp_growth": 75.0,
				"mana": 480.0, "mana_growth": 42.0,
				"atk": 50.0, "atk_growth": 5.5,
				"armor": 18.0, "armor_growth": 2.5,
				"speed": 238.0, "range": 290.0, "atk_rate": 1.0,
			},
			"passive": {"name": "မေတ္တာရေစင်", "desc": "အနီးနားမဟာမိတ်များ 1s တိုင်း HP +12 ရရှိသည်။"},
			"skills": [
				{"name": "ကြာပန်းရောင်ခြည်", "type": "projectile", "mana": 45.0, "cd": 4.8, "dmg": 135.0, "scale": 0.9, "range": 380.0, "radius": 24.0, "speed": 560.0, "slow": 0.3, "slow_dur": 1.5, "color": Color("#f9a8d4"), "desc": "ရန်သူကို ထိခိုက်နှေးကွေးစေသော ကြာပန်းစွမ်းအင် ပစ်သည်။"},
				{"name": "ရွှေကြာကုသခြင်း", "type": "heal_shield", "mana": 65.0, "cd": 8.0, "heal": 260.0, "shield": 140.0, "radius": 280.0, "color": Color("#6ee7b7"), "desc": "အနီးနားမဟာမိတ်များအား HP များများနှင့် ဒိုင်းဖြည့်ပေးသည်။"},
				{"name": "ရွှေတိဂုံကောင်းချီး", "type": "heal_shield", "mana": 100.0, "cd": 24.0, "heal": 420.0, "shield": 280.0, "radius": 450.0, "dmg": 180.0, "scale": 0.7, "color": Color("#fde047"), "desc": "မဟာမိတ်အားလုံး HP ပြန်ပြည့်ပြီး အနီးနားရန်သူများကို ထိခိုက်စေသည်။"},
			],
		},
		{
			"id": "zawgyi",
			"name_mm": "ဇော်ဂျီ",
			"name_en": "Zawgyi",
			"title_mm": "ဂမ္ဘီရတောင်ဝှေးသခင်",
			"role": "Assassin",
			"weapon": "staff",
			"primary_color": Color("#dc2626"),
			"secondary_color": Color("#facc15"),
			"emblem": "တောင်",
			"stats": {
				"hp": 760.0, "hp_growth": 72.0,
				"mana": 390.0, "mana_growth": 32.0,
				"atk": 78.0, "atk_growth": 9.8,
				"armor": 15.0, "armor_growth": 2.2,
				"speed": 268.0, "range": 105.0, "atk_rate": 1.32,
			},
			"passive": {"name": "ဆေးလုံးတန်ခိုး", "desc": "Skill သုံးပြီးတိုင်း Speed +25% (2s) ရရှိသည်။"},
			"skills": [
				{"name": "ပျံသန်းထိုးစစ်", "type": "dash_strike", "mana": 45.0, "cd": 4.8, "dmg": 170.0, "scale": 1.25, "range": 260.0, "radius": 95.0, "color": Color("#fb7185"), "desc": "ရန်သူဆီ လျင်မြန်စွာ ခုန်ဝင်ပြီး အပြင်းအထန် ထိုးနှက်သည်။"},
				{"name": "အဂ္ဂိရတ်မီးလုံး", "type": "projectile", "mana": 50.0, "cd": 6.0, "dmg": 155.0, "scale": 1.1, "range": 340.0, "radius": 24.0, "speed": 620.0, "slow": 0.35, "slow_dur": 1.8, "color": Color("#f97316"), "desc": "ပေါက်ကွဲအားပြင်းသော ဆေးလုံးမီးလုံး ပစ်လွှတ်သည်။"},
				{"name": "တန်ခိုးရှင်အလွှား", "type": "aoe_self", "mana": 90.0, "cd": 20.0, "dmg": 380.0, "scale": 1.65, "range": 0.0, "radius": 185.0, "stun": 0.7, "color": Color("#ef4444"), "desc": "ပတ်ဝန်းကျင်ရန်သူများကို အစွမ်းကုန် လှည့်ပတ်ရိုက်နှက်သည်။"},
			],
		},
		{
			"id": "bilu_min",
			"name_mm": "ဘီလူးမင်း",
			"name_en": "Bilu Min",
			"title_mm": "ယက္ခတောင်သခင်",
			"role": "Tank",
			"weapon": "club",
			"primary_color": Color("#16a34a"),
			"secondary_color": Color("#9333ea"),
			"emblem": "ဘီ",
			"stats": {
				"hp": 1240.0, "hp_growth": 130.0,
				"mana": 300.0, "mana_growth": 20.0,
				"atk": 66.0, "atk_growth": 7.5,
				"armor": 28.0, "armor_growth": 4.0,
				"speed": 218.0, "range": 95.0, "atk_rate": 0.85,
			},
			"passive": {"name": "ယက္ခအရေပြား", "desc": "အမြင့်ဆုံး HP ပမာဏ အကြီးမားဆုံးဖြစ်ပြီး 1s တိုင်း HP ပြန်ဖြည့်သည်။"},
			"skills": [
				{"name": "သံတင်းပုတ်ရိုက်ချက်", "type": "cone_slash", "mana": 45.0, "cd": 5.0, "dmg": 155.0, "scale": 1.1, "range": 165.0, "radius": 130.0, "slow": 0.35, "slow_dur": 1.8, "color": Color("#4ade80"), "desc": "သံတင်းပုတ်ကြီးဖြင့် မြေပြင်ကို ရိုက်ခွဲသည်။"},
				{"name": "ယက္ခဟိန်းသံ", "type": "aoe_self", "mana": 55.0, "cd": 9.0, "dmg": 130.0, "scale": 0.9, "radius": 180.0, "stun": 1.1, "shield": 190.0, "color": Color("#a855f7"), "desc": "ဟိန်းဟောက်ပြီး ရန်သူများကို မူးဝေစေကာ ဒိုင်းရရှိသည်။"},
				{"name": "တောင်ကမ္ဘာပြိုကျ", "type": "aoe_self", "mana": 85.0, "cd": 25.0, "dmg": 310.0, "scale": 1.35, "radius": 240.0, "stun": 1.6, "color": Color("#22c55e"), "desc": "အားအင်အပြည့်ဖြင့် ခုန်ဆင်းရိုက်ချပြီး 1.6s မူးဝေစေသည်။"},
			],
		},
		{
			"id": "naga_princess",
			"name_mm": "နဂါးမင်းသမီး",
			"name_en": "Naga Princess",
			"title_mm": "ဧရာဝတီရေနဂါးသခင်မ",
			"role": "Mage",
			"weapon": "lotus",
			"primary_color": Color("#06b6d4"),
			"secondary_color": Color("#34d399"),
			"emblem": "န",
			"stats": {
				"hp": 730.0, "hp_growth": 70.0,
				"mana": 520.0, "mana_growth": 48.0,
				"atk": 62.0, "atk_growth": 8.2,
				"armor": 14.0, "armor_growth": 2.0,
				"speed": 236.0, "range": 330.0, "atk_rate": 1.0,
			},
			"passive": {"name": "ရေလှိုင်းစီးဆင်းမှု", "desc": "Mana ပြန်လည်ဖြည့်တင်းနှုန်း အခြားသူထက် +50% မြန်သည်။"},
			"skills": [
				{"name": "ရေနဂါးအဆိပ်", "type": "projectile", "mana": 50.0, "cd": 4.2, "dmg": 180.0, "scale": 1.25, "range": 410.0, "radius": 26.0, "speed": 580.0, "slow": 0.35, "slow_dur": 2.0, "color": Color("#22d3ee"), "desc": "ရေနဂါးစွမ်းအင်လှိုင်းဖြင့် ထိခိုက်နှေးကွေးစေသည်။"},
				{"name": "ဝဲဂယက်", "type": "aoe_target", "mana": 70.0, "cd": 8.5, "dmg": 195.0, "scale": 1.15, "range": 390.0, "radius": 145.0, "stun": 0.9, "color": Color("#2dd4bf"), "desc": "ပစ်မှတ်နေရာတွင် ရေဝဲဖန်တီးပြီး မူးဝေစေသည်။"},
				{"name": "ဧရာဝတီမုန်တိုင်း", "type": "aoe_target", "mana": 110.0, "cd": 23.0, "dmg": 410.0, "scale": 1.7, "range": 430.0, "radius": 195.0, "slow": 0.5, "slow_dur": 2.5, "color": Color("#0ea5e9"), "desc": "ကြီးမားသော ရေနဂါးမုန်တိုင်းကြီး ကျရောက်စေသည်။"},
			],
		},
		{
			"id": "white_tiger",
			"name_mm": "ကျားဖြူသခင်",
			"name_en": "White Tiger Lord",
			"title_mm": "တောနက်၏ လျှပ်စီး",
			"role": "Assassin",
			"weapon": "claw",
			"primary_color": Color("#e2e8f0"),
			"secondary_color": Color("#38bdf8"),
			"emblem": "ကျား",
			"stats": {
				"hp": 740.0, "hp_growth": 70.0,
				"mana": 330.0, "mana_growth": 25.0,
				"atk": 82.0, "atk_growth": 10.5,
				"armor": 16.0, "armor_growth": 2.2,
				"speed": 274.0, "range": 95.0, "atk_rate": 1.4,
			},
			"passive": {"name": "ကျားလျင်မြန်", "desc": "ပြေးနှုန်းအမြင့်ဆုံး ဖြစ်ပြီး Critical Hit 25% ရရှိသည်။"},
			"skills": [
				{"name": "ကျားခုန်ထိုးစစ်", "type": "dash_strike", "mana": 40.0, "cd": 4.2, "dmg": 165.0, "scale": 1.25, "range": 270.0, "radius": 90.0, "color": Color("#bae6fd"), "desc": "လျှပ်စီးလို ခုန်ဝင်ပြီး လက်သည်းဖြင့် ကုတ်ခြစ်သည်။"},
				{"name": "အမဲလိုက်စိတ်", "type": "buff", "mana": 45.0, "cd": 8.5, "speed_mult": 1.45, "atk_mult": 1.38, "duration": 3.5, "color": Color("#f8fafc"), "desc": "3.5s အတွင်း ပြေးနှုန်းနှင့် တိုက်ခိုက်အား အလွန်မြင့်တက်သည်။"},
				{"name": "ကျားဖြူအဆုံးသတ်", "type": "aoe_self", "mana": 85.0, "cd": 19.0, "dmg": 400.0, "scale": 1.75, "range": 0.0, "radius": 170.0, "color": Color("#7dd3fc"), "desc": "လျှပ်စီးအလျင်ဖြင့် ရန်သူများကို အစွမ်းကုန် ဖြတ်တောက်သည်။"},
			],
		},
		{
			"id": "shwe_hpyin_gyi",
			"name_mm": "ရွှေဖျင်းကြီး",
			"name_en": "Shwe Hpyin Gyi",
			"title_mm": "တောင်ပြုံးနတ်သခင် (ကြီး)",
			"role": "Marksman",
			"weapon": "bow",
			"primary_color": Color("#f59e0b"),
			"secondary_color": Color("#b45309"),
			"emblem": "ရွှေ",
			"stats": {
				"hp": 770.0, "hp_growth": 74.0,
				"mana": 340.0, "mana_growth": 26.0,
				"atk": 74.0, "atk_growth": 9.4,
				"armor": 17.0, "armor_growth": 2.4,
				"speed": 248.0, "range": 310.0, "atk_rate": 1.28,
			},
			"passive": {"name": "ညီနောင်သစ္စာ", "desc": "အနီးနားမဟာမိတ်ရှိလျှင် ATK +15% တိုးသည်။"},
			"skills": [
				{"name": "ရွှေလှံပစ်လွှတ်", "type": "projectile", "mana": 45.0, "cd": 4.0, "dmg": 160.0, "scale": 1.2, "range": 390.0, "radius": 24.0, "speed": 650.0, "color": Color("#fbbf24"), "desc": "ထိုးဖောက်အားကောင်းသော ရွှေလှံ ပစ်လွှတ်သည်။"},
				{"name": "နတ်မြင်းအဟုန်", "type": "buff", "mana": 50.0, "cd": 8.0, "speed_mult": 1.4, "atk_mult": 1.28, "duration": 3.5, "color": Color("#fcd34d"), "desc": "မြန်ဆန်စွာ ပြေးလွှားပြီး ပစ်ခတ်အား တိုးမြှင့်သည်။"},
				{"name": "တောင်ပြုံးလှံမိုး", "type": "projectile", "mana": 90.0, "cd": 21.0, "dmg": 220.0, "scale": 1.15, "range": 450.0, "radius": 26.0, "speed": 700.0, "count": 5, "spread": 0.14, "color": Color("#f59e0b"), "desc": "ရွှေလှံ ၅ ချောင်းကို တစ်ပြိုင်တည်း ပစ်လွှတ်သည်။"},
			],
		},
		{
			"id": "shwe_hpyin_lay",
			"name_mm": "ရွှေဖျင်းလေး",
			"name_en": "Shwe Hpyin Lay",
			"title_mm": "တောင်ပြုံးနတ်သခင် (ငယ်)",
			"role": "Assassin",
			"weapon": "sword",
			"primary_color": Color("#fb923c"),
			"secondary_color": Color("#be123c"),
			"emblem": "နတ်",
			"stats": {
				"hp": 730.0, "hp_growth": 68.0,
				"mana": 370.0, "mana_growth": 30.0,
				"atk": 79.0, "atk_growth": 9.8,
				"armor": 15.0, "armor_growth": 2.1,
				"speed": 266.0, "range": 120.0, "atk_rate": 1.35,
			},
			"passive": {"name": "ဝိညာဉ်အရိပ်", "desc": "Cooldown များ အခြားသူထက် အနည်းငယ် ပိုမြန်သည်။"},
			"skills": [
				{"name": "အရိပ်ဓားခုန်", "type": "dash_strike", "mana": 40.0, "cd": 4.0, "dmg": 150.0, "scale": 1.15, "range": 250.0, "radius": 88.0, "color": Color("#fdba74"), "desc": "အရိပ်အလျင်ဖြင့် ရန်သူထံ ခုန်ဝင်ထိုးနှက်သည်။"},
				{"name": "နတ်မီးပွား", "type": "projectile", "mana": 45.0, "cd": 5.0, "dmg": 145.0, "scale": 1.0, "range": 350.0, "radius": 22.0, "speed": 640.0, "count": 2, "spread": 0.14, "color": Color("#fb7185"), "desc": "ဝိညာဉ်ဓားမြောင် ၂ ချောင်း ပစ်လွှတ်သည်။"},
				{"name": "နတ်ဝိညာဉ်အက", "type": "aoe_self", "mana": 85.0, "cd": 18.5, "dmg": 370.0, "scale": 1.6, "radius": 180.0, "stun": 0.8, "color": Color("#f43f5e"), "desc": "အနီးနားရန်သူများကို လျင်မြန်စွာ လှည့်ပတ်တိုက်ခိုက်သည်။"},
			],
		},
		{
			"id": "metta_princess",
			"name_mm": "မင်းသမီးမေတ္တာ",
			"name_en": "Metta Princess",
			"title_mm": "ငြိမ်းချမ်းရေးအလင်းသခင်မ",
			"role": "Support",
			"weapon": "lotus",
			"primary_color": Color("#34d399"),
			"secondary_color": Color("#fef08a"),
			"emblem": "မေတ္တာ",
			"stats": {
				"hp": 840.0, "hp_growth": 82.0,
				"mana": 500.0, "mana_growth": 45.0,
				"atk": 48.0, "atk_growth": 5.2,
				"armor": 20.0, "armor_growth": 2.8,
				"speed": 240.0, "range": 280.0, "atk_rate": 1.0,
			},
			"passive": {"name": "အေးချမ်းသောအရိပ်", "desc": "အနီးနားမဟာမိတ်များ Armor +12 တိုးမြှင့်ပေးသည်။"},
			"skills": [
				{"name": "ငြိမ်းချမ်းရေးဒိုင်း", "type": "heal_shield", "mana": 55.0, "cd": 7.5, "heal": 160.0, "shield": 220.0, "radius": 270.0, "color": Color("#6ee7b7"), "desc": "မဟာမိတ်များကို ဒိုင်းနှင့် HP ဖြည့်ပေးသည်။"},
				{"name": "အလင်းကြိုး", "type": "projectile", "mana": 50.0, "cd": 6.0, "dmg": 120.0, "scale": 0.85, "range": 360.0, "radius": 24.0, "speed": 560.0, "stun": 0.9, "color": Color("#fde047"), "desc": "ရန်သူကို 0.9s မူးဝေစေသော အလင်းလုံး ပစ်သည်။"},
				{"name": "မေတ္တာတရားအလင်း", "type": "heal_shield", "mana": 95.0, "cd": 23.0, "heal": 360.0, "shield": 340.0, "radius": 520.0, "color": Color("#a7f3d0"), "desc": "အဖွဲ့သားအားလုံးကို အလွန်ကြီးမားသော ဒိုင်းနှင့် ကုသမှုပေးသည်။"},
			],
		},
		{
			"id": "gambira_sayar",
			"name_mm": "ဂမ္ဘီရဆရာ",
			"name_en": "Gambira Sayar",
			"title_mm": "မိုးကြိုးအင်းကွက်သခင်",
			"role": "Mage",
			"weapon": "staff",
			"primary_color": Color("#8b5cf6"),
			"secondary_color": Color("#fbbf24"),
			"emblem": "အင်း",
			"stats": {
				"hp": 710.0, "hp_growth": 66.0,
				"mana": 540.0, "mana_growth": 50.0,
				"atk": 66.0, "atk_growth": 8.6,
				"armor": 13.0, "armor_growth": 1.9,
				"speed": 234.0, "range": 350.0, "atk_rate": 0.98,
			},
			"passive": {"name": "အင်းကွက်ပညာ", "desc": "Skill ထိခိုက်အား +10% ပိုမိုပြင်းထန်သည်။"},
			"skills": [
				{"name": "မိုးကြိုးအင်း", "type": "aoe_target", "mana": 55.0, "cd": 4.8, "dmg": 195.0, "scale": 1.25, "range": 410.0, "radius": 115.0, "color": Color("#c4b5fd"), "desc": "ပစ်မှတ်နေရာသို့ မိုးကြိုးပစ်ချသည်။"},
				{"name": "ချည်နှောင်အင်း", "type": "projectile", "mana": 60.0, "cd": 7.5, "dmg": 135.0, "scale": 0.9, "range": 390.0, "radius": 24.0, "speed": 580.0, "stun": 1.1, "color": Color("#facc15"), "desc": "ရန်သူကို 1.1s ရပ်တန့်စေသော အင်းကွက် ပစ်လွှတ်သည်။"},
				{"name": "နတ်မိုးကြိုးမုန်တိုင်း", "type": "aoe_target", "mana": 115.0, "cd": 24.0, "dmg": 440.0, "scale": 1.8, "range": 440.0, "radius": 200.0, "stun": 1.0, "color": Color("#a78bfa"), "desc": "မိုးကြိုးမုန်တိုင်းကြီး ဖန်တီးပြီး အကြီးအကျယ် ဖျက်ဆီးသည်။"},
			],
		},
		{
			"id": "hlan_shay",
			"name_mm": "လှံရှည်သခင်",
			"name_en": "Hlan Shay Thakhin",
			"title_mm": "တံတိုင်းစောင့် လှံရှည်သူရဲ",
			"role": "Fighter",
			"weapon": "spear",
			"primary_color": Color("#0f766e"),
			"secondary_color": Color("#f59e0b"),
			"emblem": "ရှည်",
			"stats": {
				"hp": 940.0, "hp_growth": 92.0,
				"mana": 340.0, "mana_growth": 25.0,
				"atk": 70.0, "atk_growth": 8.4,
				"armor": 23.0, "armor_growth": 3.2,
				"speed": 238.0, "range": 130.0, "atk_rate": 1.08,
			},
			"passive": {"name": "အရှည်အားသာချက်", "desc": "Basic Attack အကွာအဝေး အခြား Fighter များထက် ပိုရှည်သည်။"},
			"skills": [
				{"name": "အကွာအဝေးလှံထိုး", "type": "projectile", "mana": 45.0, "cd": 4.2, "dmg": 165.0, "scale": 1.2, "range": 360.0, "radius": 22.0, "speed": 720.0, "color": Color("#2dd4bf"), "desc": "လျင်မြန်သော လှံချက်လှိုင်းဖြင့် ထိုးဖောက်တိုက်ခိုက်သည်။"},
				{"name": "ဝှေ့ယမ်းကာကွယ်", "type": "aoe_self", "mana": 55.0, "cd": 7.5, "dmg": 140.0, "scale": 0.95, "radius": 150.0, "shield": 160.0, "slow": 0.3, "slow_dur": 1.5, "color": Color("#fbbf24"), "desc": "လှံရှည်ကို လှည့်ဝှေ့ပြီး ရန်သူများကို နှေးကွေးစေသည်။"},
				{"name": "ရာဇလှံဖြတ်သန်း", "type": "dash_strike", "mana": 90.0, "cd": 21.0, "dmg": 340.0, "scale": 1.55, "range": 320.0, "radius": 130.0, "stun": 1.0, "color": Color("#14b8a6"), "desc": "အဝေးသို့ ထိုးဖောက်ခုန်ဝင်ပြီး အပြင်းအထန် ချေမှုန်းသည်။"},
			],
		},
	]


func _init_items() -> void:
	items = [
		{
			"id": "bagan_blade",
			"name": "ပုဂံဓားရှည်",
			"cost": 350,
			"atk": 28.0, "hp": 0.0, "armor": 0.0, "speed": 0.0, "mana": 0.0,
			"color": Color("#f97316"),
			"desc": "ATK +28",
		},
		{
			"id": "shwe_shield",
			"name": "ရွှေစည်းခုံဒိုင်း",
			"cost": 380,
			"atk": 0.0, "hp": 260.0, "armor": 14.0, "speed": 0.0, "mana": 0.0,
			"color": Color("#38bdf8"),
			"desc": "HP +260, Armor +14",
		},
		{
			"id": "naga_boots",
			"name": "နဂါးခြေနင်း",
			"cost": 260,
			"atk": 0.0, "hp": 60.0, "armor": 4.0, "speed": 42.0, "mana": 0.0,
			"color": Color("#34d399"),
			"desc": "Speed +42, HP +60",
		},
		{
			"id": "lotus_amulets",
			"name": "ကြာပန်းအဆောင်",
			"cost": 320,
			"atk": 12.0, "hp": 120.0, "armor": 0.0, "speed": 0.0, "mana": 180.0,
			"color": Color("#f472b6"),
			"desc": "Mana +180, HP +120, ATK +12",
		},
		{
			"id": "royal_crown",
			"name": "ရွှေသရဖူ",
			"cost": 650,
			"atk": 45.0, "hp": 280.0, "armor": 12.0, "speed": 18.0, "mana": 120.0,
			"color": Color("#facc15"),
			"desc": "ATK +45, HP +280, Armor +12",
		},
		{
			"id": "thunder_spear",
			"name": "မိုးကြိုးလှံ",
			"cost": 550,
			"atk": 52.0, "hp": 0.0, "armor": 0.0, "speed": 20.0, "mana": 0.0,
			"color": Color("#a78bfa"),
			"desc": "ATK +52, Speed +20",
		},
	]
