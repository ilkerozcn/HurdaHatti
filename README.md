<div align="center">

# 🚂 HURDA HATTI

**Slot makinesinden robot çek, onları birbirine emdirip güçlendir, hurda treninle üç bölgeyi aşıp Hurda Lordlarını devir.**

Godot 4.7 ile yazılmış, tamamen kodla çizilmiş piksel sanatlı bir robot arena roguelite'ı.

![Godot 4.7](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)
![GDScript](https://img.shields.io/badge/GDScript-%E2%9C%93-6e9bd1)
![Dil](https://img.shields.io/badge/dil-T%C3%BCrk%C3%A7e-e30a17)
![Tür](https://img.shields.io/badge/t%C3%BCr-roguelite%20%C2%B7%20auto--battler-ff9a2a)

<img src="docs/gorseller/01_menu.png" alt="Hurda Hattı ana menü" width="820">

</div>

---

## 🎮 Oyun nedir?

Hurda Hattı'nda paslı bir lokomotifin makinistisin. Vagonunda bir **hurda makinesi** var: kolu çekersin, 3x3 makarada aynı sınıftan üç sembol yan yana gelirse o sınıftan bir robot doğar. Robotlarını sahaya dizersin, savaş başlayınca iki ordu arenada çarpışır. Robotların düşerse hasarı lokomotif alır; lokomotif biterse koşu biter.

<div align="center">
<img src="docs/gorseller/06_battle.png" alt="Arena savaşı" width="820">
<br><sub>Solda hurda makinesi, sağda yandan görünüm arena: lokomotifin önünde iki ordu çarpışıyor.</sub>
</div>

### Temel döngü

| | |
|---|---|
| 🎰 **Çevir** | 3x3 makinede 8 hat. Aynı 3 sembol = robot. **Tekme** ile bir sütunu kaydırıp şansını zorla. |
| 🧲 **Emdir** | Robotu robotun üstüne bırak, emsin. **Sv.1-10** arası güçlenir. |
| ⬆️ **Terfi** | Sv.3'te iki daldan birini ya da **hibrit** aşıyı seç (ör. Tesla emen Kalkan → *Şoklu Kalkan*). Sv.7'de **son form**. |
| ⚔️ **Savaş** | Robotlar otomatik dövüşür, enerjisi dolan yeteneğini kullanır. Sen **Makinist** olarak buharı harcarsın: Buhar Patlaması, Hurda Yağmuru, Acil Tamir. |
| 🗺️ **Yolculuk** | Dallanan demiryolu haritasında sıradaki istasyonu sen seçersin. |

## 🚂 Yolculuk

Üç bölge, her birinin sonunda bir **Hurda Lordu**: Hurdalık → Döküm Fabrikası → Buzul Deposu.

<div align="center">
<img src="docs/gorseller/16_map.png" alt="Demiryolu haritası" width="820">
</div>

- **İstasyonlar:** Savaş · Elit (zor, ödülü vagon) · Pazar · Olay · Maden · Tamir · Lord
- **16 vagon:** Kural bozan parçalar. Kömür, Zırhlı, Tesla, Kumarhane, Top, Yedek Lokomotif... Arenada lokomotifin arkasında görünürler.
- **5 marka:** Sahada aynı markadan 2/4/6 robot olunca yeni kurallar açılır.
- **Tehlike 0-5**, **Atölye** (kalıcı geliştirmeler) ve **Kodeks**.

<div align="center">
<img src="docs/gorseller/18_lord.png" alt="Hurda Lordu savaşı" width="820">
<br><sub>Döküm Fabrikası'nın lordu Erimiş Kral sahnede.</sub>
</div>

<table>
<tr>
<td><img src="docs/gorseller/11_branch.png" alt="Terfi seçimi"></td>
<td><img src="docs/gorseller/17_wagon.png" alt="Vagon seçimi"></td>
</tr>
<tr>
<td align="center"><sub>Terfi: iki dal ya da hibrit</sub></td>
<td align="center"><sub>Elit savaş sonrası vagon seçimi</sub></td>
</tr>
</table>

## 🤖 Robotlar

9 sınıf. Her birinin temel formu, 2 dalı ve her dalın 2 kademesi var. Son formlar altın süslüdür.

<div align="center">
<img src="docs/gorseller/robotlar.png" alt="9 sınıf, her biri 5 form" width="640">
<br><sub>Soldan sağa: temel · 1. dal kademe 1-2 · 2. dal kademe 1-2</sub>
</div>

| Sınıf | Rol | Dallar |
|---|---|---|
| 🛡️ **Kalkan** | Ön safı tutar, düşmanı üstüne çeker | Sur → Kale · Diken → Kirpi |
| 🎯 **Nişancı** | Uzaktaki tek hedefe ateş eder | Keskin → Avcı · Seri → Makineli |
| 🪚 **Kesici** | Yüksek hasarlı yakın dövüşçü | Kasırga → Tayfun · Cellat → İnfazcı |
| ⚡ **Tesla** | Yıldırımı düşmanlar arasında sektirir | Fırtına → Yıldırım · Şok → Felç |
| 🏍️ **Akıncı** | Çok hızlı, bütün sahada avlanır | Gölge → Hayalet · Yağmacı → Korsan |
| 🔧 **Tamirci** | En hasarlı robotu onarır | Hücre → Bariyer · Aşırı Yük → Çekirdek |
| 💣 **Topçu** | Kavisli havan, alan hasarı | Havan → Volkan · Kuşatma → Yıkıcı |
| 🏗️ **Mühendis** | Sahaya taret kurar | Kule Ustası → Kale Mimarı · Mayıncı → Yıkım Uzmanı |
| 🛸 **Dron Ustası** | Saldırı dronları yönetir | Sürü → Kovan Zihni · Avcı Dronu → Yırtıcı |

Her robotun 15 animasyon karesi var: bekleme, yürüme, hazırlık, vuruş, iz, toparlanma, yetenek ve hasar.

<div align="center">
<img src="docs/gorseller/animasyon.png" alt="Animasyon kareleri" width="640">
</div>

## 👾 Düşmanlar

Paslı hurda yaratıkları: 16 düşman ve 3 Hurda Lordu.

<div align="center">
<img src="docs/gorseller/dusmanlar.png" alt="Düşmanlar ve bosslar" width="640">
</div>

## 🎨 Tamamen kodla çizilmiş piksel sanat

Oyundaki bütün karakterler kodla üretilir; hazır sprite dosyası yok.

- Parçalar ([`kod/sprite_veri.gd`](kod/sprite_veri.gd)) elle tasarlanmış **piksel ızgaralarıdır**. Her harf bir malzemeyi (sınıf rengi, çelik, pas, altın, ışık...) ya da bir rampa tonunu temsil eder.
- Her renk **5 tonlu bir rampaya** açılır: gölgeler maviye/mora, ışıklar sarıya kayar.
- Büyük harfli bölgeler otomatik **hacim gölgesi** alır (sol üstten ışık + parlama pikseli).
- **Seçici kontur:** kenarlar rengin kendi koyu tonuyla, parçalar arasında koyu bir çizgi, dışta ince bir hat.
- Robotlar 6 katmandan (sırt, iki bacak, gövde, kafa, silah) oluşur; animasyon kareleri bu katmanları kaydırıp döndürerek kurulur ([`kod/sprites.gd`](kod/sprites.gd)).

## ▶️ Çalıştırma

1. [Godot 4.7](https://godotengine.org/download) indir.
2. `project.godot` dosyasını Godot'ta aç (Import) ve **F5**'e bas.

Komut satırından:

```powershell
Godot_v4.7.2-stable_win64.exe --path .
```

### Kısayollar

| Tuş | İş |
|---|---|
| `Boşluk` | Çevir / topla / durdur |
| `1` `2` `3` | Tekme (hazırlıkta) · Makinist yeteneği (savaşta) |
| `E` | Emme modu |
| `Enter` | Savaşı başlat |
| `F` | Hız |
| `M` | Ses |
| `Esc` | Menü |

## 🧪 Testler

Oyunun kendi içinde botlu testleri var:

```powershell
python araclar/toplu_test.py 18                      # autotest botu 18 koşu oynar, özet çıkarır
Godot --headless --path . -- --skilltest             # 9 sınıf × tüm terfi yolları × kademe
Godot --headless --path . -- --brandtest             # her marka × 2/4/6 robot
Godot --headless --path . -- --maptest               # 500 harita: ulaşılabilirlik
Godot --headless --path . -- --wagontest             # 16 vagonun kuralları
Godot --path . -- --shots=<klasör>                   # menüden lord savaşına ekran görüntüleri
```

## 🗂️ Kod yapısı

`game.gd` sadece giriş noktası; asıl kod `kod/` klasöründe. Dosyalar bir **kalıtım zinciri** oluşturur, her biri bir alttakini `extends` eder:

```
veri → durum → ses → gorsel → robotlar → makine → pazar → harita → kosu →
savas_temel → yetenekler → makinist → savas → cizim_saha → cizim_hud →
cizim_harita → cizim_ekran → girdi → otomatik → game
```

Ayrıntılar için [`BASLAT.txt`](BASLAT.txt).

## 📜 Emeği geçenler

- Yazı tipi: [Pixelify Sans](https://fonts.google.com/specimen/Pixelify+Sans) — SIL Open Font License ([`fonts/OFL.txt`](fonts/OFL.txt))
- [Kenney](https://kenney.nl) RTS Pack: Sci-Fi — CC0

---

<div align="center">

**Hurda Hattı** · yapan [**@ilkerozcn**](https://github.com/ilkerozcn) 🔩

<sub>Paslı ama çalışıyor.</sub>

</div>
