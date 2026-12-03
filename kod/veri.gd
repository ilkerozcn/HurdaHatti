extends Node2D
# =====================================================================
#  HURDA HATTI — VERİ
#  Sabitler: sınıflar, dallar, çipler, düşmanlar, eşyalar, olaylar, sektörler, piksel desenleri.
# =====================================================================

const SAVE_PATH := "user://hurda_hatti.json"
const FIELD := Rect2(420, 54, 852, 552)
# Yandan arena: üstte manzara (y 54-300), altta yer şeridi. Konumlar (pos) birimin gövde ortası;
# robotun ayağı pos + ROBOT_FOOT, düşmanın ayağı pos + sprite yüksekliğinin yarısı.
const GROUND_Y := 300.0           # manzara ile yer şeridinin sınırı (ufuk)
const POS_Y_MIN := 318.0          # birim konumlarının y sınırları (yer şeridi)
const POS_Y_MAX := 566.0
const UNIT_SC := 2.5              # sahadaki robot/düşman çizim ölçeği (sprite 32 px → 80 px)
const ROBOT_FOOT := 30.0
const GRID_O := Vector2(478, 340) # yerleşim ızgarasının sol üstü (konum uzayında)
const CELL_W := 85.0
const CELL_H := 80.0
const GCOLS := 4
const GROWS := 3
const REACTOR := Vector2(694, 254)   # lokomotifin kazan çekirdeği (sahanın arka ufkunda, raylar üstünde)
const LOCO_X := 610.0                # lokomotifin arka ucu; vagonlar bunun soluna dizilir
const LOCO_STACK := Vector2(743, 200)  # baca ağzı (duman buradan çıkar)
const REEL_O := Vector2(66, 108)
const RCELL := 96.0
const BENCH_Y := 618.0
const BIN := Rect2(1172, 618, 96, 86)
const MAX_WAVE := 20               # (eski) dalga sayısı; tren haritasında koşu 3 bölge bossuyla biter
# Tren haritası: 3 bölge (SECTORS sırasıyla), bölge başına MAP_COLS sütun + Hurda Lordu
const REGIONS := 3
# Makinist: savaşta buharla çalışan aktif yetenekler
const STEAM_MAX := 100.0
const STEAM_RATE := 8.0          # saniyede
const STEAM_KILL := 3.0          # düşman başına
const ABILITIES := [
	{"id": "blast", "name": "Buhar Patlaması", "cost": 40, "target": true, "r": 90.0, "col": Color("#cfe6ff"),
		"desc": "Seçtiğin noktada buhar patlar: alan hasarı, düşmanları geri iter ve kısa süre sersemletir."},
	{"id": "rain", "name": "Hurda Yağmuru", "cost": 60, "target": true, "r": 110.0, "col": Color("#c08a5a"),
		"desc": "Seçtiğin alana 3 saniye boyunca hurda yağar, içindeki düşmanlara sürekli hasar verir."},
	{"id": "repair", "name": "Acil Tamir", "cost": 50, "target": false, "r": 0.0, "col": Color("#6ee07a"),
		"desc": "Tüm robotların canı %25 dolar ve kalkan kazanırlar."},
]
const LORD_HP := [0.8, 1.15, 1.6]   # Hurda Lordu canı bölgeye göre
const MAP_COLS := 7
const MAP_X0 := 150.0
const MAP_DX := 140.0
const MAP_YC := 380.0
const MAP_DY := 120.0
const NODE_KINDS := ["battle", "elite", "shop", "event", "mine", "rest"]
const NODE_W := {"battle": 45, "elite": 12, "shop": 13, "event": 15, "mine": 8, "rest": 7}
# [ad, kısa açıklama, renk]
const NODE_INFO := {
	"battle": ["SAVAŞ", "Hurda ordusuyla savaş. Kazanırsan hurda.", Color("#d0482f")],
	"elite": ["ELİT", "Elit düşmanlar. Zor, ama ödülü büyük.", Color("#ff9a3c")],
	"shop": ["PAZAR", "Eşya, sınıf güçlendirmesi ve robot geliştirmesi al.", Color("#2f9e5a")],
	"event": ["OLAY", "Rastgele bir karşılaşma. Ne çıkacağı belli olmaz.", Color("#a46af7")],
	"mine": ["MADEN", "Hurda madeni: hurda ya da bedava bir robot.", Color("#c0a040")],
	"rest": ["TAMİR", "Tamirhane: lokomotifi onar ya da bir robotu geliştir.", Color("#4ab3e0")],
	"boss": ["LORD", "Bölgenin Hurda Lordu. Yenersen yeni bölgeye geçersin.", Color("#ff3b3b")],
}
# Vagonlar: trene takılan, oyunun kuralını değiştiren kalıcı (koşu boyu) parçalar
const VAGONS := [
	{"id": "coal", "name": "Kömür Vagonu", "col": Color("#5a5a66"), "desc": "Buhar %50 daha hızlı dolar."},
	{"id": "armor", "name": "Zırhlı Vagon", "col": Color("#8a8a9a"), "desc": "Savaş kaybedilince lokomotif yarım hasar alır."},
	{"id": "tesla", "name": "Tesla Vagonu", "col": Color("#a46af7"), "desc": "Tüm robotların vuruşlarının %15'i yakındaki düşmana şok sektirir."},
	{"id": "brandw", "name": "Marka Vagonu", "col": Color("#e0a040"), "desc": "Marka hatları 2 robot verir."},
	{"id": "shop", "name": "Atölye Vagonu", "col": Color("#c09030"), "desc": "Her emme +1 ek seviye puanı verir."},
	{"id": "casino", "name": "Kumarhane Vagonu", "col": Color("#d0482f"), "desc": "Her savaş durağında ilk çevirme bedava; +2 çevirme hakkı."},
	{"id": "shield", "name": "Kalkan Vagonu", "col": Color("#4f86e8"), "desc": "Savaş başında tüm robotlar canlarının %20'si kadar kalkan alır."},
	{"id": "cannon", "name": "Top Vagonu", "col": Color("#7a2a22"), "desc": "Tren savaşta 3 saniyede bir en kalabalık düşman grubuna top atar."},
	{"id": "hylab", "name": "Hibrit Laboratuvarı", "col": Color("#36c9ac"), "desc": "Terfide hibrit seçeneği her zaman çıkar; hibritler +%20 can ve ATK."},
	{"id": "loot", "name": "Yağma Vagonu", "col": Color("#ffd447"), "desc": "Düşman öldürünce gelen hurda ×1.5."},
	{"id": "reserve", "name": "Rezerv Vagonu", "col": Color("#6b7394"), "desc": "Raf +2 yuva."},
	{"id": "mech2", "name": "İkinci Makinist", "col": Color("#cfe6ff"), "desc": "Makinist yetenekleri %25 ucuz."},
	{"id": "press", "name": "Pres Vagonu", "col": Color("#8a5a2a"), "desc": "Her savaş durağında +2 bedava tekme."},
	{"id": "furnace", "name": "Hurda Fırını", "col": Color("#ff7a1a"), "desc": "Satılan robotlar 2 kat hurda verir."},
	{"id": "spare", "name": "Yedek Lokomotif", "col": Color("#6ee07a"), "desc": "Lokomotif bir kez yok olmak yerine %50 canla kurtulur."},
	{"id": "star", "name": "Yıldız Vagonu", "col": Color("#ff5ce1"), "desc": "Nadir robot çıkma ihtimali belirgin şekilde artar."},
]
# her bölgenin Hurda Lordu ve giriş sözü
const LORDS := ["dev", "king", "queen"]
const LORD_QUOTES := {
	"dev": "Bu hurdalık benim! Raylarını tek tek sökeceğim!",
	"king": "Fırınlarım sizin için kızgın, demir yığınları!",
	"queen": "Pas her şeyi yer. Sıra sende, makinist.",
}
const REGION_NAMES := ["Hurdalık", "Döküm Fabrikası", "Buzul Deposu"]
const SPIN_COSTS := [10, 15, 20, 25, 30, 35, 40, 45, 50, 55]
const KICK_COST := 8
# Arena: düşman ordusunun dizilimi ve gücü
const ARMY_FRONT_X := 950.0
const ARMY_BACK_X := 1215.0
const ARMY_BOSS_X := 1120.0
const ARMY_ROWS := 4
const ARMY_COL_GAP := 62.0
const ARMY_BUDGET := 0.55      # eski akış bütçesinin oranı (hepsi birden geldikleri için daha az düşman)
const ARMY_HP := 2.5           # buna karşılık daha dayanıklı
const ARMY_DMG := 1.55
const ABSORB_TIME := 0.6       # emme animasyonu süresi (sn)
const FINAL_TRIES := 2         # bir Hurda Lordu en fazla bu kadar denenir
const KITE_DIST := 70.0        # menzilli robot bu mesafedeki yakın dövüşçüden geri çekilir
const OVERTIME_AT := 45.0      # bu saniyeden sonra "aşırı ısınma": hasar her 10 sn'de ×1.5
const LINES := [
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)],
	[Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2)],
	[Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 2)],
	[Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 2)],
	[Vector2i(0, 2), Vector2i(1, 1), Vector2i(2, 0)],
]

const C_BG := Color("#0e1018")
const C_PANEL := Color("#1a1e2c")
const C_PANEL2 := Color("#222739")
const C_EDGE := Color("#3a4360")
const C_TEXT := Color("#e9edf8")
const C_DIM := Color("#8b94ae")
const C_GOLD := Color("#ffd447")
const C_RED := Color("#ff5a5f")
const C_GREEN := Color("#6ee07a")
const C_BLUE := Color("#4f9dff")

# ---------------------------------------------------------------- DATA
const CLS := [
	{"name": "Kalkan", "color": Color("#4f86e8"), "hp": 260.0, "atk": 10.0, "aspd": 0.8, "range": 30.0, "move": 75.0, "leash": 120.0, "kind": "melee",
		"desc": "Ön safı tutar. Yakınındaki düşmanları üstüne çeker."},
	{"name": "Nişancı", "color": Color("#eaa53a"), "hp": 95.0, "atk": 17.0, "aspd": 1.0, "range": 250.0, "move": 50.0, "leash": 0.0, "kind": "ranged",
		"desc": "Yerinden kıpırdamaz, uzaktaki tek hedefe ateş eder."},
	{"name": "Kesici", "color": Color("#e45555"), "hp": 150.0, "atk": 24.0, "aspd": 1.1, "range": 30.0, "move": 95.0, "leash": 180.0, "kind": "melee",
		"desc": "Yüksek hasarlı yakın dövüşçü. Yakındaki düşmana koşar."},
	{"name": "Tesla", "color": Color("#a46af7"), "hp": 85.0, "atk": 13.0, "aspd": 0.7, "range": 190.0, "move": 50.0, "leash": 0.0, "kind": "ranged",
		"desc": "Yıldırımı 3 düşman arasında sektirir."},
	{"name": "Akıncı", "color": Color("#36c9ac"), "hp": 125.0, "atk": 14.0, "aspd": 1.6, "range": 26.0, "move": 160.0, "leash": 460.0, "kind": "melee",
		"desc": "Çok hızlı. Bütün sahada avlanır."},
	{"name": "Tamirci", "color": Color("#77cf4b"), "hp": 100.0, "atk": 6.0, "aspd": 0.9, "range": 180.0, "move": 55.0, "leash": 0.0, "kind": "ranged",
		"desc": "Menzildeki en hasarlı robotu onarır."},
	{"name": "Topçu", "color": Color("#c08a5a"), "hp": 110.0, "atk": 30.0, "aspd": 0.45, "range": 340.0, "move": 40.0, "leash": 0.0, "kind": "ranged",
		"desc": "Uzağa kavisli havan mermisi atar. Düştüğü yerde alan hasarı verir."},
	{"name": "Mühendis", "color": Color("#e4d24a"), "hp": 120.0, "atk": 9.0, "aspd": 0.8, "range": 170.0, "move": 50.0, "leash": 0.0, "kind": "ranged",
		"desc": "Sahaya otomatik taret kurar. Taretler 15 sn ateş eder."},
	{"name": "Dron Ustası", "color": Color("#ff6fb0"), "hp": 95.0, "atk": 10.0, "aspd": 1.1, "range": 260.0, "move": 50.0, "leash": 0.0, "kind": "ranged",
		"desc": "Düşmanlara saldıran 2 dron yönetir. Kendisi ateş etmez."},
]

const BRANCH := [
	[["Sur", "Kale", "Can +%35 (son formda +%60), hasar azaltma +%20 (+%30). Daha geniş alandan düşman çeker."],
	 ["Diken", "Kirpi", "Aldığı hasarın %35'ini (son formda %60) saldırana yansıtır. ATK +%30."]],
	[["Keskin", "Avcı", "Kritik şansı +%25 (son formda +%40), kritik ×2.5 (×3). Menzil +60."],
	 ["Seri", "Makineli", "Saldırı hızı ×1.7 (son formda ×2.2)."]],
	[["Kasırga", "Tayfun", "Her vuruş çevredeki tüm düşmanlara %70 (son formda %100) hasar verir."],
	 ["Cellat", "İnfazcı", "Canı %35'in altındaki düşmana ×2 (son formda ×3) hasar. ATK +%15."]],
	[["Fırtına", "Yıldırım", "Yıldırım +2 (son formda +4) hedefe daha sıçrar."],
	 ["Şok", "Felç", "Vurduğunu %40 (son formda %55) yavaşlatır. ATK +%15."]],
	[["Gölge", "Hayalet", "%30 (son formda %45) ihtimalle saldırıdan kaçar. Hız +%20."],
	 ["Yağmacı", "Korsan", "Her öldürmede +2 (son formda +4) hurda. ATK +%25."]],
	[["Hücre", "Bariyer", "Onarım ×1.3 (son formda ×1.6), 2 (3) hedef. Fazla onarım kalkana döner."],
	 ["Aşırı Yük", "Çekirdek", "Menzilindeki robotlara saldırı hızı +%20 (son formda +%35)."]],
	[["Havan", "Volkan", "Mermi düştüğü yeri 3 sn yakar. Patlama alanı +%25 (son formda +%50)."],
	 ["Kuşatma", "Yıkıcı", "Ağır mermi: ATK ×1.8 (son formda ×2.6). Lordlara +%50 hasar."]],
	[["Kule Ustası", "Kale Mimarı", "3 (son formda 4) tarete kadar kurar. Taretler +%40 (son formda +%80) güçlü."],
	 ["Mayıncı", "Yıkım Uzmanı", "Taret yerine düşman yoluna mayın döşer: her 4 (son formda 3) sn'de bir."]],
	[["Sürü", "Kovan Zihni", "+2 (son formda +4) dron. Dronlar biraz daha zayıf."],
	 ["Avcı Dronu", "Yırtıcı", "Tek dev dron: hasar ×3 (son formda ×5), kritik +%20."]],
]

const TRAITS := [
	["Paslanmaz", "Can +%20"],
	["Hızlı Tetik", "Saldırı hızı +%15"],
	["Ağır Vuruş", "ATK +%20"],
	["Uzun Kol", "Menzil +%20"],
	["Vampir Devre", "Verdiği hasarın %12'si kadar iyileşir"],
	["Hurdacı", "Öldürme başına +1 hurda"],
	["Kararlı", "Aldığı hasar -%12"],
	["Kritik Çip", "Kritik şansı +%15"],
	["Aşırı Isınma", "ATK +%35, can -%15"],
	["Yedek Pil", "Dalga başına bir kez %40 canla geri döner"],
	["Mıknatıs", "Vurduğunu %20 yavaşlatır"],
	["Öncü", "Dalganın ilk 6 saniyesi saldırı hızı +%60"],
]

const MODS := [
	["Zırh Plakası", "Can +%12 / seviye"],
	["Optik", "Menzil +%8 ve kritik +%3 / seviye"],
	["Bileme", "ATK +%10 / seviye"],
	["Kıvılcım", "Vuruşta %8 / seviye ihtimalle yakındaki düşmana %60 hasarlı kıvılcım"],
	["Turbo", "Saldırı hızı +%9 / seviye"],
	["Nano Onarım", "Saniyede canın %0.8'i / seviye yenilenir"],
	["Patlayıcı Başlık", "Patlama alanı ve ATK +%8 / seviye"],
	["Taret Çekirdeği", "Taret, mayın ve dron gücü +%12 / seviye"],
	["Uzun Anten", "Menzil +%10, dron gücü +%5 / seviye"],
]

# Markalar: sahada aynı markadan 2 / 4 / 6 robot olunca kademe kuralları açılır.
# [ad, renk, tema, [2 robot, 4 robot, 6 robot]]
const BRANDS := [
	["Demir Yumruk", Color("#e0674a"), "Dayanıklılık", ["Can +%20.", "Savaş başında canlarının %15'i kadar kalkan.", "Her biri savaşta bir kez %40 canla ayağa kalkar."]],
	["Volt Atölyesi", Color("#4ab3e0"), "Elektrik", ["Saldırı hızı +%15.", "Vuruşların %20'si yakındaki düşmana şok sektirir.", "Savaşa %50 enerjiyle başlarlar, enerji %40 hızlı dolar."]],
	["Kuzgun İşleri", Color("#b17ae8"), "Suikast", ["Kritik şansı +%12.", "Kritik hasarı +0.6.", "Canı %35'in altındaki düşmana ×2 hasar; ilk vuruş garanti kritik."]],
	["Pas Kardeşleri", Color("#e0a040"), "Hurda", ["Öldürme başına +1 hurda.", "Dalga sonunda elindeki hurdanın %10'u kadar faiz (en çok 20).", "Kazanılan her savaştan sonra rastgele bir Pas Kardeşleri robotu +1 Sv."]],
	["Yeşil Çark", Color("#6ed07a"), "Destek", ["Saniyede canın %1'i yenilenir.", "120 px içindeki tüm dostlara +%10 hasar.", "Bir dost düşünce yakınındakiler canlarının %25'i kadar onarılır."]],
]
const BRAND_NEED := [2, 4, 6]

const RAR := [
	["Paslı", Color("#a39588"), 1.0],
	["Çelik", Color("#dce6f2"), 1.3],
	["Krom", Color("#5fe3ff"), 1.7],
	["Altın", Color("#ffcc3d"), 2.2],
	["Plazma", Color("#ff5ce1"), 3.0],
]
const STAR_MULT := [1.0, 1.0, 1.55, 2.3]   # terfi kademesine göre (1 = terfisiz, 2 = 1. terfi, 3 = son form)
# Emme seviyesi: Sv = 1 + emme puanı (en fazla LV_MAX). Her seviye statlara +LV_STEP.
const LV_MAX := 10
const LV_STEP := 0.06
const PROMO1_LV := 3
const PROMO2_LV := 7
const HYBRID := 2   # robot.branch == HYBRID → hibrit terfi (robot.inf = kaynak sınıf)

# Hibrit terfi: robotun en çok emdiği YABANCI sınıftan gelen aşı.
# [ad öneki, 1. terfi açıklaması, son form açıklaması]
const INFUSE := [
	["Zırhlı", "Zırh +%20, can +%25, yakındaki düşmanları üstüne çeker.", "Zırh +%30, can +%40, düşmanları üstüne çeker."],
	["Keskin", "Kritik şansı +%20, kritik hasarı +%50.", "Kritik şansı +%30, kritik hasarı +%50."],
	["Biçen", "Her vuruş çevredeki düşmanlara %40 hasar sıçratır.", "Her vuruş çevredeki düşmanlara %70 hasar sıçratır."],
	["Şoklu", "Vuruşların %30'u yakındaki düşmana kıvılcım sektirir.", "Vuruşların %45'i yakındaki düşmana kıvılcım sektirir."],
	["Çevik", "Saldırı hızı +%25, %10 kaçınma.", "Saldırı hızı +%40, %20 kaçınma."],
	["Onarımlı", "Verdiği hasarın %15'i kadar iyileşir, sürekli onarılır.", "Verdiği hasarın %25'i kadar iyileşir, sürekli onarılır."],
	["Ağır", "ATK +%20, lordlara +%40 hasar.", "ATK +%35, lordlara +%40 hasar."],
	["Taretli", "Yanına 1 taret kurar.", "Yanına 2 taret kurar, taretler daha güçlü."],
	["Dronlu", "Kendisine eşlik eden 1 saldırı dronu yönetir.", "Kendisine eşlik eden 2 saldırı dronu yönetir."],
]

const CHIPS := [
	{"id": "joker", "name": "Joker Dişli", "max": 1, "desc": "Makaralara Joker eklenir. Joker her sembolün yerine geçer."},
	{"id": "hot", "name": "Sıcak Makara", "max": 3, "desc": "Hat tutma şansı artar."},
	{"id": "cheap", "name": "Yağlı Kol", "max": 1, "desc": "Çevirme maliyetleri %25 düşer."},
	{"id": "spins", "name": "Ek Jeton", "max": 2, "desc": "Dalga başına +2 çevirme hakkı."},
	{"id": "kick", "name": "Çelik Bot", "max": 2, "desc": "Dalga başına +1 bedava tekme."},
	{"id": "field", "name": "Geniş Hat", "max": 2, "desc": "Saha limiti +1."},
	{"id": "bench", "name": "Raf Genişletme", "max": 1, "desc": "Bekleme rafı +2 yuva."},
	{"id": "interest", "name": "Hurda Faizi", "max": 1, "desc": "Dalga sonunda elindeki hurdanın %15'i kadar faiz (en çok 25)."},
	{"id": "luck", "name": "Parlak Kaplama", "max": 2, "desc": "Nadir robot çıkma şansı artar."},
	{"id": "diag", "name": "Çapraz Ustalık", "max": 1, "desc": "Çapraz hatlardan çıkan robotlar +1 nadirlik kazanır."},
	{"id": "reactor", "name": "Lokomotif Takviyesi", "max": 3, "desc": "Lokomotif +40 maks. can kazanır ve tamamen onarılır."},
	{"id": "turret", "name": "Lokomotif Topu", "max": 1, "desc": "Lokomotif saniyede bir ateş eder. Hasar: en yüksek robot ATK'sının %60'ı."},
	{"id": "melt", "name": "Emme Ustası", "max": 1, "desc": "Her emme +1 ek seviye puanı verir."},
	{"id": "repair", "name": "Tamir Ağı", "max": 1, "desc": "Savaşta tüm robotlar saniyede canının %1.5'ini yeniler."},
	{"id": "overclock", "name": "Hız Aşırtma", "max": 2, "desc": "Tüm robotlar +%12 saldırı hızı."},
	{"id": "edge", "name": "Keskin Kenar", "max": 2, "desc": "Tüm robotlar +%12 ATK."},
	{"id": "press", "name": "Hidrolik Pres", "max": 1, "desc": "Dalga başına bir kez: tabloda en az 2 kez görünen sembole tıkla, hepsi ezilip yenilenir."},
	{"id": "bounty", "name": "Ödül Avcısı", "max": 1, "desc": "Her öldürme +1 hurda."},
]

const EN := {
	"bug": {"name": "Pas Böceği", "hp": 34.0, "spd": 62.0, "dmg": 5.0, "aspd": 1.2, "range": 12.0, "cost": 1.0, "reward": 1, "rad": 10.0, "minw": 1, "w": 3.0, "desc": "Hızlı ve zayıf."},
	"walker": {"name": "Yürüyen Hurda", "hp": 80.0, "spd": 38.0, "dmg": 9.0, "aspd": 0.9, "range": 14.0, "cost": 2.0, "reward": 2, "rad": 13.0, "minw": 1, "w": 3.0, "desc": "Sıradan piyade."},
	"flyer": {"name": "Vızıltı", "hp": 50.0, "spd": 70.0, "dmg": 7.0, "aspd": 1.0, "range": 12.0, "cost": 2.0, "reward": 2, "rad": 12.0, "minw": 3, "w": 2.0, "desc": "Uçar. Mayınlara, yerdeki ateşe ve Kalkan'ın çekmesine takılmaz."},
	"shield": {"name": "Kalkanlı", "hp": 190.0, "spd": 27.0, "dmg": 12.0, "aspd": 0.7, "range": 14.0, "cost": 4.0, "reward": 3, "rad": 15.0, "minw": 4, "w": 2.0, "desc": "Gelen hasarın %35'ini engeller."},
	"gunner": {"name": "Pas Topçusu", "hp": 70.0, "spd": 32.0, "dmg": 11.0, "aspd": 0.6, "range": 150.0, "cost": 3.0, "reward": 3, "rad": 13.0, "minw": 6, "w": 2.0, "desc": "Uzaktan ateş eder."},
	"welder": {"name": "Kaynakçı", "hp": 60.0, "spd": 40.0, "dmg": 4.0, "aspd": 1.0, "range": 12.0, "cost": 3.0, "reward": 3, "rad": 12.0, "minw": 9, "w": 1.2, "desc": "Yakındaki düşmanları kaynakla onarır. Önce onu indir!"},
	"splitter": {"name": "Bölünen", "hp": 120.0, "spd": 30.0, "dmg": 10.0, "aspd": 0.9, "range": 14.0, "cost": 4.0, "reward": 2, "rad": 15.0, "minw": 11, "w": 1.5, "desc": "Ölünce iki Pas Böceği'ne bölünür."},
	"stalker": {"name": "Sinsi", "hp": 70.0, "spd": 46.0, "dmg": 14.0, "aspd": 1.0, "range": 12.0, "cost": 3.0, "reward": 3, "rad": 12.0, "minw": 7, "w": 1.4, "desc": "Görünmez. Robotlara yaklaşınca ya da vurulunca görünür olur; uzaktakiler onu hedef alamaz."},
	"jammer": {"name": "Bozucu", "hp": 90.0, "spd": 32.0, "dmg": 6.0, "aspd": 0.8, "range": 12.0, "cost": 3.0, "reward": 3, "rad": 13.0, "minw": 6, "w": 1.2, "desc": "Çevresindeki robotların enerji kazanmasını durdurur, saldırılarını %30 yavaşlatır."},
	"ram": {"name": "Koçbaşı", "hp": 160.0, "spd": 30.0, "dmg": 18.0, "aspd": 0.7, "range": 14.0, "cost": 4.0, "reward": 3, "rad": 15.0, "minw": 5, "w": 1.4, "desc": "Ara ara hücuma kalkar, önündeki robotları savurur."},
	"leaper": {"name": "Sıçrayan", "hp": 75.0, "spd": 40.0, "dmg": 12.0, "aspd": 1.0, "range": 12.0, "cost": 3.0, "reward": 3, "rad": 12.0, "minw": 8, "w": 1.4, "desc": "Ön safın üstünden atlayıp arkadaki uzak menzilli robotlara dalar."},
	"bulwark": {"name": "Kalkan Jeneratörü", "hp": 150.0, "spd": 26.0, "dmg": 8.0, "aspd": 0.8, "range": 14.0, "cost": 4.0, "reward": 4, "rad": 15.0, "minw": 10, "w": 1.0, "desc": "Her 5 sn'de yakındaki düşmanlara kalkan verir."},
	"hive": {"name": "Kovan", "hp": 320.0, "spd": 18.0, "dmg": 10.0, "aspd": 0.8, "range": 16.0, "cost": 6.0, "reward": 6, "rad": 18.0, "minw": 12, "w": 0.8, "desc": "Yavaş ilerler ve sürekli Pas Böceği doğurur."},
	"magma": {"name": "Magma Yürüyen", "hp": 140.0, "spd": 30.0, "dmg": 12.0, "aspd": 0.9, "range": 14.0, "cost": 3.0, "reward": 3, "rad": 13.0, "minw": 2, "w": 2.0, "sector": 1, "desc": "Döküm Fabrikası'na özel. Arkasında robotları yakan erimiş metal bırakır."},
	"frost": {"name": "Buz Yürüyen", "hp": 120.0, "spd": 32.0, "dmg": 9.0, "aspd": 1.0, "range": 14.0, "cost": 3.0, "reward": 3, "rad": 13.0, "minw": 2, "w": 2.0, "sector": 2, "desc": "Buzul Deposu'na özel. Vurduğu robotu dondurur: saldırı hızı yarıya iner."},
	"bomber": {"name": "Kazan", "hp": 60.0, "spd": 50.0, "dmg": 42.0, "aspd": 1.0, "range": 12.0, "cost": 3.0, "reward": 2, "rad": 12.0, "minw": 8, "w": 1.5, "desc": "Temas edince patlar, çevresine hasar verir."},
	"dev": {"name": "Paslı Baron", "lord": true, "hp": 11000.0, "spd": 19.0, "dmg": 45.0, "aspd": 0.45, "range": 22.0, "cost": 0.0, "reward": 40, "rad": 30.0, "minw": 99, "w": 0.0, "desc": "HURDALIK LORDU. Yere vurup çevresindeki her şeye hasar verir."},
	"king": {"name": "Erimiş Kral", "lord": true, "hp": 16000.0, "spd": 18.0, "dmg": 40.0, "aspd": 0.5, "range": 24.0, "cost": 0.0, "reward": 60, "rad": 30.0, "minw": 99, "w": 0.0, "desc": "DÖKÜM LORDU. Robotların altına lav döker; yarı canında erimiş kalkan kuşanır, kalkan dururken sersemletilemez."},
	"queen": {"name": "Pas Kraliçesi", "lord": true, "hp": 34000.0, "spd": 16.0, "dmg": 40.0, "aspd": 0.6, "range": 130.0, "cost": 0.0, "reward": 80, "rad": 30.0, "minw": 99, "w": 0.0, "desc": "BUZUL LORDU. Uzaktan ateş eder, durmadan böcek doğurur."},
}

const SECTORS := [
	{"name": "Hurdalık", "desc": "Paslı bir çöplük. Özel kural yok. Her şeyin başladığı yer.", "floor": [Color("#22222f"), Color("#262636"), Color("#5a3220")], "unlock": ""},
	{"name": "Döküm Fabrikası", "desc": "Erimiş metal kanalları ara ara patlar, yakındaki herkese hasar verir. Düşmanlar +%10 can, ödüller +%25.", "floor": [Color("#2b1d1b"), Color("#33221e"), Color("#9a3a10")], "unlock": "Herhangi bir koşuda 10. dalgaya ulaş"},
	{"name": "Buzul Deposu", "desc": "Soğuk her şeyi %15 yavaşlatır. Raf 8 yuva. Kar fırtınası altında savaş.", "floor": [Color("#1d2533"), Color("#222b3b"), Color("#6a8cae")], "unlock": "Bir koşuyu kazan"},
]

const ITEMS := [
	{"id": "b0", "name": "Takviyeli Plaka", "cost": 30, "kind": "class", "cls": 0, "desc": "Tüm Kalkanlar: can +%30."},
	{"id": "b1", "name": "Tungsten Mermi", "cost": 30, "kind": "class", "cls": 1, "desc": "Tüm Nişancılar: ATK +%25."},
	{"id": "b2", "name": "Elmas Diş", "cost": 30, "kind": "class", "cls": 2, "desc": "Tüm Kesiciler: ATK +%25."},
	{"id": "b3", "name": "Süper İletken", "cost": 30, "kind": "class", "cls": 3, "desc": "Tüm Teslalar: +1 sıçrama, ATK +%10."},
	{"id": "b4", "name": "Nitro", "cost": 30, "kind": "class", "cls": 4, "desc": "Tüm Akıncılar: saldırı hızı +%25."},
	{"id": "b5", "name": "Nano Sprey", "cost": 30, "kind": "class", "cls": 5, "desc": "Tüm Tamirciler: onarım +%30."},
	{"id": "b6", "name": "Ağır Barut", "cost": 30, "kind": "class", "cls": 6, "desc": "Tüm Topçular: ATK +%25."},
	{"id": "b7", "name": "Hızlı Montaj", "cost": 30, "kind": "class", "cls": 7, "desc": "Tüm Mühendisler: taret ve mayın gücü +%30."},
	{"id": "b8", "name": "Pil Paketi", "cost": 30, "kind": "class", "cls": 8, "desc": "Tüm Dron Ustaları: dron gücü +%30."},
	{"id": "repair", "name": "Kaynak Takımı", "cost": 20, "kind": "now", "desc": "Lokomotifi 40 can onarır."},
	{"id": "token", "name": "Jeton Kesesi", "cost": 25, "kind": "now", "desc": "Bu dalga +2 çevirme hakkı."},
	{"id": "boots", "name": "Yedek Bot", "cost": 15, "kind": "now", "desc": "Bu dalga +2 bedava tekme."},
	{"id": "polish", "name": "Cila", "cost": 45, "kind": "robot", "desc": "Seçtiğin robotun nadirliği +1."},
	{"id": "train", "name": "Eğitim Çipi", "cost": 25, "kind": "robot", "desc": "Seçtiğin robota +2 emme seviyesi."},
	{"id": "rewire", "name": "Yeniden Kablolama", "cost": 15, "kind": "robot", "desc": "Seçtiğin robotun özelliğini yeniden atar."},
	{"id": "rebrand", "name": "Etiket Makinesi", "cost": 15, "kind": "robot", "desc": "Seçtiğin robotun markasını değiştirir."},
	{"id": "mines", "name": "Mayın Tarlası", "cost": 35, "kind": "perm", "desc": "Her dalga başında düşman yoluna 3 mayın döşenir. Birikir."},
	{"id": "plating", "name": "Lokomotif Kaplaması", "cost": 35, "kind": "perm", "desc": "Lokomotif +30 maks. can."},
	{"id": "scope", "name": "Hedef Yazılımı", "cost": 40, "kind": "perm", "desc": "Tüm robotlar: kritik şansı +%6."},
	{"id": "cooler", "name": "Sıvı Soğutma", "cost": 40, "kind": "perm", "desc": "Tüm robotlar: saldırı hızı +%7."},
]

const EVENTS := [
	{"title": "Kaçak Tüccar", "text": "Gölgelerden paslı bir tüccar çıkıyor: \"Sana parlak bir şey göstereyim mi, ortak?\"", "opts": [["50 hurda ver: ALTIN robot al", "trader_buy"], ["Uzaklaş", "none"]]},
	{"title": "Paslı Sandık", "text": "Yolda kilitli bir sandık buldun. İçinden tuhaf bir tıkırtı geliyor.", "opts": [["Zorla aç (%65: +90 hurda, %35: patlar, lokomotif -25)", "chest_open"], ["Dokunma", "none"]]},
	{"title": "Hurda Yağmuru", "text": "Gökyüzünden metal parçaları yağıyor!", "opts": [["Topla: +60 hurda", "rain_gold"], ["Makineye besle: bu dalga +3 çevirme", "rain_spin"]]},
	{"title": "Kayıp Robot", "text": "Hasarlı ama çalışan bir robot sana doğru topallıyor.", "opts": [["Orduna kat (KROM robot)", "stray_take"], ["Parçalarına ayır: +40 hurda", "stray_scrap"]]},
	{"title": "Aşırı Gerilim", "text": "Lokomotif tehlikeli bir güç dalgası yayıyor. Bu enerjiyi robotlara aktarabilirsin.", "opts": [["Aktar: robotlar kalıcı +%10 ATK, lokomotif -25 maks. can", "surge_take"], ["Topraklama yap", "none"]]},
	{"title": "Yaşlı Mühendis", "text": "\"Bu kadar hurdayla iyi iş çıkarmışsın evlat. Gel biraz yardım edeyim.\"", "opts": [["En güçlü robotuna +3 emme seviyesi", "eng_xp"], ["Lokomotifi tamamen onar", "eng_heal"]]},
	{"title": "Kara Borsa", "text": "Kapüşonlu biri sana parlayan bir çip uzatıyor. Fiyatı tuzlu.", "opts": [["70 hurda ver: çip seç", "black_chip"], ["Geç", "none"]]},
	{"title": "Pas Fırtınası", "text": "Ufukta turuncu bir bulut. Fırtına düşmanları güçlendirecek ama beraberinde bolca hurda getirecek.", "opts": [["Fırtınaya gir: sonraki dalga düşman canı +%25, ödüller x2", "storm_in"], ["Sığınağa çekil", "none"]]},
]

const AFFIX := [["Hızlı", "Hız +%40"], ["Zırhlı", "Zırh +%20"], ["Yenilenen", "Saniyede %2 can yeniler"], ["Kalkanlı", "Canının yarısı kadar kalkan"]]
const CALM_PROG := [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62], [57, 60, 64], [53, 57, 60], [55, 59, 62], [52, 56, 59]]
const FIGHT_PROG := [[50, 53, 57], [50, 53, 57], [46, 50, 53], [48, 52, 55], [50, 53, 57], [50, 53, 57], [46, 50, 53], [45, 49, 52]]
# yer şeridinin arka kenarındaki dekor (ayak konumu)
const PROPS := [["tires", 540, 318], ["barrel", 600, 314], ["crate", 880, 316], ["barrel", 935, 312], ["girder", 1040, 318], ["crate", 1160, 316], ["barrel", 1222, 312]]

const SKILLS := {
	"wall": ["Kalkan Duvarı", "Canının %30'u kadar kalkan kazanır, yakındaki düşmanları 3 sn üstüne çeker."],
	"rampart": ["Kale Duvarı", "Canının %50'si kadar kalkan kazanır, yanındaki robotlara da kalkan verir, düşmanları üstüne çeker."],
	"spikes": ["Diken Patlaması", "Çevresine canıyla orantılı hasar verir. 4 sn boyunca yansıtma iki katına çıkar."],
	"pierce": ["Delici Atış", "Hattaki tüm düşmanları delip geçen %300 hasarlı atış."],
	"snipe": ["Suikast", "Sahadaki en canlı düşmana garantili kritik, %600 hasar."],
	"barrage": ["Mermi Yağmuru", "Bir süre menzildeki düşmanlara durmadan seri ateş açar."],
	"spin": ["Dönen Testere", "2 sn döner, çevresindeki herkese sürekli hasar verir."],
	"cyclone": ["Kasırga", "Daha uzun ve geniş döner, düşmanları kendine çeker."],
	"execute": ["İnfaz", "En zayıf düşmanın yanına sıçrar, %500 hasar. Öldürürse yetenek hızla tekrar dolar."],
	"strike": ["Yıldırım Çarpması", "En kalabalık gruba gökten yıldırım: %250 alan hasarı ve sersemletme."],
	"storm": ["Fırtına Bulutu", "4 sn boyunca rastgele düşmanlara yıldırım yağdırır."],
	"emp": ["EMP", "Çevresindeki tüm düşmanları sersemletir ve hasar verir."],
	"charge": ["Hücum", "En uzaktaki düşmana dalar, yolundaki herkese %200 hasar."],
	"shadow": ["Gölge Dansı", "Dokunulmaz olur, düşmanlar arasında ışınlanarak art arda vurur."],
	"plunder": ["Yağma", "Hücum eder. 5 sn boyunca öldürmeler 3 kat hurda verir."],
	"wave": ["Onarım Dalgası", "Yakındaki tüm robotları onarır, lokomotife de biraz can verir."],
	"dome": ["Bariyer Kubbesi", "Tüm robotlara canlarının %25'i kadar kalkan verir."],
	"overdrive": ["Aşırı Yük", "Tüm robotlara 4 sn boyunca +%50 saldırı hızı."],
	"bombard": ["Bombardıman", "En kalabalık bölgeye 5 havan mermisi yağdırır."],
	"napalm": ["Napalm", "Dev bir alanı 6 sn boyunca yakar."],
	"demolish": ["Yıkım Mermisi", "En canlı düşmana %800 hasarlı dev mermi."],
	"quickbuild": ["Hızlı Kurulum", "Anında yeni taret kurar, tüm taretlerinin ömrünü yeniler."],
	"towerboost": ["Taret Aşırı Yükü", "Taretlerini 6 sn boyunca iki kat hızlı ateş ettirir."],
	"minefield": ["Mayın Tarlası", "Düşman yoluna anında 6 mayın döşer."],
	"swarm": ["Dron Sürüsü", "6 sn boyunca 4 geçici dron çağırır."],
	"hivemind": ["Kovan", "6 sn boyunca 8 geçici dron çağırır."],
	"dive": ["Ölüm Dalışı", "Dev dron en canlı düşmana dalar: %600 kritik hasar."],
}
const SKILL_MAP := [["wall", "rampart", "spikes"], ["pierce", "snipe", "barrage"], ["spin", "cyclone", "execute"], ["strike", "storm", "emp"], ["charge", "shadow", "plunder"], ["wave", "dome", "overdrive"], ["bombard", "napalm", "demolish"], ["quickbuild", "towerboost", "minefield"], ["swarm", "hivemind", "dive"]]
const JOKER := 99
const THEMES := [
	{"name": "Karışık", "minw": 1, "w": {}},
	{"name": "Sürü", "minw": 3, "w": {"bug": 4.0, "splitter": 2.5, "hive": 2.5}},
	{"name": "Hava Saldırısı", "minw": 4, "w": {"flyer": 6.0, "leaper": 2.0}},
	{"name": "Zırhlı Konvoy", "minw": 5, "w": {"shield": 3.0, "ram": 3.0, "bulwark": 2.5, "gunner": 1.5}},
	{"name": "Sabotaj", "minw": 7, "w": {"stalker": 3.5, "jammer": 3.0, "leaper": 2.0}},
	{"name": "Kuşatma", "minw": 7, "w": {"gunner": 3.5, "bomber": 3.0, "welder": 2.0}},
]

const META := [
	{"id": "reactor", "name": "Zırhlı Lokomotif", "desc": "Lokomotif +25 maks. can.", "max": 4, "cost": [4, 8, 12, 16]},
	{"id": "start", "name": "Kumbara", "desc": "Koşuya +25 hurda ile başla.", "max": 4, "cost": [3, 6, 9, 12]},
	{"id": "kick", "name": "Usta Tekme", "desc": "Dalga başına +1 bedava tekme.", "max": 2, "cost": [8, 16]},
	{"id": "luck", "name": "Parlak Makara", "desc": "Nadir robot çıkma şansı artar.", "max": 3, "cost": [6, 12, 18]},
	{"id": "hot", "name": "Ayarlı Makara", "desc": "Hat tutma şansı artar.", "max": 3, "cost": [5, 10, 15]},
	{"id": "field", "name": "Geniş Saha", "desc": "Saha limiti +1.", "max": 2, "cost": [10, 20]},
	{"id": "chip", "name": "Çip Rafı", "desc": "Çip seçimlerinde 3 yerine 4 seçenek.", "max": 1, "cost": [15]},
	{"id": "joker", "name": "Joker Başlangıcı", "desc": "Koşuya Joker Dişli çipiyle başla.", "max": 1, "cost": [20]},
	{"id": "cls6", "name": "Topçu Lisansı", "desc": "Topçu sınıfı kadroya alınabilir.", "max": 1, "cost": [8]},
	{"id": "cls7", "name": "Mühendis Lisansı", "desc": "Mühendis sınıfı kadroya alınabilir.", "max": 1, "cost": [12]},
	{"id": "cls8", "name": "Dron Ustası Lisansı", "desc": "Dron Ustası sınıfı kadroya alınabilir.", "max": 1, "cost": [16]},
	{"id": "kazan", "name": "Buhar Kazanı", "desc": "Savaşlara +25 buharla başla.", "max": 2, "cost": [6, 12]},
	{"id": "usta_mak", "name": "Usta Makinist", "desc": "Makinist yetenekleri %15 ucuz.", "max": 1, "cost": [14]},
]


# ================================================================ PIXEL ART
const PAL := {
	"k": Color("#16121f"), "d": Color("#3b3f5c"), "g": Color("#6b7394"), "l": Color("#a9b3cc"),
	"w": Color("#f1f4ff"), "e": Color("#7ff3ff"), "y": Color("#ffd447"), "r": Color("#e8454a"),
	"o": Color("#f28c38"), "b": Color("#4aa8ff"), "p": Color("#b06bff"), "n": Color("#7c3f2a"),
	"N": Color("#c46a35"), "G": Color("#5ad16b"),
}

const SPR_JOKER := [
	".....yy.....",
	".....yy.....",
	"....yyyy....",
	"yyyyywwyyyyy",
	".yyyywwyyyy.",
	"..yyyyyyyy..",
	"...yyyyyy...",
	"..yyyyyyyy..",
	"..yyy..yyy..",
	".yy......yy.",
]
const SPR_STAR := [
	"...k...",
	"..kyk..",
	"kkkykkk",
	"kyyyyyk",
	".kyyyk.",
	"kyykyyk",
	"kkk.kkk",
]
const SPR_REACTOR := [
	"....kkkkkkkk....",
	"..kkllllllllkk..",
	".klldkkkkkkdllk.",
	".kldkbbbbbbkdlk.",
	"kldkbeeeeeebkdlk",
	"kldkbewwwwebkdlk",
	"kldkbewwwwebkdlk",
	"kldkbeeeeeebkdlk",
	".kldkbbbbbbkdlk.",
	".klldkkkkkkdllk.",
	"..kkllllllllkk..",
	"...kgggggggggk..",
	"..kgdgdgdgdgdgk.",
	"..kkkkkkkkkkkkk.",
]
