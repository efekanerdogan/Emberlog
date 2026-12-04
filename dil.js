// Emberlog arayüz dili (TR / EN)
// Panel Türkçe yazılmıştır; İngilizce seçilince ekrandaki Türkçe metinler bu sözlükle çevrilir.
// Yeni bir metin eklersen İngilizcesini EN sözlüğüne eklemen yeterli.
(function () {
  'use strict';

  const EN = {
    // Üst bar / sayaç
    'Boss Paneli · Ölüm Sayacı & Hedefler': 'Boss Panel · Death Counter & Checklist',
    'Bağlı': 'Connected',
    'Sayaç bağlı': 'Counter connected',
    'Sayaç kapalı': 'Counter offline',
    'Sayaç kapalı – Baslat.bat açık mı?': 'Counter offline – is Baslat.bat running?',
    'Oyun bekleniyor': 'Waiting for game',
    'Oyun bekleniyor…': 'Waiting for game…',
    "Bu boss'ta ölüm": 'Deaths on this boss',
    'Yayın toplamı (Total)': 'Stream total',
    'Yayın toplamı': 'Stream total',
    'Oyun toplamı': 'Game total',
    'Bu boss': 'This boss',
    'Canlı sayılıyor': 'Counting live',
    'Boss süresi': 'Boss time',
    'Elle −1': 'Manual −1',
    'Elle +1': 'Manual +1',
    'Aktif boss kesildi, sıradakine geç': 'Current boss defeated, move to next',
    'Boss kesildi →': 'Boss defeated →',
    'Sayaç modu': 'Counter mode',
    "Seçtiğin sayı panelde ve yayındaki widget'ta gösterilir": 'The selected number is shown here and on the stream widget',
    "Yayın toplamını 0'a sıfırlar": 'Resets the stream total to 0',
    '↺ Yayın sıfırla': '↺ Reset stream',
    'Ölüm sayacı modu': 'Death counter mode',
    'Her boss kesildiğinde sıfırlanır': 'Resets every time a boss is defeated',
    "Boss'tan boss'a": 'Per boss',
    "Her boss'ta sıfırlanır": 'Resets on each boss',
    'Boss kesilse de sıfırlanmaz, +1/−1 düzeltmeleri dahil': 'Not reset on boss kills, includes +1/−1 corrections',
    'Bu yayındaki tüm ölümler': 'All deaths this stream',
    'Oyunun kendi kaydındaki toplam ölüm sayısı': "Total deaths from the game's own save",
    'Karakterin tüm ölümleri': "All of your character's deaths",
    'Oyun toplamı oyundan okunur, elle değiştirilemez': 'Game total is read from the game and cannot be edited',

    // Teşhis
    'Sayım kaynağı & teşhis': 'Count source & diagnostics',
    'Elle sayım': 'Manual counting',
    'Oyunun belleğini okumaz. Ölümleri +1 / −1 butonları ya da kısayollarla sen sayarsın. Oyun okunamadığında (yeni yama, EAC açık) liste ve widget yine çalışır.':
      "Doesn't read game memory. You count deaths with the +1 / −1 buttons or hotkeys. The list and widget keep working when the game can't be read (new patch, EAC on).",
    'Durum': 'Status',
    'Oyun': 'Game',
    'Oyun sürümü': 'Game version',
    'Okunan değer': 'Raw value',
    'Sayım kaynağı': 'Count source',
    'Yönetici izni': 'Admin rights',
    'Sorun bildirirken bu bilgileri gönder': 'Include this info when reporting an issue',
    'Teşhisi kopyala': 'Copy diagnostics',
    'Kopyalandı ✓': 'Copied ✓',
    'Kopyalanamadı': 'Copy failed',
    'Bulunamadı': 'Not found',
    'Henüz yok': 'None yet',
    'Var': 'Yes',
    'Yok': 'No',
    'Oyunun belleği': 'Game memory',
    'DSDeaths.txt (yedek)': 'DSDeaths.txt (fallback)',
    'Elle sayım açık: bellek okunmuyor': 'Manual counting on: memory not read',
    'Bellekten okunuyor': 'Reading from memory',
    'Oyunu EAC kapalı (çevrimdışı) başlat ya da aşağıdan "Elle sayım"ı aç.': 'Start the game with EAC disabled (offline) or turn on "Manual counting" below.',
    'Baslat.bat\'a sağ tıkla → "Yönetici olarak çalıştır". Olmazsa "Elle sayım"ı aç.': 'Right-click Baslat.bat → "Run as administrator". If that fails, turn on "Manual counting".',

    // Sekmeler
    'Panel bölümleri': 'Panel sections',
    'Bosslar': 'Bosses',
    'Görünüm': 'Appearance',
    'Kısayollar': 'Hotkeys',
    'OBS Linkleri': 'OBS Links',
    'İstatistik': 'Stats',

    // Boss listesi
    'Boss ekle (virgülle birden fazla: Pursuer, Lost Sinner)': 'Add boss (comma-separate several: Pursuer, Lost Sinner)',
    '+ Ekle': '+ Add',
    'Hazır boss şablonları': 'Boss templates',
    'Desteklenen tüm oyunlar': 'All supported games',
    'Oyun seç': 'Choose game',
    'Ana Oyun': 'Base Game',
    'Ana Bosslar': 'Main Bosses',
    'Mini Bosslar': 'Mini Bosses',
    'Ana Hikâye': 'Main Story',
    'İsteğe Bağlı Büyük Bosslar': 'Optional Major Bosses',
    'Gauntlet / Yansıma (ücretsiz güncelleme)': 'Gauntlet / Reflections (free update)',
    'Tüm Bosslar': 'All Bosses',
    'Paket': 'Pack',
    'Komple': 'Complete',
    '+ Listeye ekle': '+ Add to list',
    'Ana oyun · Ashes of Ariandel · The Ringed City': 'Base game · Ashes of Ariandel · The Ringed City',
    'Ana oyun · Shadow of the Erdtree (offline)': 'Base game · Shadow of the Erdtree (offline)',
    'Boss ara…': 'Search bosses…',
    'Liste filtresi': 'List filter',
    'Tümü': 'All',
    'Kalanlar': 'Remaining',
    'Kesilenler': 'Defeated',
    'Boss hedefleri': 'Boss checklist',
    'Otomatik boss tanıma ayarları': 'Auto boss detection settings',
    'Oto tanıma': 'Auto detect',
    'Oto tanıma açık': 'Auto detect on',
    'Oto tanıma kapalı': 'Auto detect off',
    'Okuyor': 'Reading',
    'okunan': 'reading',
    'Otomatik boss tanıma kapalı · ayarlar için tıkla': 'Auto boss detection off · click for settings',
    '⋮⋮ sürükle: sırala · isme çift tıkla: adlandır': '⋮⋮ drag: reorder · double-click name: rename',
    'Henüz boss yok. Yukarıdan yazarak veya hazır şablonlardan ekleyebilirsin.': 'No bosses yet. Type one above or add a template.',
    'Filtreyle eşleşen boss bulunamadı.': 'No bosses match the filter.',
    'Sürükleyerek sırayı değiştir': 'Drag to reorder',
    'Sıralamak için arama ve filtreyi temizle': 'Clear search and filter to reorder',
    'Çift tıkla: yeniden adlandır': 'Double-click: rename',
    'Bekliyor': 'Pending',
    'Savaşta': 'Fighting',
    'Kesildi': 'Defeated',
    'Başarısız': 'Failed',
    '✓ Kesildi': '✓ Defeated',
    'Kesildi: ölüm sayısı bu bossa kaydedilir': 'Defeated: deaths are saved to this boss',
    'Başarısız: ölüm sayısı bu bossa kaydedilir': 'Failed: deaths are saved to this boss',
    '▶ Devam': '▶ Resume',
    '▶ Başla': '▶ Start',
    '▶ Tekrar': '▶ Retry',
    'Şu an bu bossla savaşıyorum': "I'm fighting this boss now",
    'İşareti ve kayıtlı ölümleri kaldır': 'Clear mark and saved deaths',
    'Yukarı taşı': 'Move up',
    'Aşağı taşı': 'Move down',
    'Sil': 'Delete',
    'Boss listesini, ölüm sayılarını ve süreleri bir dosyaya kaydeder': 'Saves the boss list, deaths and times to a file',
    '⤓ Yedekle': '⤓ Back up',
    'Daha önce alınan yedek dosyasını yükler': 'Loads a previously saved backup file',
    '⤒ Yedek yükle': '⤒ Restore backup',
    'Tüm işaretleri kaldır': 'Clear all marks',
    'Listeyi sil': 'Delete list',
    'Sayaç kapalı, yedek alınamadı.': 'Counter offline, backup failed.',
    'Dosya okunamadı: geçerli bir yedek değil.': 'Could not read file: not a valid backup.',
    'Bu dosyada boss listesi bulunamadı.': 'No boss list found in this file.',
    'bilinmeyen tarih': 'unknown date',

    // Görünüm
    'Görünüm bölümleri': 'Appearance sections',
    'Yayın teması': 'Stream theme',
    'Widget & liste': 'Widget & list',
    'Otomatik tanıma': 'Auto detection',
    'Her oyunun kendi teması var. Oyun açılınca o oyunun teması yayına kendiliğinden gelir.': 'Each game has its own theme. When a game starts, its theme goes live automatically.',
    'Hangi oyunun temasını düzenliyorsun?': "Which game's theme are you editing?",
    'Tema hangi oyun için': 'Theme for which game',
    'Temayı seç': 'Pick a theme',
    'Üstüne gel: önizle · tıkla: uygula': 'Hover: preview · click: apply',
    'Seçili tema': 'Selected theme',
    'Önizleme': 'Preview',
    'Yayında': 'Live',
    'Tema': 'Theme',
    'Bu oyuna özel': 'Made for this game',
    'Uygulamak için tıkla': 'Click to apply',
    'Şu an yayında': 'Live now',
    'Dark Souls temaları': 'Dark Souls themes',
    'Sekiro temaları': 'Sekiro themes',
    'Elden Ring temaları': 'Elden Ring themes',
    'Klasik temalar': 'Classic themes',
    'Şenlik Ateşi': 'Bonfire', 'Alttan yanan kor, titreyen sayı': 'Embers from below, flickering number',
    'Dumanlı karanlık, mor halka': 'Smoky dark, purple ring',
    'Gün batımı altını, çift çizgi': 'Sunset gold, double line',
    'Soğuk çelik, köşeli çerçeve': 'Cold steel, angular frame',
    'Kül grisi, kırık kızıl çizgiler': 'Ash grey, broken crimson lines',
    'Fırça darbesi, kırmızı mühür': 'Brush stroke, red seal',
    'Açık kâğıt, mürekkep yazı': 'Light paper, ink lettering',
    'Şura': 'Shura', 'Alevli kızıl, öfkeli titreşim': 'Fiery crimson, furious shake',
    'Kaynak': 'Fountainhead', 'Sisli yeşim, yuvarlak şerit': 'Misty jade, rounded strip',
    'Altın hale, lütuf ışığı': 'Golden halo, grace light',
    'Dolunay': 'Full Moon', 'Gümüş-mavi ay, yıldızlar': 'Silver-blue moon, stars',
    'Kızıl Çürük': 'Scarlet Rot', 'Lekeli bordo, nabız atan sayı': 'Blotched maroon, pulsing number',
    'Çılgın Alev': 'Frenzied Flame', 'Hastalıklı sarı, zonklayan ışık': 'Sickly yellow, throbbing light',
    'Gölge Diyarı': 'Realm of Shadow', 'Soluk sepya, kasvetli': 'Faded sepia, gloomy',
    'Altın': 'Gold', 'Sade ve klasik': 'Simple and classic',
    'Kan': 'Blood', 'Koyu kırmızı': 'Dark red',
    'Buz': 'Ice', 'Buz mavisi': 'Ice blue',
    'Zehir': 'Poison', 'Zehir yeşili': 'Poison green',
    'Karanlık': 'Dark', 'Mor karanlık': 'Purple dark',
    "OBS'te görünen sayaç ve boss listesi. Değişiklikler OBS'i yenilemeden anında uygulanır.": 'The counter and boss list shown in OBS. Changes apply instantly without refreshing OBS.',
    'Widget başlığı': 'Widget title',
    'Ölüm sayacında görünen yazı (varsayılan: ÖLÜM)': 'Text shown on the death counter (default: DEATHS)',
    'Kaydet': 'Save',
    "Widget'ta aktif boss adını göster": 'Show current boss name on widget',
    'Sayaç şeridinin üstünde şu an savaşılan bossu gösterir': 'Shows the boss you are fighting above the counter strip',
    'Boss süresini göster': 'Show boss time',
    'Panelde ve kesilen bossların yanında geçen süreyi gösterir': 'Shows elapsed time in the panel and next to defeated bosses',
    'OBS listesinde gösterilecek boss sayısı': 'Bosses shown in the OBS list',
    'Uzun listelerde aktif bossun etrafındaki bossları kayan pencere olarak gösterir': 'On long lists, shows a sliding window around the current boss',
    'OBS liste limiti': 'OBS list limit',
    'Otomatik boss tanıma': 'Auto boss detection',
    'Ekrandaki boss adını okuyup listedeki bossu kendiliğinden seçer. Görüntü diske kaydedilmez.': 'Reads the boss name on screen and selects it in your list. Images are never saved to disk.',
    'Bossu ekrandan tanı': 'Detect boss from screen',
    'Can barının üstündeki boss adı listendeki bir bossla eşleşince o boss kendiliğinden "Savaşta" olur': 'When the name above the health bar matches a boss in your list, it becomes "Fighting" automatically',
    'Boss kesilince otomatik işaretle': 'Auto-mark boss when defeated',
    'deneysel': 'experimental',
    '"Victory Achieved", "Enemy Felled" gibi yazılar görülünce bossu ✓ yapar ve sıradakine geçer': 'Marks the boss ✓ and moves on when "Victory Achieved", "Enemy Felled" etc. appear',
    'Nereden okusun': 'Capture source',
    'Otomatik: oyun penceresi. Bir ekran ya da pencere seçersen, hangi pencereye tıkladığından bağımsız hep orayı okur.': 'Automatic: the game window. If you pick a screen or window, it always reads that one regardless of focus.',
    'Okunacak ekran ya da pencere': 'Screen or window to read',
    'Otomatik (oyun penceresi)': 'Automatic (game window)',
    'Ekranın tamamı': 'Entire screen',
    'Açık pencereler': 'Open windows',
    'Tam ekran yakalama': 'Fullscreen capture',
    "OBS'in ekran yakalaması gibi doğrudan ekran kartından okur: gerçek tam ekran oyunlarda siyah görüntü sorununu çözer": "Reads straight from the GPU like OBS display capture: fixes black frames in true fullscreen games",
    'Pencere': 'Window',
    'Okunan': 'Read text',
    'Sayacın gördüğü bölge': 'Region the counter sees',
    'Okunan ekran bölgesi': 'Captured screen region',
    'Oyun açılınca burada görünür.': 'Appears here once the game is running.',
    'İpucu: Oyunu "Tam ekran" yerine "Kenarlıksız pencere" modunda oyna, tam ekranda Windows ekranı okuyamayabilir. Oyun dili İngilizce olmalı.': 'Tip: play in "Borderless window" instead of "Fullscreen"; Windows may not be able to read a fullscreen game. The game language must be English.',

    // Kısayollar
    'Kısayol tuşları': 'Hotkeys',
    "Oyun içindeyken de çalışır. Değiştir'e bas, ardından yeni tuşa bas. Ctrl, Shift ya da Alt ile birlikte de olur.": 'Works in-game too. Press Change, then press the new key. Ctrl, Shift or Alt combos work as well.',
    'eylem tuşa atanmış': 'actions assigned',
    'Varsayılan: F9 boss kesildi · F8 +1 · F7 −1 · F10 panel': 'Default: F9 boss defeated · F8 +1 · F7 −1 · F10 panel',
    'Varsayılana dön': 'Restore defaults',
    'Boss & Sayaç': 'Boss & Counter',
    'Boss Listesi': 'Boss List',
    'Görünüm & Panel': 'Appearance & Panel',
    'Boss kesildi': 'Boss defeated',
    'Aktif bossu ✓ işaretler, sayacı sıfırlar, sıradakine geçer': 'Marks current boss ✓, resets the counter, moves to next',
    'Boss başarısız': 'Boss failed',
    'Aktif bossu ✗ işaretler, sayacı sıfırlar, sıradakine geçer': 'Marks current boss ✗, resets the counter, moves to next',
    'Ölüm +1': 'Death +1',
    'Ölüm −1': 'Death −1',
    'Yanlış sayımı düzeltmek için': 'To fix a wrong count',
    'Boss sayacını sıfırla': 'Reset boss counter',
    'Listeyi değiştirmeden yalnızca bu bossun sayacını 0 yapar': "Sets only this boss's counter to 0 without changing the list",
    'Sonraki boss': 'Next boss',
    'İşaretlemeden listedeki sonraki bossa geçer': 'Moves to the next boss without marking',
    'Önceki boss': 'Previous boss',
    'İşaretlemeden listedeki önceki bossa geçer': 'Moves to the previous boss without marking',
    'Sayaç modunu değiştir': 'Switch counter mode',
    "Boss'tan boss'a / Yayın toplamı / Oyun toplamı arasında geçiş yapar": 'Cycles Per boss / Stream total / Game total',
    'Temayı değiştir': 'Switch theme',
    'Şu an oynanan oyunun temasını sıradakine geçirir (her oyunun teması ayrı)': "Cycles the current game's theme (each game has its own)",
    'Paneli aç': 'Open panel',
    'Bu sayfayı tarayıcıda açar': 'Opens this page in the browser',
    'Tuşa bas…': 'Press a key…',
    'Atanmadı': 'Unassigned',
    'İptal': 'Cancel',
    'Değiştir': 'Change',
    'Tuş ata': 'Assign',
    'İptal edildi.': 'Cancelled.',
    'Boşluk': 'Space',
    'Yeni tuşa bas. İstersen Ctrl, Shift ya da Alt ile birlikte. Vazgeçmek için Esc.': 'Press the new key, optionally with Ctrl, Shift or Alt. Esc to cancel.',
    'Bu tuş kullanılamıyor, başka bir tuş dene.': "This key can't be used, try another.",
    'Kaydedildi.': 'Saved.',
    'Kaydedildi. Dikkat: harf/rakam tuşları oyunda ve sohbette yazarken de çalışır. Ctrl ya da Alt ile birlikte kullanmak daha güvenli.': 'Saved. Note: letter/number keys also fire while typing in game or chat. Combining with Ctrl or Alt is safer.',
    'Varsayılan tuşlar geri yüklendi.': 'Default keys restored.',
    'Varsayılana dönülsün mü?': 'Restore defaults?',
    'F9 boss kesildi, F8 +1, F7 −1, F10 panel olur.\nDiğer kısayolların hepsi kapanır.': 'F9 boss defeated, F8 +1, F7 −1, F10 panel.\nAll other hotkeys are turned off.',

    // OBS
    'OBS Browser Source linkleri': 'OBS Browser Source links',
    'OBS › Kaynak ekle › Tarayıcı › URL kutusuna yapıştır': 'OBS › Add source › Browser › paste into URL',
    'Ölüm sayacı': 'Death counter',
    'Önerilen: 500 × 200': 'Recommended: 500 × 200',
    'Önerilen: 450 × 500': 'Recommended: 450 × 500',
    'Boss listesi': 'Boss list',
    'Boss listesi (sade)': 'Boss list (minimal)',
    'Ölüm sayılarını gizler': 'Hides death counts',
    'Kopyala': 'Copy',
    'Elle kopyala': 'Copy manually',

    // Onay pencereleri
    'Vazgeç': 'Cancel',
    'Onayla': 'Confirm',
    'onayla': 'confirm',
    'vazgeç': 'cancel',
    'Boss sil': 'Delete boss',
    'Bu boss listeden silinecek.': 'This boss will be removed from the list.',
    'Yeni yayın': 'New stream',
    'Yayın toplamı sıfırlansın mı?': 'Reset the stream total?',
    'Sıfırla': 'Reset',
    'Boss listen bu bosslarla oluşturulur.': 'Your boss list will be created from these bosses.',
    'Tüm işaretler kaldırılsın mı?': 'Clear all marks?',
    'İşaretleri kaldır': 'Clear marks',
    'Bosslar listede kalır ama kesildi/başarısız işaretleri, kayıtlı ölüm sayıları ve süreler silinir.\nÖnce yedek almak isteyebilirsin.': 'Bosses stay in the list, but defeated/failed marks, saved deaths and times are cleared.\nYou may want to back up first.',
    'Dikkat': 'Warning',
    'Liste tamamen silinsin mi?': 'Delete the entire list?',
    'Yedek yükle': 'Restore backup',
    'Yedeği yükle': 'Restore',

    // İstatistik ve yayın özeti
    'İstatistikler': 'Statistics',
    'Boss listendeki kayıtlı ölümler ve sürelerden hesaplanır.': 'Calculated from the deaths and times saved in your boss list.',
    'Toplam boss ölümü': 'Total boss deaths',
    'Kesilen boss': 'Bosses defeated',
    'Boss başına ortalama': 'Average per boss',
    'Bosslarda geçen süre': 'Time spent on bosses',
    'En çok öldüren bosslar': 'Deadliest bosses',
    'Oyunlara göre': 'By game',
    'Yayın geçmişi': 'Stream history',
    'Son yayınlardaki ölümler · "Yayın sıfırla" ile bir yayın kapanır': 'Deaths in recent streams · "Reset stream" closes a stream',
    'Henüz kayıtlı ölüm yok. Bir bossu kesince veya başarısız işaretleyince burada görünür.': 'No saved deaths yet. They appear here once you mark a boss defeated or failed.',
    'Henüz biten yayın yok. "Yayın sıfırla" ile yeni yayına geçince önceki yayın burada görünür.': 'No finished streams yet. When you "Reset stream", the previous stream shows up here.',
    'Bu yayın': 'This stream',
    'Diğer': 'Other',
    'Yayın sonu özeti': 'End-of-stream summary',
    'Bu yayının özet kartını oluşturur: PNG olarak indir veya metin olarak kopyala.': "Creates a summary card for this stream: download as PNG or copy as text.",
    'Özeti oluştur': 'Create summary',
    'PNG indir': 'Download PNG',
    'Metni kopyala': 'Copy text',
    'Kapat': 'Close',
    'Yayın ölümü': 'Stream deaths',
    'Yayın süresi': 'Stream length',
    'En zorlu boss': 'Toughest boss',
    'Bu yayında kesilenler': 'Defeated this stream',
    'Bu yayında henüz boss kesilmedi': 'No bosses defeated this stream yet',
    'YAYIN ÖZETİ': 'STREAM SUMMARY',
    'ÖLÜM': 'DEATHS',
    'ölüm': 'deaths',
    'Kesildi ✓': 'Defeated ✓',
    'Başarısız ✗': 'Failed ✗',
    'Sayaç bağlı değil': 'Counter not connected',

    // Bosslar: aktif boss kartı ve özet
    'Şu an savaşta': 'Fighting now',
    'Sıradaki:': 'Next:',
    'Tüm bosslar işaretlendi': 'All bosses marked',
    'Listedeki son boss': 'Last boss in the list',
    'süre': 'time',
    'Sonraki boss →': 'Next boss →',
    'Kalan': 'Remaining',
    'Bosslarda ölüm': 'Deaths on bosses',
    'Kesildi: ölüm sayısını kaydeder, sıradakine geçer': 'Defeated: saves the deaths and moves to next',
    'Başarısız: ölüm sayısını kaydeder, sıradakine geçer': 'Failed: saves the deaths and moves to next',
    'İşaretlemeden sonraki bossa geç': 'Skip to the next boss without marking',
    'Oyun içindeyken de çalışır.': 'Works in-game too. Press',
    "'e bas, ardından yeni tuşa bas. Ctrl, Shift ya da Alt ile birlikte de olur.": ', then press the new key. Ctrl, Shift or Alt combos work as well.',

    // OBS linkleri kartları
    'OBS linkleri': 'OBS links',
    'Seçenekleri işaretle, link kendiliğinden oluşur. Önizleme yayında göreceğinin aynısıdır.': 'Pick the options and the link is built for you. The preview is exactly what your stream will show.',
    'Ölüm sayacı önizlemesi': 'Death counter preview',
    'Boss listesi önizlemesi': 'Boss list preview',
    'Gösterilen sayı': 'Number shown',
    'Panelden': 'From panel',
    'Yayın': 'Stream',
    'Aktif boss adı': 'Current boss name',
    'Göster': 'Show',
    'Gizle': 'Hide',
    'Ölüm sayıları': 'Death counts',
    'Boss süreleri': 'Boss times',
    'Gösterilen boss sayısı': 'Bosses shown',
    "'ya bas": ' the link',
    "OBS'te": 'In OBS:',
    'Kaynaklar › + › Tarayıcı': 'Sources › + › Browser',
    "URL'yi yapıştır, genişlik ve yüksekliği kartta yazan boyuta ayarla": 'Paste the URL and set width and height to the size shown on the card',
    '"Panelden" seçili ayarlar, Görünüm sekmesindeki ayarı izler. Linkler sadece sayaç (Baslat.bat) açıkken çalışır.': 'Options set to "From panel" follow the Appearance tab. Links only work while the counter (Baslat.bat) is running.',
  };

  // Sayı içeren metinler: [desen, İngilizce] ($1, $2… yakalanan parçalar)
  const DESEN = [
    [/^(\d+) \/ (\d+) kesildi$/, '$1 / $2 defeated'],
    [/^(\d+) \/ (\d+) atanmış$/, '$1 / $2 assigned'],
    [/^(\d+) ölüm$/, (m, n) => `${n} ${n === '1' ? 'death' : 'deaths'}`],
    [/^(\d+) boss$/, (m, n) => `${n} ${n === '1' ? 'boss' : 'bosses'}`],
    [/^(\d+) bo…$/, '$1 bo…'],
    [/^\+(\d+) boss daha$/, '+$1 more bosses'],
    [/^(\d+) boss ekle$/, 'Add $1 bosses'],
    [/^(.+) eklensin mi\?$/, (m, ad) => `Add ${cevir(ad)}?`],
    [/^(.+) temasını seç$/, (m, ad) => `Choose ${cevir(ad)} theme`],
    [/^(.+) kısayolunu kapat$/, (m, ad) => `Turn off ${cevir(ad)} hotkey`],
    [/^(.+) açılınca yayına gelir$/, '$1 theme goes live when that game starts'],
    [/^Mevcut (\d+) bossluk listenin sonuna eklenir\.$/, 'Will be appended to your current list of $1 bosses.'],
    [/^(\d+) bossluk yedek yüklensin mi\?$/, 'Restore a backup of $1 bosses?'],
    [/^Yedek indirildi: (\d+) boss\.$/, 'Backup downloaded: $1 bosses.'],
    [/^Yedek yüklendi: (\d+) boss\.$/, 'Backup restored: $1 bosses.'],
    [/^Bu bossa dön, sayaç (\d+) ölümden devam eder$/, 'Return to this boss, counter resumes from $1 deaths'],
    [/^Bu boss listeden silinecek\. Kayıtlı (\d+) ölüm de silinir\.$/, 'This boss will be removed from the list along with its $1 saved deaths.'],
    [/^Kaydedildi\. Bu tuş "(.+)" için kullanılıyordu, oradan kaldırıldı\.$/, (m, ad) => `Saved. This key was used for "${cevir(ad)}" and was removed there.`],
    [/^Şu anki yayın toplamı: (.+) ölüm\.\nBoss listesi, boss ölümleri ve oyun toplamı korunur\.$/, 'Current stream total: $1 deaths.\nThe boss list, boss deaths and game total are kept. The finished stream is saved to Stats.'],
    [/^(\d+) boss ve kayıtlı tüm ölüm sayıları silinir\. Bu geri alınamaz\.\nÖnce “Yedekle” ile yedek almanı öneririm\.$/, '$1 bosses and all saved death counts will be deleted. This cannot be undone.\nI recommend making a "Back up" first.'],
    [/^Yedek tarihi: (.+)\nMevcut boss listesinin yerine geçer\.$/, 'Backup date: $1\nReplaces your current boss list.'],
    [/^Bu oyun sürümünün \((.+)\) bellek adresi sayaçtakiyle uyuşmuyor gibi\.[\s\S]*$/, (m, s) => `The memory address for this game version (${s === 'bilinmiyor' ? 'unknown' : s}) doesn't seem to match. If you're in-game with your character and it still fails, turn on "Manual counting" and report this version.`],
    [/^(.+) \(kapalı\)$/, '$1 (closed)'],
    [/^(\d+) yayın$/, (m, n) => `${n} ${n === '1' ? 'stream' : 'streams'}`],
    [/^(\d+) kesildi$/, '$1 defeated'],
  ];

  const KAYIT = 'emberlog_dil';
  let dil = 'tr';
  try { dil = localStorage.getItem(KAYIT) === 'en' ? 'en' : 'tr'; } catch (e) {}

  function cevirTam(m) {
    if (Object.prototype.hasOwnProperty.call(EN, m)) return EN[m];
    for (const [re, yeni] of DESEN) {
      if (re.test(m)) return m.replace(re, yeni);
    }
    // "Etiket: değer" biçimi
    const iki = /^([^:\n]{1,40}): ([\s\S]+)$/.exec(m);
    if (iki && Object.prototype.hasOwnProperty.call(EN, iki[1])) {
      return EN[iki[1]] + ': ' + (cevirTam(iki[2]) ?? iki[2]);
    }
    return null;
  }

  // Türkçe metni (gerekirse " · " ile ayrılmış parçalarını) çevirir; çeviri yoksa aynen döner
  function cevir(metin) {
    if (dil !== 'en' || metin == null) return metin;
    const ham = String(metin);
    const m = ham.trim();
    if (!m) return ham;
    let sonuc = cevirTam(m);
    if (sonuc == null && m.includes(' · ')) {
      let degisti = false;
      sonuc = m.split(' · ').map(p => { const c = cevirTam(p); if (c != null) { degisti = true; return c; } return p; }).join(' · ');
      if (!degisti) sonuc = null;
    }
    if (sonuc == null) return ham;
    return ham.replace(m, () => sonuc);
  }

  // ---- DOM çevirisi: Türkçe asıllar saklanır, dil değişince geri dönülebilir ----
  const ATTR = ['title', 'placeholder', 'aria-label', 'alt'];
  const asil = new WeakMap();   // node -> { metin, yazilan }   (metin düğümleri)
  const asilAttr = new WeakMap(); // element -> { attr: { metin, yazilan } }
  const ATLA = new Set(['SCRIPT', 'STYLE', 'CODE', 'TEXTAREA']);

  function atlanir(n) {
    for (let e = n.nodeType === 1 ? n : n.parentElement; e; e = e.parentElement) {
      if (ATLA.has(e.tagName) || (e.dataset && e.dataset.cevirme !== undefined)) return true;
    }
    return false;
  }

  function metinIsle(t) {
    const k = asil.get(t);
    const simdi = t.nodeValue;
    let kaynak;
    if (k && simdi === k.yazilan) kaynak = k.metin;   // kendi yazdığımız çeviri
    else kaynak = simdi;                               // kod yeni (Türkçe) metin yazdı
    const hedef = dil === 'en' ? cevir(kaynak) : kaynak;
    asil.set(t, { metin: kaynak, yazilan: hedef });
    if (hedef !== simdi) t.nodeValue = hedef;
  }

  function attrIsle(e) {
    let kayit = asilAttr.get(e);
    for (const a of ATTR) {
      if (!e.hasAttribute(a)) continue;
      const simdi = e.getAttribute(a);
      if (!kayit) { kayit = {}; asilAttr.set(e, kayit); }
      const k = kayit[a];
      const kaynak = (k && simdi === k.yazilan) ? k.metin : simdi;
      const hedef = dil === 'en' ? cevir(kaynak) : kaynak;
      kayit[a] = { metin: kaynak, yazilan: hedef };
      if (hedef !== simdi) e.setAttribute(a, hedef);
    }
    if (e.tagName === 'OPTGROUP' && e.label) {
      const k = kayit && kayit.label;
      const kaynak = (k && e.label === k.yazilan) ? k.metin : e.label;
      const hedef = dil === 'en' ? cevir(kaynak) : kaynak;
      if (!kayit) { kayit = {}; asilAttr.set(e, kayit); }
      kayit.label = { metin: kaynak, yazilan: hedef };
      if (hedef !== e.label) e.label = hedef;
    }
  }

  function agacIsle(kok) {
    if (!kok) return;
    if (kok.nodeType === 3) { if (!atlanir(kok)) metinIsle(kok); return; }
    if (kok.nodeType !== 1 || atlanir(kok)) return;
    attrIsle(kok);
    const w = document.createTreeWalker(kok, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT, {
      acceptNode: (n) => (n.nodeType === 1 && (ATLA.has(n.tagName) || n.dataset.cevirme !== undefined))
        ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT,
    });
    let n;
    while ((n = w.nextNode())) {
      if (n.nodeType === 3) metinIsle(n); else attrIsle(n);
    }
  }

  let gozcu = null;
  function baslat() {
    document.documentElement.lang = dil === 'en' ? 'en' : 'tr';
    agacIsle(document.body);
    if (gozcu) return;
    gozcu = new MutationObserver((kayitlar) => {
      for (const r of kayitlar) {
        if (r.type === 'characterData') { if (!atlanir(r.target)) metinIsle(r.target); }
        else if (r.type === 'attributes') { if (!atlanir(r.target)) attrIsle(r.target); }
        else r.addedNodes.forEach(agacIsle);
      }
    });
    gozcu.observe(document.body, { subtree: true, childList: true, characterData: true, attributes: true, attributeFilter: ATTR.concat('label') });
  }

  const dinleyiciler = [];
  function ayarla(yeni) {
    yeni = yeni === 'en' ? 'en' : 'tr';
    if (yeni === dil) return;
    dil = yeni;
    try { localStorage.setItem(KAYIT, dil); } catch (e) {}
    document.documentElement.lang = dil;
    agacIsle(document.body);
    dinleyiciler.forEach(f => { try { f(dil); } catch (e) {} });
  }

  window.EmberDil = {
    get dil() { return dil; },
    ayarla,
    cevir,
    t: cevir,
    degisince: (f) => dinleyiciler.push(f),
  };

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', baslat);
  else baslat();
})();
