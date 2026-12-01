extends Node2D
# =====================================================================
#  HURDA HATTI
#  Hurda makinesini çevir, robot ordunu kur, reaktörü savun.
#  Tek dosya, tüm grafik ve ses kodla üretilir.
# =====================================================================

const SAVE_PATH := "user://hurda_hatti.json"
const FIELD := Rect2(420, 54, 852, 552)
const GRID_O := Vector2(612, 118)
const CELL := 64.0
const GCOLS := 4
const GROWS := 7
const REACTOR := Vector2(490, 342)
const REEL_O := Vector2(66, 108)
const RCELL := 96.0
const BENCH_Y := 618.0
const BIN := Rect2(1172, 618, 96, 86)
const MAX_WAVE := 20
const SPIN_COSTS := [10, 15, 20, 25, 30, 35, 40, 45, 50, 55]
const KICK_COST := 8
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
	{"name": "Nişancı", "color": Color("#eaa53a"), "hp": 95.0, "atk": 17.0, "aspd": 1.0, "range": 250.0, "move": 0.0, "leash": 0.0, "kind": "ranged",
		"desc": "Yerinden kıpırdamaz, uzaktaki tek hedefe ateş eder."},
	{"name": "Kesici", "color": Color("#e45555"), "hp": 150.0, "atk": 24.0, "aspd": 1.1, "range": 30.0, "move": 95.0, "leash": 180.0, "kind": "melee",
		"desc": "Yüksek hasarlı yakın dövüşçü. Yakındaki düşmana koşar."},
	{"name": "Tesla", "color": Color("#a46af7"), "hp": 85.0, "atk": 13.0, "aspd": 0.7, "range": 190.0, "move": 0.0, "leash": 0.0, "kind": "ranged",
		"desc": "Yıldırımı 3 düşman arasında sektirir."},
	{"name": "Akıncı", "color": Color("#36c9ac"), "hp": 125.0, "atk": 14.0, "aspd": 1.6, "range": 26.0, "move": 160.0, "leash": 460.0, "kind": "melee",
		"desc": "Çok hızlı. Bütün sahada avlanır."},
	{"name": "Tamirci", "color": Color("#77cf4b"), "hp": 100.0, "atk": 6.0, "aspd": 0.9, "range": 180.0, "move": 0.0, "leash": 0.0, "kind": "ranged",
		"desc": "Menzildeki en hasarlı robotu onarır."},
	{"name": "Topçu", "color": Color("#c08a5a"), "hp": 110.0, "atk": 30.0, "aspd": 0.45, "range": 340.0, "move": 0.0, "leash": 0.0, "kind": "ranged",
		"desc": "Uzağa kavisli havan mermisi atar. Düştüğü yerde alan hasarı verir."},
	{"name": "Mühendis", "color": Color("#e4d24a"), "hp": 120.0, "atk": 9.0, "aspd": 0.8, "range": 170.0, "move": 0.0, "leash": 0.0, "kind": "ranged",
		"desc": "Sahaya otomatik taret kurar. Taretler 15 sn ateş eder."},
	{"name": "Dron Ustası", "color": Color("#ff6fb0"), "hp": 95.0, "atk": 10.0, "aspd": 1.1, "range": 260.0, "move": 0.0, "leash": 0.0, "kind": "ranged",
		"desc": "Düşmanlara saldıran 2 dron yönetir. Kendisi ateş etmez."},
]

const BRANCH := [
	[["Sur", "Kale", "Can +%35 (3★ +%60), hasar azaltma +%20 (+%30). Daha geniş alandan düşman çeker."],
	 ["Diken", "Kirpi", "Aldığı hasarın %35'ini (3★ %60) saldırana yansıtır. ATK +%30."]],
	[["Keskin", "Avcı", "Kritik şansı +%25 (3★ +%40), kritik ×2.5 (×3). Menzil +60."],
	 ["Seri", "Makineli", "Saldırı hızı ×1.7 (3★ ×2.2)."]],
	[["Kasırga", "Tayfun", "Her vuruş çevredeki tüm düşmanlara %70 (3★ %100) hasar verir."],
	 ["Cellat", "İnfazcı", "Canı %35'in altındaki düşmana ×2 (3★ ×3) hasar. ATK +%15."]],
	[["Fırtına", "Yıldırım", "Yıldırım +2 (3★ +4) hedefe daha sıçrar."],
	 ["Şok", "Felç", "Vurduğunu %40 (3★ %55) yavaşlatır. ATK +%15."]],
	[["Gölge", "Hayalet", "%30 (3★ %45) ihtimalle saldırıdan kaçar. Hız +%20."],
	 ["Yağmacı", "Korsan", "Her öldürmede +2 (3★ +4) hurda. ATK +%25."]],
	[["Hücre", "Bariyer", "Onarım ×1.3 (3★ ×1.6), 2 (3) hedef. Fazla onarım kalkana döner."],
	 ["Aşırı Yük", "Çekirdek", "Menzilindeki robotlara saldırı hızı +%20 (3★ +%35)."]],
	[["Havan", "Volkan", "Mermi düştüğü yeri 3 sn yakar. Patlama alanı +%25 (3★ +%50)."],
	 ["Kuşatma", "Yıkıcı", "Ağır mermi: ATK ×1.8 (3★ ×2.6). Boss'lara +%50 hasar."]],
	[["Kule Ustası", "Kale Mimarı", "3 (3★ 4) tarete kadar kurar. Taretler +%40 (3★ +%80) güçlü."],
	 ["Mayıncı", "Yıkım Uzmanı", "Taret yerine düşman yoluna mayın döşer: her 4 (3★ 3) sn'de bir."]],
	[["Sürü", "Kovan Zihni", "+2 (3★ +4) dron. Dronlar biraz daha zayıf."],
	 ["Avcı Dronu", "Yırtıcı", "Tek dev dron: hasar ×3 (3★ ×5), kritik +%20."]],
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

const BRANDS := [
	["Demir Yumruk", Color("#e0674a"), "Can"],
	["Volt Atölyesi", Color("#4ab3e0"), "Saldırı hızı"],
	["Kuzgun İşleri", Color("#b17ae8"), "ATK"],
]

const RAR := [
	["Paslı", Color("#a39588"), 1.0],
	["Çelik", Color("#dce6f2"), 1.3],
	["Krom", Color("#5fe3ff"), 1.7],
	["Altın", Color("#ffcc3d"), 2.2],
	["Plazma", Color("#ff5ce1"), 3.0],
]
const STAR_MULT := [1.0, 1.0, 1.55, 2.3]
const T2 := [3, 3, 2, 2, 1]
const T3 := [8, 7, 6, 5, 4]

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
	{"id": "reactor", "name": "Reaktör Takviyesi", "max": 3, "desc": "Reaktör +40 maks. can kazanır ve tamamen onarılır."},
	{"id": "turret", "name": "Reaktör Topu", "max": 1, "desc": "Reaktör saniyede bir ateş eder. Hasar: en yüksek robot ATK'sının %60'ı."},
	{"id": "melt", "name": "Eritme Ustası", "max": 1, "desc": "Her eritme +1 ek parça verir."},
	{"id": "repair", "name": "Tamir Ağı", "max": 1, "desc": "Savaşta tüm robotlar saniyede canının %1.5'ini yeniler."},
	{"id": "overclock", "name": "Hız Aşırtma", "max": 2, "desc": "Tüm robotlar +%12 saldırı hızı."},
	{"id": "edge", "name": "Keskin Kenar", "max": 2, "desc": "Tüm robotlar +%12 ATK."},
	{"id": "press", "name": "Hidrolik Pres", "max": 1, "desc": "Dalga başına bir kez: tabloda en az 2 kez görünen sembole tıkla, hepsi ezilip yenilenir."},
	{"id": "bounty", "name": "Ödül Avcısı", "max": 1, "desc": "Her öldürme +1 hurda."},
]

const EN := {
	"bug": {"name": "Pas Böceği", "hp": 34.0, "spd": 62.0, "dmg": 5.0, "aspd": 1.2, "range": 12.0, "cost": 1.0, "reward": 1, "rad": 10.0, "minw": 1, "w": 3.0, "desc": "Hızlı ve zayıf."},
	"walker": {"name": "Yürüyen Hurda", "hp": 80.0, "spd": 38.0, "dmg": 9.0, "aspd": 0.9, "range": 14.0, "cost": 2.0, "reward": 2, "rad": 13.0, "minw": 1, "w": 3.0, "desc": "Sıradan piyade."},
	"flyer": {"name": "Vızıltı", "hp": 50.0, "spd": 70.0, "dmg": 7.0, "aspd": 1.0, "range": 12.0, "cost": 2.0, "reward": 2, "rad": 12.0, "minw": 3, "w": 2.0, "desc": "Uçar. Robotlara takılmadan reaktöre dalar."},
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
	"dev": {"name": "Hurda Dev", "hp": 11000.0, "spd": 19.0, "dmg": 45.0, "aspd": 0.45, "range": 22.0, "cost": 0.0, "reward": 40, "rad": 30.0, "minw": 99, "w": 0.0, "desc": "BOSS. Yere vurup çevresindeki her şeye hasar verir."},
	"queen": {"name": "Pas Kraliçesi", "hp": 45000.0, "spd": 16.0, "dmg": 40.0, "aspd": 0.6, "range": 130.0, "cost": 0.0, "reward": 80, "rad": 30.0, "minw": 99, "w": 0.0, "desc": "BOSS. Uzaktan ateş eder, durmadan böcek doğurur."},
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
	{"id": "repair", "name": "Kaynak Takımı", "cost": 20, "kind": "now", "desc": "Reaktörü 40 can onarır."},
	{"id": "token", "name": "Jeton Kesesi", "cost": 25, "kind": "now", "desc": "Bu dalga +2 çevirme hakkı."},
	{"id": "boots", "name": "Yedek Bot", "cost": 15, "kind": "now", "desc": "Bu dalga +2 bedava tekme."},
	{"id": "polish", "name": "Cila", "cost": 45, "kind": "robot", "desc": "Seçtiğin robotun nadirliği +1."},
	{"id": "train", "name": "Eğitim Çipi", "cost": 25, "kind": "robot", "desc": "Seçtiğin robota +2 parça."},
	{"id": "rewire", "name": "Yeniden Kablolama", "cost": 15, "kind": "robot", "desc": "Seçtiğin robotun özelliğini yeniden atar."},
	{"id": "rebrand", "name": "Etiket Makinesi", "cost": 15, "kind": "robot", "desc": "Seçtiğin robotun markasını değiştirir."},
	{"id": "mines", "name": "Mayın Tarlası", "cost": 35, "kind": "perm", "desc": "Her dalga başında düşman yoluna 3 mayın döşenir. Birikir."},
	{"id": "plating", "name": "Reaktör Kaplaması", "cost": 35, "kind": "perm", "desc": "Reaktör +30 maks. can."},
	{"id": "scope", "name": "Hedef Yazılımı", "cost": 40, "kind": "perm", "desc": "Tüm robotlar: kritik şansı +%6."},
	{"id": "cooler", "name": "Sıvı Soğutma", "cost": 40, "kind": "perm", "desc": "Tüm robotlar: saldırı hızı +%7."},
]

const EVENTS := [
	{"title": "Kaçak Tüccar", "text": "Gölgelerden paslı bir tüccar çıkıyor: \"Sana parlak bir şey göstereyim mi, ortak?\"", "opts": [["50 hurda ver: ALTIN robot al", "trader_buy"], ["Uzaklaş", "none"]]},
	{"title": "Paslı Sandık", "text": "Yolda kilitli bir sandık buldun. İçinden tuhaf bir tıkırtı geliyor.", "opts": [["Zorla aç (%65: +90 hurda, %35: patlar, reaktör -25)", "chest_open"], ["Dokunma", "none"]]},
	{"title": "Hurda Yağmuru", "text": "Gökyüzünden metal parçaları yağıyor!", "opts": [["Topla: +60 hurda", "rain_gold"], ["Makineye besle: bu dalga +3 çevirme", "rain_spin"]]},
	{"title": "Kayıp Robot", "text": "Hasarlı ama çalışan bir robot sana doğru topallıyor.", "opts": [["Orduna kat (KROM robot)", "stray_take"], ["Parçalarına ayır: +40 hurda", "stray_scrap"]]},
	{"title": "Aşırı Gerilim", "text": "Reaktör tehlikeli bir güç dalgası yayıyor. Bu enerjiyi robotlara aktarabilirsin.", "opts": [["Aktar: robotlar kalıcı +%10 ATK, reaktör -25 maks. can", "surge_take"], ["Topraklama yap", "none"]]},
	{"title": "Yaşlı Mühendis", "text": "\"Bu kadar hurdayla iyi iş çıkarmışsın evlat. Gel biraz yardım edeyim.\"", "opts": [["En güçlü robotuna +3 parça", "eng_xp"], ["Reaktörü tamamen onar", "eng_heal"]]},
	{"title": "Kara Borsa", "text": "Kapüşonlu biri sana parlayan bir çip uzatıyor. Fiyatı tuzlu.", "opts": [["70 hurda ver: çip seç", "black_chip"], ["Geç", "none"]]},
	{"title": "Pas Fırtınası", "text": "Ufukta turuncu bir bulut. Fırtına düşmanları güçlendirecek ama beraberinde bolca hurda getirecek.", "opts": [["Fırtınaya gir: sonraki dalga düşman canı +%25, ödüller x2", "storm_in"], ["Sığınağa çekil", "none"]]},
]

const AFFIX := [["Hızlı", "Hız +%40"], ["Zırhlı", "Zırh +%20"], ["Yenilenen", "Saniyede %2 can yeniler"], ["Kalkanlı", "Canının yarısı kadar kalkan"]]
const CALM_PROG := [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62], [57, 60, 64], [53, 57, 60], [55, 59, 62], [52, 56, 59]]
const FIGHT_PROG := [[50, 53, 57], [50, 53, 57], [46, 50, 53], [48, 52, 55], [50, 53, 57], [50, 53, 57], [46, 50, 53], [45, 49, 52]]
const PROPS := [["tires", 452, 596], ["barrel", 530, 598], ["crate", 905, 84], ["barrel", 962, 80], ["girder", 1010, 594], ["crate", 1130, 596], ["barrel", 1180, 592], ["tires", 455, 90]]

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
	"wave": ["Onarım Dalgası", "Yakındaki tüm robotları onarır, reaktöre de can verir."],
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
	{"id": "reactor", "name": "Kalın Reaktör", "desc": "Reaktör +25 maks. can.", "max": 4, "cost": [4, 8, 12, 16]},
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
]

# ---------------------------------------------------------------- STATE
var font: Font
var font_body: Font
var t := 0.0
var mouse := Vector2.ZERO
var hits: Array = []
var tip := ""
var state := "menu"          # menu, shop, prep, battle, over
var modal := ""              # "", chip, branch, pause, help
var modal_data = null
var rng := RandomNumberGenerator.new()
var save_data := {"cores": 0, "up": {}, "best": 0, "runs": 0, "wins": 0}
var autotest := false
var shot_dir := ""
var shot_step := 0
var shot_wait := 30
var muted := false
var won := false

var robots: Array = []
var next_id := 1
var wave := 1
var gold := 0
var reactor_hp := 100.0
var reactor_max := 100.0
var reactor_flash := 0.0
var spins_used := 0
var spins_max := 6
var kicks_free := 1
var kicks_left := 1
var press_left := 0
var total_spins := 0
var next_chip_at := 4
var chip_gap := 6
var chips := {}
var field_limit := 5
var bench_cap := 6
var hot_chance := 0.40
var luck := 0.0
var kills := 0
var run_cores := 0
var selected = null
var speed := 1
var last_cost := 0
var joker_cls := 0
var gained_cores := 0

var grid := [[0, 1, 2], [3, 4, 5], [1, 2, 0]]
var reel := "idle"            # idle, spinning, pending
var reel_t := [0.0, 0.0, 0.0]
var reel_kick := [0.0, 0.0, 0.0]
var tick_t := 0.0
var lines: Array = []
var flash_lines: Array = []
var line_flash := 0.0

var enemies: Array = []
var queue: Array = []
var spawn_t := 0.0
var spawn_gap := 1.0
var wave_time := 0.0
var shots: Array = []
var fx: Array = []
var texts: Array = []
var shake := 0.0
var turret_cd := 0.0
var preview := {}
var banner := ""
var banner_col := C_GOLD
var banner_t := 0.0
var brand_cnt := [0, 0, 0]

var drag = null
var drag_from := Vector2.ZERO
var dragging := false

var tex_robot: Array = []
var tex_robot_w: Array = []
var tex_robot_atk: Array = []
var tex_var := {}
var tex_enemy_walk := {}
var tex_var_w := {}
var tex_enemy := {}
var tex_enemy_w := {}
var tex_reactor: ImageTexture
var tex_joker: ImageTexture
var tex_star: ImageTexture
var floor_tex: ImageTexture
var menu_tex: ImageTexture
var sounds := {}
var sound_cd := {}
var players: Array = []
var player_i := 0

var glow_node: Node2D
var post_mat: ShaderMaterial
var glow_tex: Texture2D
var cur_off := Vector2.ZERO
var shake_off := Vector2.ZERO
var hitstop := 0.0
var aberr := 0.0
var flash_white := 0.0
var shown_gold := 0.0
var gold_pulse := 0.0
var ui_fx: Array = []
var wrecks: Array = []
var hover_anim := {}
var reel_stop := [9.0, 9.0, 9.0]
var reel_pos := [0.0, 0.0, 0.0]
var spin_seed := 0
var tension := false
var lever := 0.0
var line_reveal := 0.0
var wave_intro := 0.0
var fade := 1.0
var music_calm: AudioStreamPlayer
var music_fight: AudioStreamPlayer
var music_ready := false
var music_thread: Thread
var dust: Array = []
var vents: Array = []
var smoke_t := 0.0
var tex_props := {}
var sector_prev: Array = []
var sector := 0
var danger := 0
var shop_offers: Array = []
var shop_rerolls := 0
var shop_seen := false
var applying = null
var class_buff := [0, 0, 0, 0, 0, 0, 0, 0, 0]
var roster: Array = [0, 1, 2, 3, 4, 5]
var sel_roster: Array = [0, 1, 2, 3, 4, 5]
var minions: Array = []
var zones: Array = []
var items_owned := {}
var event_waves := [2, 4, 7, 11, 16]
var next_wave_mod := {}
var spins_bonus := 0
var tut_step := -1
var mines: Array = []
var settings_back := ""
var settings := {"music": 2, "sfx": 2, "shake": true, "full": false}

# ================================================================ LIFECYCLE
func _ready() -> void:
	font_body = ThemeDB.fallback_font
	var pf = load("res://fonts/PixelifySans-Medium.ttf")
	font = pf if pf != null else font_body
	rng.randomize()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	load_save()
	for k in ["music", "sfx", "shake", "full"]:
		if save_data.has("set_" + k):
			settings[k] = save_data["set_" + k]
	if save_data.has("roster"):
		var rs: Array = []
		for v in save_data.roster:
			rs.append(int(v))
		if rs.size() == 6:
			sel_roster = rs
	build_textures()
	build_sfx()
	floor_tex = make_floor(213, 138, 7, SECTORS[0].floor)
	menu_tex = make_floor(320, 180, 3, SECTORS[0].floor)
	for i in 3:
		sector_prev.append(make_floor(70, 30, 11 + i, SECTORS[i].floor))
	var gt := GradientTexture2D.new()
	gt.width = 64
	gt.height = 64
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 1))
	gr.set_color(1, Color(1, 1, 1, 0))
	gr.add_point(0.3, Color(1, 1, 1, 0.45))
	gt.gradient = gr
	glow_tex = gt
	glow_node = Node2D.new()
	var gm := CanvasItemMaterial.new()
	gm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow_node.material = gm
	glow_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(glow_node)
	glow_node.draw.connect(_draw_glow)
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	var post_rect := ColorRect.new()
	post_rect.position = Vector2.ZERO
	post_rect.size = Vector2(1280, 720)
	post_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_mat = ShaderMaterial.new()
	post_mat.shader = load("res://post.gdshader")
	post_rect.material = post_mat
	layer.add_child(post_rect)
	for i in 46:
		dust.append({"p": Vector2(rng.randf_range(FIELD.position.x, FIELD.end.x), rng.randf_range(FIELD.position.y, FIELD.end.y)), "v": Vector2(rng.randf_range(-9, -3), rng.randf_range(-3, 3)), "s": rng.randf_range(1.0, 2.5)})
	for a in OS.get_cmdline_user_args():
		if a == "--autotest":
			autotest = true
		if a.begins_with("--roster="):
			sel_roster = []
			for v in a.substr(9).split(","):
				sel_roster.append(int(v))
		if a.begins_with("--shots="):
			shot_dir = a.substr(8)
			muted = true
		if a.begins_with("--sheet="):
			save_sheet(a.substr(8))
			get_tree().quit()
	apply_settings()
	if autotest:
		muted = true
		new_run()
	elif shot_dir == "":
		start_music()


func _exit_tree() -> void:
	if music_thread != null and music_thread.is_started():
		music_thread.wait_to_finish()


func save_sheet(path: String) -> void:
	var sheet := Image.create_empty(1530, 900, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#2a2f40"))
	var all: Array = []
	for i in CLS.size():
		for br in [-1, 0, 1]:
			for tier in ([0] if br < 0 else [1, 2]):
				all.append(tex_var[vkey(i, br, tier, 0)])
	for k in tex_enemy:
		all.append(tex_enemy[k])
	for k in tex_props:
		all.append(tex_props[k])
	var x := 0
	var y := 0
	for tx in all:
		var im: Image = tx.get_image()
		im.resize(im.get_width() * 3, im.get_height() * 3, Image.INTERPOLATE_NEAREST)
		if x + im.get_width() > sheet.get_width():
			x = 0
			y += 130
		sheet.blend_rect(im, Rect2i(0, 0, im.get_width(), im.get_height()), Vector2i(x, y))
		x += im.get_width() + 8
	sheet.save_png(path)


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	t += delta
	mouse = get_global_mouse_position()
	for k in sound_cd.keys():
		sound_cd[k] -= delta
	if autotest:
		auto_step()
		return
	upd_reels(delta)
	var fdt := delta
	if state == "battle" and modal == "":
		if hitstop > 0.0:
			hitstop -= delta
			fdt = delta * 0.15
		else:
			for i in speed:
				sim(delta)
				if state != "battle":
					break
			fdt = delta * speed
	if modal == "" or state != "battle":
		upd_fx(fdt)
	upd_ui_fx(delta)
	upd_ambient(delta)
	banner_t -= delta
	line_flash -= delta
	line_reveal += delta
	wave_intro -= delta
	fade = maxf(0.0, fade - delta * 2.5)
	lever = maxf(0.0, lever - delta * 2.2)
	reactor_flash = maxf(0.0, reactor_flash - delta)
	shake = maxf(0.0, shake - delta * 25.0)
	aberr = maxf(0.0, aberr - delta * 3.0)
	flash_white = maxf(0.0, flash_white - delta * 2.5)
	gold_pulse = maxf(0.0, gold_pulse - delta)
	shown_gold = lerpf(shown_gold, float(gold), minf(1.0, delta * 9.0))
	if absf(shown_gold - gold) < 0.6:
		shown_gold = float(gold)
	var sk: float = shake if settings.shake else 0.0
	shake_off = Vector2(rng.randf_range(-sk, sk), rng.randf_range(-sk, sk)) * 0.5 if sk > 0.0 else Vector2.ZERO
	if post_mat != null:
		post_mat.set_shader_parameter("aberr", aberr if settings.shake else 0.0)
		post_mat.set_shader_parameter("flash", flash_white * 0.55)
		post_mat.set_shader_parameter("time", t)
	upd_music(delta)
	queue_redraw()
	glow_node.queue_redraw()
	if shot_dir != "":
		shot_driver()


func upd_ambient(delta: float) -> void:
	for d in dust:
		var v: Vector2 = d.v
		if sector == 2:
			v = Vector2(d.v.x * 2.5, 26.0 + d.s * 8.0)
		d.p += v * delta
		if d.p.x < FIELD.position.x:
			d.p.x = FIELD.end.x
		if d.p.y > FIELD.end.y:
			d.p.y = FIELD.position.y
		elif d.p.y < FIELD.position.y:
			d.p.y = FIELD.end.y
	if state == "battle" and modal == "":
		smoke_t -= delta
		if smoke_t <= 0.0 and reactor_hp / reactor_max < 0.35:
			smoke_t = 0.12
			fx.append({"k": "smoke", "p": REACTOR + Vector2(rng.randf_range(-20, 20), -18), "v": Vector2(rng.randf_range(-12, 12), -42), "t": 1.3, "t0": 1.3, "sz": rng.randf_range(4.0, 8.0), "col": Color.GRAY})


func upd_ui_fx(delta: float) -> void:
	for r in robots:
		if r.evo_t > 0.0:
			r.evo_t = maxf(0.0, r.evo_t - delta)
	for f in ui_fx:
		f.t += delta
		if f.t >= f.dur and not f.done:
			f.done = true
			if f.k == "fly":
				add_ring(f.b, RAR[f.rar][1], 42.0)
				for i in 8 + f.rar * 4:
					add_part(f.b, RAR[f.rar][1], 170.0)
				sfx("stop")
				if f.rar >= 3:
					fx.append({"k": "pillar", "p": f.b, "t": 1.0, "t0": 1.0, "col": RAR[f.rar][1]})
			elif f.k == "coin":
				gold_pulse = 0.2
				sfx("tick")
	ui_fx = ui_fx.filter(func(x): return not x.done)

# ================================================================ MUSIC
func start_music() -> void:
	music_calm = AudioStreamPlayer.new()
	music_fight = AudioStreamPlayer.new()
	add_child(music_calm)
	add_child(music_fight)
	music_calm.volume_db = -80.0
	music_fight.volume_db = -80.0
	music_thread = Thread.new()
	music_thread.start(_gen_music_thread)


func _gen_music_thread() -> void:
	var a := gen_music(96.0, CALM_PROG, false)
	var b := gen_music(140.0, FIGHT_PROG, true)
	call_deferred("_music_done", a, b)


func _music_done(a: AudioStreamWAV, b: AudioStreamWAV) -> void:
	music_thread.wait_to_finish()
	music_calm.stream = a
	music_fight.stream = b
	music_calm.play()
	music_fight.play()
	music_ready = true


func upd_music(delta: float) -> void:
	if not music_ready:
		return
	var base: float = [-80.0, -22.0, -13.0][int(settings.music)]
	if muted:
		base = -80.0
	var fight := state == "battle"
	music_calm.volume_db = move_toward(music_calm.volume_db, base if not fight else -80.0, delta * 50.0)
	music_fight.volume_db = move_toward(music_fight.volume_db, base if fight else -80.0, delta * 50.0)


func midi(m: int) -> float:
	return 440.0 * pow(2.0, (m - 69) / 12.0)


func gen_music(bpm: float, prog: Array, fight: bool) -> AudioStreamWAV:
	var rate := 16000
	var step_len := int(rate * 60.0 / bpm / 4.0)
	var steps := prog.size() * 16
	var n := steps * step_len
	var data := PackedByteArray()
	data.resize(n * 2)
	var g := RandomNumberGenerator.new()
	g.seed = 1234 if fight else 77
	var mel: Array = []
	var motif: Array = []
	for i in 16:
		motif.append(g.randi_range(0, 2) if g.randf() < (0.6 if fight else 0.4) else -1)
	for st in steps:
		var sb := st % 16
		var chord: Array = prog[st / 16]
		var m: int = motif[sb]
		if st >= 64 and g.randf() < 0.3:
			m = g.randi_range(-1, 2)
		mel.append(chord[m] + 12 + (12 if fight and sb % 8 == 6 else 0) if m >= 0 else -1)
	var pb := 0.0
	var pa := 0.0
	var pl := 0.0
	var pk := 0.0
	var lead_f := 0.0
	var b_age := 9.0
	var a_age := 9.0
	var l_age := 9.0
	var k_age := 9.0
	var s_age := 9.0
	var h_age := 9.0
	var dt := 1.0 / rate
	var idx := 0
	for st in steps:
		var sb := st % 16
		var chord: Array = prog[st / 16]
		var bass_on := (sb % 2 == 0) if fight else (sb % 4 == 0 or sb == 10)
		var bass_f := midi(chord[0] - 12 if fight else chord[0] - 24)
		if fight and sb % 4 == 2:
			bass_f *= 2.0
		var arp_f := midi(chord[(sb if fight else sb / 2) % 3] + 12)
		if bass_on:
			b_age = 0.0
		if fight or sb % 2 == 0:
			a_age = 0.0
		if mel[st] >= 0:
			lead_f = midi(mel[st])
			l_age = 0.0
		if (sb % 4 == 0) if fight else (sb % 8 == 0):
			k_age = 0.0
			pk = 0.0
		if fight and sb % 8 == 4:
			s_age = 0.0
		if (sb % 2 == 1) if fight else (sb % 4 == 2):
			h_age = 0.0
		for i in step_len:
			var v := 0.0
			pb += bass_f * dt
			v += (absf(fmod(pb, 1.0) * 4.0 - 2.0) - 1.0) * 0.24 * exp(-b_age * 3.0)
			pa += arp_f * dt
			v += (1.0 if fmod(pa, 1.0) < 0.25 else -1.0) * 0.04 * exp(-a_age * 14.0)
			if lead_f > 0.0:
				pl += lead_f * dt
				if fight:
					v += (1.0 if fmod(pl, 1.0) < 0.5 else -1.0) * 0.05 * exp(-l_age * 5.0)
				else:
					v += (absf(fmod(pl, 1.0) * 4.0 - 2.0) - 1.0) * 0.12 * exp(-l_age * 2.5)
			if k_age < 0.2:
				pk += (45.0 + 110.0 * exp(-k_age * 35.0)) * dt
				v += sin(TAU * pk) * 0.42 * exp(-k_age * 14.0)
			if s_age < 0.18:
				v += (g.randf() * 2.0 - 1.0) * 0.15 * exp(-s_age * 22.0)
			if h_age < 0.05:
				v += (g.randf() * 2.0 - 1.0) * 0.05 * exp(-h_age * 90.0)
			b_age += dt
			a_age += dt
			l_age += dt
			k_age += dt
			s_age += dt
			h_age += dt
			data.encode_s16(idx * 2, int(clampf(v * 0.8, -1.0, 1.0) * 30000.0))
			idx += 1
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.stereo = false
	s.data = data
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = n
	return s


func apply_settings() -> void:
	var vols := [-80.0, -16.0, -7.0]
	for pl in players:
		pl.volume_db = vols[int(settings.sfx)]
	if not autotest and shot_dir == "":
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if settings.full else DisplayServer.WINDOW_MODE_WINDOWED
		var cur := DisplayServer.window_get_mode()
		var is_full := cur == DisplayServer.WINDOW_MODE_FULLSCREEN or cur == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
		if settings.full != is_full:
			if Engine.is_embedded_in_editor():
				if settings.full:
					show_banner("Editör içinde tam ekran olmaz. Oyunu ayrı pencerede çalıştır.", C_RED)
			else:
				DisplayServer.window_set_mode(want)
	for k in settings:
		save_data["set_" + k] = settings[k]
	write_save()


func shot_driver() -> void:
	shot_wait -= 1
	if shot_wait > 0:
		return
	var names := ["01_menu", "02_select", "03_spin", "04_pending", "05_prep", "06_battle", "07_battle2", "08_market", "09_event", "10_chip", "11_branch", "12_over", "13_codex", "14_select2"]
	if shot_step > 0 and shot_step <= names.size():
		get_viewport().get_texture().get_image().save_png(shot_dir + "/" + names[shot_step - 1] + ".png")
	match shot_step:
		0:
			shot_wait = 30
		1:
			state = "select"
			shot_wait = 10
		2:
			sector = 1
			sel_roster = [0, 2, 5, 6, 7, 8]
			new_run()
			tut_step = -1
			gold = 500
			spin()
			shot_wait = 30
		3:
			shot_wait = 60
		4:
			collect()
			modal = ""
			var demo := [[6, 2], [7, 1], [8, 3], [2, 0], [5, 4], [0, 2]]
			for d in demo:
				var r := new_robot(d[0], d[1])
				r.born = -10.0
				r.slot = first_free_slot()
				if r.slot < 0:
					break
				robots.append(r)
			for r in robots.duplicate():
				if r.loc == "bench" and field_count() < field_limit:
					deploy(r, free_cell_for(r))
			for r in robots:
				r.born = -10.0
			var big = robots[0]
			big.xp = 5
			big.star = 2
			big.branch = 0
			big.mods = {2: 2, 4: 1}
			selected = big
			var k := 0
			for r in robots:
				if r != big and r.loc == "field":
					r.branch = k % 2
					r.star = 3 if k % 3 != 1 else 2
					k += 1
			items_owned["mines"] = 1
			shot_wait = 40
		5:
			wave = 13
			preview = build_wave(13)
			start_wave()
			shot_wait = 60
		6:
			for r in robots:
				r.energy = 95.0
			shot_wait = 420
		7:
			modal = "market"
			shot_wait = 10
		8:
			modal = "event"
			modal_data = EVENTS[0]
			shot_wait = 10
		9:
			modal = ""
			open_chip()
			shot_wait = 10
		10:
			modal = "branch"
			modal_data = robots[1]
			shot_wait = 10
		11:
			modal = ""
			end_run(false)
			shot_wait = 10
		12:
			state = "codex"
			shot_wait = 10
		13:
			state = "select"
			shot_wait = 10
		_:
			get_tree().quit()
	shot_step += 1


# ================================================================ SAVE
func load_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			for k in d:
				save_data[k] = d[k]


func write_save() -> void:
	if autotest or shot_dir != "":
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save_data))


func up(id: String) -> int:
	return int(save_data.up.get(id, 0))

# ================================================================ RUN FLOW
func new_run() -> void:
	robots.clear()
	enemies.clear()
	shots.clear()
	fx.clear()
	texts.clear()
	chips = {}
	next_id = 1
	wave = 1
	kills = 0
	run_cores = 0
	won = false
	total_spins = 0
	next_chip_at = 4
	chip_gap = 6
	reactor_max = 100.0 + 25.0 * up("reactor")
	reactor_hp = reactor_max
	gold = 60 + 25 * up("start")
	kicks_free = 1 + up("kick")
	luck = float(up("luck"))
	hot_chance = 0.40 + 0.04 * up("hot")
	field_limit = 5 + up("field")
	bench_cap = 8 if sector == 2 else 6
	spins_max = 6
	wrecks.clear()
	mines.clear()
	ui_fx.clear()
	class_buff = [0, 0, 0, 0, 0, 0, 0, 0, 0]
	roster = sel_roster.duplicate()
	if not autotest and shot_dir == "":
		var fallback := [0, 1, 2, 3, 4, 5]
		for i in roster.size():
			if not class_unlocked(roster[i]):
				for fb in fallback:
					if not roster.has(fb):
						roster[i] = fb
						break
	if roster.size() != 6:
		roster = [0, 1, 2, 3, 4, 5]
	minions.clear()
	zones.clear()
	items_owned = {}
	applying = null
	next_wave_mod = {}
	hitstop = 0.0
	floor_tex = make_floor(213, 138, 7 + sector, SECTORS[sector].floor)
	vents.clear()
	if sector == 1:
		for vp in [Vector2(950, 176), Vector2(1090, 470), Vector2(708, 214)]:
			vents.append({"p": vp, "t": rng.randf_range(4.0, 9.0)})
	shown_gold = 0.0
	tut_step = -1 if save_data.get("tut_done", false) or autotest else 0
	fade = 1.0
	if up("joker") > 0:
		chips["joker"] = 1
	for c in 3:
		for r in 3:
			grid[c][r] = roster[rng.randi_range(0, 5)]
	reel = "idle"
	lines.clear()
	selected = null
	speed = 1
	modal = ""
	var first_cls := 1
	if not roster.has(1):
		for ci in roster:
			if CLS[ci].kind == "ranged" and ci != 5:
				first_cls = ci
				break
	var first := new_robot(first_cls, 0)
	first.loc = "field"
	first.cell = Vector2i(0, 3)
	robots.append(first)
	begin_prep()
	state = "prep"
	show_banner("Kolu çevir, hatları tuttur, robotlarını sahaya diz!", C_GOLD)


func begin_prep() -> void:
	spins_used = 0
	spins_bonus = 0
	kicks_left = kicks_free
	press_left = chip_count("press")
	preview = build_wave(wave)
	shop_rerolls = 0
	shop_seen = false
	roll_shop()
	state = "prep"


func build_wave(w: int) -> Dictionary:
	var elite_w := w == 5 or w == 15
	var boss_w := w == 10 or w == 20
	var budget := 6.0 + w * 5.2
	if w == 1:
		budget *= 0.8
	if elite_w:
		budget *= 1.3
	if boss_w:
		budget *= 0.6
	var theme: Dictionary = THEMES[0]
	if w >= 3 and rng.randf() < 0.65:
		var opts: Array = THEMES.filter(func(th): return th.minw <= w and th.name != "Karışık")
		if not opts.is_empty():
			theme = opts[rng.randi_range(0, opts.size() - 1)]
	var pool: Array = []
	var weights: Array = []
	var total := 0.0
	for k in EN:
		var d: Dictionary = EN[k]
		if d.minw > w:
			continue
		if d.has("sector") and int(d.sector) != sector:
			continue
		var tw: Dictionary = theme.w
		var wt: float = d.w * (float(tw.get(k, 0.35)) if not tw.is_empty() else 1.0)
		if wt <= 0.0:
			continue
		pool.append(k)
		weights.append(wt)
		total += wt
	var list: Array = []
	while budget > 0.0:
		var roll := rng.randf() * total
		var pick: String = pool[0]
		for i in pool.size():
			roll -= weights[i]
			if roll <= 0.0:
				pick = pool[i]
				break
		var el := (elite_w and rng.randf() < 0.35) or (w > 8 and rng.randf() < 0.06)
		list.append({"type": pick, "elite": el})
		budget -= EN[pick].cost
	list.shuffle()
	if boss_w:
		list.insert(int(list.size() / 3.0), {"type": "dev" if w == 10 else "queen", "elite": false})
	var counts := {}
	for e in list:
		var key: String = e.type
		counts[key] = counts.get(key, 0) + 1
	return {"list": list, "elite": elite_w, "boss": boss_w, "counts": counts, "theme": theme.name}


func start_wave() -> void:
	if state != "prep" or modal != "":
		return
	if field_count() == 0:
		show_banner("Sahada en az bir robot olmalı!", C_RED)
		sfx("bad")
		return
	if reel == "spinning":
		for c in 3:
			reel_t[c] = 0.0
		reel = "pending"
		eval_lines()
	if reel == "pending":
		collect()
		if modal != "":
			return
	drag = null
	dragging = false
	update_brands()
	for r in robots:
		if r.loc == "field":
			r.s = calc(r)
			r.pos = cell_center(r.cell)
			r.hp = r.s.hp
			r.cd = rng.randf() * 0.4
			r.alive = true
			r.shield = 0.0
			r.revived = false
			r.flash = 0.0
			r.tgt = null
			r.aura = 1.0
			r.lunge = 0.0
			r.energy = 20.0
			r.atk_t = 0.0
			r.aim = false
			r.jam = false
			r.frozen_t = 0.0
			r.build_cd = 1.5
			r.skill_t = 0.0
			r.skill_act = ""
			r.cast_t = 0.0
			r.od_t = 0.0
			r.inv_t = 0.0
			r.loot_t = 0.0
			r.refl_t = 0.0
	enemies.clear()
	shots.clear()
	wrecks.clear()
	mines.clear()
	minions.clear()
	zones.clear()
	for i in 3 * int(items_owned.get("mines", 0)):
		mines.append({"p": Vector2(rng.randf_range(880, 1190), rng.randf_range(FIELD.position.y + 40, FIELD.end.y - 40)), "used": false})
	wave_intro = 1.8
	if tut_step == 3:
		tut_step = 4
	if applying != null:
		cancel_apply()
	queue = preview.list.duplicate()
	spawn_gap = maxf(0.32, 1.05 - wave * 0.035)
	spawn_t = 0.6
	wave_time = 0.0
	turret_cd = 1.0
	state = "battle"
	sfx("wave")
	if preview.boss:
		show_banner("BOSS DALGASI!", C_RED)
	elif preview.elite:
		show_banner("BASKIN DALGASI! Elit düşmanlar geliyor", C_RED)


func wave_cleared() -> void:
	var inc := 25 + 4 * wave
	var interest := 0
	if chips.has("interest"):
		interest = mini(25, int(gold * 0.15))
	gold += inc + interest
	reactor_hp = minf(reactor_max, reactor_hp + reactor_max * 0.15)
	next_wave_mod = {}
	wrecks.clear()
	minions.clear()
	zones.clear()
	run_cores += 1
	if preview.elite:
		run_cores += 3
	if preview.boss:
		run_cores += 6
	shots.clear()
	if autotest:
		var power := 0.0
		for r in robots:
			if r.loc == "field":
				power += calc(r).atk
		print("W%02d temiz | reaktör %d/%d | hurda %d | saha %d raf %d | toplam ATK %d | çip %s" % [wave, reactor_hp, reactor_max, gold, field_count(), bench_count(), power, str(chips.keys())])
	if wave >= MAX_WAVE:
		run_cores += 10
		end_run(true)
		return
	wave += 1
	var msg := "DALGA TEMİZLENDİ  +%d hurda" % inc
	if interest > 0:
		msg += "  (+%d faiz)" % interest
	if wave == 7 or wave == 14:
		field_limit += 1
		msg += "   Saha limiti +1!"
	begin_prep()
	show_banner(msg, C_GREEN)
	sfx("win")
	if (wave - 1) in event_waves:
		open_event()


func end_run(victory: bool) -> void:
	won = victory
	state = "over"
	run_cores = int(round(run_cores * (1.0 + 0.2 * danger)))
	if victory and danger >= int(save_data.get("danger_max", 0)) and danger < 5:
		save_data.danger_max = danger + 1
	if tut_step >= 0:
		save_data.tut_done = true
	modal = ""
	gained_cores = run_cores
	save_data.cores = int(save_data.cores) + run_cores
	save_data.runs = int(save_data.runs) + 1
	if victory:
		save_data.wins = int(save_data.wins) + 1
	save_data.best = maxi(int(save_data.best), wave)
	write_save()
	sfx("win" if victory else "lose")
	if autotest:
		print("  saha: %s | düşman: %s" % [str(robots.filter(func(r): return r.loc == "field").map(func(r): return "%s hp%d alive%s pos%s" % [CLS[r.cls].name, r.hp, r.alive, r.pos])), str(enemies.map(func(e): return "%s@%d,%d" % [e.type, e.pos.x, e.pos.y]))])
		print("KOŞU BİTTİ: %s | dalga %d | öldürme %d | çekirdek %d" % ["ZAFER" if victory else "YENİLGİ", wave, kills, run_cores])
		get_tree().quit()

# ================================================================ ROBOTS
func new_robot(cls: int, rar: int) -> Dictionary:
	var r := {
		"id": next_id, "cls": cls, "rar": rar, "brand": rng.randi_range(0, 2), "xp": 0, "star": 1, "branch": -1,
		"trait": rng.randi_range(0, TRAITS.size() - 1), "trait2": -1, "mods": {},
		"loc": "bench", "cell": Vector2i(-1, -1), "slot": -1,
		"pos": Vector2.ZERO, "hp": 1.0, "cd": 0.0, "alive": true, "shield": 0.0, "revived": false,
		"flash": 0.0, "tgt": null, "aura": 1.0, "lunge": 0.0, "s": {}, "born": t, "dmg_total": 0.0, "moving": false,
		"energy": 0.0, "skill_t": 0.0, "skill_act": "", "skill_tick": 0.0, "cast_t": 0.0, "od_t": 0.0, "od_amt": 0.0,
		"inv_t": 0.0, "loot_t": 0.0, "refl_t": 0.0, "evo_t": 0.0, "atk_t": 0.0, "aim": false, "jam": false, "frozen_t": 0.0, "build_cd": 1.5,
	}
	next_id += 1
	return r


func rname(r: Dictionary) -> String:
	if r.branch < 0:
		return CLS[r.cls].name
	return BRANCH[r.cls][r.branch][1 if r.star >= 3 else 0]


func field_count() -> int:
	var n := 0
	for r in robots:
		if r.loc == "field":
			n += 1
	return n


func bench_count() -> int:
	var n := 0
	for r in robots:
		if r.loc == "bench":
			n += 1
	return n


func bench_free() -> int:
	return bench_cap - bench_count()


func robot_at_cell(c: Vector2i):
	for r in robots:
		if r.loc == "field" and r.cell == c:
			return r
	return null


func robot_at_slot(i: int):
	for r in robots:
		if r.loc == "bench" and r.slot == i:
			return r
	return null


func first_free_slot() -> int:
	for i in bench_cap:
		if robot_at_slot(i) == null:
			return i
	return -1


func cell_center(c: Vector2i) -> Vector2:
	return GRID_O + Vector2(c.x * CELL + CELL * 0.5, c.y * CELL + CELL * 0.5)


func cell_at(p: Vector2) -> Vector2i:
	var q := (p - GRID_O) / CELL
	if q.x < 0 or q.y < 0 or q.x >= GCOLS or q.y >= GROWS:
		return Vector2i(-1, -1)
	return Vector2i(int(q.x), int(q.y))


func slot_rect(i: int) -> Rect2:
	return Rect2(424 + i * 84, BENCH_Y, 76, 86)


func slot_at(p: Vector2) -> int:
	for i in bench_cap:
		if slot_rect(i).has_point(p):
			return i
	return -1


func free_cell_for(r: Dictionary) -> Vector2i:
	var cols := [3, 2, 1, 0]
	if CLS[r.cls].kind == "ranged":
		cols = [0, 1, 2, 3]
	for cx in cols:
		for cy in [3, 2, 4, 1, 5, 0, 6]:
			var c := Vector2i(cx, cy)
			if robot_at_cell(c) == null:
				return c
	return Vector2i(-1, -1)


func robot_screen_pos(r: Dictionary) -> Vector2:
	if r.loc == "field":
		if state == "battle":
			return r.pos
		return cell_center(r.cell)
	return slot_rect(r.slot).get_center() + Vector2(0, -6)


func update_brands() -> void:
	brand_cnt = [0, 0, 0]
	for r in robots:
		if r.loc == "field":
			brand_cnt[r.brand] += 1


func brand_tier(n: int) -> float:
	if n >= 6:
		return 0.45
	if n >= 4:
		return 0.25
	if n >= 2:
		return 0.10
	return 0.0


func chip_count(id: String) -> int:
	return int(chips.get(id, 0))


func calc(r: Dictionary) -> Dictionary:
	var c: Dictionary = CLS[r.cls]
	var m: float = RAR[r.rar][2] * STAR_MULT[r.star] * (1.0 + 0.05 * r.xp)
	var s := {
		"hp": c.hp * m, "atk": c.atk * m, "aspd": c.aspd, "range": c.range,
		"armor": 0.0, "crit": 0.05, "critm": 2.0, "ls": 0.0, "regen": 0.0,
		"dodge": 0.0, "reflect": 0.0, "cleave": 0.0, "exec": 1.0, "chain": 0,
		"slow": 0.0, "loot": 0, "taunt": 0.0, "heal": 0.0, "htargets": 1,
		"hshield": false, "aura": 0.0, "zap": 0.0, "revive": false, "vanguard": false,
		"leash": c.leash, "move": c.move,
		"aoe": 50.0 if r.cls == 6 else 0.0, "summon": 1.0, "turrets": 2, "drones": 2, "mine_mode": false,
		"mine_cd": 4.0, "burn": false, "boss_bonus": 0.0,
	}
	if r.cls == 0:
		s.taunt = 110.0
	if r.cls == 3:
		s.chain = 2
	if r.cls == 5:
		s.heal = 15.0 * m
	var s3: bool = r.star >= 3
	var key: int = r.cls * 10 + r.branch
	if r.branch >= 0:
		match key:
			0:
				s.hp *= (1.6 if s3 else 1.35)
				s.armor += (0.3 if s3 else 0.2)
				s.taunt = (185.0 if s3 else 150.0)
			1:
				s.reflect = (0.6 if s3 else 0.35)
				s.atk *= 1.3
			10:
				s.crit += (0.4 if s3 else 0.25)
				s.critm = (3.0 if s3 else 2.5)
				s.range += 60.0
			11:
				s.aspd *= (2.2 if s3 else 1.7)
			20:
				s.cleave = (1.0 if s3 else 0.7)
			21:
				s.exec = (3.0 if s3 else 2.0)
				s.atk *= 1.15
			30:
				s.chain += (4 if s3 else 2)
			31:
				s.slow = (0.55 if s3 else 0.4)
				s.atk *= 1.15
			40:
				s.dodge = (0.45 if s3 else 0.3)
				s.aspd *= 1.2
			41:
				s.loot += (4 if s3 else 2)
				s.atk *= 1.25
			50:
				s.heal *= (1.6 if s3 else 1.3)
				s.hshield = true
				s.htargets = (3 if s3 else 2)
			51:
				s.aura = (0.35 if s3 else 0.2)
			60:
				s.aoe *= (1.5 if s3 else 1.25)
				s.burn = true
			61:
				s.atk *= (2.6 if s3 else 1.8)
				s.boss_bonus = 0.5
			70:
				s.turrets = (4 if s3 else 3)
				s.summon *= (1.8 if s3 else 1.4)
			71:
				s.mine_mode = true
				s.mine_cd = (3.0 if s3 else 4.0)
			80:
				s.drones = (6 if s3 else 4)
				s.summon *= 0.8
			81:
				s.drones = 1
				s.summon *= (5.0 if s3 else 3.0)
				s.crit += 0.2
	for tr in [r.trait, r.trait2]:
		match tr:
			0:
				s.hp *= 1.2
			1:
				s.aspd *= 1.15
			2:
				s.atk *= 1.2
			3:
				s.range *= 1.2
				s.leash += 30.0
			4:
				s.ls += 0.12
			5:
				s.loot += 1
			6:
				s.armor += 0.12
			7:
				s.crit += 0.15
			8:
				s.atk *= 1.35
				s.hp *= 0.85
			9:
				s.revive = true
			10:
				s.slow = maxf(s.slow, 0.2)
			11:
				s.vanguard = true
	for k in r.mods:
		var lv: int = r.mods[k]
		match int(k):
			0:
				s.hp *= 1.0 + 0.12 * lv
			1:
				s.range *= 1.0 + 0.08 * lv
				s.crit += 0.03 * lv
			2:
				s.atk *= 1.0 + 0.10 * lv
			3:
				s.zap = 0.08 * lv
			4:
				s.aspd *= 1.0 + 0.09 * lv
			5:
				s.regen += 0.008 * lv
			6:
				s.aoe *= 1.0 + 0.08 * lv
				s.atk *= 1.0 + 0.08 * lv
			7:
				s.summon *= 1.0 + 0.12 * lv
			8:
				s.range *= 1.0 + 0.1 * lv
				s.summon *= 1.0 + 0.05 * lv
	if r.loc == "field":
		var bc: int = brand_cnt[r.brand]
		var bt := brand_tier(bc)
		match r.brand:
			0:
				s.hp *= 1.0 + bt
			1:
				s.aspd *= 1.0 + bt
			2:
				s.atk *= 1.0 + bt
				if bc >= 4:
					s.crit += 0.1
	s.atk *= 1.0 + 0.12 * chip_count("edge")
	s.aspd *= 1.0 + 0.12 * chip_count("overclock")
	if chips.has("repair"):
		s.regen += 0.015
	var cb: int = class_buff[r.cls]
	if cb > 0:
		match r.cls:
			0:
				s.hp *= 1.0 + 0.3 * cb
			1, 2:
				s.atk *= 1.0 + 0.25 * cb
			3:
				s.chain += cb
				s.atk *= 1.0 + 0.1 * cb
			4:
				s.aspd *= 1.0 + 0.25 * cb
			5:
				s.heal *= 1.0 + 0.3 * cb
			6:
				s.atk *= 1.0 + 0.25 * cb
			7, 8:
				s.summon *= 1.0 + 0.3 * cb
	s.crit += 0.06 * int(items_owned.get("scope", 0))
	s.aspd *= 1.0 + 0.07 * int(items_owned.get("cooler", 0))
	s.atk *= 1.0 + 0.1 * int(items_owned.get("surge", 0))
	s.armor = minf(s.armor, 0.75)
	return s


func roll_rarity() -> int:
	var L: float = luck + (wave - 1) * 0.12 + chip_count("luck") * 1.0
	var w := [maxf(10.0, 62.0 - 7.0 * L), 26.0 + 2.5 * L, 9.0 + 3.0 * L, 2.6 + 1.2 * L, 0.4 + 0.3 * L]
	var total := 0.0
	for x in w:
		total += x
	var roll := rng.randf() * total
	for i in w.size():
		roll -= w[i]
		if roll <= 0.0:
			return i
	return 0


func melt_gain(a: Dictionary) -> int:
	return 1 + a.rar + int(a.xp / 2) + (1 if chips.has("melt") else 0)


func melt_preview(a: Dictionary, b: Dictionary) -> String:
	var g := melt_gain(a)
	var s := "ERİT: %s → %s\n+%d parça" % [rname(a), rname(b), g]
	var m: int = a.cls
	if b.mods.has(m):
		if b.mods[m] < 5:
			s += ", %s %s" % [MODS[m][0], roman(b.mods[m] + 1)]
		else:
			s += " (%s zaten V)" % MODS[m][0]
	elif b.mods.size() < b.rar + 1:
		s += ", yeni modül: %s I" % MODS[m][0]
	else:
		s += " (modül yuvası dolu)"
	var nx: int = b.xp + g
	if b.star == 1 and nx >= T2[b.rar]:
		s += "\n2 YILDIZA YÜKSELİR, dal seçeceksin!"
	elif b.star == 2 and b.branch >= 0 and nx >= T3[b.rar]:
		s += "\n3 YILDIZA YÜKSELİR!"
	return s


func melt(a: Dictionary, b: Dictionary) -> void:
	var g := melt_gain(a)
	b.xp += g
	var m: int = a.cls
	if b.mods.has(m):
		b.mods[m] = mini(5, b.mods[m] + 1)
	elif b.mods.size() < b.rar + 1:
		b.mods[m] = 1
	robots.erase(a)
	if selected == a:
		selected = b
	selected = b
	var p := robot_screen_pos(b)
	add_ring(p, CLS[a.cls].color, 46.0)
	for i in 12:
		add_part(p, CLS[a.cls].color, 140.0)
	add_text(p + Vector2(0, -30), "+%d parça" % g, C_GOLD, 16)
	sfx("melt")
	if tut_step == 4:
		tut_step = 5
	check_star(b)


func check_star(b: Dictionary) -> void:
	if b.star == 1 and b.xp >= T2[b.rar]:
		b.star = 2
		sfx("level")
		modal = "branch"
		modal_data = b
		return
	if b.star == 2 and b.branch >= 0 and b.xp >= T3[b.rar]:
		b.star = 3
		evolve_fx(b)
		if b.trait2 < 0:
			var tr := rng.randi_range(0, TRAITS.size() - 1)
			while tr == b.trait:
				tr = rng.randi_range(0, TRAITS.size() - 1)
			b.trait2 = tr
		sfx("level")
		show_banner("%s 3 YILDIZ OLDU! Yeni özellik: %s" % [rname(b), TRAITS[b.trait2][0]], C_GOLD)
		add_ring(robot_screen_pos(b), C_GOLD, 60.0)


func evolve_fx(b: Dictionary) -> void:
	b.evo_t = 1.2
	var p := robot_screen_pos(b)
	fx.append({"k": "pillar", "p": p + Vector2(0, 24), "t": 1.2, "t0": 1.2, "col": C_GOLD})
	add_ring(p, C_GOLD, 70.0)
	for i in 30:
		add_part(p, C_GOLD if i % 2 == 0 else CLS[b.cls].color.lightened(0.4), 220.0)
	flash_white = maxf(flash_white, 0.3)
	sfx("level")


func pick_branch(i: int) -> void:
	var b = modal_data
	modal = ""
	modal_data = null
	if b == null:
		return
	b.branch = i
	evolve_fx(b)
	show_banner("EVRİM: %s → %s  ·  Yeni yetenek: %s" % [CLS[b.cls].name, rname(b), SKILLS[skill_of(b)][0]], C_GOLD)
	check_star(b)


func sell_value(r: Dictionary) -> int:
	return 5 + r.rar * 6 + r.xp * 3


func sell(r: Dictionary) -> void:
	var v := sell_value(r)
	gold += v
	robots.erase(r)
	if selected == r:
		selected = null
	add_text(BIN.get_center() + Vector2(0, -30), "+%d hurda" % v, C_GOLD, 16)
	for i in 10:
		add_part(BIN.get_center(), Color("#c46a35"), 120.0)
	sfx("coin")


func deploy(r: Dictionary, c: Vector2i) -> bool:
	if r.loc != "field" and field_count() >= field_limit:
		show_banner("Saha dolu (%d/%d). Önce bir robotu rafa al ya da erit." % [field_count(), field_limit], C_RED)
		sfx("bad")
		return false
	r.loc = "field"
	r.cell = c
	r.slot = -1
	sfx("click")
	return true


func to_bench(r: Dictionary, i: int) -> void:
	r.loc = "bench"
	r.slot = i
	r.cell = Vector2i(-1, -1)
	sfx("click")


func drop(r: Dictionary, p: Vector2) -> void:
	var c := cell_at(p)
	if c.x >= 0:
		var o = robot_at_cell(c)
		if o == r:
			return
		if o != null:
			melt(r, o)
			return
		deploy(r, c)
		return
	var si := slot_at(p)
	if si >= 0:
		var o2 = robot_at_slot(si)
		if o2 == r:
			return
		if o2 != null:
			melt(r, o2)
			return
		to_bench(r, si)
		return
	if BIN.has_point(p):
		sell(r)

# ================================================================ SLOT MACHINE
func spin_cost() -> int:
	var base: int = SPIN_COSTS[mini(spins_used, SPIN_COSTS.size() - 1)] + 3 * (wave - 1)
	if chips.has("cheap"):
		base = int(round(base * 0.75))
	return base


func spins_total() -> int:
	return spins_max + 2 * chip_count("spins") + spins_bonus


func spin_block() -> String:
	if state != "prep":
		return "Savaş sürerken makine kilitli."
	if spins_used >= spins_total():
		return "Bu dalganın çevirme hakları bitti."
	if bench_free() <= 0:
		return "Raf dolu. Robot yerleştir, erit ya da sat."
	if gold < spin_cost():
		return "Yeterli hurdan yok."
	return ""


func roll_symbol(hot: int) -> int:
	if chips.has("joker") and rng.randf() < 0.07:
		return JOKER
	var hc := hot_chance + 0.05 * chip_count("hot")
	if hot >= 0 and rng.randf() < hc:
		return hot
	return roster[rng.randi_range(0, 5)]


func spin() -> void:
	if reel == "pending" or reel == "spinning" or spin_block() != "":
		return
	var cost := spin_cost()
	gold -= cost
	last_cost = cost
	spins_used += 1
	total_spins += 1
	var hot: int = roster[rng.randi_range(0, 5)]
	joker_cls = roster[rng.randi_range(0, 5)]
	spin_seed = rng.randi_range(0, 99999)
	for c in 3:
		for r in 3:
			grid[c][r] = roll_symbol(hot)
	lines.clear()
	reel = "spinning"
	reel_t = [0.5, 0.75, 1.0]
	reel_stop = [9.0, 9.0, 9.0]
	var pairs := 0
	for L in LINES:
		if L[0].x == 0 and L[1].x == 1:
			var a: int = grid[0][L[0].y]
			var b: int = grid[1][L[1].y]
			if a == b or a == JOKER or b == JOKER:
				pairs += 1
	tension = pairs >= 2
	if tension:
		reel_t[2] += 0.5
	lever = 1.0
	sfx("lever")
	if tut_step == 0:
		tut_step = 1


func quick_stop() -> void:
	if reel != "spinning":
		return
	for c in 3:
		if reel_t[c] > 0.0:
			reel_t[c] = minf(reel_t[c], 0.04 + c * 0.07)


func strip_sym(c: int, i: int) -> int:
	return roster[int(absf(sin(float(i) * 12.9898 + c * 78.233 + spin_seed * 0.0173)) * 43758.5453) % 6]


func cell_in_lines(c: int, r: int) -> bool:
	for L in lines:
		for p in LINES[L.i]:
			if p.x == c and p.y == r:
				return true
	return false


func upd_reels(delta: float) -> void:
	for c in 3:
		reel_kick[c] = maxf(0.0, reel_kick[c] - delta)
		reel_stop[c] += delta
	if reel != "spinning":
		return
	var done := true
	for c in 3:
		if reel_t[c] > 0.0:
			reel_t[c] -= delta
			reel_pos[c] += delta * 16.0
			if reel_t[c] <= 0.0:
				reel_stop[c] = 0.0
				sfx("stop")
				shake = maxf(shake, 1.5)
			else:
				done = false
	tick_t -= delta
	if tick_t <= 0.0 and not done:
		var tense: bool = tension and reel_t[0] <= 0.0 and reel_t[1] <= 0.0
		tick_t = 0.035 if tense else 0.06
		sfx("tick")
	if done:
		reel = "pending"
		eval_lines()
		line_reveal = 0.0
		if lines.size() > 0:
			sfx("coin")
			if lines.size() >= 2:
				flash_white = 0.18


func eval_lines() -> void:
	lines.clear()
	for i in LINES.size():
		var cls := -1
		var ok := true
		for p in LINES[i]:
			var s: int = grid[p.x][p.y]
			if s == JOKER:
				continue
			if cls == -1:
				cls = s
			elif cls != s:
				ok = false
				break
		if ok:
			if cls == -1:
				cls = joker_cls
			lines.append({"i": i, "cls": cls, "diag": i >= 6})


func kick(c: int) -> void:
	if reel != "pending" or state != "prep":
		return
	if kicks_left > 0:
		kicks_left -= 1
	elif gold >= KICK_COST:
		gold -= KICK_COST
	else:
		sfx("bad")
		return
	grid[c][2] = grid[c][1]
	grid[c][1] = grid[c][0]
	grid[c][0] = roll_symbol(-1)
	reel_kick[c] = 0.16
	eval_lines()
	sfx("stop")
	if lines.size() > 0:
		sfx("coin")


func sym_count(sym: int) -> int:
	var n := 0
	for c in 3:
		for r in 3:
			if grid[c][r] == sym:
				n += 1
	return n


func press(sym: int) -> void:
	if reel != "pending" or press_left <= 0 or sym_count(sym) < 2:
		return
	press_left -= 1
	for c in 3:
		for r in 3:
			if grid[c][r] == sym:
				grid[c][r] = roll_symbol(-1)
		reel_kick[c] = 0.16
	eval_lines()
	shake = 4.0
	sfx("boom")


func collect() -> void:
	if reel != "pending":
		return
	var free := bench_free()
	var got := 0
	var best := 0
	for L in lines:
		if got >= free:
			break
		var rar := roll_rarity()
		if L.diag and chips.has("diag"):
			rar = mini(4, rar + 1)
		var r := new_robot(L.cls, rar)
		r.slot = first_free_slot()
		robots.append(r)
		best = maxi(best, rar)
		var a := Vector2.ZERO
		for p in LINES[L.i]:
			a += REEL_O + Vector2(p.x * RCELL + RCELL * 0.5, p.y * RCELL + RCELL * 0.5)
		a /= 3.0
		r.born = t + 0.5 + got * 0.12
		ui_fx.append({"k": "fly", "cls": L.cls, "rar": rar, "a": a, "b": slot_rect(r.slot).get_center() + Vector2(0, -8), "t": -got * 0.12, "dur": 0.5, "done": false})
		got += 1
	if lines.is_empty():
		var ref := int(last_cost * 0.3)
		gold += ref
		add_text(REEL_O + Vector2(144, 150), "Hat yok: +%d iade" % ref, C_DIM, 16)
	else:
		sfx("win")
		if best >= 3:
			sfx("level")
			flash_white = 0.35
			show_banner("%s robot çıktı!" % RAR[best][0].to_upper(), RAR[best][1])
		if got < lines.size():
			show_banner("Raf doldu, %d robot kayboldu." % (lines.size() - got), C_RED)
	flash_lines = lines.duplicate()
	line_flash = 0.7
	lines.clear()
	reel = "idle"
	if tut_step == 1:
		tut_step = 2
	if total_spins >= next_chip_at:
		open_chip()


func give_robot(cls: int, rar: int) -> void:
	var sl := first_free_slot()
	if sl < 0:
		gold += 30
		show_banner("Raf dolu! Robot 30 hurdaya satıldı.", C_RED)
		return
	var r := new_robot(cls, rar)
	r.slot = sl
	r.born = t + 0.5
	robots.append(r)
	ui_fx.append({"k": "fly", "cls": cls, "rar": rar, "a": Vector2(640, 300), "b": slot_rect(sl).get_center() + Vector2(0, -8), "t": 0.0, "dur": 0.5, "done": false})
	show_banner("%s %s orduna katıldı!" % [RAR[rar][0], CLS[cls].name], RAR[rar][1])


func open_chip(advance := true) -> void:
	var pool: Array = []
	for ch in CHIPS:
		if chip_count(ch.id) < ch.max:
			pool.append(ch.id)
	pool.shuffle()
	if advance:
		next_chip_at += chip_gap
		chip_gap += 1
	if pool.is_empty():
		return
	modal_data = pool.slice(0, 3 + up("chip"))
	modal = "chip"
	sfx("level")


func chip_def(id: String) -> Dictionary:
	for ch in CHIPS:
		if ch.id == id:
			return ch
	return {}


func take_chip(id: String) -> void:
	chips[id] = chip_count(id) + 1
	match id:
		"reactor":
			reactor_max += 40.0
			reactor_hp = reactor_max
		"field":
			field_limit += 1
		"bench":
			bench_cap += 2
		"kick":
			kicks_free += 1
			kicks_left += 1
		"press":
			press_left += 1
	modal = ""
	modal_data = null
	show_banner("Çip takıldı: %s" % chip_def(id).name, C_BLUE)
	sfx("coin")

# ================================================================ PAZAR & OLAYLAR
func item_def(id: String) -> Dictionary:
	for it in ITEMS:
		if it.id == id:
			return it
	return {}


func item_cost(it: Dictionary) -> int:
	return int(round(it.cost * (1.0 + 0.06 * (wave - 1))))


func roll_shop() -> void:
	shop_offers.clear()
	var pool := ITEMS.duplicate()
	pool.shuffle()
	for it in pool:
		if shop_offers.size() >= 4:
			break
		if it.kind == "class" and not roster.has(it.cls):
			continue
		shop_offers.append({"id": it.id, "sold": false})


func reroll_cost() -> int:
	return 5 + 3 * shop_rerolls


func reroll_shop() -> void:
	if gold < reroll_cost():
		sfx("bad")
		return
	gold -= reroll_cost()
	shop_rerolls += 1
	roll_shop()
	sfx("coin")


func buy_item(i: int) -> void:
	var o: Dictionary = shop_offers[i]
	if o.sold:
		return
	var it := item_def(o.id)
	var c := item_cost(it)
	if gold < c:
		sfx("bad")
		return
	match it.kind:
		"robot":
			if robots.is_empty():
				return
			applying = {"id": it.id, "cost": c, "name": it.name}
			modal = ""
			show_banner("%s: bir robota tıkla  (sağ tık / Esc: iptal)" % it.name, C_BLUE)
		"class":
			class_buff[it.cls] += 1
			show_banner("%s takıldı!" % it.name, C_BLUE)
		"now":
			match it.id:
				"repair":
					reactor_hp = minf(reactor_max, reactor_hp + 40.0)
				"token":
					spins_bonus += 2
				"boots":
					kicks_left += 2
		"perm":
			items_owned[it.id] = int(items_owned.get(it.id, 0)) + 1
			if it.id == "plating":
				reactor_max += 30.0
				reactor_hp += 30.0
	gold -= c
	o.sold = true
	sfx("coin")


func apply_item(r: Dictionary) -> void:
	var id: String = applying.id
	match id:
		"polish":
			if r.rar >= 4:
				show_banner("Bu robot zaten Plazma!", C_RED)
				sfx("bad")
				return
			r.rar += 1
		"train":
			r.xp += 2
		"rewire":
			var tr := rng.randi_range(0, TRAITS.size() - 1)
			while tr == r.trait or tr == r.trait2:
				tr = rng.randi_range(0, TRAITS.size() - 1)
			r.trait = tr
			show_banner("Yeni özellik: %s" % TRAITS[tr][0], C_BLUE)
		"rebrand":
			r.brand = (r.brand + 1) % 3
	applying = null
	selected = r
	var p := robot_screen_pos(r)
	add_ring(p, C_BLUE, 50.0)
	for i in 14:
		add_part(p, C_BLUE, 160.0)
	sfx("level")
	check_star(r)


func cancel_apply() -> void:
	if applying == null:
		return
	gold += applying.cost
	applying = null
	show_banner("İptal edildi, hurda iade edildi.", C_DIM)


func open_event() -> void:
	modal_data = EVENTS[rng.randi_range(0, EVENTS.size() - 1)]
	modal = "event"
	sfx("level")


func event_cost(act: String) -> int:
	match act:
		"trader_buy":
			return 50
		"black_chip":
			return 70
	return 0


func do_event(act: String) -> void:
	var c := event_cost(act)
	if gold < c:
		sfx("bad")
		return
	gold -= c
	modal = ""
	modal_data = null
	match act:
		"trader_buy":
			give_robot(roster[rng.randi_range(0, 5)], 3)
		"chest_open":
			if rng.randf() < 0.65:
				gold += 90
				show_banner("Sandıktan 90 hurda çıktı!", C_GOLD)
				sfx("win")
			else:
				reactor_hp = maxf(1.0, reactor_hp - 25.0)
				show_banner("Sandık patladı! Reaktör -25", C_RED)
				shake = 10.0
				aberr = 1.0
				sfx("boom")
		"rain_gold":
			gold += 60
			sfx("coin")
		"rain_spin":
			spins_bonus += 3
		"stray_take":
			give_robot(roster[rng.randi_range(0, 5)], 2)
		"stray_scrap":
			gold += 40
			sfx("coin")
		"surge_take":
			items_owned["surge"] = int(items_owned.get("surge", 0)) + 1
			reactor_max = maxf(40.0, reactor_max - 25.0)
			reactor_hp = minf(reactor_hp, reactor_max)
			show_banner("Robotlar güç doldu: ATK +%10", C_GOLD)
		"eng_xp":
			var best = null
			var bp := -1.0
			for r in robots:
				var pw: float = calc(r).atk
				if pw > bp:
					bp = pw
					best = r
			if best != null:
				best.xp += 3
				selected = best
				show_banner("%s +3 parça kazandı!" % rname(best), C_GOLD)
				check_star(best)
		"eng_heal":
			reactor_hp = reactor_max
			sfx("heal")
		"black_chip":
			open_chip(false)
		"storm_in":
			next_wave_mod = {"hp": 1.25, "gold": true}
			show_banner("Fırtına yaklaşıyor... ödüller x2!", Color("#ff9a3c"))


func sector_unlocked(i: int) -> bool:
	match i:
		1:
			return int(save_data.best) >= 10
		2:
			return int(save_data.wins) >= 1
	return true


# ================================================================ BATTLE
func hp_mult(w: int) -> float:
	return 1.0 + 0.3 * (w - 1) + 0.036 * (w - 1) * (w - 1)


func spawn_enemy(entry: Dictionary, at = null) -> void:
	var tp: String = entry.type
	var d: Dictionary = EN[tp]
	var boss := tp == "dev" or tp == "queen"
	var dang := 1.0 + 0.15 * danger
	var hm: float = hp_mult(wave) * dang * float(next_wave_mod.get("hp", 1.0))
	if sector == 1:
		hm *= 1.1
	var hp: float = d.hp * dang if boss else d.hp * hm
	var dmg: float = d.dmg * (1.0 + 0.11 * (wave - 1)) * (1.0 + 0.1 * danger)
	var reward: int = d.reward
	var spd: float = d.spd * rng.randf_range(0.9, 1.1)
	if sector == 2:
		spd *= 0.85
	var armor := 0.35 if tp == "shield" else 0.0
	var affix := -1
	var shield := 0.0
	if entry.elite:
		hp *= 1.8
		dmg *= 1.3
		reward *= 3
		if wave >= 8:
			affix = rng.randi_range(0, AFFIX.size() - 1)
		match affix:
			0:
				spd *= 1.4
			1:
				armor += 0.2
			3:
				shield = hp * 0.5
	armor = minf(armor, 0.5)
	var pos := Vector2(FIELD.end.x + 16, rng.randf_range(FIELD.position.y + 40, FIELD.end.y - 40))
	if boss:
		pos.y = REACTOR.y
	if at != null:
		pos = at + Vector2(rng.randf_range(-20, 20), rng.randf_range(-20, 20))
	else:
		fx.append({"k": "ring", "p": Vector2(FIELD.end.x - 8, pos.y), "r": 30.0, "t": 0.3, "t0": 0.3, "col": Color("#ff7a2a")})
	var e := {
		"type": tp, "pos": pos, "hp": hp, "maxhp": hp, "spd": spd, "dmg": dmg,
		"aspd": d.aspd, "range": d.range, "cd": 0.5, "armor": armor,
		"fly": tp == "flyer", "ranged": tp == "gunner" or tp == "queen", "bomb": tp == "bomber", "boss": boss,
		"elite": entry.elite, "slow": 0.0, "slow_t": 0.0, "flash": 0.0, "tgt": null, "reward": reward,
		"rad": d.rad, "dead": false, "walk": rng.randf() * 10.0, "spawn_cd": 4.0,
		"affix": affix, "shield": shield, "age": 0.0, "heal_cd": 2.0, "atk_t": 0.0, "stun_t": 0.0, "taunt_t": 0.0, "taunt_by": null,
		"cloak": tp == "stalker", "reveal_t": 0.0, "aura_cd": 2.0, "trail_cd": 0.5, "charge_cd": 3.0, "charge_t": 0.0, "hit_list": [],
		"leap_cd": 3.0, "leap": null, "lift": 0.0, "phase": 1,
	}
	enemies.append(e)
	var seen: Array = save_data.get("seen", [])
	if not seen.has(tp):
		seen.append(tp)
		save_data.seen = seen
	if boss:
		shake = 10.0
		aberr = 0.8
		sfx("boom")


func sim(dt: float) -> void:
	wave_time += dt
	if not queue.is_empty():
		spawn_t -= dt
		if spawn_t <= 0.0:
			spawn_enemy(queue.pop_front())
			spawn_t = spawn_gap * rng.randf_range(0.55, 1.45)
	var alive_r: Array = []
	for r in robots:
		if r.loc == "field" and r.alive:
			r.aura = 1.0
			alive_r.append(r)
	for r in alive_r:
		if r.s.aura > 0.0:
			for o in alive_r:
				if o.pos.distance_to(r.pos) <= r.s.range:
					o.aura = maxf(o.aura, 1.0 + r.s.aura)
	for r in alive_r:
		r.jam = false
	for e in enemies:
		if e.type == "jammer" and not e.dead:
			for r in alive_r:
				if r.pos.distance_to(e.pos) < 100.0:
					r.jam = true
	for r in alive_r:
		if r.alive:
			upd_robot(r, dt)
	upd_minions(dt)
	upd_zones(dt)
	for e in enemies:
		if not e.dead:
			upd_enemy(e, dt, alive_r)
	separate()
	upd_shots(dt)
	if sector == 1:
		upd_vents(dt)
	if chips.has("turret"):
		turret_cd -= dt
		if turret_cd <= 0.0:
			turret_cd = 1.0
			var best := 0.0
			for r in alive_r:
				best = maxf(best, r.s.atk)
			var e = nearest_enemy(REACTOR, 300.0)
			if e != null and best > 0.0:
				shots.append({"pos": REACTOR + Vector2(0, -20), "tgt": e, "src": null, "dmg": best * 0.6, "spd": 520.0, "foe": false, "col": C_BLUE, "done": false})
	enemies = enemies.filter(func(x): return not x.dead)
	if reactor_hp <= 0.0:
		reactor_hp = 0.0
		end_run(false)
		return
	if queue.is_empty() and enemies.is_empty():
		wave_cleared()


func upd_vents(dt: float) -> void:
	for v in vents:
		v.t -= dt
		if v.t <= 0.0:
			v.t = rng.randf_range(8.0, 12.0)
			fx.append({"k": "ring", "p": v.p, "r": 70.0, "t": 0.45, "t0": 0.45, "col": Color("#ff6a1a")})
			for i in 22:
				add_chunk(v.p, Color("#ff8a2a") if i % 2 == 0 else Color("#ffd447"), 3.0)
			for r in robots:
				if r.loc == "field" and r.alive and r.pos.distance_to(v.p) < 62.0:
					hurt_robot(r, 15.0 + 5.0 * wave, null)
			for e in enemies:
				if not e.dead and not e.fly and e.pos.distance_to(v.p) < 62.0:
					deal(e, e.maxhp * 0.2, false, null)
			shake = maxf(shake, 6.0)
			sfx("boom")


func mine_boom(p: Vector2, dmg := -1.0, own = null) -> void:
	if dmg < 0.0:
		dmg = 35.0 + 12.0 * wave
	fx.append({"k": "ring", "p": p, "r": 65.0, "t": 0.35, "t0": 0.35, "col": Color("#ff5a3a")})
	for i in 14:
		add_chunk(p, Color("#ffd447") if i % 2 == 0 else Color("#5d5b6b"), 3.0)
	for e in enemies:
		if not e.dead and e.pos.distance_to(p) <= 65.0:
			deal(e, dmg, true, own)
	shake = maxf(shake, 5.0)
	sfx("boom")


func cluster_target(p: Vector2, maxd: float):
	var best = null
	var bn := -1
	for e in enemies:
		if e.dead or e.cloak or p.distance_to(e.pos) > maxd:
			continue
		var n := 0
		for o in enemies:
			if not o.dead and o.pos.distance_to(e.pos) < 70.0:
				n += 1
		if n > bn:
			bn = n
			best = e
	return best


func lob(r: Dictionary, e: Dictionary) -> void:
	shell(r, e.pos + Vector2(-e.spd * 0.6, 0), 1.0, r.s.aoe, r.s.burn, 0.0)
	r.lunge = 0.1
	r.atk_t = 0.3
	add_energy(r, 16.0)
	sfx("shot")


func shell(r: Dictionary, target: Vector2, mult: float, aoe: float, burn: bool, delay: float, extra := {}) -> void:
	var sh := {"arc": true, "a": r.pos + Vector2(16, -24), "b": target, "pos": r.pos + Vector2(16, -24), "t": -delay, "dur": 0.8, "src": r, "mult": mult,
		"aoe": aoe, "burn": burn, "foe": false, "done": false, "col": Color("#ffb03a"), "spd": 0.0, "tgt": null}
	sh.merge(extra, true)
	shots.append(sh)


func upd_arc(s_: Dictionary, dt: float) -> void:
	s_.t += dt
	if s_.t < 0.0:
		return
	var k: float = minf(1.0, s_.t / s_.dur)
	s_.pos = s_.a.lerp(s_.b, k) + Vector2(0, -sin(k * PI) * 95.0)
	if k >= 1.0:
		s_.done = true
		var src: Dictionary = s_.src
		fx.append({"k": "ring", "p": s_.b, "r": s_.aoe, "t": 0.35, "t0": 0.35, "col": Color("#ffb03a")})
		for i in 8:
			add_chunk(s_.b, Color("#6a5040") if i % 2 == 0 else Color("#ffb03a"), 2.5)
		for e in enemies:
			if not e.dead and e.pos.distance_to(s_.b) <= s_.aoe + e.rad * 0.5:
				hit_enemy(e, src, s_.mult * (1.0 + (src.s.boss_bonus if e.boss else 0.0)), false)
		if s_.burn:
			zones.append({"p": s_.b, "r": s_.aoe, "t": 3.0, "t0": 3.0, "dps": src.s.atk * 0.45, "side": "enemy", "src": src, "col": Color("#ff7a1a")})
		if s_.has("napalm"):
			zones.append({"p": s_.b, "r": 110.0, "t": 6.0, "t0": 6.0, "dps": src.s.atk * 0.8 * s_.napalm, "side": "enemy", "src": src, "col": Color("#ff5a1a")})
		shake = maxf(shake, 2.5)
		sfx("boom")


func upd_zones(dt: float) -> void:
	for z in zones:
		z.t -= dt
		if z.side == "enemy":
			for e in enemies:
				if not e.dead and e.pos.distance_to(z.p) <= z.r:
					deal(e, z.dps * dt, false, z.src, true)
		else:
			for r in robots:
				if r.loc == "field" and r.alive and r.pos.distance_to(z.p) <= z.r:
					hurt_robot(r, z.dps * dt, null)
	zones = zones.filter(func(x): return x.t > 0.0)


func upd_builder(r: Dictionary, dt: float) -> void:
	r.build_cd -= dt
	if r.build_cd > 0.0 or (enemies.is_empty() and queue.is_empty()):
		return
	var s: Dictionary = r.s
	if s.mine_mode:
		r.build_cd = s.mine_cd
		var p := Vector2(rng.randf_range(860, 1180), clampf(r.pos.y + rng.randf_range(-150, 150), FIELD.position.y + 40, FIELD.end.y - 40))
		mines.append({"p": p, "used": false, "dmg": s.atk * 3.0 * s.summon, "own": r})
		fx.append({"k": "laser", "a": r.pos, "b": p, "t": 0.2, "t0": 0.2, "col": C_GOLD, "w": 2.0})
		r.atk_t = 0.3
		return
	var have := 0
	for m in minions:
		if m.kind == "turret" and m.owner == r:
			have += 1
	if have >= s.turrets:
		r.build_cd = 1.0
		return
	r.build_cd = 6.0
	spawn_turret(r)


func spawn_turret(r: Dictionary) -> void:
	var p: Vector2 = r.pos + Vector2(rng.randf_range(45, 95), rng.randf_range(-55, 55))
	p.y = clampf(p.y, FIELD.position.y + 30, FIELD.end.y - 30)
	minions.append({"kind": "turret", "owner": r, "p": p, "life": 15.0, "cd": 0.6, "ang": 0.0, "boost_t": 0.0, "dead": false, "born": t, "temp": false, "big": false, "tgt": null, "phase": 0.0})
	add_ring(p, Color("#f0d24a"), 30.0)
	for i in 6:
		add_part(p, Color("#f0d24a"), 90.0)
	r.atk_t = 0.3
	sfx("stop")


func upd_summoner(r: Dictionary) -> void:
	var have := 0
	for m in minions:
		if m.kind == "drone" and m.owner == r and not m.temp:
			have += 1
	while have < r.s.drones:
		spawn_drone(r, false, 0.0)
		have += 1


func spawn_drone(r: Dictionary, temp: bool, life: float) -> void:
	minions.append({"kind": "drone", "owner": r, "p": r.pos + Vector2(rng.randf_range(-10, 10), -26), "cd": rng.randf() * 0.5, "tgt": null,
		"phase": rng.randf() * TAU, "temp": temp, "life": life, "dead": false, "big": r.branch == 1 and not temp, "born": t, "ang": 0.0, "boost_t": 0.0})


func upd_minions(dt: float) -> void:
	for m in minions:
		var o: Dictionary = m.owner
		if not o.alive or o.loc != "field":
			m.dead = true
			continue
		if m.kind == "turret":
			m.life -= dt
			m.boost_t = maxf(0.0, m.boost_t - dt)
			if m.life <= 0.0:
				m.dead = true
				add_ring(m.p, Color("#8a8a8a"), 20.0)
				continue
			m.cd -= dt
			var e = target_for(m.p, 220.0)
			if e != null:
				m.ang = (e.pos - m.p).angle()
				if m.cd <= 0.0:
					m.cd = 0.55 if m.boost_t <= 0.0 else 0.25
					shots.append({"pos": m.p + Vector2(cos(m.ang), sin(m.ang)) * 12.0 + Vector2(0, -8), "tgt": e, "src": o, "dmg": 0.0, "spd": 620.0, "foe": false, "col": Color("#ffe27a"), "done": false, "mult": 0.9 * o.s.summon})
					add_energy(o, 3.0)
		else:
			if m.temp:
				m.life -= dt
				if m.life <= 0.0:
					m.dead = true
					continue
			m.cd -= dt
			var tg = m.tgt
			if tg == null or tg.dead or tg.cloak or tg.pos.distance_to(o.pos) > o.s.range + 60.0:
				tg = nearest_enemy(o.pos, o.s.range)
				m.tgt = tg
			var dest: Vector2
			if tg != null:
				dest = tg.pos + Vector2(0, -14)
			else:
				dest = o.pos + Vector2(cos(t * 2.0 + m.phase), sin(t * 2.0 + m.phase) * 0.5) * 30.0 + Vector2(0, -30)
			var dv: Vector2 = dest - m.p
			var sp := 200.0 if m.big else 270.0
			if dv.length() > 3.0:
				m.p += dv.normalized() * minf(dv.length(), sp * dt)
				m.ang = dv.x
			if tg != null and m.p.distance_to(tg.pos + Vector2(0, -14)) < 18.0 and m.cd <= 0.0:
				m.cd = 1.0 / o.s.aspd
				hit_enemy(tg, o, o.s.summon * (0.7 if m.temp else 1.0), false)
				add_energy(o, 10.0 if m.big else 4.0)
				add_part(tg.pos, Color("#ff6fb0"), 80.0)
	minions = minions.filter(func(x): return not x.dead)


func nearest_enemy(p: Vector2, maxd: float, except = null):
	var best = null
	var bd := maxd
	for e in enemies:
		if e.dead or e == except or e.cloak:
			continue
		var d := p.distance_to(e.pos)
		if d <= bd:
			bd = d
			best = e
	return best


func target_for(p: Vector2, rng_: float):
	# en tehlikeli: menzildeki, reaktöre en yakın düşman
	var best = null
	var bd := 1e9
	for e in enemies:
		if e.dead or e.cloak:
			continue
		if p.distance_to(e.pos) <= rng_ + e.rad:
			var d := REACTOR.distance_to(e.pos)
			if d < bd:
				bd = d
				best = e
	return best


func upd_robot(r: Dictionary, dt: float) -> void:
	var s: Dictionary = r.s
	if s.regen > 0.0:
		r.hp = minf(s.hp, r.hp + s.hp * s.regen * dt)
	r.flash = maxf(0.0, r.flash - dt)
	r.lunge = maxf(0.0, r.lunge - dt)
	r.cast_t = maxf(0.0, r.cast_t - dt)
	r.atk_t = maxf(0.0, r.atk_t - dt)
	r.aim = false
	r.od_t = maxf(0.0, r.od_t - dt)
	r.inv_t = maxf(0.0, r.inv_t - dt)
	r.loot_t = maxf(0.0, r.loot_t - dt)
	r.refl_t = maxf(0.0, r.refl_t - dt)
	if upd_skill(r, dt):
		return
	if r.energy >= 100.0 and r.skill_t <= 0.0:
		if cast_skill(r):
			r.energy = 0.0
			return
	var aspd: float = s.aspd * r.aura
	if r.od_t > 0.0:
		aspd *= 1.0 + r.od_amt
	if r.jam:
		aspd *= 0.7
	if r.frozen_t > 0.0:
		r.frozen_t -= dt
		aspd *= 0.5
	if s.vanguard and wave_time < 6.0:
		aspd *= 1.6
	r.cd -= dt
	var home := cell_center(r.cell)
	var mvf := 0.85 if sector == 2 else 1.0
	r.moving = false
	if r.cls == 5:
		if r.cd <= 0.0:
			var hurt: Array = []
			for o in robots:
				if o.loc == "field" and o.alive and o.hp < o.s.hp - 1.0 and o.pos.distance_to(r.pos) <= s.range:
					hurt.append(o)
			if hurt.size() > 0:
				hurt.sort_custom(func(a, b): return a.hp / a.s.hp < b.hp / b.s.hp)
				for i in mini(s.htargets, hurt.size()):
					var o = hurt[i]
					var missing: float = o.s.hp - o.hp
					var amt: float = s.heal
					o.hp = minf(o.s.hp, o.hp + amt)
					if s.hshield and amt > missing:
						o.shield = minf(o.s.hp * 0.5, o.shield + (amt - missing) * 0.6)
					fx.append({"k": "beam", "a": r.pos, "b": o.pos, "t": 0.25, "t0": 0.25, "col": C_GREEN})
					add_text(o.pos + Vector2(0, -24), "+%d" % amt, C_GREEN, 12)
				sfx("heal")
				r.lunge = 0.2
				r.atk_t = 0.3
				add_energy(r, 20.0)
				r.cd = 1.0 / aspd
			else:
				var e = target_for(r.pos, s.range)
				if e != null:
					fire(r, e)
					r.cd = 1.0 / aspd
		return
	if r.cls == 7:
		upd_builder(r, dt)
	elif r.cls == 8:
		upd_summoner(r)
		return
	if CLS[r.cls].kind == "ranged":
		if r.cd < 0.16 and r.cd > 0.0:
			r.aim = target_for(r.pos, s.range) != null
		if r.cd <= 0.0:
			var e = target_for(r.pos, s.range)
			if e != null:
				if r.cls == 3:
					tesla(r, e)
				elif r.cls == 6:
					lob(r, e)
				else:
					fire(r, e)
				r.cd = 1.0 / aspd
		return
	# yakın dövüş
	var leash: float = s.leash if wave_time < 40.0 else 3000.0
	var tgt = r.tgt
	if tgt == null or tgt.dead or tgt.pos.distance_to(home) > leash + 50.0:
		tgt = null
		var bd: float = leash
		for e in enemies:
			if e.dead or e.cloak:
				continue
			var dh := home.distance_to(e.pos)
			if dh <= leash:
				var d: float = r.pos.distance_to(e.pos)
				if d < bd:
					bd = d
					tgt = e
		r.tgt = tgt
	if tgt != null:
		var d2: float = r.pos.distance_to(tgt.pos)
		var reach: float = s.range + tgt.rad
		r.aim = d2 <= reach + 6.0 and r.cd < 0.16
		if d2 > reach:
			r.pos += (tgt.pos - r.pos).normalized() * s.move * mvf * dt
			r.moving = true
		elif r.cd <= 0.0:
			r.cd = 1.0 / aspd
			r.lunge = 0.12
			r.atk_t = 0.3
			add_energy(r, 12.0)
			fx.append({"k": "smear", "p": r.pos + Vector2(10, -8), "t": 0.14, "t0": 0.14, "col": CLS[r.cls].color.lightened(0.5)})
			hit_enemy(tgt, r, 1.0, true)
			if not tgt.boss and not tgt.dead:
				tgt.pos += (tgt.pos - r.pos).normalized() * 7.0
			sfx("hit")
			if s.cleave > 0.0:
				fx.append({"k": "ring", "p": tgt.pos, "r": 55.0, "t": 0.2, "t0": 0.2, "col": CLS[r.cls].color})
				for o in enemies:
					if o != tgt and not o.dead and o.pos.distance_to(tgt.pos) <= 55.0:
						hit_enemy(o, r, s.cleave, false)
	else:
		var to_home: Vector2 = home - r.pos
		if to_home.length() > 3.0:
			r.pos += to_home.normalized() * minf(to_home.length(), s.move * mvf * dt)
			r.moving = true


func fire(r: Dictionary, e: Dictionary) -> void:
	var col: Color = CLS[r.cls].color.lightened(0.3)
	shots.append({"pos": r.pos + Vector2(22, -6), "tgt": e, "src": r, "dmg": 0.0, "spd": 560.0, "foe": false, "col": col, "done": false})
	r.lunge = 0.1
	r.atk_t = 0.3
	add_energy(r, 12.0)
	sfx("shot")


func tesla(r: Dictionary, e: Dictionary) -> void:
	var pts := PackedVector2Array([r.pos + Vector2(14, -16)])
	var hit_list: Array = [e]
	var cur = e
	pts.append(cur.pos)
	for i in r.s.chain:
		var best = null
		var bd := 125.0
		for o in enemies:
			if o.dead or hit_list.has(o):
				continue
			var d: float = cur.pos.distance_to(o.pos)
			if d < bd:
				bd = d
				best = o
		if best == null:
			break
		hit_list.append(best)
		pts.append(best.pos)
		cur = best
	for i in hit_list.size():
		hit_enemy(hit_list[i], r, pow(0.85, i), i == 0)
	fx.append({"k": "bolt", "pts": pts, "t": 0.18, "t0": 0.18, "col": Color("#d7b8ff")})
	r.lunge = 0.18
	r.atk_t = 0.3
	add_energy(r, 14.0)
	sfx("zap")


func hit_enemy(e: Dictionary, r: Dictionary, mult: float, proc: bool) -> void:
	if e.dead:
		return
	var s: Dictionary = r.s
	var dmg: float = s.atk * mult
	var crit: bool = rng.randf() < s.crit
	if crit:
		dmg *= s.critm
	if s.exec > 1.0 and e.hp < e.maxhp * 0.35:
		dmg *= s.exec
	deal(e, dmg, crit, r)
	if s.slow > 0.0:
		e.slow = maxf(e.slow, s.slow)
		e.slow_t = 1.5
	if s.ls > 0.0 and r.alive:
		r.hp = minf(s.hp, r.hp + dmg * s.ls)
	if proc and s.zap > 0.0 and rng.randf() < s.zap:
		var o = nearest_enemy(e.pos, 140.0, e)
		if o != null:
			fx.append({"k": "bolt", "pts": PackedVector2Array([e.pos, o.pos]), "t": 0.14, "t0": 0.14, "col": C_GOLD})
			hit_enemy(o, r, 0.6, false)


func deal(e: Dictionary, dmg: float, crit: bool, r, quiet := false) -> void:
	if e.dead:
		return
	dmg *= 1.0 - e.armor
	if r != null:
		r.dmg_total += dmg
	if e.shield > 0.0:
		var ab := minf(e.shield, dmg)
		e.shield -= ab
		dmg -= ab
	e.hp -= dmg
	e.reveal_t = 2.0
	if dmg >= 2.0:
		e.flash = 0.1
	if crit:
		add_text(e.pos + Vector2(rng.randf_range(-8, 8), -26), "%d!" % dmg, C_GOLD, 17)
		hitstop = maxf(hitstop, 0.02)
	elif dmg >= 1.0 and not quiet and rng.randf() < 0.55:
		add_text(e.pos + Vector2(rng.randf_range(-10, 10), -22), str(int(dmg)), C_TEXT, 12)
	if e.hp <= 0.0:
		kill(e, r)


func kill(e: Dictionary, r) -> void:
	e.dead = true
	kills += 1
	var g: int = e.reward + chip_count("bounty")
	if r != null:
		g += r.s.loot
		if r.loot_t > 0.0:
			g *= 3
	if sector == 1:
		g = int(ceil(g * 1.25))
	if next_wave_mod.has("gold"):
		g *= 2
	gold += g
	for i in mini(g, 5):
		ui_fx.append({"k": "coin", "a": e.pos + shake_off + Vector2(rng.randf_range(-8, 8), -10), "b": Vector2(232, 23), "t": -i * 0.05, "dur": rng.randf_range(0.55, 0.8), "done": false})
	shatter(tex_enemy[e.type], e.pos, 2.0, 1.4 if e.boss else 1.0)
	var cols := [Color("#b25a2e"), Color("#713521"), Color("#5d5b6b"), Color("#e39150")]
	for i in (20 if e.boss else 5):
		add_chunk(e.pos, cols[i % 4], 5.0 if e.boss else 3.0)
	add_ring(e.pos, Color("#ff9a3c"), 90.0 if e.boss else 24.0)
	if e.type == "splitter":
		for i in 2:
			spawn_enemy({"type": "bug", "elite": false}, e.pos)
	if e.boss:
		shake = 16.0
		hitstop = 0.3
		flash_white = 0.5
		aberr = 1.2
		sfx("boom")
		show_banner("%s YIKILDI!" % EN[e.type].name.to_upper(), C_GOLD)
	elif e.elite:
		hitstop = maxf(hitstop, 0.06)
		shake = maxf(shake, 4.0)
		sfx("boom")
	else:
		sfx("hit")


func upd_enemy(e: Dictionary, dt: float, alive_r: Array) -> void:
	e.flash = maxf(0.0, e.flash - dt)
	e.atk_t = maxf(0.0, e.atk_t - dt)
	e.slow_t -= dt
	if e.slow_t <= 0.0:
		e.slow = 0.0
	e.cd -= dt
	e.age += dt
	if e.affix == 2:
		e.hp = minf(e.maxhp, e.hp + e.maxhp * 0.02 * dt)
	if e.type == "welder":
		e.heal_cd -= dt
		if e.heal_cd <= 0.0:
			e.heal_cd = 2.0
			for o in enemies:
				if not o.dead and o != e and o.pos.distance_to(e.pos) < 90.0 and o.hp < o.maxhp:
					o.hp = minf(o.maxhp, o.hp + o.maxhp * 0.1)
					fx.append({"k": "beam", "a": e.pos, "b": o.pos, "t": 0.25, "t0": 0.25, "col": Color("#ffb347")})
	match e.type:
		"stalker":
			e.reveal_t = maxf(0.0, e.reveal_t - dt)
			var near := false
			for r in alive_r:
				if r.pos.distance_to(e.pos) < 110.0:
					near = true
					break
			e.cloak = not near and e.reveal_t <= 0.0
		"bulwark":
			e.aura_cd -= dt
			if e.aura_cd <= 0.0:
				e.aura_cd = 5.0
				for o in enemies:
					if not o.dead and o.pos.distance_to(e.pos) < 110.0:
						o.shield = minf(o.maxhp * 0.5, o.shield + o.maxhp * 0.25)
				fx.append({"k": "ring", "p": e.pos, "r": 110.0, "t": 0.45, "t0": 0.45, "col": Color("#4a9ad0")})
		"hive":
			e.spawn_cd -= dt
			if e.spawn_cd <= 0.0:
				e.spawn_cd = 4.0
				for i in 2:
					spawn_enemy({"type": "bug", "elite": false}, e.pos)
				add_ring(e.pos, Color("#c46a35"), 40.0)
		"magma":
			e.trail_cd -= dt
			if e.trail_cd <= 0.0:
				e.trail_cd = 0.7
				zones.append({"p": e.pos + Vector2(0, 10), "r": 24.0, "t": 3.5, "t0": 3.5, "dps": 6.0 + 1.5 * wave, "side": "robot", "src": null, "col": Color("#ff5a1a")})
	if e.boss and e.phase == 1 and e.hp < e.maxhp * 0.5:
		e.phase = 2
		e.spd *= 1.35
		e.aspd *= 1.3
		show_banner("%s ÖFKELENDİ!" % EN[e.type].name.to_upper(), C_RED)
		shake = 10.0
		aberr = 1.0
		sfx("boom")
		if e.type == "dev":
			for i in 3:
				spawn_enemy({"type": "walker", "elite": true}, e.pos)
		else:
			for i in 2:
				spawn_enemy({"type": "welder", "elite": false}, e.pos)
	if not e.fly and not mines.is_empty():
		for m in mines:
			if not m.used and m.p.distance_to(e.pos) < 16.0 + e.rad * 0.5:
				m.used = true
				mine_boom(m.p, m.get("dmg", -1.0), m.get("own", null))
	if e.stun_t > 0.0:
		e.stun_t -= dt
		return
	var spd: float = e.spd * (1.0 - e.slow)
	if e.type == "ram":
		e.charge_cd -= dt
		if e.charge_t > 0.0:
			e.charge_t -= dt
			var dirc: Vector2 = (REACTOR - e.pos).normalized()
			e.pos += dirc * e.spd * 3.5 * dt
			e.walk += dt * 25.0
			if int(e.age * 20.0) % 2 == 0:
				add_part(e.pos + Vector2(14, 10), Color("#8a7a6a"), 40.0)
			for r in alive_r:
				if r.alive and not e.hit_list.has(r) and r.pos.distance_to(e.pos) < 28.0:
					e.hit_list.append(r)
					r.pos += (r.pos - e.pos).normalized() * 36.0 + Vector2(-10, 0)
					hurt_robot(r, e.dmg * 1.5, e)
					shake = maxf(shake, 4.0)
					sfx("hurt")
			if e.pos.distance_to(REACTOR) < 52.0:
				hurt_reactor(e.dmg * 2.0)
				e.charge_t = 0.0
			return
		elif e.charge_cd <= 0.0 and e.pos.x > REACTOR.x + 220.0:
			e.charge_t = 1.1
			e.charge_cd = 6.0
			e.hit_list = []
			add_text(e.pos + Vector2(0, -34), "HÜCUM!", C_RED, 13)
	if e.type == "leaper":
		if e.leap != null:
			var L: Dictionary = e.leap
			L.t += dt
			var k: float = minf(1.0, L.t / 0.6)
			e.pos = L.a.lerp(L.b, k)
			e.lift = -sin(k * PI) * 60.0
			if k >= 1.0:
				e.leap = null
				e.lift = 0.0
				for r in alive_r:
					if r.alive and r.pos.distance_to(e.pos) < 40.0:
						hurt_robot(r, e.dmg * 1.5, e)
				add_ring(e.pos, Color("#ff9a3c"), 40.0)
				shake = maxf(shake, 3.0)
			return
		e.leap_cd -= dt
		if e.leap_cd <= 0.0:
			e.leap_cd = 5.0
			var lb = null
			var ld := 340.0
			for r in alive_r:
				if r.alive and CLS[r.cls].kind == "ranged" and r.pos.distance_to(e.pos) < ld:
					ld = r.pos.distance_to(e.pos)
					lb = r
			if lb != null:
				e.leap = {"a": e.pos, "b": lb.pos + Vector2(24, 0), "t": 0.0}
				e.tgt = lb
				return
	if e.type == "queen":
		e.spawn_cd -= dt
		if e.spawn_cd <= 0.0:
			e.spawn_cd = 5.5 if e.phase == 1 else 3.5
			for i in 3:
				spawn_enemy({"type": "bug", "elite": false}, e.pos)
			add_ring(e.pos, Color("#c46a35"), 60.0)
	var tgt = null
	if e.taunt_t > 0.0:
		e.taunt_t -= dt
	if not e.fly and e.taunt_t > 0.0 and e.taunt_by != null and e.taunt_by.alive:
		tgt = e.taunt_by
		e.tgt = tgt
	elif not e.fly:
		if e.tgt != null and e.tgt.alive and e.tgt.pos.distance_to(e.pos) < 170.0:
			tgt = e.tgt
		else:
			var aggro: float = e.range + 50.0
			var bd := 1e9
			for r in alive_r:
				if not r.alive:
					continue
				var d: float = r.pos.distance_to(e.pos)
				if r.s.taunt > 0.0 and d < r.s.taunt:
					d -= 1000.0
				elif d > aggro:
					continue
				if d < bd:
					bd = d
					tgt = r
		e.tgt = tgt
	var tpos: Vector2 = REACTOR if tgt == null else tgt.pos
	var trad := 40.0 if tgt == null else 14.0
	var dist: float = e.pos.distance_to(tpos)
	if dist > e.range + trad + e.rad * 0.5:
		e.pos += (tpos - e.pos).normalized() * spd * dt
		e.walk += dt * spd * 0.25
	elif e.cd <= 0.0:
		e.cd = 1.0 / e.aspd
		enemy_attack(e, tgt, tpos)


func enemy_attack(e: Dictionary, tgt, tpos: Vector2) -> void:
	e.atk_t = 0.22
	if e.bomb:
		e.dead = true
		boom(e.pos, 65.0, e.dmg)
		return
	if e.type == "dev":
		boom(tpos, 80.0 if e.phase == 1 else 125.0, e.dmg)
		shake = 7.0
		return
	if e.ranged:
		shots.append({"pos": e.pos + Vector2(-10, -6), "tgt": tgt, "src": e, "dmg": e.dmg, "spd": 330.0, "foe": true, "col": Color("#ff7a3c"), "done": false})
		return
	if tgt == null:
		hurt_reactor(e.dmg if not e.boss else e.dmg * 3.0)
	else:
		hurt_robot(tgt, e.dmg, e)
		if e.type == "frost":
			tgt.frozen_t = 2.0


func boom(p: Vector2, radius: float, dmg: float) -> void:
	fx.append({"k": "ring", "p": p, "r": radius, "t": 0.35, "t0": 0.35, "col": Color("#ff9a3c")})
	for i in 16:
		add_part(p, Color("#ff9a3c") if i % 2 == 0 else Color("#ffd447"), 220.0)
	for r in robots:
		if r.loc == "field" and r.alive and r.pos.distance_to(p) <= radius + 12.0:
			hurt_robot(r, dmg, null)
	if REACTOR.distance_to(p) <= radius + 40.0:
		hurt_reactor(dmg)
	shake = maxf(shake, 5.0)
	sfx("boom")


func hurt_reactor(dmg: float) -> void:
	reactor_hp -= dmg
	reactor_flash = 0.15
	aberr = maxf(aberr, 0.6)
	shake = maxf(shake, 3.0)
	add_text(REACTOR + Vector2(rng.randf_range(-14, 14), -50), "-%d" % dmg, C_RED, 15)
	sfx("hurt")


func hurt_robot(r: Dictionary, dmg: float, src) -> void:
	if not r.alive or r.inv_t > 0.0:
		return
	if r.s.dodge > 0.0 and rng.randf() < r.s.dodge:
		add_text(r.pos + Vector2(0, -26), "kaçtı", C_DIM, 11)
		return
	dmg *= 1.0 - r.s.armor
	if r.shield > 0.0:
		var ab := minf(r.shield, dmg)
		r.shield -= ab
		dmg -= ab
	r.hp -= dmg
	if dmg >= 2.0:
		r.flash = 0.08
	add_energy(r, dmg / r.s.hp * 90.0)
	var refl: float = r.s.reflect * (2.0 if r.refl_t > 0.0 else 1.0)
	if r.refl_t > 0.0 and refl <= 0.0:
		refl = 0.5
	if src != null and refl > 0.0 and not src.dead:
		deal(src, dmg * refl, false, r)
	if r.hp <= 0.0:
		if r.s.revive and not r.revived:
			r.revived = true
			r.hp = r.s.hp * 0.4
			add_text(r.pos + Vector2(0, -30), "YEDEK PİL!", C_GREEN, 13)
			add_ring(r.pos, C_GREEN, 40.0)
		else:
			r.alive = false
			wrecks.append({"cls": r.cls, "tex": rtex(r, 14), "p": r.pos, "rot": rng.randf_range(-0.5, 0.5)})
			shatter(rtex(r, 14), r.pos + Vector2(0, 8), 2.0, 0.8)
			hitstop = maxf(hitstop, 0.05)
			shake = maxf(shake, 5.0)
			for i in 12:
				add_part(r.pos, CLS[r.cls].color, 180.0)
			add_part(r.pos, C_TEXT, 100.0)
			sfx("boom")


func upd_shots(dt: float) -> void:
	for s in shots:
		if s.has("arc"):
			upd_arc(s, dt)
			continue
		var tp: Vector2
		if s.foe:
			if s.tgt != null and s.tgt.alive:
				tp = s.tgt.pos
			else:
				s.tgt = null
				tp = REACTOR
		else:
			if s.tgt.dead:
				s.done = true
				continue
			tp = s.tgt.pos
		var dir: Vector2 = tp - s.pos
		var step: float = s.spd * dt
		if dir.length() <= step + 6.0:
			s.done = true
			if s.foe:
				if s.tgt == null:
					hurt_reactor(s.dmg)
				else:
					hurt_robot(s.tgt, s.dmg, s.src)
			elif s.src == null:
				deal(s.tgt, s.dmg, false, null)
			else:
				hit_enemy(s.tgt, s.src, s.get("mult", 1.0), not s.has("mult"))
		else:
			s.pos += dir.normalized() * step
	shots = shots.filter(func(x): return not x.done)


func separate() -> void:
	var n := enemies.size()
	for i in n:
		var a = enemies[i]
		if a.dead:
			continue
		for j in range(i + 1, n):
			var b = enemies[j]
			if b.dead or a.fly != b.fly:
				continue
			var d: Vector2 = b.pos - a.pos
			var minr: float = (a.rad + b.rad) * 0.8
			var l := d.length()
			if l < minr and l > 0.01:
				var push := d / l * (minr - l) * 0.5
				var wa := 0.1 if a.boss else 1.0
				var wb := 0.1 if b.boss else 1.0
				a.pos -= push * wa
				b.pos += push * wb
	for e in enemies:
		e.pos.y = clampf(e.pos.y, FIELD.position.y + 16, FIELD.end.y - 12)

# ================================================================ YETENEKLER
func skill_of(r: Dictionary) -> String:
	return SKILL_MAP[r.cls][0 if r.branch < 0 else r.branch + 1]


func skill_pow(r: Dictionary) -> float:
	return [1.0, 1.35, 1.8][tier_of(r)]


func add_energy(r: Dictionary, x: float) -> void:
	if r.jam:
		return
	r.energy = minf(100.0, r.energy + x)


func alive_field() -> Array:
	return robots.filter(func(o): return o.loc == "field" and o.alive)


func seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)


func rand_enemy(p: Vector2, maxd: float):
	var pool: Array = enemies.filter(func(e): return not e.dead and not e.cloak and e.pos.distance_to(p) <= maxd)
	if pool.is_empty():
		return null
	return pool[rng.randi_range(0, pool.size() - 1)]


func sky_bolt(p: Vector2) -> void:
	fx.append({"k": "bolt", "pts": PackedVector2Array([p + Vector2(rng.randf_range(-30, 30), -260), p + Vector2(rng.randf_range(-15, 15), -120), p]), "t": 0.22, "t0": 0.22, "col": Color("#d7b8ff")})


func cast_skill(r: Dictionary) -> bool:
	var id := skill_of(r)
	var p := skill_pow(r)
	var s: Dictionary = r.s
	var home := cell_center(r.cell)
	var col: Color = CLS[r.cls].color.lightened(0.35)
	match id:
		"wall", "rampart":
			if nearest_enemy(r.pos, 230.0) == null:
				return false
			r.shield = minf(s.hp, r.shield + s.hp * (0.3 if id == "wall" else 0.5) * p)
			var rad := 170.0 * (1.0 + 0.15 * (p - 1.0))
			for e in enemies:
				if not e.dead and not e.fly and e.pos.distance_to(r.pos) < rad:
					e.taunt_by = r
					e.taunt_t = 3.0
			if id == "rampart":
				for o in alive_field():
					if o != r and o.pos.distance_to(r.pos) < 140.0:
						o.shield = minf(o.s.hp, o.shield + o.s.hp * 0.2 * p)
						fx.append({"k": "beam", "a": r.pos, "b": o.pos, "t": 0.3, "t0": 0.3, "col": C_BLUE})
			fx.append({"k": "ring", "p": r.pos, "r": rad, "t": 0.5, "t0": 0.5, "col": C_BLUE})
		"spikes":
			if nearest_enemy(r.pos, 95.0) == null:
				return false
			var rad2 := 85.0 * (1.0 + 0.2 * (p - 1.0))
			for e in enemies:
				if not e.dead and e.pos.distance_to(r.pos) <= rad2:
					deal(e, s.hp * 0.25 * p, false, r)
					e.slow = maxf(e.slow, 0.3)
					e.slow_t = 2.0
			r.refl_t = 4.0
			fx.append({"k": "ring", "p": r.pos, "r": rad2, "t": 0.4, "t0": 0.4, "col": C_TEXT})
			for i in 16:
				add_chunk(r.pos, Color("#e4e9f2"), 2.0)
		"pierce":
			var tg = target_for(r.pos, s.range + 80.0)
			if tg == null:
				return false
			var a: Vector2 = r.pos + Vector2(18, -6)
			var dir: Vector2 = (tg.pos - a).normalized()
			var b: Vector2 = a + dir * 800.0
			for e in enemies:
				if not e.dead and seg_dist(e.pos, a, b) < 20.0 + e.rad:
					hit_enemy(e, r, 3.0 * p, false)
			fx.append({"k": "laser", "a": a, "b": b, "t": 0.35, "t0": 0.35, "col": Color("#ffd447"), "w": 8.0})
		"snipe":
			var best = null
			for e in enemies:
				if not e.dead and (best == null or e.hp > best.hp):
					best = e
			if best == null:
				return false
			var a2: Vector2 = r.pos + Vector2(18, -6)
			fx.append({"k": "laser", "a": a2, "b": best.pos, "t": 0.45, "t0": 0.45, "col": C_RED, "w": 4.0})
			deal(best, s.atk * 6.0 * p * s.critm * (1.0 + (1.0 if tier_of(r) == 2 and best.hp < best.maxhp * 0.3 else 0.0)), true, r)
			add_ring(best.pos, C_RED, 40.0)
		"barrage":
			if target_for(r.pos, s.range + 40.0) == null:
				return false
			r.skill_act = id
			r.skill_t = 1.5 if tier_of(r) < 2 else 2.6
			r.skill_tick = 0.0
		"spin", "cyclone":
			if nearest_enemy(r.pos, 120.0) == null:
				return false
			r.skill_act = id
			r.skill_t = (2.0 if id == "spin" else 2.8) * (1.0 + 0.25 * (p - 1.0))
			r.skill_tick = 0.0
		"execute":
			var weak = null
			for e in enemies:
				if not e.dead and home.distance_to(e.pos) < 340.0 and (weak == null or e.hp / e.maxhp < weak.hp / weak.maxhp):
					weak = e
			if weak == null:
				return false
			fx.append({"k": "laser", "a": r.pos, "b": weak.pos, "t": 0.2, "t0": 0.2, "col": C_RED, "w": 6.0})
			r.pos = weak.pos + Vector2(-18, 0)
			hit_enemy(weak, r, 5.0 * p, false)
			add_ring(weak.pos, C_RED, 50.0)
			shake = maxf(shake, 4.0)
			if weak.dead:
				r.cast_t = 0.4
				r.energy = 70.0
				add_text(r.pos + Vector2(0, -50), "İNFAZ!", C_RED, 16)
				sfx("skill")
				return false
		"strike":
			var best2 = null
			var bn := -1
			for e in enemies:
				if e.dead or r.pos.distance_to(e.pos) > s.range + 140.0:
					continue
				var n := 0
				for o in enemies:
					if not o.dead and o.pos.distance_to(e.pos) < 70.0:
						n += 1
				if n > bn:
					bn = n
					best2 = e
			if best2 == null:
				return false
			var c2: Vector2 = best2.pos
			sky_bolt(c2)
			for e in enemies:
				if not e.dead and e.pos.distance_to(c2) <= 70.0:
					hit_enemy(e, r, 2.5 * p, false)
					e.stun_t = maxf(e.stun_t, 1.0)
			fx.append({"k": "ring", "p": c2, "r": 70.0, "t": 0.4, "t0": 0.4, "col": Color("#d7b8ff")})
			shake = maxf(shake, 5.0)
		"storm":
			if target_for(r.pos, s.range + 120.0) == null:
				return false
			r.skill_act = id
			r.skill_t = 4.0 if tier_of(r) < 2 else 5.5
			r.skill_tick = 0.0
		"emp":
			var rad3 := 180.0 * (1.0 + 0.2 * (p - 1.0))
			if nearest_enemy(r.pos, rad3) == null:
				return false
			for e in enemies:
				if not e.dead and e.pos.distance_to(r.pos) <= rad3:
					e.stun_t = maxf(e.stun_t, minf(3.5, 2.0 * p))
					hit_enemy(e, r, 1.0 * p, false)
			fx.append({"k": "ring", "p": r.pos, "r": rad3, "t": 0.6, "t0": 0.6, "col": Color("#7fe8ff")})
			aberr = maxf(aberr, 0.5)
		"charge", "plunder":
			var far = null
			var fd := -1.0
			for e in enemies:
				if e.dead:
					continue
				var dh := home.distance_to(e.pos)
				if dh < s.leash + 60.0 and dh > fd:
					fd = dh
					far = e
			if far == null:
				return false
			var a3: Vector2 = r.pos
			var b3: Vector2 = far.pos
			for e in enemies:
				if not e.dead and seg_dist(e.pos, a3, b3) < 30.0:
					hit_enemy(e, r, 2.0 * p, false)
			fx.append({"k": "laser", "a": a3, "b": b3, "t": 0.3, "t0": 0.3, "col": col, "w": 10.0})
			r.pos = b3 - (b3 - a3).normalized() * 20.0
			if id == "plunder":
				r.loot_t = 5.0 if tier_of(r) < 2 else 7.0
		"shadow":
			if nearest_enemy(r.pos, s.leash) == null:
				return false
			r.skill_act = id
			r.skill_t = 0.9 if tier_of(r) < 2 else 1.5
			r.inv_t = r.skill_t + 0.2
			r.skill_tick = 0.0
		"wave":
			var need_heal := reactor_hp < reactor_max
			for o in alive_field():
				if o.hp < o.s.hp * 0.85:
					need_heal = true
			if not need_heal:
				return false
			for o in alive_field():
				if o.pos.distance_to(r.pos) <= 240.0:
					o.hp = minf(o.s.hp, o.hp + s.heal * 1.5 * p)
					fx.append({"k": "beam", "a": r.pos, "b": o.pos, "t": 0.35, "t0": 0.35, "col": C_GREEN})
			reactor_hp = minf(reactor_max, reactor_hp + 5.0 * p)
			fx.append({"k": "ring", "p": r.pos, "r": 240.0, "t": 0.6, "t0": 0.6, "col": C_GREEN})
		"dome":
			if enemies.is_empty():
				return false
			for o in alive_field():
				o.shield = minf(o.s.hp, o.shield + o.s.hp * 0.25 * p)
				fx.append({"k": "ring", "p": o.pos, "r": 30.0, "t": 0.5, "t0": 0.5, "col": Color("#7fe8ff")})
		"overdrive":
			if enemies.is_empty():
				return false
			for o in alive_field():
				o.od_t = 4.0 if tier_of(r) < 2 else 6.0
				o.od_amt = minf(0.9, 0.5 * p)
				fx.append({"k": "beam", "a": r.pos, "b": o.pos, "t": 0.3, "t0": 0.3, "col": C_GOLD})
		"bombard":
			var c5 = cluster_target(r.pos, s.range + 80.0)
			if c5 == null:
				return false
			for i in 5:
				shell(r, c5.pos + Vector2(rng.randf_range(-45, 45), rng.randf_range(-35, 35)), 1.2 * p, s.aoe, s.burn, i * 0.12)
		"napalm":
			var c6 = cluster_target(r.pos, s.range + 80.0)
			if c6 == null:
				return false
			shell(r, c6.pos, 1.5 * p, 90.0, false, 0.0, {"napalm": p})
		"demolish":
			var bh = null
			for e in enemies:
				if not e.dead and (bh == null or e.hp > bh.hp):
					bh = e
			if bh == null:
				return false
			shell(r, bh.pos + Vector2(-bh.spd, 0), 8.0 * p, 45.0, false, 0.0, {"dur": 1.0})
		"quickbuild":
			if enemies.is_empty():
				return false
			spawn_turret(r)
			for m in minions:
				if m.kind == "turret" and m.owner == r:
					m.life = 15.0
		"towerboost":
			if enemies.is_empty():
				return false
			var any := false
			for m in minions:
				if m.kind == "turret" and m.owner == r:
					m.boost_t = 6.0 * (1.0 + 0.3 * (p - 1.0))
					any = true
			if not any:
				spawn_turret(r)
		"minefield":
			if enemies.is_empty():
				return false
			for i in 6:
				var mp := Vector2(rng.randf_range(820, 1180), rng.randf_range(FIELD.position.y + 40, FIELD.end.y - 40))
				mines.append({"p": mp, "used": false, "dmg": s.atk * 3.0 * s.summon * p, "own": r})
				fx.append({"k": "laser", "a": r.pos, "b": mp, "t": 0.25, "t0": 0.25, "col": C_GOLD, "w": 2.0})
		"swarm", "hivemind":
			if enemies.is_empty():
				return false
			for i in (4 if id == "swarm" else 8):
				spawn_drone(r, true, 6.0 * (1.0 + 0.25 * (p - 1.0)))
		"dive":
			var bd2 = null
			for e in enemies:
				if not e.dead and (bd2 == null or e.hp > bd2.hp):
					bd2 = e
			if bd2 == null:
				return false
			var from: Vector2 = r.pos + Vector2(0, -30)
			for m in minions:
				if m.owner == r and m.big:
					from = m.p
					m.p = bd2.pos + Vector2(0, -14)
			fx.append({"k": "laser", "a": from, "b": bd2.pos, "t": 0.3, "t0": 0.3, "col": C_RED, "w": 6.0})
			deal(bd2, s.atk * s.summon * 6.0 * p * s.critm, true, r)
			add_ring(bd2.pos, C_RED, 50.0)
	r.cast_t = 0.45
	add_text(r.pos + Vector2(0, -54), SKILLS[id][0].to_upper() + "!", col, 16)
	sfx("skill")
	return true


func upd_skill(r: Dictionary, dt: float) -> bool:
	if r.skill_t <= 0.0:
		return false
	r.skill_t -= dt
	r.skill_tick -= dt
	var s: Dictionary = r.s
	var p := skill_pow(r)
	match r.skill_act:
		"barrage":
			if r.skill_tick <= 0.0:
				r.skill_tick = 0.07
				var e = rand_enemy(r.pos, s.range + 40.0)
				if e != null:
					shots.append({"pos": r.pos + Vector2(20, -6), "tgt": e, "src": r, "dmg": 0.0, "spd": 700.0, "foe": false, "col": C_GOLD, "done": false, "mult": 0.8 * p})
					r.lunge = 0.06
					sfx("shot")
		"spin", "cyclone":
			r.cast_t = 0.1
			if r.skill_tick <= 0.0:
				r.skill_tick = 0.25
				var rad := (60.0 if r.skill_act == "spin" else 80.0) * (1.0 + 0.2 * (p - 1.0))
				fx.append({"k": "ring", "p": r.pos, "r": rad, "t": 0.22, "t0": 0.22, "col": CLS[r.cls].color})
				for e in enemies:
					if not e.dead and e.pos.distance_to(r.pos) <= rad:
						hit_enemy(e, r, (0.6 if r.skill_act == "spin" else 0.7) * p, false)
						if r.skill_act == "cyclone" and not e.boss:
							e.pos += (r.pos - e.pos).normalized() * 12.0
				sfx("hit")
		"storm":
			if r.skill_tick <= 0.0:
				r.skill_tick = 0.35
				var e2 = rand_enemy(r.pos, s.range + 140.0)
				if e2 != null:
					sky_bolt(e2.pos)
					for o in enemies:
						if not o.dead and o.pos.distance_to(e2.pos) <= 42.0:
							hit_enemy(o, r, 1.5 * p, false)
					sfx("zap")
		"shadow":
			r.cast_t = 0.1
			if r.skill_tick <= 0.0:
				r.skill_tick = 0.15
				var e3 = rand_enemy(cell_center(r.cell), s.leash + 60.0)
				if e3 != null:
					for i in 5:
						add_part(r.pos, Color("#9a5af0"), 80.0)
					r.pos = e3.pos + Vector2(-16, rng.randf_range(-6, 6))
					hit_enemy(e3, r, 1.5 * p, false)
					sfx("hit")
			return true
	return false

# ================================================================ FX
func add_text(p: Vector2, s: String, col: Color, fs: int) -> void:
	if texts.size() > 80:
		texts.pop_front()
	texts.append({"p": p, "s": s, "col": col, "fs": fs, "t": 0.9})


func add_part(p: Vector2, col: Color, sp: float) -> void:
	if fx.size() > 500:
		return
	var a := rng.randf() * TAU
	fx.append({"k": "part", "p": p, "v": Vector2(cos(a), sin(a)) * rng.randf_range(0.3, 1.0) * sp, "t": rng.randf_range(0.3, 0.7), "t0": 0.7, "col": col, "sz": rng.randf_range(2.0, 4.0)})


func shatter(tex: Texture2D, p: Vector2, sc: float, power := 1.0) -> void:
	var sz := tex.get_size()
	var hw := sz.x * 0.5
	var hh := sz.y * 0.5
	for qy in 2:
		for qx in 2:
			var reg := Rect2(qx * hw, qy * hh, hw, hh)
			var off := Vector2((qx - 0.5) * hw, (qy - 1.0) * hh) * sc
			fx.append({"k": "shard", "tex": tex, "reg": reg, "p": p + off, "v": Vector2((qx - 0.5) * 220.0 + rng.randf_range(-60, 60), rng.randf_range(-320, -140)) * power, "rot": 0.0, "rv": rng.randf_range(-9, 9), "t": 1.1, "t0": 1.1, "floor": p.y + rng.randf_range(2, 14), "sc": sc})


func add_chunk(p: Vector2, col: Color, sz: float) -> void:
	if fx.size() > 650:
		return
	fx.append({"k": "chunk", "p": p, "v": Vector2(rng.randf_range(-120, 120), rng.randf_range(-280, -90)), "t": rng.randf_range(0.8, 1.3), "t0": 1.3, "col": col, "sz": rng.randf_range(sz, sz + 2.0), "floor": p.y + rng.randf_range(6, 18)})


func add_ring(p: Vector2, col: Color, radius: float) -> void:
	fx.append({"k": "ring", "p": p, "r": radius, "t": 0.4, "t0": 0.4, "col": col})


func show_banner(s: String, col: Color) -> void:
	banner = s
	banner_col = col
	banner_t = 2.6


func upd_fx(dt: float) -> void:
	for f in fx:
		f.t -= dt
		match f.k:
			"part":
				f.p += f.v * dt
				f.v *= 0.9
			"chunk":
				f.v.y += 750.0 * dt
				f.p += f.v * dt
				if f.p.y > f.floor:
					f.p.y = f.floor
					f.v.y *= -0.35
					f.v.x *= 0.6
			"smoke":
				f.p += f.v * dt
			"shard":
				f.v.y += 800.0 * dt
				f.p += f.v * dt
				f.rot += f.rv * dt
				if f.p.y > f.floor:
					f.p.y = f.floor
					f.v.y *= -0.3
					f.v.x *= 0.5
					f.rv *= 0.5
	fx = fx.filter(func(x): return x.t > 0.0)
	for x in texts:
		x.t -= dt
		x.p.y -= 28.0 * dt
	texts = texts.filter(func(x): return x.t > 0.0)


# ================================================================ INPUT
func _input(event: InputEvent) -> void:
	if autotest:
		return
	if event is InputEventMouseButton:
		var p := get_global_mouse_position()
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				for i in range(hits.size() - 1, -1, -1):
					var h = hits[i]
					if h.r.has_point(p):
						if h.en:
							on_button(h.id)
						return
				if modal != "":
					return
				if state == "prep" and applying != null:
					var ar = robot_under(p)
					if ar != null:
						apply_item(ar)
					return
				if state == "prep":
					if reel == "pending" and press_left > 0:
						var rc := reel_cell_at(p)
						if rc.x >= 0 and sym_count(grid[rc.x][rc.y]) >= 2:
							press(grid[rc.x][rc.y])
							return
					var r = robot_under(p)
					if r != null:
						drag = r
						drag_from = p
						dragging = false
						return
					selected = null
				elif state == "battle":
					var r2 = robot_under(p)
					selected = r2
			else:
				if drag != null:
					if dragging:
						drop(drag, p)
					else:
						selected = drag
						sfx("click")
					drag = null
					dragging = false
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and state == "prep" and modal == "":
			if applying != null:
				cancel_apply()
				return
			var r = robot_under(p)
			if r != null:
				if r.loc == "field":
					var sl := first_free_slot()
					if sl >= 0:
						to_bench(r, sl)
					else:
						show_banner("Raf dolu.", C_RED)
				else:
					var c := free_cell_for(r)
					if c.x >= 0:
						deploy(r, c)
	elif event is InputEventMouseMotion:
		if drag != null and not dragging and get_global_mouse_position().distance_to(drag_from) > 6.0:
			dragging = true
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				if applying != null:
					cancel_apply()
				elif modal == "settings":
					modal = settings_back
					settings_back = ""
				elif modal == "pause" or modal == "help" or modal == "market":
					modal = ""
				elif modal == "" and (state == "prep" or state == "battle"):
					modal = "pause"
				elif state == "shop" or state == "select" or state == "codex":
					state = "menu"
			KEY_SPACE:
				if state == "prep" and modal == "":
					if reel == "pending":
						collect()
					elif reel == "spinning":
						quick_stop()
					else:
						spin()
			KEY_ENTER, KEY_KP_ENTER:
				if state == "prep" and modal == "":
					start_wave()
			KEY_1, KEY_2, KEY_3:
				if state == "prep" and modal == "":
					kick(event.keycode - KEY_1)
			KEY_F:
				speed = speed % 3 + 1
			KEY_M:
				muted = not muted
				show_banner("Ses kapalı (M)" if muted else "Ses açık", C_DIM)
			KEY_F11:
				settings.full = not settings.full
				apply_settings()


func robot_under(p: Vector2):
	if state == "battle":
		for r in robots:
			if r.loc == "field" and r.alive and r.pos.distance_to(p) < 24.0:
				return r
		return null
	var c := cell_at(p)
	if c.x >= 0:
		return robot_at_cell(c)
	var si := slot_at(p)
	if si >= 0:
		return robot_at_slot(si)
	return null


func reel_cell_at(p: Vector2) -> Vector2i:
	var q := (p - REEL_O) / RCELL
	if q.x < 0 or q.y < 0 or q.x >= 3 or q.y >= 3:
		return Vector2i(-1, -1)
	return Vector2i(int(q.x), int(q.y))


func on_button(id: String) -> void:
	sfx("click")
	if id.begins_with("chip:"):
		take_chip(modal_data[int(id.substr(5))])
		return
	if id.begins_with("branch:"):
		pick_branch(int(id.substr(7)))
		return
	if id.begins_with("kick:"):
		kick(int(id.substr(5)))
		return
	if id.begins_with("buy_item:"):
		buy_item(int(id.substr(9)))
		return
	if id.begins_with("ev:"):
		do_event(modal_data.opts[int(id.substr(3))][1])
		return
	if id.begins_with("ros:"):
		var ci := int(id.substr(4))
		if sel_roster.has(ci):
			sel_roster.erase(ci)
		elif sel_roster.size() < 6 and class_unlocked(ci):
			sel_roster.append(ci)
		sel_roster.sort()
		return
	if id.begins_with("sec:"):
		sector = int(id.substr(4))
		return
	if id.begins_with("buy:"):
		var mid := id.substr(4)
		for m in META:
			if m.id == mid:
				var lv := up(mid)
				if lv < m.max and int(save_data.cores) >= m.cost[lv]:
					save_data.cores = int(save_data.cores) - m.cost[lv]
					save_data.up[mid] = lv + 1
					write_save()
					sfx("level")
		return
	match id:
		"spin":
			if reel == "pending":
				collect()
			elif reel == "spinning":
				quick_stop()
			else:
				spin()
		"lever":
			spin()
		"market":
			modal = "market"
			shop_seen = true
			if tut_step == 5:
				tut_step = -1
				save_data.tut_done = true
				write_save()
		"reroll":
			reroll_shop()
		"dng-":
			danger = maxi(0, danger - 1)
		"dng+":
			danger = mini(int(save_data.get("danger_max", 0)), danger + 1)
		"go":
			if sector_unlocked(sector) and sel_roster.size() == 6:
				save_data.roster = sel_roster.duplicate()
				write_save()
				new_run()
		"again":
			new_run()
		"settings":
			settings_back = "pause" if modal == "pause" else ""
			modal = "settings"
		"set_music":
			settings.music = (int(settings.music) + 1) % 3
			apply_settings()
		"set_sfx":
			settings.sfx = (int(settings.sfx) + 1) % 3
			apply_settings()
		"set_shake":
			settings.shake = not settings.shake
			apply_settings()
		"set_full":
			settings.full = not settings.full
			apply_settings()
		"tut_off":
			tut_step = -1
			save_data.tut_done = true
			write_save()
		"start":
			start_wave()
		"speed":
			speed = speed % 3 + 1
		"mute":
			muted = not muted
		"pause":
			modal = "pause"
		"resume":
			modal = ""
		"abandon":
			modal = ""
			end_run(false)
		"new":
			state = "select"
			fade = 0.6
			if not sector_unlocked(sector):
				sector = 0
		"shop":
			state = "shop"
			modal = ""
			fade = 0.6
		"menu":
			state = "menu"
			modal = ""
			fade = 0.6
		"help":
			modal = "help"
		"codex":
			state = "codex"
			fade = 0.6
		"close":
			modal = settings_back if modal == "settings" else ""
			settings_back = ""
		"quit":
			get_tree().quit()

# ================================================================ AUTOTEST
func auto_step() -> void:
	if state == "over" or state == "menu":
		get_tree().quit()
		return
	if modal == "chip":
		var pref := ["edge", "overclock", "field", "turret", "hot", "spins", "joker", "reactor", "luck"]
		var pick = modal_data[0]
		for p in pref:
			if modal_data.has(p):
				pick = p
				break
		take_chip(pick)
		return
	if modal == "branch":
		pick_branch(rng.randi_range(0, 1))
		return
	if modal == "event":
		var opts: Array = modal_data.opts
		for o in opts:
			if gold >= event_cost(o[1]):
				do_event(o[1])
				return
		modal = ""
		return
	if state == "prep":
		for i in shop_offers.size():
			var it := item_def(shop_offers[i].id)
			if (it.kind == "class" or it.kind == "perm") and gold >= item_cost(it) + 40:
				buy_item(i)
		var guard := 0
		while guard < 30:
			guard += 1
			if modal != "":
				return
			if reel == "pending":
				if lines.is_empty() and kicks_left > 0:
					kick(rng.randi_range(0, 2))
					continue
				auto_manage()
				collect()
				continue
			if spin_block() == "" and gold >= spin_cost():
				spin()
				reel_t = [0.0, 0.0, 0.0]
				reel = "pending"
				eval_lines()
				continue
			break
		auto_manage()
		start_wave()
		return
	if state == "battle":
		if wave_time > 400.0:
			var tl: Array = []
			for e in enemies:
				tl.append("%s@%d,%d tgt=%s" % [e.type, e.pos.x, e.pos.y, e.tgt != null])
			print("TAKILDI W%d: %s | robotlar: %s" % [wave, str(tl), str(robots.filter(func(r): return r.loc == "field" and r.alive).map(func(r): return CLS[r.cls].name))])
			get_tree().quit()
			return
		for i in 900:
			sim(1.0 / 30.0)
			upd_fx(1.0 / 30.0)
			if state != "battle":
				return


func auto_manage() -> void:
	var bench: Array = robots.filter(func(r): return r.loc == "bench")
	bench.sort_custom(func(a, b): return a.rar > b.rar)
	for r in bench:
		if field_count() < field_limit:
			var c := free_cell_for(r)
			if c.x >= 0:
				deploy(r, c)
	bench = robots.filter(func(r): return r.loc == "bench")
	for r in bench:
		if modal != "":
			return
		var best = null
		for f in robots:
			if f.loc == "field" and (best == null or f.rar > best.rar or (f.rar == best.rar and f.xp > best.xp)):
				best = f
		if best != null:
			melt(r, best)

# ================================================================ GLOW (additive ışık katmanı)
func _draw_glow() -> void:
	if modal != "" or not (state == "prep" or state == "battle"):
		return
	var o := shake_off
	var pulse := 0.5 + 0.5 * sin(t * 3.0)
	var low := reactor_hp / reactor_max < 0.35
	if low:
		gl(REACTOR + o, 150.0, Color(1.0, 0.15, 0.1, 0.25 + 0.2 * sin(t * 8.0)))
	else:
		gl(REACTOR + o, 130.0 + pulse * 14.0, Color(0.2, 0.6, 1.0, 0.32))
	gl(REACTOR + o, 40.0, Color(0.6, 0.95, 1.0, 0.5))
	if reactor_flash > 0.0:
		gl(REACTOR + o, 100.0, Color(1.0, 0.3, 0.2, 0.7))
	for i in 4:
		gl(Vector2(FIELD.end.x - 4, FIELD.position.y + 70 + i * 140) + o, 80.0, Color(1.0, 0.35, 0.1, 0.13 + 0.06 * sin(t * 2.0 + i)))
	for s_ in shots:
		gl(s_.pos + o, 18.0, Color(s_.col, 0.6))
	for f in fx:
		var a: float = f.t / f.t0
		match f.k:
			"ring":
				gl(f.p + o, f.r * 1.7, Color(f.col, 0.55 * a))
			"bolt":
				for pt in f.pts:
					gl(pt + o, 40.0, Color(0.7, 0.5, 1.0, 0.7 * a))
			"beam":
				gl((f.a + f.b) * 0.5 + o, 44.0, Color(f.col, 0.35 * a))
			"laser":
				for k in 6:
					gl(f.a.lerp(f.b, k / 5.0) + o, 30.0, Color(f.col, 0.4 * a))
			"pillar":
				glow_node.draw_rect(Rect2(f.p.x - 18 * a, f.p.y - 260, 36 * a, 260), Color(f.col, 0.3 * a))
				gl(f.p, 70.0, Color(f.col, 0.7 * a))
	for r in robots:
		if r.loc != "field" or t < r.born or (state == "battle" and not r.alive):
			continue
		var rp := robot_screen_pos(r) + o
		if r.rar >= 3:
			gl(rp + Vector2(0, 18), 38.0, Color(rar_color(r.rar), 0.3 + 0.1 * pulse))
		if r.cls == 3:
			gl(rp + Vector2(15, -18), 16.0 + (10.0 if r.lunge > 0.0 and state == "battle" else 0.0), Color(0.5, 0.9, 1.0, 0.55))
		if state == "battle" and (r.cast_t > 0.0 or r.skill_t > 0.0):
			gl(rp, 50.0, Color(CLS[r.cls].color.lightened(0.3), 0.45))
		if r.evo_t > 0.0:
			gl(rp, 80.0 * r.evo_t, Color(1.0, 0.85, 0.4, 0.8 * r.evo_t))
		if state == "battle" and r.lunge > 0.0 and r.cls == 1:
			gl(rp + Vector2(26, -2), 26.0, Color(1.0, 0.8, 0.3, 0.9))
	for e in enemies:
		if e.elite:
			gl(e.pos + o, 44.0, Color(1.0, 0.75, 0.2, 0.25))
		if e.boss:
			gl(e.pos + o + Vector2(-10, -30), 70.0, Color(1.0, 0.2, 0.1, 0.3))
	for z in zones:
		gl(z.p + o, z.r * 1.3, Color(z.col, 0.3 * clampf(z.t / z.t0, 0.0, 1.0)))
	for m in minions:
		if m.kind == "drone":
			gl(m.p + o, 16.0, Color(1.0, 0.4, 0.7, 0.45))
		elif m.boost_t > 0.0:
			gl(m.p + o, 26.0, Color(1.0, 0.85, 0.3, 0.5))
	for m in mines:
		if not m.used and fmod(t * 3.0 + m.p.x, 1.0) < 0.5:
			gl(m.p + o, 14.0, Color(1.0, 0.1, 0.1, 0.7))
	if sector == 1:
		for v in vents:
			var w := 0.35 + 0.15 * sin(t * 2.0 + v.p.x)
			if state == "battle" and v.t < 1.4:
				w = 0.6 + 0.4 * sin(t * 22.0)
			gl(v.p + o, 60.0, Color(1.0, 0.4, 0.1, w))
	if reel == "pending":
		for L in lines:
			for p in LINES[L.i]:
				gl(REEL_O + Vector2(p.x * RCELL + RCELL * 0.5, p.y * RCELL + RCELL * 0.5), 64.0, Color(CLS[L.cls].color, 0.25))
	gl(Vector2(392, 152 + 128 * lever), 22.0, Color(1.0, 0.3, 0.3, 0.45))

# ================================================================ DRAW HELPERS
func txt(p: Vector2, s: String, fs := 14, col := C_TEXT, align := 0, w := -1.0, outline := 0) -> void:
	var ha := HORIZONTAL_ALIGNMENT_LEFT
	if align == 1:
		ha = HORIZONTAL_ALIGNMENT_CENTER
	elif align == 2:
		ha = HORIZONTAL_ALIGNMENT_RIGHT
	var f: Font = font if fs >= 24 else font_body
	if outline > 0:
		draw_string_outline(f, p, s, ha, w, fs, outline, Color(0, 0, 0, 0.9 * col.a))
	draw_string(f, p, s, ha, w, fs, col)


func wraptext(p: Vector2, s: String, w: float, fs := 13, col := C_TEXT, max_lines := -1) -> float:
	draw_multiline_string(font_body, p, s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, max_lines, col)
	return font_body.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, max_lines).y


func panel(r: Rect2, bg := C_PANEL, edge := C_EDGE) -> void:
	draw_rect(Rect2(r.position + Vector2(0, 5), r.size), Color(0, 0, 0, 0.4))
	draw_rect(r, bg)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), bg.lightened(0.14))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3), Vector2(r.size.x, 3)), bg.darkened(0.25))
	draw_rect(r, edge, false, 2.0)
	draw_rect(r.grow(-3), Color(0, 0, 0, 0.25), false, 1.0)
	if r.size.x > 70 and r.size.y > 50:
		for cp in [r.position + Vector2(5, 5), Vector2(r.end.x - 8, r.position.y + 5), Vector2(r.position.x + 5, r.end.y - 8), r.end - Vector2(8, 8)]:
			draw_rect(Rect2(cp, Vector2(3, 3)), edge.lightened(0.3))
			draw_rect(Rect2(cp + Vector2(1, 1), Vector2(1, 1)), edge.darkened(0.3))


func button(id: String, r: Rect2, label: String, enabled := true, col := Color("#3a6fd8"), fs := 16, tip_s := "") -> void:
	var hover := r.has_point(mouse)
	var h: float = hover_anim.get(id, 0.0)
	h = move_toward(h, 1.0 if hover and enabled else 0.0, 0.18)
	hover_anim[id] = h
	var base: Color = col if enabled else Color("#33384a")
	base = base.lightened(0.15 * h)
	var down := hover and enabled and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var rr := r.grow(h * 2.0)
	var off := Vector2(0, 3) if down else Vector2.ZERO
	draw_rect(Rect2(rr.position + Vector2(0, 5), rr.size), base.darkened(0.6))
	draw_rect(Rect2(rr.position + off, rr.size), base)
	draw_rect(Rect2(rr.position + off, Vector2(rr.size.x, 4)), base.lightened(0.28))
	draw_rect(Rect2(rr.position + off + Vector2(0, rr.size.y - 4), Vector2(rr.size.x, 4)), base.darkened(0.22))
	draw_rect(Rect2(rr.position + off, rr.size), base.darkened(0.5), false, 2.0)
	txt(Vector2(rr.position.x, rr.position.y + rr.size.y * 0.5 + fs * 0.36) + off, label, fs, C_TEXT if enabled else C_DIM, 1, rr.size.x, 3 if enabled else 0)
	hits.append({"r": r, "id": id, "en": enabled})
	if hover and tip_s != "":
		tip = tip_s


func spr_feet(tex: Texture2D, feet: Vector2, sc: Vector2, rot := 0.0, mod := Color.WHITE) -> void:
	draw_set_transform(feet + cur_off, rot, sc)
	var sz := tex.get_size()
	draw_texture_rect(tex, Rect2(Vector2(-sz.x * 0.5, -sz.y), sz), false, mod)
	draw_set_transform(cur_off)


func gl(p: Vector2, radius: float, col: Color) -> void:
	glow_node.draw_texture_rect(glow_tex, Rect2(p - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, col)


func add_tip(r: Rect2, s: String) -> void:
	if r.has_point(mouse):
		tip = s


func ellipse(c: Vector2, rx: float, ry: float, col: Color, filled := true, width := 2.0) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	if filled:
		draw_colored_polygon(pts, col)
	else:
		pts.append(pts[0])
		draw_polyline(pts, col, width)


func spr(tex: Texture2D, center: Vector2, sc: float, mod := Color.WHITE) -> void:
	var sz := tex.get_size() * sc
	draw_texture_rect(tex, Rect2(center - sz * 0.5, sz), false, mod)


func coin(p: Vector2, r := 7.0) -> void:
	draw_circle(p, r + 1.5, Color("#2a1f0a"))
	draw_circle(p, r, C_GOLD)
	draw_circle(p + Vector2(-1, -1), r * 0.55, Color("#fff0a8"))
	draw_rect(Rect2(p - Vector2(1.5, r * 0.6), Vector2(3, r * 1.2)), Color("#b8860b"))


func stars(p: Vector2, n: int, sc := 2.0) -> void:
	var w := 7.0 * sc
	var x0 := p.x - w * n * 0.5 + w * 0.5
	for i in n:
		spr(tex_star, Vector2(x0 + i * w, p.y), sc)


func roman(n: int) -> String:
	return ["", "I", "II", "III", "IV", "V"][clampi(n, 0, 5)]


func rar_color(rar: int) -> Color:
	if rar == 4:
		return Color.from_hsv(fmod(t * 0.4, 1.0), 0.55, 1.0)
	return RAR[rar][1]

# ================================================================ DRAW
func _draw() -> void:
	hits.clear()
	tip = ""
	cur_off = Vector2.ZERO
	draw_rect(Rect2(0, 0, 1280, 720), C_BG)
	match state:
		"menu":
			draw_menu()
		"shop":
			draw_shop()
		"select":
			draw_select()
		"codex":
			draw_codex()
		"prep", "battle":
			draw_game()
		"over":
			draw_game()
			draw_over()
	draw_ui_fx()
	if (state == "prep" or state == "battle") and modal == "":
		draw_wave_intro()
		draw_tutorial()
		if applying != null:
			var ap := Rect2(mouse + Vector2(14, 10), Vector2(150, 24))
			draw_rect(ap, Color(0.1, 0.2, 0.4, 0.9))
			draw_rect(ap, C_BLUE, false, 2.0)
			txt(ap.position + Vector2(0, 17), applying.name, 13, C_TEXT, 1, ap.size.x)
	if modal != "":
		hits.clear()
		tip = ""
		draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.66))
		match modal:
			"chip":
				draw_chip_modal()
			"branch":
				draw_branch_modal()
			"pause":
				draw_pause()
			"help":
				draw_help()
			"market":
				draw_market()
			"event":
				draw_event()
			"settings":
				draw_settings()
	if tip != "":
		draw_tip(tip)
	if fade > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, clampf(fade, 0.0, 1.0)))


func draw_ui_fx() -> void:
	for f in ui_fx:
		if f.t < 0.0:
			continue
		var k := clampf(f.t / f.dur, 0.0, 1.0)
		if f.k == "fly":
			var e := k * k * (3.0 - 2.0 * k)
			var a: Vector2 = f.a
			var b: Vector2 = f.b
			var mid := (a + b) * 0.5 + Vector2(0, -150)
			var pos := a.lerp(mid, e).lerp(mid.lerp(b, e), e)
			var col: Color = RAR[f.rar][1]
			for i in 4:
				var e2 := maxf(0.0, e - i * 0.05)
				var p2 := a.lerp(mid, e2).lerp(mid.lerp(b, e2), e2)
				draw_circle(p2, 6.0 - i, Color(col, 0.5 - i * 0.1))
			ellipse(pos + Vector2(0, 2), 24, 24, Color(col, 0.25))
			spr_feet(tex_robot[f.cls], pos + Vector2(0, 24 * lerpf(1.5, 1.0, e)), Vector2.ONE * lerpf(3.0, 2.0, e), (1.0 - e) * 0.6)
		elif f.k == "coin":
			var e3 := k * k
			var a3: Vector2 = f.a
			var b3: Vector2 = f.b
			var mid3 := a3.lerp(b3, 0.3) + Vector2(0, -110)
			var pos3 := a3.lerp(mid3, e3).lerp(mid3.lerp(b3, e3), e3)
			coin(pos3, 5.0)


func draw_wave_intro() -> void:
	if wave_intro <= 0.0 or state != "battle":
		return
	var k := 1.8 - wave_intro
	var x := 0.0
	var a := 1.0
	if k < 0.3:
		var e := 1.0 - pow(1.0 - k / 0.3, 3.0)
		x = lerpf(-700.0, 0.0, e)
		a = e
	elif k > 1.4:
		var e2 := (k - 1.4) / 0.4
		x = lerpf(0.0, 700.0, e2 * e2)
		a = 1.0 - e2
	var band := Rect2(FIELD.position.x, 270, FIELD.size.x, 96)
	draw_rect(band, Color(0, 0, 0, 0.55 * a))
	draw_rect(Rect2(band.position.x, band.position.y, band.size.x, 3), Color(C_GOLD, 0.8 * a))
	draw_rect(Rect2(band.position.x, band.end.y - 3, band.size.x, 3), Color(C_GOLD, 0.8 * a))
	var title := "DALGA %d" % wave
	var col := C_GOLD
	var sub := "%d düşman geliyor" % preview.list.size()
	if preview.boss:
		col = C_RED
		sub = "BOSS: " + EN["dev" if wave == 10 else "queen"].name
	elif preview.elite:
		col = Color("#ff9a3c")
		sub = "BASKIN! Elit düşmanlar"
	if next_wave_mod.has("gold"):
		sub += "  ·  PAS FIRTINASI"
	txt(Vector2(band.position.x + x, band.position.y + 58), title, 52, Color(col, a), 1, band.size.x, 6)
	txt(Vector2(band.position.x - x * 0.6, band.position.y + 84), sub, 18, Color(C_TEXT, a), 1, band.size.x, 3)


func draw_tutorial() -> void:
	if tut_step < 0 or state != "prep" or applying != null:
		return
	var target := Rect2()
	var msg := ""
	match tut_step:
		0:
			target = Rect2(REEL_O.x - 4, 446, RCELL * 3 + 8, 34)
			msg = "Kolu çevir! Bir hatta (yatay, dikey ya da çapraz) aynı 3 sembol gelirse o sınıftan robot çıkar."
		1:
			if reel == "spinning":
				return
			if reel == "pending" and lines.size() > 0:
				target = Rect2(REEL_O.x - 4, 446, RCELL * 3 + 8, 34)
				msg = "Hat tuttu! TOPLA'ya bas, robot rafa gelsin."
			elif reel == "pending":
				target = Rect2(REEL_O.x, 410, RCELL * 3, 28)
				msg = "Hat yok. TEKME ile bir sütunu aşağı kaydırıp hattı tamamlamayı dene. Olmazsa TOPLA."
			else:
				tut_step = 2
				return
		2:
			if field_count() >= 2:
				tut_step = 3
				return
			if bench_count() == 0:
				target = Rect2(REEL_O.x - 4, 446, RCELL * 3 + 8, 34)
				msg = "Bir daha çevir ve bir robot daha kazan."
			else:
				target = Rect2(424, BENCH_Y, 84 * bench_cap - 8, 86)
				msg = "Robotu raftan sahadaki YERLEŞİM ALANI'na sürükle. (Sağ tık da olur.)"
		3:
			target = Rect2(1180, 8, 92, 30)
			msg = "Hazırsın! SAVAŞ'a bas. Robotlar kendi kendine savaşır."
		4:
			if wave < 2:
				return
			target = Rect2(GRID_O, Vector2(GCOLS * CELL, GROWS * CELL))
			msg = "ERİTME: Bir robotu sürükleyip başka bir robotun üstüne bırak. Alttaki güçlenir, modül kazanır, yıldız atlar."
		5:
			target = Rect2(1076, 622, 90, 78)
			msg = "PAZAR her dalga yenilenir. Fazla hurdanı eşyalara harca!"
	if msg == "":
		return
	var pulse := 0.5 + 0.5 * sin(t * 6.0)
	draw_rect(target.grow(4 + pulse * 3), Color(C_GOLD, 0.5 + 0.4 * pulse), false, 3.0)
	var w := 330.0
	var hgt := font_body.get_multiline_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, w - 24, 14).y + 52
	var bx := clampf(target.get_center().x - w * 0.5, 10.0, 1270.0 - w)
	var by := target.position.y - hgt - 26
	var above := true
	if by < 50:
		by = target.end.y + 26
		above = false
	var box := Rect2(bx, by, w, hgt)
	panel(box, Color("#202a44"), C_GOLD)
	var ay := box.end.y + 4 + pulse * 6 if above else box.position.y - 4 - pulse * 6
	var ax := clampf(target.get_center().x, box.position.x + 20, box.end.x - 20)
	if above:
		draw_colored_polygon(PackedVector2Array([Vector2(ax - 10, ay - 6), Vector2(ax + 10, ay - 6), Vector2(ax, ay + 8)]), C_GOLD)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(ax - 10, ay + 6), Vector2(ax + 10, ay + 6), Vector2(ax, ay - 8)]), C_GOLD)
	txt(box.position + Vector2(12, 20), "İPUCU %d/6" % (tut_step + 1), 12, C_GOLD)
	wraptext(box.position + Vector2(12, 38), msg, w - 24, 14, C_TEXT)
	button("tut_off", Rect2(box.end.x - 88, box.position.y + 6, 80, 20), "Kapat", true, Color("#3a4360"), 11, "Rehberi tamamen kapat")


func draw_tip(s: String) -> void:
	var w := 300.0
	var sz := font_body.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, 13)
	var real_w := minf(w, sz.x) + 20.0
	var box := Rect2(mouse + Vector2(18, 14), Vector2(real_w, sz.y + 16))
	if box.end.x > 1272:
		box.position.x = mouse.x - box.size.x - 12
	if box.end.y > 712:
		box.position.y = mouse.y - box.size.y - 10
	panel(box, Color("#10131e"), C_GOLD.darkened(0.3))
	draw_multiline_string(font_body, box.position + Vector2(10, 22), s, HORIZONTAL_ALIGNMENT_LEFT, w, 13, -1, C_TEXT)


func draw_game() -> void:
	draw_field()
	draw_bench()
	draw_slot()
	draw_info()
	draw_top()
	if dragging and drag != null:
		var p := mouse
		var c := cell_at(p)
		var si := slot_at(p)
		var other = null
		if c.x >= 0:
			other = robot_at_cell(c)
		elif si >= 0:
			other = robot_at_slot(si)
		if other != null and other != drag:
			tip = melt_preview(drag, other)
		elif BIN.has_point(p):
			tip = "SAT: +%d hurda" % sell_value(drag)
		draw_robot(drag, p + Vector2(0, -4), 2.0, 0.85, false)
	if banner_t > 0.0:
		var a := clampf(banner_t / 0.5, 0.0, 1.0)
		var w := font_body.get_string_size(banner, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 40
		var r := Rect2(FIELD.get_center().x - w * 0.5, FIELD.end.y - 52, w, 38)
		draw_rect(r, Color(0.05, 0.06, 0.1, 0.85 * a))
		draw_rect(r, Color(banner_col, a), false, 2.0)
		txt(Vector2(r.position.x, r.position.y + 26), banner, 20, Color(banner_col, a), 1, r.size.x, 3)


func draw_top() -> void:
	draw_rect(Rect2(0, 0, 1280, 46), Color("#141827"))
	draw_rect(Rect2(0, 46, 1280, 2), C_EDGE)
	var wt := "DALGA %d / %d" % [wave, MAX_WAVE]
	txt(Vector2(16, 30), wt, 20, C_TEXT, 0, -1, 3)
	var tag := ""
	var tagc := C_TEXT
	if preview.get("boss", false):
		tag = "BOSS"
		tagc = C_RED
	elif preview.get("elite", false):
		tag = "BASKIN"
		tagc = Color("#ff9a3c")
	if tag != "":
		var tx := 16 + font_body.get_string_size(wt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 10
		draw_rect(Rect2(tx, 12, 62, 22), tagc.darkened(0.5))
		txt(Vector2(tx, 29), tag, 14, tagc, 1, 62)
	# hurda
	var gp := gold_pulse / 0.2
	coin(Vector2(232, 23), 9 + gp * 2)
	txt(Vector2(248, 31 + gp * 2), str(int(shown_gold)), int(22 + gp * 5), C_GOLD.lightened(gp * 0.4), 0, -1, 3)
	add_tip(Rect2(220, 6, 110, 34), "Hurda: makineyi çevirmek ve tekme atmak için harcanır. Düşman öldürünce ve dalga bitince kazanılır.")
	# reactor
	var rb := Rect2(340, 14, 230, 18)
	draw_rect(rb, Color("#2a1016"))
	var hpw := rb.size.x * clampf(reactor_hp / reactor_max, 0.0, 1.0)
	draw_rect(Rect2(rb.position, Vector2(hpw, rb.size.y)), C_RED if reactor_flash <= 0.0 else C_TEXT)
	draw_rect(Rect2(rb.position, Vector2(hpw, 4)), Color("#ff9da0"))
	draw_rect(rb, Color("#000000"), false, 2.0)
	txt(Vector2(rb.position.x, rb.position.y + 14), "REAKTÖR %d / %d" % [ceili(reactor_hp), reactor_max], 13, C_TEXT, 1, rb.size.x, 3)
	add_tip(rb, "Reaktörün canı. Sıfırlanırsa koşu biter. Her dalga sonunda %15 onarılır.")
	# saha / raf
	txt(Vector2(588, 30), "Saha %d/%d" % [field_count(), field_limit], 15, C_TEXT if field_count() < field_limit else C_GOLD, 0, -1, 2)
	add_tip(Rect2(584, 8, 90, 30), "Sahaya koyabileceğin en fazla robot sayısı. 7. ve 14. dalgada +1 artar.")
	txt(Vector2(684, 30), "Raf %d/%d" % [bench_count(), bench_cap], 15, C_TEXT if bench_free() > 0 else C_RED, 0, -1, 2)
	add_tip(Rect2(680, 8, 84, 30), "Yeni robotlar rafa gelir. Raf doluyken makine çevrilemez.")
	# çip ilerlemesi
	var cb := Rect2(778, 16, 120, 14)
	var prev_at := next_chip_at - chip_gap + 1
	var prog := clampf(float(total_spins - prev_at) / float(next_chip_at - prev_at), 0.0, 1.0)
	draw_rect(cb, Color("#16233a"))
	draw_rect(Rect2(cb.position, Vector2(cb.size.x * prog, cb.size.y)), C_BLUE)
	draw_rect(cb, Color.BLACK, false, 2.0)
	txt(Vector2(cb.position.x, 13), "SONRAKİ ÇİP: %d çevirme" % maxi(0, next_chip_at - total_spins), 10, C_DIM, 1, cb.size.x)
	add_tip(cb.grow(6), "Belirli sayıda çevirmeden sonra 3 çipten birini seçersin. Çipler makinenin ve ordunun kurallarını değiştirir.")
	var cx := 908.0
	for id in chips:
		var cr := Rect2(cx, 12, 22, 22)
		draw_rect(cr, Color("#1d3354"))
		draw_rect(cr, C_BLUE, false, 2.0)
		txt(Vector2(cx, 29), chip_def(id).name.substr(0, 1), 13, C_TEXT, 1, 22)
		if chips[id] > 1:
			txt(Vector2(cx + 14, 40), str(chips[id]), 10, C_GOLD)
		add_tip(cr, "%s (%d)\n%s" % [chip_def(id).name, chips[id], chip_def(id).desc])
		cx += 25
		if cx > 1060:
			break
	button("speed", Rect2(1078, 8, 52, 30), "%dx" % speed, true, Color("#3a4360"), 15, "Savaş hızı (F)")
	button("pause", Rect2(1136, 8, 36, 30), "II", true, Color("#3a4360"), 15, "Duraklat (Esc)")
	if state == "prep":
		button("start", Rect2(1180, 8, 92, 30), "SAVAŞ!", field_count() > 0 and modal == "", Color("#d0482f"), 16, "Dalgayı başlat (Enter)")
	else:
		var left := queue.size() + enemies.size()
		txt(Vector2(1180, 30), "Kalan %d" % left, 15, C_RED, 0, -1, 2)

# ---------------------------------------------------------------- SLOT PANEL
func draw_slot() -> void:
	var bodyc := Color("#2a2034")
	var body := Rect2(10, 56, 400, 432)
	panel(body, bodyc, Color("#6b4a3a"))
	var win := Rect2(REEL_O - Vector2(10, 10), Vector2(RCELL * 3 + 20, RCELL * 3 + 20))
	draw_rect(win, Color("#08070c"))
	for c in 3:
		draw_rect(Rect2(REEL_O.x + c * RCELL + 1, win.position.y, RCELL - 2, win.size.y), Color("#15131d"))
		var spinning: bool = reel == "spinning" and reel_t[c] > 0.0
		if spinning:
			var pos: float = reel_pos[c]
			var base := int(floor(pos))
			for i in range(base - 3, base + 2):
				var y := pos - i
				if y < -1.0 or y > 3.0:
					continue
				var cell := Rect2(REEL_O + Vector2(c * RCELL + 4, y * RCELL + 4), Vector2(RCELL - 8, RCELL - 8))
				draw_symbol(strip_sym(c, i), cell, true, 1.0)
		else:
			var off := 0.0
			var st: float = reel_stop[c]
			if st < 0.7:
				off = RCELL * 0.17 * sin(st * 22.0) * exp(-st * 8.0)
			if reel_kick[c] > 0.0:
				off = -RCELL * (reel_kick[c] / 0.16)
			for r in range(-1 if reel_kick[c] > 0.0 else 0, 3):
				var sym: int = grid[c][r] if r >= 0 else strip_sym(c, 77)
				var cell2 := Rect2(REEL_O + Vector2(c * RCELL + 4, r * RCELL + 4 + off), Vector2(RCELL - 8, RCELL - 8))
				var won_cell := r >= 0 and reel == "pending" and cell_in_lines(c, r)
				var k := 1.0 + ((0.05 + 0.04 * sin(t * 10.0)) if won_cell else 0.0)
				draw_symbol(sym, cell2, false, k)
				if reel == "pending" and lines.size() > 0 and not won_cell and r >= 0:
					draw_rect(cell2, Color(0, 0, 0, 0.35))
	# taşan sembolleri gizleyen kapaklar
	draw_rect(Rect2(win.position.x - 2, win.position.y - RCELL - 6, win.size.x + 4, RCELL + 6), bodyc)
	draw_rect(Rect2(win.position.x - 2, win.end.y, win.size.x + 4, RCELL), bodyc)
	for i in 6:
		var al := 0.4 - i * 0.065
		draw_rect(Rect2(win.position.x, win.position.y + i * 4, win.size.x, 4), Color(0, 0, 0, al))
		draw_rect(Rect2(win.position.x, win.end.y - (i + 1) * 4, win.size.x, 4), Color(0, 0, 0, al))
	draw_colored_polygon(PackedVector2Array([win.position + Vector2(70, 0), win.position + Vector2(110, 0), win.position + Vector2(50, win.size.y), win.position + Vector2(10, win.size.y)]), Color(1, 1, 1, 0.035))
	draw_rect(win, Color("#c09030"), false, 3.0)
	draw_rect(win.grow(3), Color("#3a2a1a"), false, 2.0)
	for c in range(1, 3):
		draw_rect(Rect2(REEL_O.x + c * RCELL - 1, win.position.y, 2, win.size.y), Color("#3a2a1a"))
	# kazanan hatlar sırayla açılır
	var show_lines: Array = lines if reel == "pending" else (flash_lines if line_flash > 0.0 else [])
	for li in show_lines.size():
		if reel == "pending" and line_reveal < li * 0.14:
			continue
		var L: Dictionary = show_lines[li]
		var pts := PackedVector2Array()
		for p in LINES[L.i]:
			pts.append(REEL_O + Vector2(p.x * RCELL + RCELL * 0.5, p.y * RCELL + RCELL * 0.5))
		var dir := (pts[2] - pts[0]).normalized()
		var grow := clampf((line_reveal - li * 0.14) / 0.14, 0.0, 1.0) if reel == "pending" else 1.0
		var a := pts[0] - dir * 30.0
		var b := a.lerp(pts[2] + dir * 30.0, grow)
		var col: Color = CLS[L.cls].color.lightened(0.35)
		col.a = 0.7 + 0.3 * sin(t * 10.0)
		draw_line(a, b, Color(0, 0, 0, 0.6), 11.0)
		draw_line(a, b, col, 6.0)
		draw_line(a, b, Color(1, 1, 1, 0.7), 2.0)
	# başlık ve ışıklar
	draw_rect(Rect2(30, 64, 330, 30), Color("#1a1320"))
	draw_rect(Rect2(30, 64, 330, 30), Color("#6b4a3a"), false, 2.0)
	for i in 8:
		var on := false
		if reel == "spinning":
			on = int(t * 14.0) % 8 == i or int(t * 14.0 + 4) % 8 == i
		elif reel == "pending" and lines.size() > 0:
			on = int(t * 6.0) % 2 == i % 2
		else:
			on = int(t * 1.5) % 8 == i
		var bp := Vector2(42 + i * 44, 79)
		if i == 0 or i == 7:
			draw_circle(bp, 5, C_GOLD if on else Color("#5a4418"))
	txt(Vector2(30, 86), "HURDA MAKİNESİ", 18, C_GOLD, 1, 330, 3)
	if press_left > 0:
		txt(Vector2(300, 108), "PRES %d" % press_left, 11, C_RED, 0, -1, 2)
		add_tip(Rect2(296, 96, 60, 16), "Hidrolik Pres: sonuç gelince tabloda en az 2 kez görünen bir sembole tıkla, hepsi ezilip yenilenir.")
	if reel == "pending" and press_left > 0:
		var rc := reel_cell_at(mouse)
		if rc.x >= 0 and sym_count(grid[rc.x][rc.y]) >= 2:
			for c2 in 3:
				for r2 in 3:
					if grid[c2][r2] == grid[rc.x][rc.y]:
						draw_rect(Rect2(REEL_O + Vector2(c2 * RCELL + 4, r2 * RCELL + 4), Vector2(RCELL - 8, RCELL - 8)), Color(1, 0.3, 0.2, 0.35))
			tip = "PRES: bu sembolün %d kopyası ezilip yenilenir." % sym_count(grid[rc.x][rc.y])
	# tekme
	for c in 3:
		var kr := Rect2(REEL_O.x + c * RCELL + 6, 410, RCELL - 12, 28)
		var can := reel == "pending" and (kicks_left > 0 or gold >= KICK_COST)
		var lab := "TEKME ×%d" % kicks_left if kicks_left > 0 else "TEKME %dh" % KICK_COST
		button("kick:%d" % c, kr, lab, can and modal == "", Color("#8a5a2a"), 13,
			"Bu sütunu bir aşağı kaydır: alttaki sembol düşer, tepeye yenisi gelir. (Kısayol: %d)\nBedava tekme: %d. Sonrası %d hurda." % [c + 1, kicks_left, KICK_COST])
	# ana düğme
	var sb := Rect2(REEL_O.x - 4, 446, RCELL * 3 + 8, 34)
	if reel == "pending":
		var n := lines.size()
		var lab2 := "TOPLA: %d robot" % n if n > 0 else "TOPLA (hat yok, %%30 iade)"
		if n > bench_free():
			lab2 = "TOPLA (%d sığar, raf dolu!)" % bench_free()
		button("spin", sb, lab2, modal == "", Color("#2f9e5a") if n > 0 else Color("#5a6078"), 17, "Çıkan robotları rafa al. (Boşluk)")
	elif reel == "spinning":
		button("spin", sb, "DURDUR", modal == "", Color("#8a4a2a"), 17, "Makaraları hemen durdur. (Boşluk)")
	else:
		var blk := spin_block()
		var lab3 := "ÇEVİR  ·  %d hurda  ·  %d/%d" % [spin_cost(), spins_total() - spins_used, spins_total()]
		if spins_used >= spins_total():
			lab3 = "HAK BİTTİ"
		button("spin", sb, lab3, blk == "" and modal == "", Color("#d0482f"), 18,
			(blk if blk != "" else "Makineyi çevir. (Boşluk)\nBir hatta aynı 3 sembol gelirse o sınıftan robot çıkar. 8 hat var: 3 yatay, 3 dikey, 2 çapraz."))
	draw_lever()


func draw_lever() -> void:
	var base := Vector2(392, 300)
	var top := Vector2(392, 152 + 128 * lever)
	draw_rect(Rect2(378, 284, 28, 44), Color("#1a1320"))
	draw_rect(Rect2(380, 286, 24, 40), Color("#6b4a3a"))
	draw_rect(Rect2(380, 286, 24, 3), Color("#8a6a4a"))
	draw_line(base, top, Color("#16121f"), 8.0)
	draw_line(base, top, Color("#a9b3cc"), 4.0)
	draw_line(base + Vector2(-1, 0), top + Vector2(-1, 0), Color("#e4e9f2"), 1.0)
	draw_circle(top, 12, Color("#16121f"))
	draw_circle(top, 10, C_RED)
	draw_circle(top + Vector2(-3, -3), 3.5, Color(1, 0.75, 0.75))
	var can := reel == "idle" and spin_block() == "" and modal == "" and state == "prep"
	var lr := Rect2(370, 136, 40, 196)
	hits.append({"r": lr, "id": "lever", "en": can})
	if lr.has_point(mouse) and can:
		tip = "Kolu çek! (%d hurda)" % spin_cost()


func draw_symbol(sym: int, r: Rect2, blur: bool, k := 1.0) -> void:
	if k != 1.0:
		var c := r.get_center()
		r = Rect2(c - r.size * k * 0.5, r.size * k)
	var bg: Color = Color("#3a2a5a") if sym == JOKER else CLS[sym].color.darkened(0.6)
	draw_rect(r, bg.darkened(0.2))
	draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.5)), bg)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), bg.lightened(0.25))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3), Vector2(r.size.x, 3)), bg.darkened(0.45))
	draw_rect(r, bg.darkened(0.55), false, 2.0)
	var center := r.get_center()
	ellipse(center + Vector2(0, 30 * k), 22 * k, 5 * k, Color(0, 0, 0, 0.35))
	if blur:
		var tex: Texture2D = tex_joker if sym == JOKER else tex_robot[sym]
		var sz := tex.get_size() * 3.0
		draw_texture_rect(tex, Rect2(center - Vector2(sz.x * 0.5, sz.y * 0.85), Vector2(sz.x, sz.y * 1.5)), false, Color(1, 1, 1, 0.55))
		for i in 3:
			draw_rect(Rect2(r.position.x + 10 + i * 30, r.position.y, 2, r.size.y), Color(1, 1, 1, 0.05))
	elif sym == JOKER:
		spr(tex_joker, center, 5.0 * k)
	else:
		spr(tex_robot[sym], center + Vector2(0, -12), 3.0 * k)


# ---------------------------------------------------------------- INFO PANEL
func draw_info() -> void:
	var box := Rect2(10, 496, 400, 216)
	panel(box, C_PANEL, C_EDGE)
	var r = null
	if dragging and drag != null:
		r = drag
	else:
		r = robot_under(mouse)
		if r == null:
			r = selected
	if r != null and not robots.has(r):
		r = null
		selected = null
	if r == null:
		txt(Vector2(24, 520), "NASIL OYNANIR", 15, C_GOLD, 0, -1, 2)
		var help := "• Kolu çevir. Aynı sembolden 3'ü yan yana, alt alta ya da çapraz gelirse o sınıftan robot çıkar.\n• TEKME ile bir sütunu kaydırıp hattı tamamla.\n• Robotu rafından sahaya sürükle. Sağ tık = hızlı yerleştir.\n• Bir robotu diğerinin üstüne bırak = ERİT: güçlenir, evrimleşir.\n• Robotlar savaşta enerji toplar ve YETENEK kullanır."
		wraptext(Vector2(24, 542), help, 372, 13, C_TEXT)
		return
	var s: Dictionary = calc(r) if state != "battle" or r.loc != "field" else r.s
	var c: Dictionary = CLS[r.cls]
	var pbox := Rect2(20, 506, 80, 80)
	draw_rect(pbox, c.color.darkened(0.65))
	draw_rect(Rect2(pbox.position, Vector2(80, 40)), c.color.darkened(0.55))
	draw_rect(pbox, rar_color(r.rar), false, 2.0)
	spr_feet(rtex(r, int(t * 5.0) % 4), Vector2(60, 584), Vector2(2, 2))
	if r.star > 1:
		stars(Vector2(60, 512), r.star, 1.3)
	txt(Vector2(110, 524), rname(r), 18, C_TEXT, 0, -1, 2)
	var nm_w := font_body.get_string_size(rname(r), HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	txt(Vector2(118 + nm_w, 524), "(%s)" % c.name if r.branch >= 0 else "", 12, C_DIM)
	txt(Vector2(110, 542), RAR[r.rar][0], 13, rar_color(r.rar), 0, -1, 2)
	txt(Vector2(170, 542), BRANDS[r.brand][0], 13, BRANDS[r.brand][1], 0, -1, 2)
	txt(Vector2(300, 542), "Satış: %d" % sell_value(r), 12, C_DIM)
	var st := "CAN %d   ATK %d   HIZ %.2f/sn   MENZİL %d" % [s.hp, s.atk, s.aspd, s.range]
	if r.cls == 5:
		st = "CAN %d   ONARIM %d   HIZ %.2f/sn   MENZİL %d" % [s.hp, s.heal, s.aspd, s.range]
	txt(Vector2(110, 560), st, 12, C_TEXT)
	var need := ""
	if r.star == 1:
		need = "Parça %d / %d → 2★ evrim" % [r.xp, T2[r.rar]]
	elif r.star == 2:
		need = "Parça %d / %d → 3★ evrim" % [r.xp, T3[r.rar]]
	else:
		need = "Parça %d · son form" % r.xp
	txt(Vector2(110, 578), need, 12, C_GOLD)
	if r.dmg_total > 0.0:
		txt(Vector2(300, 578), "Hasar: %d" % r.dmg_total, 12, Color("#ff9a3c"))
	var y := 604.0
	var sk := skill_of(r)
	var sk_s := "YETENEK · %s%s: %s" % [SKILLS[sk][0], (" (güçlü)" if tier_of(r) == 1 else (" (en güçlü)" if tier_of(r) == 2 else "")), SKILLS[sk][1]]
	y += wraptext(Vector2(22, y), sk_s, 380, 12, Color("#7fe8ff"), 2) + 2
	var tr_s := "Özellik: %s (%s)" % [TRAITS[r.trait][0], TRAITS[r.trait][1]]
	if r.trait2 >= 0:
		tr_s += " + %s" % TRAITS[r.trait2][0]
	y += wraptext(Vector2(22, y), tr_s, 380, 12, Color("#c9d3ea"), 1) + 2
	var ms := "Modüller (%d/%d): " % [r.mods.size(), r.rar + 1]
	if r.mods.is_empty():
		ms += "yok"
	else:
		var parts: Array = []
		for k in r.mods:
			parts.append("%s %s" % [MODS[k][0], roman(r.mods[k])])
		ms += ", ".join(parts)
	y += wraptext(Vector2(22, y), ms, 380, 12, Color("#9fd0ff"), 1) + 2
	var d: String = c.desc
	if r.branch >= 0:
		d = BRANCH[r.cls][r.branch][2]
	wraptext(Vector2(22, y), d, 380, 12, C_DIM, 1)


# ---------------------------------------------------------------- FIELD
func draw_field() -> void:
	cur_off = shake_off
	draw_set_transform(cur_off)
	draw_texture_rect(floor_tex, FIELD, false)
	for pr in PROPS:
		var ptex: Texture2D = tex_props[pr[0]]
		spr_feet(ptex, Vector2(pr[1], pr[2]), Vector2(2, 2), 0.0, Color(0.85, 0.85, 0.9) if sector != 2 else Color(0.75, 0.85, 1.0))
	if sector == 1:
		for v in vents:
			ellipse(v.p, 30, 14, Color("#1a0a06"))
			ellipse(v.p, 24, 10, Color("#5a1a08"))
			var hot := 0.5 + 0.3 * sin(t * 3.0 + v.p.x)
			if state == "battle" and v.t < 1.4:
				hot = 0.7 + 0.3 * sin(t * 25.0)
			ellipse(v.p, 16, 6, Color(1.0, 0.45, 0.1, hot))
			ellipse(v.p + Vector2(-3, -1), 7, 3, Color(1.0, 0.85, 0.3, hot))
	# spawn kapısı
	var gx := FIELD.end.x - 14
	draw_rect(Rect2(gx, FIELD.position.y, 14, FIELD.size.y), Color("#1a0c08"))
	for i in 15:
		var yy := FIELD.position.y + fmod(i * 40.0 + t * 26.0, FIELD.size.y)
		draw_rect(Rect2(gx + 2, yy, 10, minf(18.0, FIELD.end.y - yy)), Color("#7a3a1a"))
	# ızgara
	var prep := state == "prep"
	for cx in GCOLS:
		for cy in GROWS:
			var cr := Rect2(GRID_O + Vector2(cx * CELL, cy * CELL), Vector2(CELL, CELL)).grow(-3)
			draw_rect(cr, Color(1, 1, 1, 0.045 if prep else 0.015))
			if prep:
				draw_rect(cr, Color(0.6, 0.8, 1.0, 0.12), false, 1.0)
	if prep:
		var gr := Rect2(GRID_O, Vector2(GCOLS * CELL, GROWS * CELL)).grow(2)
		draw_rect(gr, Color(0.45, 0.75, 1.0, 0.25 + 0.1 * sin(t * 2.0)), false, 2.0)
		txt(Vector2(gr.position.x, gr.position.y - 6), "YERLEŞİM ALANI", 11, Color(0.6, 0.8, 1.0, 0.7), 1, gr.size.x)
		if dragging and drag != null:
			var c := cell_at(mouse)
			if c.x >= 0:
				var o = robot_at_cell(c)
				var cr2 := Rect2(GRID_O + Vector2(c.x * CELL, c.y * CELL), Vector2(CELL, CELL)).grow(-3)
				var ok: bool = o != null or drag.loc == "field" or field_count() < field_limit
				var hc := C_GOLD if o != null and o != drag else (C_GREEN if ok else C_RED)
				draw_rect(cr2, Color(hc, 0.2))
				draw_rect(cr2, hc, false, 2.0)
		elif applying != null:
			var ar = robot_under(mouse)
			if ar != null and ar.loc == "field":
				draw_rect(Rect2(GRID_O + Vector2(ar.cell.x * CELL, ar.cell.y * CELL), Vector2(CELL, CELL)).grow(-3), C_BLUE, false, 3.0)
	# mayınlar & enkaz
	for m in mines:
		if not m.used:
			ellipse(m.p, 8, 4, Color("#2a2a33"))
			ellipse(m.p + Vector2(0, -1), 6, 3, Color("#4a4a55"))
			draw_rect(Rect2(m.p - Vector2(1.5, 4), Vector2(3, 3)), C_RED if fmod(t * 3.0 + m.p.x, 1.0) < 0.5 else Color("#5a1a1a"))
	for w in wrecks:
		spr_feet(w.tex, w.p + Vector2(0, 22), Vector2(2, 1.4), w.rot, Color(0.22, 0.22, 0.28, 0.85))
	for z in zones:
		var za: float = clampf(z.t / z.t0, 0.0, 1.0)
		ellipse(z.p, z.r, z.r * 0.45, Color(z.col, 0.2 * za + 0.06 * sin(t * 12.0 + z.p.x)))
		ellipse(z.p, z.r * 0.6, z.r * 0.27, Color(z.col.lightened(0.3), 0.25 * za))
	for m in minions:
		if m.kind == "turret":
			ellipse(m.p + Vector2(0, 8), 14, 4, Color(0, 0, 0, 0.4))
			spr_feet(tex_props["turret"], m.p + Vector2(0, 8), Vector2(2, 2))
			var bp: Vector2 = m.p + Vector2(0, -6)
			var be: Vector2 = bp + Vector2(cos(m.ang), sin(m.ang)) * 13.0
			draw_line(bp, be, Color("#16121f"), 6.0)
			draw_line(bp, be, Color("#a9b3cc") if m.boost_t <= 0.0 else C_GOLD, 3.0)
			var lf: float = clampf(m.life / 15.0, 0.0, 1.0)
			draw_rect(Rect2(m.p + Vector2(-12, 12), Vector2(24 * lf, 2)), Color("#f0d24a"))
	draw_reactor()
	# menzil göstergesi
	var hov = robot_under(mouse) if not dragging else drag
	if hov != null and hov.loc == "field" and t >= hov.born:
		var hs: Dictionary = calc(hov) if state != "battle" else hov.s
		var hp_ := robot_screen_pos(hov) if not dragging else mouse
		var rr: float = hs.range if CLS[hov.cls].kind == "ranged" else hs.leash
		draw_circle(hp_, rr, Color(CLS[hov.cls].color, 0.07))
		ellipse(hp_, rr, rr, Color(CLS[hov.cls].color, 0.5), false, 1.5)
	# varlıklar (y sırası)
	var drawables: Array = []
	for r in robots:
		if r.loc == "field" and (state != "battle" or r.alive) and not (dragging and r == drag):
			drawables.append([robot_screen_pos(r).y, 0, r])
	for e in enemies:
		drawables.append([e.pos.y, 1, e])
	drawables.sort_custom(func(a, b): return a[0] < b[0])
	for d in drawables:
		if d[1] == 0:
			draw_robot(d[2], robot_screen_pos(d[2]), 2.0, 1.0, state == "battle")
		else:
			draw_enemy(d[2])
	for s_ in shots:
		var col: Color = s_.col
		if s_.has("arc"):
			if s_.t < 0.0:
				continue
			var kk: float = clampf(s_.t / s_.dur, 0.0, 1.0)
			var gpos: Vector2 = s_.a.lerp(s_.b, kk)
			ellipse(s_.b + Vector2(0, 6), s_.aoe * 0.6, s_.aoe * 0.22, Color(1, 0.5, 0.2, 0.25 * kk), false, 1.5)
			ellipse(gpos + Vector2(0, 8), 5, 2, Color(0, 0, 0, 0.35))
			draw_circle(s_.pos, 5, Color("#2a2a30"))
			draw_circle(s_.pos + Vector2(-1, -1), 2, col)
			continue
		if s_.foe:
			draw_circle(s_.pos, 5, Color(0, 0, 0, 0.5))
			draw_circle(s_.pos, 4, col)
			draw_circle(s_.pos, 2, Color(1, 1, 0.7))
		else:
			var tp: Vector2 = s_.tgt.pos if not s_.tgt.dead else s_.pos
			var dir: Vector2 = (tp - s_.pos).normalized()
			draw_line(s_.pos - dir * 16, s_.pos, Color(col, 0.35), 4)
			draw_line(s_.pos - dir * 8, s_.pos, col, 3)
			draw_line(s_.pos - dir * 3, s_.pos, Color.WHITE, 2)
	for m in minions:
		if m.kind == "drone":
			var dt_: Texture2D = tex_props["drone_big" if m.big else "drone"]
			var bob := sin(t * 10.0 + m.phase) * 2.0
			ellipse(m.p + Vector2(0, 30), 7, 2, Color(0, 0, 0, 0.3))
			spr(dt_, m.p + Vector2(0, bob), 2.0, Color(1, 1, 1, 0.7 if m.temp else 1.0))
	for f in fx:
		var a: float = f.t / f.t0
		match f.k:
			"part":
				draw_rect(Rect2(f.p - Vector2(f.sz, f.sz) * 0.5, Vector2(f.sz, f.sz)), Color(f.col, minf(1.0, a * 1.5)))
			"chunk":
				var al := minf(1.0, f.t * 3.0)
				draw_rect(Rect2(f.p - Vector2(f.sz, f.sz) * 0.5, Vector2(f.sz, f.sz)), Color(f.col, al))
				draw_rect(Rect2(f.p - Vector2(f.sz, f.sz) * 0.5, Vector2(f.sz, 1)), Color(f.col.lightened(0.35), al))
			"smoke":
				draw_circle(f.p, f.sz * (2.2 - a), Color(0.28, 0.28, 0.32, a * 0.4))
			"ring":
				var rad: float = f.r * (1.0 - a * 0.7)
				ellipse(f.p, rad, rad * 0.7, Color(f.col, a), false, 3.0)
				ellipse(f.p, rad * 0.8, rad * 0.56, Color(1, 1, 1, a * 0.4), false, 1.0)
			"bolt":
				var pts: PackedVector2Array = f.pts
				for i in range(pts.size() - 1):
					var j := PackedVector2Array([pts[i]])
					for k in range(1, 5):
						var q: Vector2 = pts[i].lerp(pts[i + 1], float(k) / 5.0)
						j.append(q + Vector2(rng.randf_range(-7, 7), rng.randf_range(-7, 7)))
					j.append(pts[i + 1])
					draw_polyline(j, Color(f.col, a * 0.5), 6.0)
					draw_polyline(j, Color(1, 1, 1, a), 2.0)
			"beam":
				draw_line(f.a, f.b, Color(f.col, a * 0.5), 6.0)
				draw_line(f.a, f.b, Color(1, 1, 1, a * 0.8), 2.0)
			"pillar":
				draw_rect(Rect2(f.p.x - 10 * a, f.p.y - 240, 20 * a, 240), Color(f.col, 0.3 * a))
			"shard":
				draw_set_transform(f.p + cur_off, f.rot, Vector2(f.sc, f.sc))
				var rg: Rect2 = f.reg
				draw_texture_rect_region(f.tex, Rect2(-rg.size * 0.5, rg.size), rg, Color(1, 1, 1, minf(1.0, f.t * 2.5)))
				draw_set_transform(cur_off)
			"smear":
				var pts := PackedVector2Array()
				for k in 9:
					var ang := deg_to_rad(-75.0 + k * 15.0)
					pts.append(f.p + Vector2(cos(ang), sin(ang)) * 22.0)
				draw_polyline(pts, Color(f.col, a * 0.5), 7.0)
				draw_polyline(pts, Color(1, 1, 1, a), 2.5)
			"laser":
				draw_line(f.a, f.b, Color(f.col, 0.45 * a), f.w * 2.0)
				draw_line(f.a, f.b, Color(f.col, a), f.w)
				draw_line(f.a, f.b, Color(1, 1, 1, a), maxf(1.0, f.w * 0.35))
	for x in texts:
		var age: float = 0.9 - x.t
		var kk := 1.0 + maxf(0.0, 0.15 - age) / 0.15 * 0.8
		txt(x.p - Vector2(60, 0), x.s, int(x.fs * kk), Color(x.col, minf(1.0, x.t * 2.0)), 1, 120.0, 3)
	cur_off = Vector2.ZERO
	draw_set_transform(Vector2.ZERO)
	for d2 in dust:
		if sector == 2:
			draw_rect(Rect2(d2.p, Vector2(d2.s + 1, d2.s + 1)), Color(0.9, 0.95, 1.0, 0.55))
		else:
			draw_rect(Rect2(d2.p, Vector2(d2.s, d2.s)), Color(1, 0.9, 0.7, 0.07))
	if sector == 2:
		for i in 10:
			draw_rect(Rect2(FIELD.position.x, FIELD.position.y + i * 3, FIELD.size.x, 3), Color(0.7, 0.85, 1.0, 0.09 - i * 0.009))
	draw_rect(FIELD, C_EDGE, false, 2.0)
	if state == "prep":
		update_brands()
	var by := FIELD.position.y + 10
	for i in 3:
		var n: int = brand_cnt[i]
		var br := Rect2(FIELD.position.x + 8, by + i * 24, 150, 20)
		var on := n >= 2
		draw_rect(br, Color(BRANDS[i][1], 0.25 if on else 0.08))
		draw_rect(Rect2(br.position, Vector2(4, 20)), BRANDS[i][1])
		txt(br.position + Vector2(10, 15), "%s %d" % [BRANDS[i][0], n], 12, C_TEXT if on else C_DIM)
		for k in 3:
			var need: int = [2, 4, 6][k]
			draw_rect(Rect2(br.end.x - 36 + k * 11, br.position.y + 6, 8, 8), BRANDS[i][1] if n >= need else Color(1, 1, 1, 0.15))
		add_tip(br, "%s\nSahada 2 / 4 / 6 robot: %s +%%10 / +%%25 / +%%45%s" % [BRANDS[i][0], BRANDS[i][2], (" (4+: kritik +%10)" if i == 2 else "")])
	if state == "prep":
		draw_preview()


func draw_reactor() -> void:
	var low := reactor_hp / reactor_max < 0.35
	ellipse(REACTOR + Vector2(0, 30), 50, 14, Color(0, 0, 0, 0.45))
	for i in 3:
		var a := t * (1.1 + i * 0.5) * (1.0 if i % 2 == 0 else -1.0) + i
		var rr := 40.0 + i * 7.0
		var col := Color(0.4, 0.85, 1.0, 0.55 - i * 0.13) if not low else Color(1.0, 0.35, 0.3, 0.6 - i * 0.13)
		for k in 3:
			var a0 := a + k * TAU / 3.0
			draw_arc(REACTOR, rr, a0, a0 + 0.75, 10, col, 2.0)
	spr(tex_reactor, REACTOR, 4.0, Color(3, 3, 3) if reactor_flash > 0.0 else Color.WHITE)
	if reactor_flash > 0.0:
		spr(tex_reactor, REACTOR, 4.0, Color(1, 0.4, 0.4, 0.6))
	var fr := clampf(reactor_hp / reactor_max, 0.0, 1.0)
	draw_arc(REACTOR, 34, -PI * 0.5, -PI * 0.5 + TAU * fr, 32, Color(C_GREEN if fr > 0.35 else C_RED, 0.8), 3.0)
	add_tip(Rect2(REACTOR - Vector2(32, 32), Vector2(64, 64)), "REAKTÖR %d/%d\nDüşmanların hedefi. Canı sıfırlanırsa koşu biter." % [reactor_hp, reactor_max])


func draw_preview() -> void:
	var counts: Dictionary = preview.get("counts", {})
	var seen: Array = save_data.get("seen", [])
	var bx := FIELD.end.x - 214
	var box := Rect2(bx, FIELD.position.y + 10, 202, 50 + counts.size() * 32)
	draw_rect(box, Color(0.04, 0.05, 0.08, 0.82))
	draw_rect(box, Color("#6b2a1a"), false, 2.0)
	txt(box.position + Vector2(10, 19), "GELEN DÜŞMANLAR", 12, Color("#ff9a3c"))
	var th: String = preview.get("theme", "Karışık")
	if th != "Karışık":
		txt(box.position + Vector2(10, 37), "Tema: " + th, 13, C_GOLD, 0, -1, 2)
	else:
		txt(box.position + Vector2(10, 37), "Karışık dalga", 12, C_DIM)
	var y := box.position.y + 66
	for k in counts:
		var tex: Texture2D = tex_enemy[k]
		var sc := 1.0 if tex.get_width() < 30 else 0.6
		spr(tex, Vector2(bx + 24, y - 6), sc)
		txt(Vector2(bx + 48, y), "%d × %s" % [counts[k], EN[k].name], 13, C_TEXT)
		if not seen.has(k):
			var nb := Rect2(box.end.x - 42, y - 13, 36, 15)
			draw_rect(nb, C_RED)
			txt(nb.position + Vector2(0, 12), "YENİ", 10, C_TEXT, 1, nb.size.x)
		add_tip(Rect2(bx, y - 20, 202, 30), "%s\n%s" % [EN[k].name, EN[k].desc])
		y += 32


func robot_frame(r: Dictionary, battle: bool) -> int:
	var idle := int(t * 5.0 + r.id * 0.7) % 4
	if not battle:
		return idle
	if r.cast_t > 0.0 or r.skill_t > 0.0:
		return 12 + int(t * 12.0) % 2
	if r.flash > 0.0:
		return 14
	if r.atk_t > 0.0:
		var k: float = 0.3 - r.atk_t
		return 9 if k < 0.08 else (10 if k < 0.17 else 11)
	if r.aim:
		return 8
	if r.moving:
		return 4 + int(t * 11.0 + r.id) % 4
	return idle


func draw_robot(r: Dictionary, p: Vector2, sc: float, alpha: float, battle: bool) -> void:
	var age: float = t - r.born
	if age < 0.0:
		return
	var fr := robot_frame(r, battle)
	var tex := rtex(r, fr)
	var pop := 1.0
	if age < 0.25:
		pop = 0.4 + 0.6 * (age / 0.25) + sin(age / 0.25 * PI) * 0.35
	if r.evo_t > 0.0:
		pop *= 1.0 + sin(r.evo_t / 1.2 * PI) * 0.35
	var br := sin(t * 3.0 + r.id) * 0.012
	var sx := sc * (1.0 - br * 0.5) * pop
	var sy := sc * (1.0 + br) * pop
	var rot := 0.0
	if battle:
		if r.flash > 0.0:
			sx *= 0.9
			sy *= 1.08
		if r.moving:
			rot = sin(t * 16.0 + r.id) * 0.03
		if r.skill_act in ["spin", "cyclone"] and r.skill_t > 0.0:
			rot = t * 25.0
	var feet := p + Vector2(0, 24)
	var a2 := alpha * (0.45 if battle and r.inv_t > 0.0 else 1.0)
	var tint := Color(0.65, 0.85, 1.35, a2) if battle and r.frozen_t > 0.0 else Color(1, 1, 1, a2)
	ellipse(feet + Vector2(0, -2), 17, 5, Color(0, 0, 0, 0.4 * alpha))
	ellipse(feet + Vector2(0, -2), 19, 6, Color(rar_color(r.rar), 0.85 * alpha), false, 2.0)
	if selected == r:
		ellipse(feet + Vector2(0, -2), 23, 8, Color(1, 1, 1, 0.6 + 0.3 * sin(t * 6.0)), false, 2.0)
	if rot != 0.0 and r.skill_t > 0.0:
		spr_feet(tex, feet + Vector2(0, -30) + Vector2(0, 30).rotated(rot), Vector2(sx, sy), rot, tint)
	else:
		spr_feet(tex, feet, Vector2(sx, sy), rot, tint)
	if battle and r.jam:
		for i in 3:
			if fmod(t * 9.0 + i, 1.0) < 0.5:
				draw_rect(Rect2(p + Vector2(-10 + i * 8, -52), Vector2(3, 3)), C_RED)
	if (r.flash > 0.0 and battle) or r.evo_t > 0.0:
		var wa := 0.85 if r.evo_t <= 0.0 else clampf(sin(r.evo_t / 1.2 * PI) * 1.2, 0.0, 1.0)
		spr_feet(rtex_w(r, 14 if r.evo_t <= 0.0 else 0), feet, Vector2(sx, sy), rot, Color(1, 1, 1, wa))
	draw_rect(Rect2(p + Vector2(-24, 14), Vector2(6, 6)), Color(0, 0, 0, alpha))
	draw_rect(Rect2(p + Vector2(-23, 15), Vector2(4, 4)), Color(BRANDS[r.brand][1], alpha))
	if r.star > 1:
		stars(p + Vector2(0, -32 if r.star < 3 else -38), r.star, 1.6)
	if battle:
		var hpw := 32.0
		var frac: float = clampf(r.hp / r.s.hp, 0.0, 1.0)
		var hb := Rect2(p + Vector2(-hpw * 0.5, -46), Vector2(hpw, 4))
		draw_rect(Rect2(hb.position - Vector2(1, 1), Vector2(hpw + 2, 9)), Color.BLACK)
		draw_rect(Rect2(hb.position, Vector2(hpw * frac, 4)), C_GREEN if frac > 0.35 else C_RED)
		draw_rect(Rect2(hb.position, Vector2(hpw * frac, 1)), Color(1, 1, 1, 0.4))
		var en: float = clampf(r.energy / 100.0, 0.0, 1.0)
		var ec := Color("#5fd8ff") if en < 1.0 else Color(1, 1, 1).lerp(Color("#5fd8ff"), 0.5 + 0.5 * sin(t * 12.0))
		draw_rect(Rect2(hb.position + Vector2(0, 5), Vector2(hpw * en, 2)), ec)
		if r.shield > 0.0:
			draw_rect(Rect2(hb.position + Vector2(0, -3), Vector2(hpw * clampf(r.shield / r.s.hp, 0, 1), 2)), C_BLUE)


func draw_enemy(e: Dictionary) -> void:
	var tex: Texture2D = tex_enemy[e.type]
	if not e.fly and not e.boss and e.stun_t <= 0.0 and e.atk_t <= 0.0 and int(e.walk * 0.9) % 2 == 1:
		tex = tex_enemy_walk[e.type]
	var p: Vector2 = e.pos
	if e.atk_t > 0.0:
		var ak: float = sin((0.22 - e.atk_t) / 0.22 * PI)
		p += Vector2(-7.0 * ak, -2.0 * ak)
	var h := tex.get_height() * 2.0
	var lift := 0.0
	if e.fly:
		lift = -16.0 + sin(t * 6.0 + e.walk) * 3.0
	lift += e.lift
	if e.type == "jammer":
		ellipse(p + Vector2(0, 10), 100, 40, Color(1, 0.2, 0.2, 0.06 + 0.04 * sin(t * 6.0)))
		ellipse(p + Vector2(0, 10), 100, 40, Color(1, 0.3, 0.3, 0.25), false, 1.0)
	var feet := p + Vector2(0, h * 0.5)
	ellipse(feet + Vector2(0, -2), tex.get_width() * 0.8, 9.0 if e.boss else 4.0, Color(0, 0, 0, 0.4))
	if e.elite:
		ellipse(feet + Vector2(0, -2), tex.get_width() * 0.95, 7.0, Color(1.0, 0.8, 0.2, 0.5 + 0.3 * sin(t * 6.0)), false, 2.0)
	var sc := Vector2(2, 2)
	var rot := 0.0
	if not e.fly:
		rot = sin(e.walk * 1.3) * (0.04 if e.boss else 0.05)
	if e.atk_t > 0.0:
		rot = -0.15 * sin((0.22 - e.atk_t) / 0.22 * PI)
	if e.flash > 0.0:
		sc *= Vector2(1.18, 0.86)
	var appear := clampf(e.age / 0.35, 0.0, 1.0)
	sc *= 0.5 + 0.5 * appear
	var mod := Color(1, 1, 1, appear)
	if e.slow > 0.0:
		mod = Color(0.65, 0.85, 1.3, appear)
	if e.boss and e.phase == 2:
		mod = Color(1.0, 0.55 + 0.15 * sin(t * 8.0), 0.55, appear)
	if e.cloak:
		mod.a = 0.14 + 0.06 * sin(t * 9.0 + e.walk)
	spr_feet(tex, feet + Vector2(0, lift), sc, rot, mod)
	if e.flash > 0.0:
		spr_feet(tex_enemy_w[e.type], feet + Vector2(0, lift), sc, rot, Color(1, 1, 1, 0.85))
	var top := feet.y - h - 8 + lift
	if e.stun_t > 0.0:
		for i in 3:
			var ang := t * 6.0 + i * TAU / 3.0
			draw_rect(Rect2(Vector2(p.x + cos(ang) * 12.0 - 2, top - 8 + sin(ang) * 4.0), Vector2(4, 4)), C_GOLD)
	if (e.hp < e.maxhp or e.boss or e.elite) and not e.cloak:
		var w := 90.0 if e.boss else 30.0
		var hb := Rect2(p.x - w * 0.5, top, w, 7 if e.boss else 4)
		draw_rect(hb.grow(1), Color.BLACK)
		draw_rect(Rect2(hb.position, Vector2(w * clampf(e.hp / e.maxhp, 0, 1), hb.size.y)), C_GOLD if e.elite else Color("#ff9a3c"))
		if e.shield > 0.0:
			draw_rect(Rect2(hb.position + Vector2(0, -3), Vector2(w * clampf(e.shield / e.maxhp, 0, 1), 2)), C_BLUE)
		if e.boss:
			txt(Vector2(p.x - 80, top - 5), EN[e.type].name, 13, C_RED, 1, 160, 3)
		elif e.elite and e.affix >= 0:
			txt(Vector2(p.x - 50, top - 4), AFFIX[e.affix][0], 10, C_GOLD, 1, 100, 2)


# ---------------------------------------------------------------- BENCH
func draw_bench() -> void:
	var area := Rect2(418, 610, 856, 102)
	panel(area, Color("#171a26"), C_EDGE)
	txt(Vector2(424, 628 - 12), "", 1)
	for i in 8:
		var r := slot_rect(i)
		if i >= bench_cap:
			draw_rect(r, Color(1, 1, 1, 0.02))
			draw_rect(r, Color(1, 1, 1, 0.05), false, 1.0)
			continue
		var hl := dragging and r.has_point(mouse)
		draw_rect(r, Color("#232838") if not hl else Color("#2f3850"))
		draw_rect(r, Color("#3c4562") if not hl else C_GOLD, false, 2.0)
		txt(r.position + Vector2(5, 14), str(i + 1), 10, C_DIM)
	for rb in robots:
		if rb.loc == "bench" and not (dragging and rb == drag):
			draw_robot(rb, robot_screen_pos(rb) + Vector2(0, -2), 2.0, 1.0, false)
			var sr := slot_rect(rb.slot)
			txt(Vector2(sr.position.x, sr.end.y - 6), CLS[rb.cls].name, 11, rar_color(rb.rar), 1, sr.size.x, 2)
	if state == "prep":
		var unsold := 0
		for o in shop_offers:
			if not o.sold:
				unsold += 1
		button("market", Rect2(1076, 622, 90, 78), "PAZAR", modal == "" and applying == null, Color("#2f7a5a"), 17, "Eşya al: sınıf güçlendirmeleri, robot geliştirmeleri, reaktör onarımı... Her dalga yenilenir.")
		if not shop_seen and unsold > 0:
			var bx := Rect2(1136, 616, 36, 16)
			draw_rect(bx, C_RED)
			txt(bx.position + Vector2(0, 12), "YENİ", 10, C_TEXT, 1, 36)
	else:
		txt(Vector2(1082, 650), "RAF", 14, C_DIM)
		txt(Vector2(1082, 670), "%d/%d" % [bench_count(), bench_cap], 12, C_DIM)
	var hb := dragging and BIN.has_point(mouse)
	draw_rect(BIN, Color("#3a1a1a") if not hb else Color("#6a2a2a"))
	draw_rect(BIN, Color("#8a3a3a") if not hb else C_RED, false, 2.0)
	# çöp kutusu çizimi
	var bc := BIN.get_center() + Vector2(0, -8)
	draw_rect(Rect2(bc - Vector2(16, 12), Vector2(32, 30)), Color("#6b7394"))
	draw_rect(Rect2(bc - Vector2(20, 18), Vector2(40, 6)), Color("#a9b3cc"))
	for k in 3:
		draw_rect(Rect2(bc + Vector2(-10 + k * 8, -8), Vector2(3, 22)), Color("#3b3f5c"))
	txt(Vector2(BIN.position.x, BIN.end.y - 8), "SAT", 13, C_TEXT, 1, BIN.size.x, 2)
	add_tip(BIN, "Robotu buraya sürükleyerek hurdaya sat.")

# ---------------------------------------------------------------- MODALS
func card(r: Rect2, accent: Color) -> void:
	var hover := r.has_point(mouse)
	panel(r.grow(4 if hover else 0), Color("#1d2233") if not hover else Color("#252c42"), accent if hover else accent.darkened(0.35))


func draw_chip_modal() -> void:
	var ids: Array = modal_data
	txt(Vector2(0, 150), "ÇİP SEÇ", 34, C_BLUE, 1, 1280, 5)
	txt(Vector2(0, 182), "Makineni ya da ordunu kalıcı olarak değiştir. Birini seç.", 15, C_DIM, 1, 1280)
	var n := ids.size()
	var w := 250.0
	var gap := 24.0
	var x0 := 640.0 - (n * w + (n - 1) * gap) * 0.5
	for i in n:
		var ch := chip_def(ids[i])
		var r := Rect2(x0 + i * (w + gap), 220, w, 300)
		card(r, C_BLUE)
		# çip ikonu
		var ic := Rect2(r.get_center().x - 34, r.position.y + 26, 68, 68)
		draw_rect(ic, Color("#16304f"))
		draw_rect(ic, C_BLUE, false, 3.0)
		for k in 4:
			draw_rect(Rect2(ic.position.x - 8, ic.position.y + 10 + k * 14, 8, 4), C_GOLD)
			draw_rect(Rect2(ic.end.x, ic.position.y + 10 + k * 14, 8, 4), C_GOLD)
		txt(Vector2(ic.position.x, ic.position.y + 46), ch.name.substr(0, 1), 32, C_TEXT, 1, 68, 4)
		txt(Vector2(r.position.x, r.position.y + 130), ch.name, 20, C_TEXT, 1, w, 3)
		if chip_count(ch.id) > 0:
			txt(Vector2(r.position.x, r.position.y + 152), "Sahip: %d / %d" % [chip_count(ch.id), ch.max], 12, C_GOLD, 1, w)
		wraptext(Vector2(r.position.x + 18, r.position.y + 180), ch.desc, w - 36, 14, Color("#c9d3ea"))
		button("chip:%d" % i, Rect2(r.position.x + 30, r.end.y - 52, w - 60, 36), "SEÇ", true, Color("#2f6fc8"), 16)


func draw_branch_modal() -> void:
	var b = modal_data
	txt(Vector2(0, 120), "EVRİM ZAMANI!", 38, C_GOLD, 1, 1280, 6)
	txt(Vector2(0, 152), "%s 2 yıldıza ulaştı. Bir dal seç: görünüşü, pasifi ve yeteneği değişecek." % CLS[b.cls].name, 16, C_DIM, 1, 1280, 2)
	for i in 2:
		var br: Array = BRANCH[b.cls][i]
		var r := Rect2(640 - 340 - 12 + i * 364, 176, 340, 430)
		card(r, C_GOLD)
		var pv := Rect2(r.position.x + 18, r.position.y + 18, 180, 140)
		draw_rect(pv, CLS[b.cls].color.darkened(0.68))
		draw_rect(Rect2(pv.position, Vector2(pv.size.x, 70)), CLS[b.cls].color.darkened(0.58))
		draw_rect(pv, Color.BLACK, false, 2.0)
		var cyc := fmod(t, 3.0)
		var fr := int(t * 5.0) % 4
		if cyc > 1.6 and cyc < 2.0:
			fr = 8 + int((cyc - 1.6) / 0.1)
		elif cyc > 2.4:
			fr = 12 + int(t * 12.0) % 2
		ellipse(pv.position + Vector2(90, 130), 40, 8, Color(0, 0, 0, 0.4))
		spr_feet(tex_var[vkey(b.cls, i, 1, fr)], pv.position + Vector2(90, 132), Vector2(3, 3))
		var pv2 := Rect2(r.position.x + 210, r.position.y + 38, 112, 120)
		draw_rect(pv2, Color(0, 0, 0, 0.3))
		draw_rect(pv2, C_GOLD.darkened(0.4), false, 1.0)
		txt(Vector2(pv2.position.x, pv2.position.y - 6), "3★ FORMU", 11, C_GOLD, 1, pv2.size.x)
		spr_feet(tex_var[vkey(b.cls, i, 2, int(t * 5.0 + 2) % 4)], pv2.position + Vector2(56, 114), Vector2(2, 2))
		txt(Vector2(r.position.x, r.position.y + 196), br[0], 26, C_TEXT, 1, r.size.x, 3)
		txt(Vector2(r.position.x, r.position.y + 216), "3★'da: %s" % br[1], 13, C_GOLD, 1, r.size.x)
		var yy := r.position.y + 240
		yy += wraptext(Vector2(r.position.x + 20, yy), "PASİF: " + br[2], r.size.x - 40, 13, Color("#c9d3ea"), 3) + 6
		var sk: String = SKILL_MAP[b.cls][i + 1]
		wraptext(Vector2(r.position.x + 20, yy), "YETENEK · %s: %s" % [SKILLS[sk][0], SKILLS[sk][1]], r.size.x - 40, 13, Color("#7fe8ff"), 3)
		button("branch:%d" % i, Rect2(r.position.x + 50, r.end.y - 50, r.size.x - 100, 36), "BU DALA EVRİMLEŞ", true, Color("#b8862a"), 15)


func draw_pause() -> void:
	var r := Rect2(440, 190, 400, 320)
	panel(r, C_PANEL, C_EDGE)
	txt(Vector2(r.position.x, r.position.y + 56), "DURAKLATILDI", 30, C_TEXT, 1, r.size.x, 4)
	button("resume", Rect2(r.position.x + 70, r.position.y + 90, 260, 44), "DEVAM ET", true, Color("#2f9e5a"), 18)
	button("help", Rect2(r.position.x + 70, r.position.y + 144, 260, 40), "NASIL OYNANIR", true, Color("#3a4360"), 16)
	button("settings", Rect2(r.position.x + 70, r.position.y + 194, 260, 40), "AYARLAR", true, Color("#3a4360"), 16)
	button("abandon", Rect2(r.position.x + 70, r.position.y + 250, 260, 40), "KOŞUYU BIRAK", true, Color("#a03a3a"), 15, "Koşuyu bitirir. Şimdiye kadar kazandığın çekirdekleri alırsın.")


func draw_settings() -> void:
	var r := Rect2(440, 170, 400, 380)
	panel(r, C_PANEL, C_EDGE)
	txt(Vector2(r.position.x, r.position.y + 52), "AYARLAR", 30, C_TEXT, 1, r.size.x, 4)
	var lv := ["KAPALI", "DÜŞÜK", "YÜKSEK"]
	button("set_music", Rect2(r.position.x + 50, r.position.y + 80, 300, 40), "MÜZİK: " + lv[int(settings.music)], true, Color("#3a4360"), 16)
	button("set_sfx", Rect2(r.position.x + 50, r.position.y + 130, 300, 40), "EFEKT SESİ: " + lv[int(settings.sfx)], true, Color("#3a4360"), 16)
	button("set_shake", Rect2(r.position.x + 50, r.position.y + 180, 300, 40), "EKRAN SARSINTISI: " + ("AÇIK" if settings.shake else "KAPALI"), true, Color("#3a4360"), 16)
	button("set_full", Rect2(r.position.x + 50, r.position.y + 230, 300, 40), "TAM EKRAN: " + ("AÇIK" if settings.full else "KAPALI"), true, Color("#3a4360"), 16)
	if Engine.is_embedded_in_editor():
		txt(Vector2(r.position.x, r.end.y - 74), "Editör içinde tam ekran çalışmaz (F11 ayrı pencerede çalışır).", 12, C_DIM, 1, r.size.x)
	if muted:
		txt(Vector2(r.position.x, r.end.y - 74), "Ses M tuşuyla kapatılmış. Açmak için M'ye bas.", 12, C_RED, 1, r.size.x)
	button("close", Rect2(r.position.x + 110, r.end.y - 62, 180, 42), "TAMAM", true, Color("#2f9e5a"), 17)


func draw_market() -> void:
	txt(Vector2(0, 112), "PAZAR", 40, C_GREEN, 1, 1280, 6)
	coin(Vector2(590, 140), 8)
	txt(Vector2(604, 147), "%d hurda" % gold, 18, C_GOLD, 0, -1, 3)
	for i in shop_offers.size():
		var o: Dictionary = shop_offers[i]
		var it := item_def(o.id)
		var r := Rect2(112 + i * 270, 172, 246, 320)
		var acc: Color = {"class": C_BLUE, "now": C_GREEN, "robot": Color("#b17ae8"), "perm": C_GOLD}[it.kind]
		card(r, acc)
		var ic := Rect2(r.get_center().x - 44, r.position.y + 22, 88, 88)
		draw_rect(ic, acc.darkened(0.7))
		draw_rect(ic, acc, false, 3.0)
		if it.kind == "class":
			spr(tex_robot[it.cls], ic.get_center(), 3.0)
		else:
			var glyph: String = {"repair": "+", "token": "J", "boots": "T", "polish": "C", "train": "E", "rewire": "?", "rebrand": "M", "mines": "!", "plating": "R", "scope": "%", "cooler": "S"}.get(it.id, "*")
			txt(Vector2(ic.position.x, ic.position.y + 60), glyph, 46, acc.lightened(0.3), 1, ic.size.x, 5)
		var kind_s: String = {"class": "SINIF GÜÇLENDİRME", "now": "ANINDA", "robot": "ROBOTA UYGULA", "perm": "KALICI"}[it.kind]
		txt(Vector2(r.position.x, r.position.y + 132), kind_s, 11, acc, 1, r.size.x)
		txt(Vector2(r.position.x, r.position.y + 156), it.name, 19, C_TEXT, 1, r.size.x, 3)
		wraptext(r.position + Vector2(18, 182), it.desc, r.size.x - 36, 14, Color("#c9d3ea"))
		if it.kind == "class" and class_buff[it.cls] > 0:
			txt(Vector2(r.position.x, r.end.y - 66), "Sahip: %d" % class_buff[it.cls], 12, C_GOLD, 1, r.size.x)
		var c := item_cost(it)
		if o.sold:
			txt(Vector2(r.position.x, r.end.y - 28), "SATILDI", 18, C_DIM, 1, r.size.x)
		else:
			button("buy_item:%d" % i, Rect2(r.position.x + 30, r.end.y - 52, r.size.x - 60, 38), "AL  %d" % c, gold >= c, Color("#2f7a5a"), 17)
	button("reroll", Rect2(440, 520, 190, 42), "YENİLE  %d" % reroll_cost(), gold >= reroll_cost(), Color("#8a5a2a"), 16, "Teklifleri yenile. Her yenilemede fiyat artar.")
	button("close", Rect2(650, 520, 190, 42), "KAPAT", true, Color("#3a4360"), 16)
	var owned: Array = []
	for k in CLS.size():
		if class_buff[k] > 0:
			owned.append("%s x%d" % [CLS[k].name, class_buff[k]])
	for k in items_owned:
		var d := item_def(k)
		owned.append("%s x%d" % [d.get("name", "Aşırı Gerilim"), items_owned[k]])
	if owned.size() > 0:
		txt(Vector2(0, 600), "Sahip olunanlar: " + ", ".join(owned), 13, C_DIM, 1, 1280, 2)


func draw_event() -> void:
	var ev: Dictionary = modal_data
	var r := Rect2(340, 150, 600, 400)
	panel(r, Color("#221d2c"), Color("#ff9a3c"))
	txt(Vector2(r.position.x, r.position.y + 28), "OLAY", 13, Color("#ff9a3c"), 1, r.size.x)
	txt(Vector2(r.position.x, r.position.y + 66), ev.title, 32, C_TEXT, 1, r.size.x, 4)
	draw_rect(Rect2(r.position.x + 60, r.position.y + 82, r.size.x - 120, 2), Color("#ff9a3c").darkened(0.4))
	wraptext(r.position + Vector2(50, 116), ev.text, r.size.x - 100, 17, Color("#d9def0"))
	var opts: Array = ev.opts
	for i in opts.size():
		var c := event_cost(opts[i][1])
		button("ev:%d" % i, Rect2(r.position.x + 50, r.position.y + 220 + i * 60, r.size.x - 100, 46), opts[i][0], gold >= c, Color("#8a5a2a") if i == 0 else Color("#3a4360"), 15)


func draw_help() -> void:
	var r := Rect2(190, 50, 900, 620)
	panel(r, C_PANEL, C_GOLD.darkened(0.3))
	txt(Vector2(r.position.x, r.position.y + 44), "NASIL OYNANIR", 28, C_GOLD, 1, r.size.x, 4)
	var s := """HAZIRLIK
• ÇEVİR: Hurda harcayıp makineyi çevirirsin. 3×3 tabloda 8 hat var (3 yatay, 3 dikey, 2 çapraz). Bir hatta aynı sembolden 3 tane varsa o sınıftan bir robot çıkar. Bir çevirme birden fazla robot verebilir. Hat tutmazsa bedelin %30'u iade edilir.
• Her dalgada 6 çevirme hakkın var. Maliyet her seferinde artar: 10 → 15 → 20 → 25 → 30 → 35.
• TEKME: Sonuç gelince bir sütunu bir aşağı kaydırabilirsin. Alttaki sembol düşer, tepeye yenisi gelir. Dalga başına 1 bedava, sonra 8 hurda. TOPLA'ya basınca robotlar rafa gelir.
• Robotları raftan sahadaki ızgaraya sürükle. Sağ tık: hızlı yerleştir / rafa al. Saha limiti var.
• ERİTME: Bir robotu diğerinin üstüne bırak. Alttaki robot parça kazanır ve eritilen robotun sınıf modülünü alır (aynı modül V'e kadar güçlenir). Modül yuvası nadirliğe bağlı: Paslı 1 … Plazma 5. Özellikler aktarılmaz.
• EVRİM: Parça biriktikçe 2★ olur ve iki daldan birini seçersin: robotun görünüşü, pasifi ve YETENEĞİ değişir. 3★'da son formuna evrimleşir, yeteneği güçlenir, ikinci özellik kazanır.
• YETENEK: Robotlar saldırdıkça ve hasar aldıkça mavi enerji barı dolar; dolunca yeteneğini kendiliğinden kullanır.
• MARKALAR: Sahada aynı markadan 2/4/6 robot olunca bonus açılır.
• ÇİPLER: Belirli sayıda çevirmeden sonra 3 çipten birini seçersin.
• PAZAR: Her dalga yenilenir. Sınıf güçlendirmeleri, robot geliştirmeleri, mayınlar, reaktör onarımı.
• OLAYLAR: Bazı dalgalardan sonra seçim yapacağın rastgele bir olay çıkar.
• KADRO: 9 sınıftan makineye girecek 6'sını koşu başında seçersin. Topçu, Mühendis ve Dron Ustası Atölye'den açılır.
• DALGA TEMALARI: Sürü, Hava Saldırısı, Zırhlı Konvoy, Sabotaj, Kuşatma. Bosslar canı yarıya inince öfkelenir.

SAVAŞ
• Robotlar kendi kendine savaşır. Düşmanlar sağdan gelip reaktöre saldırır. 5. ve 15. dalga BASKIN, 10. ve 20. dalga BOSS dalgası. 20 dalgayı geçersen kazanırsın.
• Elit düşmanlar (8. dalgadan sonra) Hızlı, Zırhlı, Yenilenen ya da Kalkanlı olabilir. Kaynakçı düşmanları onarır, Bölünen ölünce ikiye ayrılır.
• Koşu bitince ÇEKİRDEK kazanırsın. Atölye'de kalıcı geliştirmeler alırsın. Yeni sektörler ve tehlike seviyeleri ilerledikçe açılır.

KISAYOLLAR: Boşluk = çevir/topla/durdur   1-2-3 = tekme   Enter = savaş   F = hız   M = ses   Esc = menü"""
	wraptext(Vector2(r.position.x + 30, r.position.y + 80), s, r.size.x - 60, 14, C_TEXT)
	button("close", Rect2(r.get_center().x - 90, r.end.y - 56, 180, 40), "KAPAT", true, Color("#3a4360"), 16)


func draw_over() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.65))
	var r := Rect2(370, 90, 540, 560)
	panel(r, C_PANEL, C_GOLD if won else C_RED)
	txt(Vector2(r.position.x, r.position.y + 64), "ZAFER!" if won else "REAKTÖR ÇÖKTÜ", 42, C_GOLD if won else C_RED, 1, r.size.x, 6)
	txt(Vector2(r.position.x, r.position.y + 92), "%s  ·  Tehlike %d" % [SECTORS[sector].name, danger], 14, C_DIM, 1, r.size.x)
	var ls := [
		"Ulaşılan dalga: %d / %d" % [wave, MAX_WAVE],
		"Yok edilen düşman: %d" % kills,
		"Kazanılan çekirdek: +%d" % gained_cores,
		"Toplam çekirdek: %d" % int(save_data.cores),
	]
	for i in ls.size():
		txt(Vector2(r.position.x, r.position.y + 134 + i * 30), ls[i], 18, C_TEXT if i != 2 else C_BLUE, 1, r.size.x, 2)
	var top: Array = robots.duplicate()
	top.sort_custom(func(a, b): return a.dmg_total > b.dmg_total)
	txt(Vector2(r.position.x, r.position.y + 270), "EN İYİ ROBOTLAR", 15, C_GOLD, 1, r.size.x, 2)
	for i in mini(3, top.size()):
		var rb: Dictionary = top[i]
		var row := Rect2(r.position.x + 70, r.position.y + 286 + i * 50, r.size.x - 140, 44)
		draw_rect(row, Color(1, 1, 1, 0.04))
		draw_rect(row, rar_color(rb.rar).darkened(0.3), false, 1.0)
		spr_feet(rtex(rb, 0), row.position + Vector2(30, 42), Vector2(1.2, 1.2))
		txt(row.position + Vector2(58, 20), "%d. %s" % [i + 1, rname(rb)], 16, C_TEXT, 0, -1, 2)
		txt(row.position + Vector2(58, 37), "%s · %d★" % [RAR[rb.rar][0], rb.star], 12, rar_color(rb.rar))
		txt(Vector2(row.position.x, row.position.y + 28), "%d hasar" % rb.dmg_total, 15, Color("#ff9a3c"), 2, row.size.x - 12, 2)
	button("again", Rect2(r.position.x + 40, r.end.y - 104, 220, 44), "TEKRAR OYNA", true, Color("#2f9e5a"), 16)
	button("shop", Rect2(r.end.x - 260, r.end.y - 104, 220, 44), "ATÖLYE", true, Color("#2f6fc8"), 16)
	button("menu", Rect2(r.get_center().x - 100, r.end.y - 52, 200, 38), "ANA MENÜ", true, Color("#3a4360"), 15)


# ---------------------------------------------------------------- MENU & SHOP
func draw_menu_bg() -> void:
	draw_texture_rect(menu_tex, Rect2(0, 0, 1280, 720), false)
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.03, 0.04, 0.08, 0.55))
	# yürüyen robotlar ve düşmanlar
	for i in 6:
		var x := fmod(t * 40.0 + i * 220.0, 1500.0) - 110.0
		var y := 560.0 + (i % 2) * 40.0
		ellipse(Vector2(x, y + 18), 16, 5, Color(0, 0, 0, 0.4))
		spr(tex_var[vkey(i, -1, 0, 4 + int(t * 10.0 + i) % 4)], Vector2(x, y), 2.0)
	for i in 5:
		var tp: String = ["bug", "walker", "flyer", "shield", "splitter"][i]
		var x2 := 1400.0 - fmod(t * 30.0 + i * 280.0, 1500.0)
		var y2 := 470.0 + (i % 2) * 30.0
		spr(tex_enemy_walk[tp] if int(t * 6.0 + i) % 2 == 0 else tex_enemy[tp], Vector2(x2, y2), 2.0)


func draw_menu() -> void:
	draw_menu_bg()
	var title := "HURDA HATTI"
	var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 92).x
	var x0 := 640.0 - tw * 0.5
	var xx := x0
	for i in title.length():
		var ch := title[i]
		var cw := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 92).x
		var yy := 196.0 + sin(t * 3.0 + i * 0.45) * 6.0
		txt(Vector2(xx + 5, yy + 7), ch, 92, Color(0, 0, 0, 0.6))
		txt(Vector2(xx, yy), ch, 92, C_GOLD.lerp(Color("#ff9a3c"), 0.5 + 0.5 * sin(t * 2.0 + i * 0.6)), 0, -1, 10)
		xx += cw
	txt(Vector2(0, 242), "Makineyi çevir · Robotları erit · Reaktörü savun", 20, C_TEXT, 1, 1280, 4)
	for i in 3:
		var r := Rect2(640 - 150 + i * 104, 270, 92, 92)
		var sym := int(t * 2.0 + i * 2) % 6
		draw_symbol(sym, r, false, 1.0 + 0.04 * sin(t * 4.0 + i))
		draw_rect(r.grow(2), C_GOLD.darkened(0.3), false, 2.0)
	button("new", Rect2(530, 384, 220, 46), "YENİ KOŞU", true, Color("#d0482f"), 21)
	button("shop", Rect2(530, 438, 220, 38), "ATÖLYE", true, Color("#2f6fc8"), 17)
	button("codex", Rect2(530, 484, 220, 38), "KODEKS", true, Color("#6a3a8a"), 17, "Karşılaştığın düşmanlar ve ne yaptıkları.")
	button("help", Rect2(530, 530, 220, 38), "NASIL OYNANIR", true, Color("#3a4360"), 17)
	button("settings", Rect2(530, 576, 106, 32), "AYARLAR", true, Color("#3a4360"), 14)
	button("quit", Rect2(644, 576, 106, 32), "ÇIKIŞ", true, Color("#3a2a3a"), 14)
	txt(Vector2(20, 700), "Çekirdek: %d   En iyi dalga: %d   Koşu: %d   Zafer: %d   Tehlike: %d" % [int(save_data.cores), int(save_data.best), int(save_data.runs), int(save_data.wins), int(save_data.get("danger_max", 0))], 14, C_DIM, 0, -1, 2)


func class_unlocked(i: int) -> bool:
	return i < 6 or up("cls%d" % i) > 0


func draw_select() -> void:
	draw_menu_bg()
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.5))
	txt(Vector2(0, 62), "YENİ KOŞU", 36, C_GOLD, 1, 1280, 6)
	for i in 3:
		var r := Rect2(115 + i * 360, 80, 330, 262)
		var un := sector_unlocked(i)
		var sel := sector == i
		if un:
			hits.append({"r": r, "id": "sec:%d" % i, "en": true})
		var hov := r.has_point(mouse) and un
		panel(r.grow(4 if sel else (2 if hov else 0)), Color("#1d2233") if un else Color("#121420"), C_GOLD if sel else (C_EDGE.lightened(0.2) if hov else C_EDGE))
		draw_texture_rect(sector_prev[i], Rect2(r.position + Vector2(16, 14), Vector2(r.size.x - 32, 92)), false, Color.WHITE if un else Color(0.35, 0.35, 0.4))
		draw_rect(Rect2(r.position + Vector2(16, 14), Vector2(r.size.x - 32, 92)), Color.BLACK, false, 2.0)
		spr(tex_var[vkey([1, 2, 4][i], -1, 0, int(t * 5.0) % 4)], r.position + Vector2(110, 64), 2.0, Color.WHITE if un else Color(0.2, 0.2, 0.25))
		spr(tex_enemy[["walker", "magma", "frost"][i]], r.position + Vector2(230, 66), 2.0, Color.WHITE if un else Color(0.2, 0.2, 0.25))
		txt(Vector2(r.position.x, r.position.y + 136), SECTORS[i].name, 24, C_TEXT if un else C_DIM, 1, r.size.x, 3)
		wraptext(r.position + Vector2(20, 160), SECTORS[i].desc, r.size.x - 40, 13, Color("#c9d3ea") if un else C_DIM, 4)
		if not un:
			draw_rect(Rect2(r.position.x + 16, r.end.y - 42, r.size.x - 32, 30), Color(0, 0, 0, 0.5))
			txt(Vector2(r.position.x, r.end.y - 22), "KİLİTLİ: " + SECTORS[i].unlock, 12, C_RED, 1, r.size.x)
	var n := sel_roster.size()
	txt(Vector2(0, 370), "KADRO: makinede çıkacak 6 sınıfı seç  (%d / 6)" % n, 16, C_GOLD if n == 6 else C_RED, 1, 1280, 3)
	for i in CLS.size():
		var rr := Rect2(640 - CLS.size() * 42 + i * 84 + 4, 380, 76, 92)
		var un2 := class_unlocked(i)
		var on: bool = sel_roster.has(i)
		if un2:
			hits.append({"r": rr, "id": "ros:%d" % i, "en": true})
		var hv := rr.has_point(mouse)
		draw_rect(rr, CLS[i].color.darkened(0.6) if on else Color("#151824"))
		draw_rect(rr, C_GOLD if on else (C_EDGE.lightened(0.2) if hv and un2 else C_EDGE), false, 2.0 if not on else 3.0)
		spr(tex_var[vkey(i, -1, 0, int(t * 5.0 + i) % 4 if on else 0)], rr.get_center() + Vector2(0, -14), 2.0, Color.WHITE if un2 else Color(0.12, 0.12, 0.16))
		txt(Vector2(rr.position.x, rr.end.y - 8), CLS[i].name, 11, C_TEXT if un2 else C_DIM, 1, rr.size.x, 2)
		if not un2:
			txt(Vector2(rr.position.x, rr.position.y + 50), "KİLİTLİ", 11, C_RED, 1, rr.size.x, 2)
		add_tip(rr, "%s\n%s%s" % [CLS[i].name, CLS[i].desc, ("\nKilitli: Atölye'den lisans al." if not un2 else "\nTıkla: kadroya ekle / çıkar.")])
	var dm := int(save_data.get("danger_max", 0))
	var dr := Rect2(390, 486, 500, 82)
	panel(dr, C_PANEL, Color("#a03a3a") if danger > 0 else C_EDGE)
	txt(Vector2(dr.position.x, dr.position.y + 30), "TEHLİKE SEVİYESİ  %d / %d" % [danger, dm], 22, C_RED if danger > 0 else C_TEXT, 1, dr.size.x, 3)
	txt(Vector2(dr.position.x, dr.position.y + 54), "Her seviye: düşman canı +%15, hasar +%10, çekirdek ödülü +%20", 13, C_DIM, 1, dr.size.x)
	txt(Vector2(dr.position.x, dr.position.y + 72), "Bir koşuyu en üst seviyede kazanınca sonraki seviye açılır.", 12, C_DIM, 1, dr.size.x)
	button("dng-", Rect2(dr.position.x + 14, dr.position.y + 10, 36, 32), "-", danger > 0, Color("#3a4360"), 20)
	button("dng+", Rect2(dr.end.x - 50, dr.position.y + 10, 36, 32), "+", danger < dm, Color("#a03a3a"), 20)
	button("go", Rect2(540, 586, 200, 48), "BAŞLA", sector_unlocked(sector) and n == 6, Color("#d0482f"), 22, "" if n == 6 else "Kadroda tam 6 sınıf olmalı.")
	button("menu", Rect2(560, 644, 160, 34), "GERİ", true, Color("#3a4360"), 15)


func draw_codex() -> void:
	draw_menu_bg()
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.55))
	var seen: Array = save_data.get("seen", [])
	var keys: Array = EN.keys()
	txt(Vector2(0, 60), "KODEKS", 38, Color("#c08aff"), 1, 1280, 6)
	txt(Vector2(0, 88), "Karşılaştığın düşmanlar: %d / %d" % [seen.size(), keys.size()], 14, C_DIM, 1, 1280, 2)
	for i in keys.size():
		var k: String = keys[i]
		var col := i % 6
		var row := i / 6
		var r := Rect2(58 + col * 196, 104 + row * 170, 184, 160)
		var known := seen.has(k)
		var d: Dictionary = EN[k]
		var edge := C_RED if k == "dev" or k == "queen" else (C_GOLD if d.has("sector") else C_EDGE)
		panel(r, C_PANEL if known else Color("#121420"), edge)
		var tex: Texture2D = tex_enemy[k]
		var sc := 2.0 if tex.get_width() < 30 else 1.1
		spr(tex_enemy_walk[k] if known and int(t * 4.0 + i) % 2 == 0 else tex, r.position + Vector2(92, 44), sc, Color.WHITE if known else Color(0, 0, 0, 0.9))
		txt(Vector2(r.position.x, r.position.y + 92), d.name if known else "???", 15, C_TEXT if known else C_DIM, 1, r.size.x, 2)
		if known:
			wraptext(r.position + Vector2(10, 108), d.desc, r.size.x - 20, 11, Color("#c9d3ea"), 4)
		else:
			txt(Vector2(r.position.x, r.position.y + 118), "Henüz karşılaşılmadı", 11, C_DIM, 1, r.size.x)
	button("menu", Rect2(560, 620, 160, 40), "GERİ", true, Color("#3a4360"), 16)


func draw_shop() -> void:
	draw_menu_bg()
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.45))
	txt(Vector2(0, 58), "ATÖLYE", 40, C_BLUE, 1, 1280, 6)
	txt(Vector2(0, 84), "Çekirdeklerinle kalıcı geliştirmeler al. Her koşuda geçerli olurlar.", 14, C_DIM, 1, 1280, 2)
	txt(Vector2(0, 112), "ÇEKİRDEK: %d" % int(save_data.cores), 22, C_BLUE, 1, 1280, 4)
	for i in META.size():
		var m: Dictionary = META[i]
		var col := i % 2
		var row := i / 2
		var r := Rect2(150 + col * 500, 126 + row * 82, 480, 74)
		var is_cls: bool = str(m.id).begins_with("cls")
		panel(r, C_PANEL if not is_cls else Color("#2a2034"), C_EDGE if not is_cls else Color("#8a5aa0"))
		var lv := up(m.id)
		var tx := 18.0
		if is_cls:
			var ci := int(str(m.id).substr(3))
			spr(tex_var[vkey(ci, -1, 0, int(t * 5.0) % 4 if lv > 0 else 0)], r.position + Vector2(36, 34), 1.6, Color.WHITE if lv > 0 else Color(0.4, 0.4, 0.5))
			tx = 70.0
		txt(r.position + Vector2(tx, 28), m.name, 18, C_TEXT, 0, -1, 2)
		txt(r.position + Vector2(tx, 48), m.desc, 13, C_DIM)
		for k in m.max:
			draw_rect(Rect2(r.position.x + tx + k * 20, r.position.y + 56, 14, 10), C_BLUE if k < lv else Color(1, 1, 1, 0.1))
		if lv >= m.max:
			txt(Vector2(r.end.x - 150, r.position.y + 44), "TAMAM", 16, C_GREEN, 1, 130)
		else:
			var cost: int = m.cost[lv]
			button("buy:" + m.id, Rect2(r.end.x - 140, r.position.y + 18, 120, 36), "AL  %d" % cost, int(save_data.cores) >= cost, Color("#2f6fc8"), 16)
	button("menu", Rect2(540, 646, 200, 40), "GERİ", true, Color("#3a4360"), 17)


# ================================================================ ASSETS
func make_tex(rows: Array, cmap: Dictionary, white := false) -> ImageTexture:
	var w := 0
	for row in rows:
		w = maxi(w, row.length())
	var img := Image.create_empty(w, rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var ch := row[x]
			if ch == ".":
				continue
			var col: Color = cmap.get(ch, PAL.get(ch, Color.MAGENTA))
			if white:
				col = Color.WHITE
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


func vkey(cls: int, br: int, tier: int, f: int) -> String:
	return "%d_%d_%d_%d" % [cls, br, tier, f]


func tier_of(r: Dictionary) -> int:
	if r.branch < 0:
		return 0
	return 1 if r.star < 3 else 2


func rtex(r: Dictionary, f := 0) -> Texture2D:
	return tex_var[vkey(r.cls, r.branch, tier_of(r), f)]


func rtex_w(r: Dictionary, f := 0) -> Texture2D:
	var k := vkey(r.cls, r.branch, tier_of(r), f)
	if tex_var_w.has(k):
		return tex_var_w[k]
	return tex_var_w[vkey(r.cls, r.branch, tier_of(r), 0)]


func build_textures() -> void:
	var SP = load("res://sprites.gd")
	var pen = SP.new()
	var t0 := Time.get_ticks_msec()
	for i in CLS.size():
		var c: Color = CLS[i].color
		for br in [-1, 0, 1]:
			for tier in ([0] if br < 0 else [1, 2]):
				var frames: Array = pen.robot_frames(i, c, br, tier)
				for f in frames.size():
					var key := vkey(i, br, tier, f)
					tex_var[key] = ImageTexture.create_from_image(frames[f])
					if f == 0 or f == 14:
						tex_var_w[key] = ImageTexture.create_from_image(SP.white(frames[f]))
		tex_robot.append(tex_var[vkey(i, -1, 0, 0)])
		tex_robot_w.append(tex_var_w[vkey(i, -1, 0, 0)])
		tex_robot_atk.append(tex_var[vkey(i, -1, 0, 9)])
	if autotest or shot_dir != "":
		print("robot kareleri: %d ms" % (Time.get_ticks_msec() - t0))
	for k in ["barrel", "crate", "tires", "girder", "drone", "drone_big", "turret"]:
		tex_props[k] = ImageTexture.create_from_image(pen.prop(k))
	for k in EN.keys():
		var im2: Image = pen.enemy(k)
		tex_enemy[k] = ImageTexture.create_from_image(im2)
		tex_enemy_walk[k] = ImageTexture.create_from_image(SP.walk_frame(im2))
		tex_enemy_w[k] = ImageTexture.create_from_image(SP.white(im2))
	tex_reactor = make_tex(SPR_REACTOR, {})
	tex_joker = make_tex(SPR_JOKER, {})
	tex_star = make_tex(SPR_STAR, {})


func make_floor(w: int, h: int, seed_: int, pal: Array) -> ImageTexture:
	var g := RandomNumberGenerator.new()
	g.seed = seed_
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var c0: Color = pal[0]
	var c1: Color = pal[1]
	var rust: Color = pal[2]
	for y in h:
		for x in w:
			var tx := x / 16
			var ty := y / 16
			var px := x % 16
			var py := y % 16
			var c := c0 if (tx + ty) % 2 == 0 else c1
			if px == 0 or py == 0:
				c = c0.darkened(0.3)
			elif px == 1 or py == 1:
				c = c.lightened(0.07)
			if (px == 3 or px == 13) and (py == 3 or py == 13):
				c = c.lightened(0.25)
			var n := g.randf()
			if n < 0.05:
				c = c.darkened(0.12)
			elif n < 0.07:
				c = c.lightened(0.05)
			img.set_pixel(x, y, c)
	for i in int(w * h / 420.0):
		var cx := g.randi_range(0, w - 1)
		var cy := g.randi_range(0, h - 1)
		var rr := g.randi_range(1, 3)
		var col := rust if g.randf() < 0.65 else rust.darkened(0.4)
		for yy in range(-rr, rr + 1):
			for xx in range(-rr, rr + 1):
				var X := cx + xx
				var Y := cy + yy
				if X >= 0 and Y >= 0 and X < w and Y < h and xx * xx + yy * yy <= rr * rr and g.randf() < 0.7:
					img.set_pixel(X, Y, img.get_pixel(X, Y).lerp(col, 0.5))
	return ImageTexture.create_from_image(img)


# ================================================================ SOUND
func build_sfx() -> void:
	var spec := {
		"click": [[880.0], 0.05, "sq", 0.18, 1.0],
		"tick": [[1400.0], 0.02, "sq", 0.08, 1.0],
		"stop": [[220.0], 0.08, "sq", 0.25, 0.6],
		"coin": [[988.0, 1319.0], 0.14, "sq", 0.2, 1.0],
		"win": [[523.0, 659.0, 784.0, 1047.0], 0.36, "sq", 0.2, 1.0],
		"level": [[523.0, 659.0, 784.0, 1047.0, 1319.0, 1568.0], 0.55, "tri", 0.4, 1.0],
		"shot": [[3000.0], 0.05, "noise", 0.12, 0.3],
		"zap": [[6000.0], 0.12, "noise", 0.16, 1.0],
		"hit": [[1500.0], 0.04, "noise", 0.14, 0.5],
		"boom": [[900.0], 0.4, "noise", 0.4, 0.15],
		"hurt": [[160.0], 0.16, "sq", 0.25, 0.6],
		"bad": [[330.0, 220.0], 0.22, "sq", 0.2, 1.0],
		"wave": [[392.0, 523.0, 659.0], 0.4, "tri", 0.4, 1.0],
		"melt": [[200.0], 0.25, "sq", 0.2, 4.0],
		"heal": [[660.0, 880.0], 0.12, "tri", 0.18, 1.0],
		"lose": [[392.0, 330.0, 262.0, 196.0], 0.9, "tri", 0.4, 1.0],
		"lever": [[200.0, 140.0], 0.2, "sq", 0.22, 0.7],
		"skill": [[440.0, 660.0, 990.0], 0.28, "sq", 0.22, 1.25],
	}
	for k in spec:
		var s: Array = spec[k]
		sounds[k] = gen_sound(s[0], s[1], s[2], s[3], s[4])
	for i in 14:
		var pl := AudioStreamPlayer.new()
		pl.volume_db = -8.0
		add_child(pl)
		players.append(pl)


func gen_sound(freqs: Array, dur: float, typ: String, vol: float, slide: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	var hold := 0.0
	var g := RandomNumberGenerator.new()
	g.seed = 99
	var hold_n := 0
	for i in n:
		var tt := float(i) / n
		var seg := mini(int(tt * freqs.size()), freqs.size() - 1)
		var f: float = freqs[seg] * lerpf(1.0, slide, tt)
		phase += f / rate
		var v := 0.0
		match typ:
			"sq":
				v = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
			"tri":
				v = absf(fmod(phase, 1.0) * 4.0 - 2.0) - 1.0
			"noise":
				hold_n -= 1
				if hold_n <= 0:
					hold = g.randf() * 2.0 - 1.0
					hold_n = maxi(1, int(rate / maxf(f, 1.0)))
				v = hold
		var env := minf(1.0, i / (rate * 0.004)) * pow(1.0 - tt, 2.0)
		data.encode_s16(i * 2, int(clampf(v * env * vol, -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.stereo = false
	s.data = data
	return s


func sfx(k: String) -> void:
	if muted or int(settings.sfx) == 0 or not sounds.has(k):
		return
	if sound_cd.get(k, 0.0) > 0.0:
		return
	sound_cd[k] = 0.05 if k in ["shot", "hit", "zap", "heal"] else 0.02
	var pl: AudioStreamPlayer = players[player_i]
	player_i = (player_i + 1) % players.size()
	pl.stream = sounds[k]
	pl.play()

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
