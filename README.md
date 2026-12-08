# 🔥 Emberlog

💀 **Soulslike oyunlar için ölüm sayacı ve boss hedef listesi (OBS / Streamlabs overlay)**
💀 **Death counter and boss checklist overlay for Soulslike games (OBS / Streamlabs)**

🇹🇷 [Türkçe](#-türkçe) · 🇬🇧 [English](#-english)

🎮 Desteklenen oyunlar / Supported games: Dark Souls (Prepare to Die & Remastered), Dark Souls II (Vanilla & SotFS), Dark Souls III, Sekiro, Elden Ring

![Emberlog kontrol paneli](docs/screenshots/panel.png)

---

## 🇹🇷 Türkçe

### 🤔 Bu ne?

Emberlog, Soulslike oyunları yayında oynayanlar için hazırlanmış bir ölüm sayacı ve boss takip aracıdır. Ölümleri elle saymaya gerek kalmadan her şeyi otomatik olarak takip eder ve OBS / Streamlabs yayınına şık bir overlay olarak yansıtır. Windows'ta çalışır:

- 🧠 Ölüm sayısını **doğrudan oyunun belleğinden** okur ve her boss için ayrı ayrı sayar.
- 📺 Yayına iki **Browser Source** eklenir: biri ölüm sayacı, diğeri boss hedef listesi.
- 🎛️ Boss listesi, temalar, kısayollar ve ayarlar tarayıcıda açılan bir **kontrol panelinden** yönetilir.
- 👁️ İsteğe bağlı olarak ekrandaki boss adını **Windows'un yerleşik OCR'ı** ile okur ve o anki bossu otomatik seçer.
- 📊 En çok öldüren bosslar ve her yayındaki ölüm sayıları **İstatistik** sekmesinde görülür.
- 🏁 Yayın sonunda tek tıkla bir **yayın özeti kartı** oluşturulur; PNG olarak indirilip Discord'a ya da Twitter'a paylaşılabilir.
- 🌐 Arayüz **Türkçe ve İngilizce** destekler. Sağ üstteki TR | EN düğmesi panel, widget ve boss listesini birlikte değiştirir.

✅ Kurulum ya da ek program gerektirmez. Windows ile birlikte gelen PowerShell üzerinde çalışır.

### 📸 Ekran görüntüleri

**🏁 Yayın sonu özeti kartı:** yayın bitince tek tıkla PNG olarak indirilebilir

![Yayın sonu özeti](docs/screenshots/ozet.png)

**📊 İstatistik sekmesi:** en çok öldüren bosslar, oyunlara göre ölümler ve yayın geçmişi

![İstatistik sekmesi](docs/screenshots/istatistik.png)

**📺 OBS linkleri:** seçenekler işaretlendikçe link otomatik oluşur, yanında canlı önizleme gösterilir

![OBS linkleri](docs/screenshots/obs.png)

> Ekran görüntülerindeki bosslar ve sayılar örnek veri.

### 🎯 Özellikler

| Alan | Ayrıntı |
|---|---|
| 💀 Ölüm sayacı | Üç mod: *Boss'tan boss'a* (her bossta sıfırlanır), *Yayın toplamı*, *Oyun toplamı*. Hatalı sayım +1 / −1 ile düzeltilebilir. |
| 📜 Boss listesi | Elle ekleme, 5 oyun için hazır boss şablonları (ana oyun + DLC), arama ve filtre, sürükle-bırak sıralama, durum işaretleri (Şu an / Kesildi / Başarısız), her boss için ölüm ve süre kaydı. |
| 📊 İstatistik | Toplam boss ölümü, kesilen boss sayısı, boss başına ortalama ölüm, bosslarda geçen süre, en çok öldüren bosslar, oyunlara göre ölümler ve son yayınların grafiği. |
| 🏁 Yayın sonu özeti | Yayındaki ölümler, kesilen bosslar ve her birindeki ölüm sayısı, yayın süresi ve en zorlu boss tek bir kartta. PNG olarak indirilebilir ya da metin olarak kopyalanabilir. |
| 🌐 Dil | Türkçe / İngilizce. Seçilen dil OBS'teki widget'a ve boss listesine de yansır. |
| ⌨️ Kısayollar | Oyun içindeyken de çalışan global kısayollar (varsayılan F7–F10). Panelden değiştirilebilir, Ctrl/Shift/Alt kombinasyonları desteklenir. |
| 🎨 Temalar | Her oyun grubu için ayrı tema (Dark Souls / Sekiro / Elden Ring), toplam 19 tema ve canlı önizleme. Oyun açıldığında o oyunun teması yayına otomatik geçer. |
| 👁️ Otomatik boss tanıma | Can barının üstündeki boss adını OCR ile okur ve listeyle bulanık eşleştirme yapar. Deneysel olarak "Victory Achieved" gibi yazıları algılayınca bossu kesildi olarak işaretler. Ekran görüntüleri diske kaydedilmez. |
| 💾 Yedekleme | Boss listesi, ölüm sayıları ve süreler JSON olarak dışa/içe aktarılabilir. |

### ⚙️ Nasıl çalışır?

```mermaid
flowchart LR
    Oyun[Oyun süreci] -- ReadProcessMemory --> PS[BossSayac.ps1]
    Ekran[Ekran / pencere] -- GDI veya DXGI yakalama + Windows OCR --> PS
    Klavye[Global kısayollar] -- GetAsyncKeyState --> PS
    PS -- HttpListener localhost:8787 --> Panel[panel.html]
    PS --> Widget[widget.html]
    PS --> Liste[hedefler.html]
    Widget --> OBS[OBS Browser Source]
    Liste --> OBS
    PS <--> Durum[(sayac_durum.json)]
```

1. `BossSayac.ps1` açık olan oyunu süreç adından bulur ve ölüm sayısını bilinen bellek adreslerinden (pointer zinciri) **yalnızca okur**. Oyuna hiçbir şey yazmaz, enjeksiyon yapmaz.
2. Aynı betik `http://localhost:8787` üzerinde küçük bir HTTP sunucusu açar. Panel ve widget'lar durumu buradan JSON olarak alır.
3. Otomatik tanıma açıksa ayrı bir iş parçacığında (runspace) ekranın boss adı şeridini yakalar, gri tonlama ve kontrastla hazırlar ve Windows OCR'a verir. Boss görünmüyorken okuma aralığını uzatır, değişmeyen karelerde OCR'ı atlar; böylece sistemi yormaz.
4. Her şey `sayac_durum.json` dosyasına kaydedilir: boss listesi, ölümler, bossların kesildiği zamanlar ve biten yayınların özeti. Program kapatılıp açıldığında hiçbir veri kaybolmaz.

### 🛠️ Teknolojiler

| Katman | Teknoloji |
|---|---|
| Arka uç | Windows PowerShell 5.1 (`BossSayac.ps1`) |
| Yerel kod | PowerShell'in içine `Add-Type` ile gömülü C# |
| Bellek okuma | Win32 `OpenProcess` / `ReadProcessMemory` (kernel32) |
| Kısayollar | Win32 `GetAsyncKeyState` (user32) |
| Ekran yakalama | GDI+ `Graphics.CopyFromScreen`; deneysel tam ekran için DXGI Desktop Duplication (D3D11) |
| Yazı tanıma | `Windows.Media.Ocr` (Windows'un kendi OCR motoru, WinRT) |
| Sunucu | .NET `System.Net.HttpListener` (sadece `localhost`) |
| Arayüz | Düz HTML + CSS + JavaScript (framework yok, derleme adımı yok) |
| Yayın özeti kartı | HTML Canvas (PNG tarayıcıda oluşturuluyor) |
| Yazı tipleri | Google Fonts (Inter, Cinzel ve tema yazı tipleri) |
| Başlatıcı | `Baslat.bat` |

Harici paket, npm, Python ya da .NET SDK kurulumu gerekmez.

### 📁 Dosyalar

| Dosya | Görevi |
|---|---|
| `BossSayac.ps1` | Ana program: bellek okuma, OCR, kısayollar, HTTP sunucu, durum kaydı |
| `Baslat.bat` | Programı tek tıkla başlatır |
| `panel.html` | Kontrol paneli (F10) |
| `widget.html` | Yayın için ölüm sayacı widget'ı |
| `hedefler.html` | Yayın için boss hedef listesi |
| `dil.js` | Türkçe / İngilizce çeviriler |
| `tema.css` | Widget ve liste temaları |
| `logo.svg` | Logo |
| `OKUBENI.txt` | Ayrıntılı Türkçe kullanım kılavuzu |
| `README_EN.txt` | Ayrıntılı İngilizce kullanım kılavuzu |

### 📋 Gereksinimler

- 🪟 Windows 10 / 11
- 💻 Windows PowerShell 5.1 (Windows'la birlikte geliyor)
- 🔤 Otomatik tanıma için Windows'ta **İngilizce** OCR dil paketi yüklü ve oyun dili İngilizce olmalıdır

### 🚀 Kurulum ve kullanım

1. Depoyu indir (Code → Download ZIP) ve bir klasöre çıkar. Çıkarmadan önce ZIP'e sağ tıkla → Özellikler → *Engellemeyi kaldır*.
2. Oyunu aç ve karakterinle gir.
3. `Baslat.bat`'a çift tıkla. Açılan pencere yayın boyunca açık kalsın.
4. OBS'e iki Browser Source ekle:
   - Ölüm sayacı: `http://localhost:8787/widget` (500 × 200)
   - Boss listesi: `http://localhost:8787/hedefler` (450 × 500)
5. Panel için F10'a bas ya da `http://localhost:8787/panel` adresini aç.
6. Yayın bitince **İstatistik → Yayın sonu özeti** ile kartını al, sonra **↺ Yayın sıfırla** ile yeni yayına geç. Biten yayın yayın geçmişine kaydediliyor.

⌨️ Varsayılan kısayollar: **F9** boss kesildi · **F8** +1 · **F7** −1 · **F10** panel

URL parametreleri ve diğer ayrıntılar [OKUBENI.txt](OKUBENI.txt) dosyasında.

### ⚠️ Bilinen sınırlamalar

- Bellek adresleri oyunun sürümüne bağlıdır. Oyun yama alırsa okuma durabilir; bu durumda panelde "Oyun bekleniyor" yazar ve "Elle sayım" ile devam edilebilir.
- **Elden Ring:** Easy Anti-Cheat açıkken program belleği bilinçli olarak okumaz. Oyun EAC kapalı (çevrimdışı) başlatılmalıdır.
- Oyun bulunuyor ama okunamıyorsa `Baslat.bat` yönetici olarak çalıştırılmalıdır.
- Otomatik tanıma en iyi "Kenarlıksız pencere" modunda çalışır. Gerçek tam ekran için deneysel DXGI yakalamanın açılması gerekir.
- Yalnızca Windows'ta çalışır.

### 🙏 Teşekkür

Ölüm sayısının bellek adresleri [quidrex/DSDeaths](https://github.com/quidrex/DSDeaths) projesinden alınmıştır, emeği geçenlere teşekkürler.

ℹ️ Bu projenin FromSoftware ya da Bandai Namco ile bir bağlantısı yoktur. Oyun adları sahiplerinin ticari markalarıdır.

---

## 🇬🇧 English

### 🤔 What is it?

Emberlog is a death counter and boss tracker built for streamers playing Soulslike games. It tracks everything automatically, with no manual counting, and shows it on stream as a clean OBS / Streamlabs overlay. It runs on Windows:

- 🧠 Reads the death count **straight from the game's memory** and tracks deaths per boss.
- 📺 Adds two **Browser Sources** to your stream: a death counter and a boss checklist.
- 🎛️ Manage the boss list, themes, hotkeys and settings from a **control panel** in the browser.
- 👁️ Optionally reads the boss name on screen with **Windows' built-in OCR** and picks the current boss automatically.
- 📊 The **Stats** tab shows the deadliest bosses and how many deaths each stream had.
- 🏁 Generates an **end-of-stream summary card** in one click, ready to share as a PNG on Discord or Twitter.
- 🌐 The UI is available in **English and Turkish**. The TR | EN toggle in the top right switches the panel, widget and boss list together.

✅ No installation, no extra downloads. Runs on the PowerShell that ships with Windows.

### 📸 Screenshots

**🏁 End-of-stream summary card**

![End-of-stream summary](docs/screenshots/ozet-en.png)

**🎛️ Control panel:** counter, counter modes, the current boss and the boss list

![Control panel](docs/screenshots/panel-en.png)

**📊 Stats tab:** deadliest bosses, deaths by game and stream history

![Stats tab](docs/screenshots/istatistik-en.png)

**📺 OBS links:** pick the options and the link is built automatically, with a live preview next to it

![OBS links](docs/screenshots/obs-en.png)

> The bosses and numbers in the screenshots are sample data.

### 🎯 Features

| Area | Details |
|---|---|
| 💀 Death counter | Three modes: *Per boss* (resets on each boss), *Stream total*, *Game total*. Fix a wrong count with +1 / −1. |
| 📜 Boss list | Manual entry, ready-made boss templates for 5 games (base game + DLC), search and filter, drag-and-drop ordering, status marks (Current / Defeated / Failed), per-boss deaths and time. |
| 📊 Stats | Total boss deaths, bosses defeated, average deaths per boss, time spent on bosses, deadliest bosses, deaths by game and a chart of recent streams. |
| 🏁 End-of-stream summary | Stream deaths, the bosses defeated and the deaths on each, stream length and the toughest boss on one card. Download as PNG or copy as text. |
| 🌐 Language | English / Turkish. The chosen language also applies to the OBS widget and boss list. |
| ⌨️ Hotkeys | Global hotkeys that work in-game (defaults F7–F10), rebindable from the panel, Ctrl/Shift/Alt combos supported. |
| 🎨 Themes | A separate theme per game group (Dark Souls / Sekiro / Elden Ring), 19 themes in total with live preview. The matching theme goes live by itself when a game starts. |
| 👁️ Auto boss detection | Reads the boss name above the health bar via OCR and fuzzy-matches it against the list. Experimental: marks a boss as defeated when it sees text like "Victory Achieved". Screenshots are never written to disk. |
| 💾 Backup | Export/import the boss list, death counts and times as JSON. |

### ⚙️ How it works

```mermaid
flowchart LR
    Game[Game process] -- ReadProcessMemory --> PS[BossSayac.ps1]
    Screen[Screen / window] -- GDI or DXGI capture + Windows OCR --> PS
    Keys[Global hotkeys] -- GetAsyncKeyState --> PS
    PS -- HttpListener localhost:8787 --> Panel[panel.html]
    PS --> Widget[widget.html]
    PS --> List[hedefler.html]
    Widget --> OBS[OBS Browser Source]
    List --> OBS
    PS <--> State[(sayac_durum.json)]
```

1. `BossSayac.ps1` finds the running game by process name and **only reads** the death count from known memory addresses (pointer chains). It never writes to the game or injects anything.
2. The same script starts a small HTTP server on `http://localhost:8787`; the panel and widgets get their state from it as JSON.
3. When auto detection is on, a separate runspace captures the boss name strip, preprocesses it (grayscale/contrast) and hands it to Windows OCR. It reads less often while no boss is visible and skips OCR on unchanged frames, so it stays light on your PC.
4. Everything is saved to `sayac_durum.json`: the boss list, deaths, when each boss was beaten and summaries of finished streams. Nothing is lost when you restart.

### 🛠️ Tech stack

| Layer | Technology |
|---|---|
| Backend | Windows PowerShell 5.1 (`BossSayac.ps1`) |
| Native code | C# embedded in PowerShell via `Add-Type` |
| Memory reading | Win32 `OpenProcess` / `ReadProcessMemory` (kernel32) |
| Hotkeys | Win32 `GetAsyncKeyState` (user32) |
| Screen capture | GDI+ `Graphics.CopyFromScreen`; DXGI Desktop Duplication (D3D11) for experimental fullscreen capture |
| Text recognition | `Windows.Media.Ocr` (Windows' built-in OCR engine, WinRT) |
| Server | .NET `System.Net.HttpListener` (`localhost` only) |
| UI | Plain HTML + CSS + JavaScript (no framework, no build step) |
| Summary card | HTML Canvas (the PNG is rendered in the browser) |
| Fonts | Google Fonts (Inter, Cinzel and theme fonts) |
| Launcher | `Baslat.bat` |

No packages, npm, Python or .NET SDK needed.

### 📁 Files

| File | What it does |
|---|---|
| `BossSayac.ps1` | Main program: memory reading, OCR, hotkeys, HTTP server, state |
| `Baslat.bat` | One-click launcher |
| `panel.html` | Control panel (F10) |
| `widget.html` | Death counter widget for the stream |
| `hedefler.html` | Boss checklist for the stream |
| `dil.js` | English / Turkish translations |
| `tema.css` | Widget and list themes |
| `logo.svg` | Logo |
| `OKUBENI.txt` | Detailed user guide (Turkish) |
| `README_EN.txt` | Detailed user guide (English) |

### 📋 Requirements

- 🪟 Windows 10 / 11
- 💻 Windows PowerShell 5.1 (included with Windows)
- 🔤 For auto detection: the **English** OCR language pack in Windows, and the game set to English

### 🚀 Setup and usage

1. Download the repo (Code → Download ZIP) and extract it. Before extracting, right-click the ZIP → Properties → *Unblock*.
2. Start the game and load your character.
3. Double-click `Baslat.bat`. Keep its window open while you stream.
4. Add two Browser Sources in OBS:
   - Death counter: `http://localhost:8787/widget` (500 × 200)
   - Boss list: `http://localhost:8787/hedefler` (450 × 500)
5. Press F10 or open `http://localhost:8787/panel` for the control panel, and switch to **EN** in the top right.
6. When the stream ends, grab your card from **Stats → End-of-stream summary**, then hit **↺ Reset stream** to start a new one. The finished stream is saved to the stream history.

⌨️ Default hotkeys: **F9** boss defeated · **F8** +1 · **F7** −1 · **F10** panel

See [README_EN.txt](README_EN.txt) for URL parameters and more details.

### ⚠️ Known limitations

- Memory addresses depend on the game version. A patch can break reading; the panel then shows "Waiting for game" and you can keep going with "Manual counting".
- **Elden Ring:** the tool deliberately doesn't read memory while Easy Anti-Cheat is running. Start the game with EAC disabled (offline).
- If the game is found but can't be read, run `Baslat.bat` as administrator.
- Auto detection works best in borderless window mode; true fullscreen needs the experimental DXGI capture.
- Windows only.

### 🙏 Credits

The death count memory addresses come from [quidrex/DSDeaths](https://github.com/quidrex/DSDeaths), big thanks.

ℹ️ This project is not affiliated with FromSoftware or Bandai Namco. Game titles are trademarks of their respective owners.
