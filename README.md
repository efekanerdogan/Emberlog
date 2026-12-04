# 🔥 Emberlog

💀 **Soulslike oyunlar için ölüm sayacı ve boss hedef listesi (OBS / Streamlabs overlay)**
💀 **Death counter and boss checklist overlay for Soulslike games (OBS / Streamlabs)**

🇹🇷 [Türkçe](#-türkçe) · 🇬🇧 [English](#-english)

🎮 Desteklenen oyunlar / Supported games: Dark Souls (Prepare to Die & Remastered), Dark Souls II (Vanilla & SotFS), Dark Souls III, Sekiro, Elden Ring

---

## 🇹🇷 Türkçe

### 🤔 Ne işe yarar?

Emberlog, yayın yapan oyuncular için Windows'ta çalışan küçük bir araçtır:

- 🧠 Ölüm sayısını **doğrudan oyunun belleğinden** okur, boss başına ayrı sayar.
- 📺 Yayında iki **Browser Source** sunar: ölüm sayacı widget'ı ve boss hedef listesi.
- 🎛️ Tarayıcıda açılan bir **kontrol paneli** ile boss listesi, temalar, kısayollar ve ayarlar yönetilir.
- 👁️ İsteğe bağlı olarak ekrandaki boss adını **Windows'un yerleşik OCR'ı** ile okuyup aktif bossu otomatik seçer.

✅ Kurulum gerektirmez, ek program indirmez; Windows'ta zaten bulunan PowerShell ile çalışır.

### 📸 Ekran görüntüleri

**🎛️ Kontrol paneli** — ölüm sayacı, sayaç modları, hazır boss şablonları ve boss hedef listesi

![Kontrol paneli](docs/screenshots/panel.png)

| 💀 Ölüm sayacı widget'ı (OBS) | 📜 Boss hedef listesi (OBS) |
|---|---|
| ![Ölüm sayacı widget'ı](docs/screenshots/widget.png) | ![Boss hedef listesi](docs/screenshots/hedefler.png) |

### 🎯 Özellikler

| Alan | Ayrıntı |
|---|---|
| 💀 Ölüm sayacı | Üç mod: *Boss'tan boss'a* (her boss'ta sıfırlanır), *Yayın toplamı*, *Oyun toplamı*. Elle +1 / −1 düzeltme. |
| 📜 Boss listesi | Elle ekleme, 5 oyun için hazır boss şablonları (ana oyun + DLC), arama/filtre, sürükle-bırak sıralama, durum işaretleri (Şu an / Kesildi / Başarısız), boss başına ölüm ve süre kaydı. |
| ⌨️ Kısayollar | Oyun içindeyken de çalışan global kısayollar (varsayılan F7–F10), panelden yeniden atanabilir, Ctrl/Shift/Alt kombinasyonları. |
| 🎨 Temalar | Her oyun grubu (Dark Souls / Sekiro / Elden Ring) için ayrı tema; toplam 19 tema, canlı önizleme. Oyun açılınca o oyunun teması yayına otomatik gelir. |
| 👁️ Otomatik boss tanıma | Can barı üstündeki boss adını OCR ile okur, listeyle bulanık eşleştirme yapar. Deneysel: "Victory Achieved" gibi yazılarla bossu otomatik kesildi işaretleme. Ekran görüntüsü diske kaydedilmez. |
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

1. `BossSayac.ps1` çalışan oyunu süreç adından bulur ve ölüm sayısını bilinen bellek adreslerinden (pointer zinciri) **yalnızca okur**. Oyuna yazma ya da enjeksiyon yapmaz.
2. Aynı betik `http://localhost:8787` üzerinde küçük bir HTTP sunucusu açar; panel ve widget'lar buradan JSON durum bilgisi alır.
3. Otomatik tanıma açıksa ayrı bir iş parçacığında (runspace) ekranın boss adı şeridi yakalanır, gri tonlama/kontrast ile hazırlanır ve Windows OCR'a verilir. Yükü azaltmak için boss görünmüyorken okuma aralığı uzar, değişmeyen karelerde OCR atlanır.
4. Tüm durum `sayac_durum.json` dosyasına kaydedilir; program kapanıp açılsa da kaybolmaz.

### 🛠️ Kullanılan teknolojiler

| Katman | Teknoloji |
|---|---|
| Arka uç | Windows PowerShell 5.1 (`BossSayac.ps1`) |
| Yerel kod | PowerShell içine `Add-Type` ile gömülü C# |
| Bellek okuma | Win32 `OpenProcess` / `ReadProcessMemory` (kernel32) |
| ⌨️ Kısayollar | Win32 `GetAsyncKeyState` (user32) |
| Ekran yakalama | GDI+ `Graphics.CopyFromScreen`; deneysel tam ekran için DXGI Desktop Duplication (D3D11) |
| Yazı tanıma | `Windows.Media.Ocr` (Windows'un yerleşik OCR motoru, WinRT) |
| Sunucu | .NET `System.Net.HttpListener` (yalnızca `localhost`) |
| Arayüz | Saf HTML + CSS + JavaScript (framework yok, derleme adımı yok) |
| Yazı tipleri | Google Fonts (Inter, Cinzel ve tema yazı tipleri) |
| Başlatıcı | `Baslat.bat` |

📦 Harici paket, npm, Python ya da .NET SDK kurulumu gerekmez.

### 📁 Dosyalar

| Dosya | Açıklama |
|---|---|
| `BossSayac.ps1` | Ana program: bellek okuma, OCR, kısayollar, HTTP sunucu, durum kaydı |
| `Baslat.bat` | Programı tek tıkla başlatır |
| `panel.html` | Kontrol paneli (F10) |
| `widget.html` | Yayın için ölüm sayacı widget'ı |
| `hedefler.html` | Yayın için boss hedef listesi |
| `tema.css` | Widget ve liste temaları |
| `logo.svg` | Logo |
| `OKUBENI.txt` | Ayrıntılı Türkçe kullanım kılavuzu |

### 📋 Gereksinimler

- 🪟 Windows 10 / 11
- 💻 Windows PowerShell 5.1 (Windows ile birlikte gelir)
- 🔤 Otomatik tanıma için: Windows'ta **İngilizce** OCR dil paketi ve oyun dilinin İngilizce olması

### 🚀 Kurulum ve kullanım

1. Depoyu indir (Code → Download ZIP) ve bir klasöre çıkar. ZIP'e sağ tık → Özellikler → *Engellemeyi kaldır*.
2. Oyunu aç, karakterle gir.
3. `Baslat.bat`'a çift tıkla. Açılan pencere yayın boyunca açık kalmalı.
4. OBS'e iki Browser Source ekle:
   - Ölüm sayacı: `http://localhost:8787/widget` (500 × 200)
   - Boss listesi: `http://localhost:8787/hedefler` (450 × 500)
5. Panel için F10'a bas ya da `http://localhost:8787/panel` adresini aç.

⌨️ Varsayılan kısayollar: **F9** boss kesildi · **F8** +1 · **F7** −1 · **F10** panel

URL parametreleri ve diğer ayrıntılar için [OKUBENI.txt](OKUBENI.txt) dosyasına bak.

### ⚠️ Bilinen sınırlamalar

- Bellek adresleri oyun sürümüne bağlıdır; oyun yama alırsa okuma durabilir (panelde "Oyun bekleniyor" yazar).
- **Elden Ring:** Easy Anti-Cheat çalışıyorsa program belleği bilerek okumaz. Oyunun EAC kapalı (çevrimdışı) başlatılması gerekir.
- Oyun bulunur ama okunamazsa `Baslat.bat` yönetici olarak çalıştırılmalıdır.
- Otomatik tanıma "Kenarlıksız pencere" modunda en iyi çalışır; gerçek tam ekranda deneysel DXGI yakalama gerekir.
- Yalnızca Windows'ta çalışır.

### 🙏 Teşekkür

Ölüm sayısının bellek adresleri [quidrex/DSDeaths](https://github.com/quidrex/DSDeaths) projesinden alınmıştır.

ℹ️ Bu proje FromSoftware veya Bandai Namco ile ilişkili değildir. Oyun adları ilgili sahiplerinin ticari markalarıdır.

---

## 🇬🇧 English

### 🤔 What is it?

Emberlog is a small Windows tool for streamers:

- 🧠 Reads the death count **directly from the game's memory** and tracks deaths per boss.
- 📺 Serves two **Browser Sources** for your stream: a death counter widget and a boss checklist.
- 🎛️ Provides a browser-based **control panel** for the boss list, themes, hotkeys and settings.
- 👁️ Optionally reads the on-screen boss name with **Windows' built-in OCR** and selects the current boss automatically.

✅ No installation and no extra downloads: it runs on the PowerShell that ships with Windows.

### 📸 Screenshots

**🎛️ Control panel** — death counter, counter modes, ready-made boss templates and the boss checklist

![Control panel](docs/screenshots/panel.png)

| 💀 Death counter widget (OBS) | 📜 Boss checklist (OBS) |
|---|---|
| ![Death counter widget](docs/screenshots/widget.png) | ![Boss checklist](docs/screenshots/hedefler.png) |

### 🎯 Features

| Area | Details |
|---|---|
| 💀 Death counter | Three modes: *Per boss* (resets on each boss), *Stream total*, *Game total*. Manual +1 / −1 correction. |
| 📜 Boss list | Manual entry, ready-made boss templates for 5 games (base game + DLC), search/filter, drag-and-drop ordering, status marks (Current / Defeated / Failed), per-boss death count and time. |
| ⌨️ Hotkeys | Global hotkeys that work in-game (defaults F7–F10), rebindable from the panel, Ctrl/Shift/Alt combinations. |
| 🎨 Themes | A separate theme per game group (Dark Souls / Sekiro / Elden Ring); 19 themes in total with live preview. The matching theme goes live automatically when a game starts. |
| 👁️ Auto boss detection | Reads the boss name above the health bar via OCR and fuzzy-matches it against the list. Experimental: automatically marks a boss as defeated on texts like "Victory Achieved". Screenshots are never written to disk. |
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

1. `BossSayac.ps1` finds the running game by process name and **only reads** the death count from known memory addresses (pointer chains). It never writes to the game or injects code.
2. The same script starts a small HTTP server on `http://localhost:8787`; the panel and widgets poll it for JSON state.
3. When auto detection is on, a separate runspace captures the boss name strip, preprocesses it (grayscale/contrast) and passes it to Windows OCR. To save CPU, the read interval grows while no boss is visible and OCR is skipped for unchanged frames.
4. All state is saved to `sayac_durum.json` and survives restarts.

### 🛠️ Tech stack

| Layer | Technology |
|---|---|
| Backend | Windows PowerShell 5.1 (`BossSayac.ps1`) |
| Native code | C# embedded in PowerShell via `Add-Type` |
| Memory reading | Win32 `OpenProcess` / `ReadProcessMemory` (kernel32) |
| ⌨️ Hotkeys | Win32 `GetAsyncKeyState` (user32) |
| Screen capture | GDI+ `Graphics.CopyFromScreen`; DXGI Desktop Duplication (D3D11) for experimental fullscreen capture |
| Text recognition | `Windows.Media.Ocr` (Windows' built-in OCR engine, WinRT) |
| Server | .NET `System.Net.HttpListener` (`localhost` only) |
| UI | Plain HTML + CSS + JavaScript (no framework, no build step) |
| Fonts | Google Fonts (Inter, Cinzel and theme fonts) |
| Launcher | `Baslat.bat` |

📦 No packages, npm, Python or .NET SDK required.

### 📁 Files

| File | Description |
|---|---|
| `BossSayac.ps1` | Main program: memory reading, OCR, hotkeys, HTTP server, state persistence |
| `Baslat.bat` | One-click launcher |
| `panel.html` | Control panel (F10) |
| `widget.html` | Death counter widget for the stream |
| `hedefler.html` | Boss checklist for the stream |
| `tema.css` | Widget and list themes |
| `logo.svg` | Logo |
| `OKUBENI.txt` | Detailed user guide (Turkish) |

### 📋 Requirements

- 🪟 Windows 10 / 11
- 💻 Windows PowerShell 5.1 (included with Windows)
- 🔤 For auto detection: the **English** OCR language pack in Windows, and the game set to English

### 🚀 Setup and usage

1. Download the repo (Code → Download ZIP) and extract it. Right-click the ZIP → Properties → *Unblock*.
2. Start the game and load your character.
3. Double-click `Baslat.bat`. Keep its window open while streaming.
4. Add two Browser Sources in OBS:
   - Death counter: `http://localhost:8787/widget` (500 × 200)
   - Boss list: `http://localhost:8787/hedefler` (450 × 500)
5. Press F10 or open `http://localhost:8787/panel` for the control panel.

⌨️ Default hotkeys: **F9** boss defeated · **F8** +1 · **F7** −1 · **F10** panel

The UI is in Turkish. See [OKUBENI.txt](OKUBENI.txt) for URL parameters and more details.

### ⚠️ Known limitations

- Memory addresses depend on the game version; a game patch can break reading (the panel shows "Oyun bekleniyor" / waiting for game).
- **Elden Ring:** the tool deliberately does not read memory while Easy Anti-Cheat is running. Start the game with EAC disabled (offline).
- If the game is found but cannot be read, run `Baslat.bat` as administrator.
- Auto detection works best in borderless window mode; true fullscreen requires the experimental DXGI capture.
- Windows only.

### 🙏 Credits

Death count memory addresses come from the [quidrex/DSDeaths](https://github.com/quidrex/DSDeaths) project.

ℹ️ This project is not affiliated with FromSoftware or Bandai Namco. Game titles are trademarks of their respective owners.
