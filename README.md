# 🔥 Emberlog

💀 **Soulslike oyunlar için ölüm sayacı ve boss hedef listesi (OBS / Streamlabs overlay)**
💀 **Death counter and boss checklist overlay for Soulslike games (OBS / Streamlabs)**

🇹🇷 [Türkçe](#-türkçe) · 🇬🇧 [English](#-english)

🎮 Desteklenen oyunlar / Supported games: Dark Souls (Prepare to Die & Remastered), Dark Souls II (Vanilla & SotFS), Dark Souls III, Sekiro, Elden Ring

![Emberlog yayın özeti](docs/screenshots/ozet.png)

---

## 🇹🇷 Türkçe

### 🤔 Bu ne?

Soulslike oyunları yayında oynarken kaç kere öldüğümü elle saymaktan sıkıldım, sonra da bunu yaptım. Emberlog Windows'ta çalışan küçük bir araç:

- 🧠 Ölüm sayısını **direkt oyunun belleğinden** okuyor ve her boss için ayrı sayıyor.
- 📺 Yayına iki **Browser Source** ekliyorsun: biri ölüm sayacı, diğeri boss hedef listesi.
- 🎛️ Boss listesini, temaları, kısayolları ve ayarları tarayıcıda açılan bir **kontrol panelinden** yönetiyorum.
- 👁️ İstersen ekrandaki boss adını **Windows'un kendi OCR'ıyla** okuyup o anki bossu kendisi seçiyor.
- 📊 Hangi boss beni kaç kere öldürmüş, hangi yayında kaç ölüm vermişim, hepsini **istatistik** sekmesinde görüyorum.
- 🏁 Yayının sonunda tek tıkla bir **yayın özeti kartı** çıkarıyorum; PNG olarak indirip Discord'a ya da Twitter'a atıyorum.
- 🌐 Arayüz **Türkçe ve İngilizce**. Sağ üstteki TR | EN düğmesiyle panel, widget ve boss listesi birlikte değişiyor.

✅ Kurulum yok, ek program yok. Windows'ta zaten olan PowerShell ile çalışıyor.

### 📸 Ekran görüntüleri

**🎛️ Kontrol paneli:** sayaç, sayaç modları, şu an savaştığım boss ve boss listesi

![Kontrol paneli](docs/screenshots/panel.png)

**📊 İstatistik sekmesi:** en çok öldüren bosslar, oyunlara göre ölümler ve yayın geçmişi

![İstatistik sekmesi](docs/screenshots/istatistik.png)

**📺 OBS linkleri:** seçenekleri işaretliyorum, link kendiliğinden oluşuyor, yanında da canlı önizlemesi var

![OBS linkleri](docs/screenshots/obs.png)

> Ekran görüntülerindeki bosslar ve sayılar örnek veri.

### 🎯 Özellikler

| Alan | Ayrıntı |
|---|---|
| 💀 Ölüm sayacı | Üç mod var: *Boss'tan boss'a* (her boss'ta sıfırlanıyor), *Yayın toplamı*, *Oyun toplamı*. Yanlış sayarsa +1 / −1 ile düzeltiyorum. |
| 📜 Boss listesi | Elle ekleme, 5 oyun için hazır boss şablonları (ana oyun + DLC), arama ve filtre, sürükle-bırak sıralama, durum işaretleri (Şu an / Kesildi / Başarısız), her boss için ölüm ve süre kaydı. |
| 📊 İstatistik | Toplam boss ölümü, kesilen boss sayısı, boss başına ortalama ölüm, bosslarda geçen süre, en çok öldüren bosslar, oyunlara göre ölümler ve son yayınların grafiği. |
| 🏁 Yayın sonu özeti | Yayındaki ölümler, kesilen bosslar ve her birinde kaç kere öldüğüm, yayın süresi ve en zorlu boss tek bir kartta. PNG olarak indiriliyor ya da metin olarak kopyalanıyor. |
| 🌐 Dil | Türkçe / İngilizce. Seçtiğim dil OBS'teki widget'a ve boss listesine de geçiyor. |
| ⌨️ Kısayollar | Oyunun içindeyken de çalışan global kısayollar (varsayılan F7–F10). Panelden değiştirilebiliyor, Ctrl/Shift/Alt kombinasyonları da oluyor. |
| 🎨 Temalar | Her oyun grubu için ayrı tema (Dark Souls / Sekiro / Elden Ring), toplam 19 tema ve canlı önizleme. Oyunu açınca o oyunun teması yayına kendisi geliyor. |
| 👁️ Otomatik boss tanıma | Can barının üstündeki boss adını OCR ile okuyup listeyle bulanık eşleştirme yapıyor. Deneysel olarak "Victory Achieved" gibi yazıları görünce bossu kesildi diye işaretliyor. Ekran görüntüleri diske kaydedilmiyor. |
| 💾 Yedekleme | Boss listesini, ölüm sayılarını ve süreleri JSON olarak dışa/içe aktarabiliyorum. |

### ⚙️ Nasıl çalışıyor?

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

1. `BossSayac.ps1` açık olan oyunu süreç adından buluyor ve ölüm sayısını bilinen bellek adreslerinden (pointer zinciri) **sadece okuyor**. Oyuna hiçbir şey yazmıyor, enjeksiyon yapmıyor.
2. Aynı betik `http://localhost:8787` üzerinde küçük bir HTTP sunucusu açıyor. Panel ve widget'lar durumu buradan JSON olarak alıyor.
3. Otomatik tanıma açıksa ayrı bir iş parçacığında (runspace) ekranın boss adı şeridini yakalayıp gri tonlama ve kontrastla hazırlıyor, sonra Windows OCR'a veriyor. Boss görünmüyorken okuma aralığını uzatıyor, değişmeyen karelerde OCR'ı atlıyor; yani bilgisayarı yormuyor.
4. Her şey `sayac_durum.json` dosyasına kaydediliyor: boss listesi, ölümler, bossların kesildiği zamanlar ve biten yayınların özeti. Programı kapatıp açınca hiçbir şey kaybolmuyor.

### 🛠️ Kullandığım teknolojiler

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

Harici paket, npm, Python ya da .NET SDK kurmana gerek yok.

### 📁 Dosyalar

| Dosya | Ne işe yarıyor |
|---|---|
| `BossSayac.ps1` | Ana program: bellek okuma, OCR, kısayollar, HTTP sunucu, durum kaydı |
| `Baslat.bat` | Programı tek tıkla başlatıyor |
| `panel.html` | Kontrol paneli (F10) |
| `widget.html` | Yayın için ölüm sayacı widget'ı |
| `hedefler.html` | Yayın için boss hedef listesi |
| `dil.js` | Türkçe / İngilizce çeviriler |
| `tema.css` | Widget ve liste temaları |
| `logo.svg` | Logo |
| `OKUBENI.txt` | Ayrıntılı Türkçe kullanım kılavuzu |

### 📋 Gereksinimler

- 🪟 Windows 10 / 11
- 💻 Windows PowerShell 5.1 (Windows'la birlikte geliyor)
- 🔤 Otomatik tanıma için Windows'ta **İngilizce** OCR dil paketi olmalı ve oyunun dili İngilizce olmalı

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

- Bellek adresleri oyunun sürümüne bağlı. Oyun yama alırsa okuma durabilir; o zaman panelde "Oyun bekleniyor" yazıyor ve "Elle sayım" ile devam edebiliyorsun.
- **Elden Ring:** Easy Anti-Cheat açıkken program belleği bilerek okumuyor. Oyunu EAC kapalı (çevrimdışı) başlatman lazım.
- Oyun bulunuyor ama okunamıyorsa `Baslat.bat`'ı yönetici olarak çalıştır.
- Otomatik tanıma en iyi "Kenarlıksız pencere" modunda çalışıyor. Gerçek tam ekran için deneysel DXGI yakalamayı açman gerekiyor.
- Sadece Windows'ta çalışıyor.

### 🙏 Teşekkür

Ölüm sayısının bellek adreslerini [quidrex/DSDeaths](https://github.com/quidrex/DSDeaths) projesinden aldım, emeğine sağlık.

ℹ️ Bu projenin FromSoftware ya da Bandai Namco ile bir ilgisi yok. Oyun adları sahiplerinin ticari markaları.

---

## 🇬🇧 English

### 🤔 What is it?

I got tired of counting my deaths by hand while streaming Soulslike games, so I built this. Emberlog is a small Windows tool:

- 🧠 It reads the death count **straight from the game's memory** and tracks deaths per boss.
- 📺 You add two **Browser Sources** to your stream: a death counter and a boss checklist.
- 🎛️ I manage the boss list, themes, hotkeys and settings from a **control panel** in the browser.
- 👁️ Optionally it reads the boss name on screen with **Windows' built-in OCR** and picks the current boss by itself.
- 📊 The **Stats** tab shows which bosses killed me the most and how many deaths each stream had.
- 🏁 At the end of a stream I generate an **end-of-stream summary card** in one click and post the PNG to Discord or Twitter.
- 🌐 The UI is in **English and Turkish**. The TR | EN toggle in the top right switches the panel, widget and boss list together.

✅ No installation, no extra downloads. It runs on the PowerShell that ships with Windows.

### 📸 Screenshots

**🏁 End-of-stream summary card**

![End-of-stream summary](docs/screenshots/ozet-en.png)

**🎛️ Control panel:** counter, counter modes, the boss I'm fighting right now, and the boss list

![Control panel](docs/screenshots/panel-en.png)

**📊 Stats tab:** deadliest bosses, deaths by game and stream history

![Stats tab](docs/screenshots/istatistik-en.png)

**📺 OBS links:** pick the options, the link is built for you, with a live preview next to it

![OBS links](docs/screenshots/obs-en.png)

> The bosses and numbers in the screenshots are sample data.

### 🎯 Features

| Area | Details |
|---|---|
| 💀 Death counter | Three modes: *Per boss* (resets on each boss), *Stream total*, *Game total*. Fix a wrong count with +1 / −1. |
| 📜 Boss list | Manual entry, ready-made boss templates for 5 games (base game + DLC), search and filter, drag-and-drop ordering, status marks (Current / Defeated / Failed), per-boss deaths and time. |
| 📊 Stats | Total boss deaths, bosses defeated, average deaths per boss, time spent on bosses, deadliest bosses, deaths by game and a chart of recent streams. |
| 🏁 End-of-stream summary | Stream deaths, the bosses I beat and how many times I died to each, stream length and the toughest boss on one card. Download as PNG or copy as text. |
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

See [OKUBENI.txt](OKUBENI.txt) (Turkish) for URL parameters and more details.

### ⚠️ Known limitations

- Memory addresses depend on the game version. A patch can break reading; the panel then shows "Waiting for game" and you can keep going with "Manual counting".
- **Elden Ring:** the tool deliberately doesn't read memory while Easy Anti-Cheat is running. Start the game with EAC disabled (offline).
- If the game is found but can't be read, run `Baslat.bat` as administrator.
- Auto detection works best in borderless window mode; true fullscreen needs the experimental DXGI capture.
- Windows only.

### 🙏 Credits

The death count memory addresses come from [quidrex/DSDeaths](https://github.com/quidrex/DSDeaths), big thanks.

ℹ️ This project is not affiliated with FromSoftware or Bandai Namco. Game titles are trademarks of their respective owners.
