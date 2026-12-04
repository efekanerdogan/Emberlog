# ==============================================================
#  Emberlog - Soulslike Boss Olum Sayaci + Boss Hedefleri  (DSDeaths + Browser Source)
# --------------------------------------------------------------
#  - DSDeaths.txt'deki toplam olum sayisini okur, boss basina sayar.
#  Varsayilan kisayollar (panelden degistirilebilir):
#  - F9  = yeni boss: boss sayaci sifirlanir. Listede "aktif" boss varsa
#          kesildi (tamam) olur ve siradaki boss aktif olur.
#  - F8  = elle +1      F7 = elle -1
#  - F10 = Boss paneli (hedefleri guncelleme ekrani) acilir.
#  - Tuslar oyun icindeyken de calisir (global kisayol).
#
#  Browser Source adresleri:
#    http://localhost:8787/widget    -> olum sayaci
#    http://localhost:8787/hedefler  -> boss hedefleri listesi
#  Panel: http://localhost:8787/panel
#
#  Bu dosyayi DSDeaths.exe ile ayni klasore koyun.
#  Her seyi sifirlamak icin: -Sifirla parametresiyle baslatin.
# ==============================================================
param(
    [int]$Port = 8787,
    [switch]$Sifirla
)

# ---- Kisayollar (panelden degistirilir, burada sadece varsayilanlar) ----
$EYLEMLER = @(
    'yeniboss', 'basarisiz',
    'sonrakiboss', 'oncekiboss',
    'arti', 'eksi', 'bosssifirla',
    'moddegistir', 'temadegistir', 'panel'
)

function New-Tus([int]$vk, [string]$ad, [bool]$ctrl = $false, [bool]$shift = $false, [bool]$alt = $false) {
    return [ordered]@{ vk = $vk; ctrl = $ctrl; shift = $shift; alt = $alt; ad = $ad }
}
function Get-VarsayilanTuslar {
    return [ordered]@{
        yeniboss     = (New-Tus 0x78 'F9')
        basarisiz    = (New-Tus 0 '')
        sonrakiboss  = (New-Tus 0 '')
        oncekiboss   = (New-Tus 0 '')
        arti         = (New-Tus 0x77 'F8')
        eksi         = (New-Tus 0x76 'F7')
        bosssifirla  = (New-Tus 0 '')
        moddegistir  = (New-Tus 0 '')
        temadegistir = (New-Tus 0 '')
        panel        = (New-Tus 0x79 'F10')
    }
}
function Get-TusAdi($t) {
    if ($null -eq $t -or $t.vk -eq 0) { return 'kapali' }
    $p = @(); if ($t.ctrl) { $p += 'Ctrl' }; if ($t.shift) { $p += 'Shift' }; if ($t.alt) { $p += 'Alt' }
    $p += $t.ad
    return ($p -join '+')
}
# ---------------------------------------------------------------

$klasor       = Split-Path -Parent $MyInvocation.MyCommand.Path
$kaynak       = Join-Path $klasor 'DSDeaths.txt'
$durumDosyasi = Join-Path $klasor 'sayac_durum.json'
$bossTxt      = Join-Path $klasor 'olum_boss.txt'
$oturumTxt    = Join-Path $klasor 'olum_oturum.txt'
$utf8         = New-Object System.Text.UTF8Encoding $false
$gecerliDurum = @('bekliyor', 'aktif', 'tamam', 'basarisiz')
$gecerliTema  = @(
    'altin', 'kan', 'buz', 'zehir', 'karanlik',              # klasik
    'kul', 'abis', 'anor', 'drangleic', 'lothric',          # Dark Souls
    'ashina', 'sakura', 'shura', 'kaynak',                  # Sekiro
    'erdtree', 'ay', 'curuk', 'cilgin', 'golge'             # Elden Ring
)
$gecerliGrup  = @('ds', 'sekiro', 'er')   # tema gruplari: Dark Souls serisi / Sekiro / Elden Ring
$gecerliMod   = @('boss', 'oturum', 'toplam')

Add-Type -Namespace DS2Sayac -Name Klavye -MemberDefinition '[DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey);'

# ---- Yerlesik olum okuyucu ------------------------------------
# DSDeaths.exe'ye gerek kalmadan olum sayisini oyunun belleginden okur.
# Bellek adresleri (pointer zincirleri) DSDeaths projesinden alinmistir:
#   https://github.com/quidrex/DSDeaths  (quidrex)
# Oyun yama alirsa adresler degisebilir; o zaman asagidaki tabloyu guncellemek gerekir.
Add-Type -TypeDefinition @'
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;

namespace Emberlog {
    public class OlumOkuyucu {
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern IntPtr OpenProcess(uint erisim, bool miras, int pid);
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern bool CloseHandle(IntPtr tutamak);
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern bool IsWow64Process(IntPtr tutamak, out bool wow64);
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern bool ReadProcessMemory(IntPtr tutamak, IntPtr adres, byte[] tampon, int boyut, out IntPtr okunan);

        const uint SORGU_VE_OKUMA = 0x0400 | 0x0010; // PROCESS_QUERY_INFORMATION | PROCESS_VM_READ

        class Oyun {
            public string Islem, Ad, Id;
            public long[] Ofset32, Ofset64;
            public Oyun(string islem, string ad, long[] o32, long[] o64, string id) { Islem = islem; Ad = ad; Ofset32 = o32; Ofset64 = o64; Id = id; }
        }

        static readonly Oyun[] OYUNLAR = {
            new Oyun("DARKSOULS",           "Dark Souls: Prepare to Die", new long[] { 0xF78700, 0x5C }, null, "ds1"),
            new Oyun("DarkSoulsII",         "Dark Souls II",              new long[] { 0x1150414, 0x74, 0xB8, 0x34, 0x4, 0x28C, 0x100 },
                                                                          new long[] { 0x16148F0, 0xD0, 0x490, 0x104 }, "ds2"),
            new Oyun("DarkSoulsIII",        "Dark Souls III",             null, new long[] { 0x47572B8, 0x98 }, "ds3"),
            new Oyun("DarkSoulsRemastered", "Dark Souls Remastered",      null, new long[] { 0x1C8A530, 0x98 }, "ds1"),
            new Oyun("sekiro",              "Sekiro",                     null, new long[] { 0x3D5AAC0, 0x90 }, "sekiro"),
            new Oyun("eldenring",           "Elden Ring",                 null, new long[] { 0x3D5DF38, 0x94 }, "er"),
        };

        Process surec;
        IntPtr tutamak = IntPtr.Zero;
        Oyun oyun;
        bool x64;
        long taban;

        public string Durum = "Oyun bekleniyor";
        // Teshis: panelde "Sayac neden calismiyor?" kartinda gosterilir
        public string Surum = "", Mimari = "", Adim = "", ExeAdi = "";
        public long HamDeger = -1;
        public bool Bagli { get { return tutamak != IntPtr.Zero; } }
        public string OyunAdi { get { return oyun == null ? null : oyun.Ad; } }
        public string OyunId { get { return oyun == null ? null : oyun.Id; } }
        public int Pid { get { try { return surec == null ? 0 : surec.Id; } catch { return 0; } } }

        static bool EacAcik() {
            foreach (string ad in new string[] { "EasyAntiCheat", "EasyAntiCheat_EOS", "start_protected_game" }) {
                Process[] p = Process.GetProcessesByName(ad);
                if (p.Length > 0) return true;
            }
            return false;
        }

        public void Kapat() {
            if (tutamak != IntPtr.Zero) CloseHandle(tutamak);
            tutamak = IntPtr.Zero; surec = null; oyun = null;
            Surum = ""; Mimari = ""; ExeAdi = ""; HamDeger = -1;
        }

        bool Baglan() {
            foreach (Oyun o in OYUNLAR) {
                Process[] bulunan = Process.GetProcessesByName(o.Islem);
                if (bulunan.Length == 0) continue;
                // Elden Ring: Easy Anti-Cheat acikken bellege dokunma (ban riski)
                ExeAdi = o.Islem + ".exe";
                if (o.Islem == "eldenring" && EacAcik()) {
                    Durum = "Elden Ring EAC açıkken okunmaz (ban riski) · oyunu EAC kapalı başlat";
                    Adim = "Easy Anti-Cheat çalışıyor: bellek bilerek okunmuyor";
                    return false;
                }
                Process p = bulunan[0];
                IntPtr h = OpenProcess(SORGU_VE_OKUMA, false, p.Id);
                if (h == IntPtr.Zero) {
                    Durum = o.Ad + " bulundu ama okunamadı · sayacı yönetici olarak açmayı dene";
                    Adim = "Windows oyuna erişim izni vermedi (hata " + Marshal.GetLastWin32Error() + ")";
                    return false;
                }
                bool wow64;
                if (!IsWow64Process(h, out wow64)) { CloseHandle(h); Durum = o.Ad + " okunamadı"; Adim = "Oyunun 32/64 bit bilgisi alınamadı"; return false; }
                Mimari = wow64 ? "32 bit" : "64 bit";
                long[] ofset = wow64 ? o.Ofset32 : o.Ofset64;
                if (ofset == null) { CloseHandle(h); Durum = o.Ad + ": bu sürüm desteklenmiyor"; Adim = Mimari + " sürüm için adres yok"; return false; }
                try { taban = p.MainModule.BaseAddress.ToInt64(); }
                catch { CloseHandle(h); Durum = o.Ad + " henüz açılıyor…"; Adim = "Oyun henüz yükleniyor"; return false; }
                try { Surum = p.MainModule.FileVersionInfo.FileVersion ?? ""; } catch { Surum = ""; }
                surec = p; tutamak = h; oyun = o; x64 = !wow64;
                Durum = o.Ad + " bağlandı";
                Adim = "Bağlandı, ölüm sayısı okunuyor";
                return true;
            }
            Durum = "Oyun bekleniyor";
            Adim = "Desteklenen bir oyun çalışmıyor";
            ExeAdi = "";
            return false;
        }

        // Olum sayisini dondurur; oyun kapaliysa ya da o an okunamiyorsa (yukleme ekrani vb.) null
        public int? Oku() {
            if (surec != null) {
                bool kapandi;
                try { kapandi = surec.HasExited; } catch { kapandi = true; }
                if (kapandi) Kapat();
            }
            if (tutamak == IntPtr.Zero && !Baglan()) return null;

            long[] ofset = x64 ? oyun.Ofset64 : oyun.Ofset32;
            long adres = taban;
            byte[] tampon = new byte[8];
            IntPtr okunan;
            for (int i = 0; i < ofset.Length; i++) {
                if (adres == 0) { Adim = "Adres zincirinin " + (i + 1) + ". adımı boş: karakter yüklenmemiş ya da oyun sürümü uyuşmuyor"; HamDeger = -1; return null; }
                adres += ofset[i];
                if (!ReadProcessMemory(tutamak, new IntPtr(adres), tampon, x64 ? 8 : 4, out okunan)) {
                    Adim = "Adres zincirinin " + (i + 1) + ". adımı okunamadı: oyun sürümü uyuşmuyor olabilir"; HamDeger = -1; return null;
                }
                adres = x64 ? BitConverter.ToInt64(tampon, 0) : BitConverter.ToInt32(tampon, 0);
            }
            int deger = (int)adres;
            HamDeger = deger;
            if (deger < 0 || deger > 9999999) { Adim = "Okunan değer anlamsız (" + deger + "): oyun sürümü uyuşmuyor olabilir"; return null; } // anlamsiz deger: yok say
            Adim = "Okunuyor";
            return deger;
        }
    }
}
'@
$okuyucu   = New-Object Emberlog.OlumOkuyucu
$yoneticiMi = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$kaynakAdi = $null   # 'bellek' ya da 'DSDeaths.txt'

# ---- Otomatik boss tanima (ekrandan) ---------------------------
# Oyun penceresinde boss adinin yazdigi bolgenin goruntusunu alir, Windows'un
# yerlesik yazi tanima (OCR) ozelligiyle okur ve listedeki bosslarla eslestirir.
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using System.Text;

namespace Emberlog {
    public static class Ekran {
        [StructLayout(LayoutKind.Sequential)] struct RECT { public int Sol, Ust, Sag, Alt; }
        [StructLayout(LayoutKind.Sequential)] struct POINT { public int X, Y; }
        [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr h, out RECT r);
        [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr h, ref POINT p);
        [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
        [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
        // Ekran olceklendirmesi (%125, %150...) varken koordinatlar ile yakalanan goruntu kaymasin:
        // sayac gercek piksellerle calissin
        static Ekran() { DpiAyarla(); }
        [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr deger);
        static bool dpiTamam;
        // Her monitorun kendi olcegini bilen mod (iki ekranin olcegi farkli olabilir); olmazsa sistem olcegi
        public static void DpiAyarla() {
            if (dpiTamam) return; dpiTamam = true;
            try { if (SetProcessDpiAwarenessContext(new IntPtr(-4))) return; } catch { }
            try { SetProcessDPIAware(); } catch { }
        }
        [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);

        // Test modu: o an onde olan pencerenin ic alani (or. YouTube videosu acik tarayici)
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);

        // Paneli ya da boss adlarini gosteren kendi pencerelerimizi okumayalim (yoksa listedeki adlari "gorur")
        public static string AtlanmaSebebi = "";
        public static string OkunanPencere = "";   // panelde gosterilir: hangi program, hangi ekran
        static bool Atlanacak(IntPtr h) {
            StringBuilder baslik = new StringBuilder(512);
            GetWindowText(h, baslik, 512);
            string b = baslik.ToString();
            string islem = "";
            try { uint pid; GetWindowThreadProcessId(h, out pid); islem = Process.GetProcessById((int)pid).ProcessName.ToLowerInvariant(); } catch { }
            OkunanPencere = (islem.Length > 0 ? islem : "?") + " · " + EkranAdi(h);
            if (b.IndexOf("Emberlog", StringComparison.OrdinalIgnoreCase) >= 0) { AtlanmaSebebi = "panel penceresi"; return true; }
            if (islem == "claude" || islem.StartsWith("powershell") || islem == "cmd" || islem == "windowsterminal" || islem == "obs64") {
                AtlanmaSebebi = islem + " penceresi"; return true;
            }
            AtlanmaSebebi = "";
            return false;
        }

        public static Rectangle OndekiPencere() {
            IntPtr h = GetForegroundWindow();
            if (h == IntPtr.Zero || IsIconic(h)) return Rectangle.Empty;
            if (Atlanacak(h)) return Rectangle.Empty;
            RECT r; if (!GetClientRect(h, out r)) return Rectangle.Empty;
            POINT p = new POINT(); if (!ClientToScreen(h, ref p)) return Rectangle.Empty;
            return new Rectangle(p.X, p.Y, r.Sag - r.Sol, r.Alt - r.Ust);
        }

        // Oyun penceresinin ekrandaki ic alani (kenarlik/baslik haric). Kucultulmusse bos.
        [DllImport("user32.dll")] static extern IntPtr MonitorFromWindow(IntPtr h, uint bayrak);
        [StructLayout(LayoutKind.Sequential)] struct MONITORINFO { public int cbSize; public RECT Alan, Calisma; public uint Bayrak; }
        [DllImport("user32.dll")] static extern bool GetMonitorInfo(IntPtr m, ref MONITORINFO bilgi);
        static string EkranAdi(IntPtr h) {
            try {
                MONITORINFO mi = new MONITORINFO(); mi.cbSize = Marshal.SizeOf(typeof(MONITORINFO));
                if (GetMonitorInfo(MonitorFromWindow(h, 2), ref mi)) return (mi.Bayrak & 1) != 0 ? "ana ekran" : "ikinci ekran";
            } catch { }
            return "ekran ?";
        }

        [DllImport("user32.dll")] static extern bool EnumWindows(PencereGeriCagir cb, IntPtr veri);
        delegate bool PencereGeriCagir(IntPtr h, IntPtr veri);
        [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
        [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int sira);

        // Panelde secilebilecek acik pencereler: "islem|baslik" (OBS'in pencere listesi gibi)
        public static string[] Pencereler() {
            var liste = new System.Collections.Generic.List<string>();
            var gorulen = new System.Collections.Generic.HashSet<string>();
            int benim = Process.GetCurrentProcess().Id;
            EnumWindows(delegate (IntPtr h, IntPtr v) {
                if (!IsWindowVisible(h) || IsIconic(h)) return true;
                if ((GetWindowLong(h, -20) & 0x80) != 0) return true;           // arac penceresi
                StringBuilder baslik = new StringBuilder(256); GetWindowText(h, baslik, 256);
                if (baslik.Length == 0) return true;
                RECT r; if (!GetClientRect(h, out r) || r.Sag - r.Sol < 320 || r.Alt - r.Ust < 200) return true;
                uint pid; GetWindowThreadProcessId(h, out pid);
                if ((int)pid == benim) return true;
                string islem; try { islem = Process.GetProcessById((int)pid).ProcessName; } catch { return true; }
                string kucuk = islem.ToLowerInvariant();
                // Windows'un kendi arka plan pencereleri listede gorunmesin
                if (kucuk == "textinputhost" || kucuk == "applicationframehost" || kucuk == "shellexperiencehost" ||
                    kucuk == "searchhost" || kucuk == "startmenuexperiencehost" || kucuk == "explorer" || kucuk == "lockapp") return true;
                if (gorulen.Add(kucuk)) liste.Add(islem + "|" + baslik.ToString());
                return true;
            }, IntPtr.Zero);
            return liste.ToArray();
        }

        // Secilen programin en buyuk gorunur penceresinin ic alani
        public static Rectangle IslemPenceresi(string islemAdi) {
            Rectangle en = Rectangle.Empty; IntPtr enH = IntPtr.Zero;
            EnumWindows(delegate (IntPtr h, IntPtr v) {
                if (!IsWindowVisible(h) || IsIconic(h)) return true;
                uint pid; GetWindowThreadProcessId(h, out pid);
                string islem; try { islem = Process.GetProcessById((int)pid).ProcessName; } catch { return true; }
                if (!string.Equals(islem, islemAdi, StringComparison.OrdinalIgnoreCase)) return true;
                RECT r; if (!GetClientRect(h, out r)) return true;
                POINT p = new POINT(); if (!ClientToScreen(h, ref p)) return true;
                Rectangle alan = new Rectangle(p.X, p.Y, r.Sag - r.Sol, r.Alt - r.Ust);
                if (alan.Width * alan.Height > en.Width * en.Height) { en = alan; enH = h; }
                return true;
            }, IntPtr.Zero);
            OkunanPencere = enH == IntPtr.Zero ? islemAdi + " · bulunamadi" : islemAdi + " · " + EkranAdi(enH);
            return en;
        }

        public static Rectangle PencereAlani(int pid) {
            try {
                IntPtr h = Process.GetProcessById(pid).MainWindowHandle;
                if (h == IntPtr.Zero || IsIconic(h)) return Rectangle.Empty;
                OkunanPencere = "oyun · " + EkranAdi(h);
                RECT r; if (!GetClientRect(h, out r)) return Rectangle.Empty;
                POINT p = new POINT(); if (!ClientToScreen(h, ref p)) return Rectangle.Empty;
                return new Rectangle(p.X, p.Y, r.Sag - r.Sol, r.Alt - r.Ust);
            } catch { return Rectangle.Empty; }
        }

        // Pencerenin oransal bir bolgesini yakalar (x0,y0,x1,y1: 0..1) ve OCR icin hazirlar
        public static Bitmap Yakala(Rectangle pencere, double x0, double y0, double x1, double y1, out bool karanlik) {
            int x = pencere.X + (int)(pencere.Width * x0), y = pencere.Y + (int)(pencere.Height * y0);
            int w = Math.Max(8, (int)(pencere.Width * (x1 - x0))), hgt = Math.Max(8, (int)(pencere.Height * (y1 - y0)));
            using (Bitmap ham = new Bitmap(w, hgt, PixelFormat.Format32bppArgb)) {
                using (Graphics g = Graphics.FromImage(ham)) g.CopyFromScreen(x, y, 0, 0, new Size(w, hgt));
                return Hazirla(ham, out karanlik);
            }
        }

        // Gri tonlama + ters cevirme + kontrast: oyundaki acik renkli yaziyi beyaz zemin uzerine koyu yazi yapar
        public static Bitmap Hazirla(Bitmap kaynak, out bool karanlik) {
            // Boss adi kucuk ve ince bir yazi: OCR'in okuyabilmesi icin seridi 2 kat buyut
            double olcek = kaynak.Height < 600 ? 2.0 : 1.0;
            int w = (int)(kaynak.Width * olcek), h = (int)(kaynak.Height * olcek);
            Bitmap cikti = new Bitmap(w, h, PixelFormat.Format32bppArgb);
            using (Graphics g = Graphics.FromImage(cikti)) {
                g.InterpolationMode = InterpolationMode.Bilinear;
                g.DrawImage(kaynak, 0, 0, w, h);
            }
            BitmapData v = cikti.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
            byte[] px = new byte[v.Stride * h];
            Marshal.Copy(v.Scan0, px, 0, px.Length);
            int enParlak = 0;
            for (int i = 0; i < px.Length; i += 4) {
                int lum = (px[i + 2] * 30 + px[i + 1] * 59 + px[i] * 11) / 100;
                if (lum > enParlak) enParlak = lum;
                // 60 altini zemin say, ustunu gerer: yazi koyulasir
                int d = 255 - Math.Max(0, Math.Min(255, (lum - 60) * 255 / 150));
                px[i] = px[i + 1] = px[i + 2] = (byte)d; px[i + 3] = 255;
            }
            Marshal.Copy(px, 0, v.Scan0, px.Length);
            cikti.UnlockBits(v);
            karanlik = enParlak < 14; // tamamen siyah: tam ekran (exclusive) mod ya da yukleme ekrani
            return cikti;
        }

        // Hazirlanmis goruntu bir oncekiyle neredeyse ayni mi? Ayniysa OCR'i tekrar calistirmaya gerek yok.
        // Seyrek bir izgaradan ornek alir; kanal: 0 = boss adi seridi, 1 = ekran ortasi (zafer yazisi)
        static byte[][] oncekiOrnek = new byte[2][];
        public static bool Degisti(Bitmap bmp, int kanal) {
            const int adim = 4;
            int w = bmp.Width, h = bmp.Height;
            int sx = (w + adim - 1) / adim, sy = (h + adim - 1) / adim;
            byte[] ornek = new byte[sx * sy];
            BitmapData v = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
            byte[] satir = new byte[v.Stride];
            int n = 0;
            for (int y = 0; y < h; y += adim) {
                Marshal.Copy(new IntPtr(v.Scan0.ToInt64() + (long)y * v.Stride), satir, 0, v.Stride);
                for (int x = 0; x < w; x += adim) ornek[n++] = satir[x * 4];
            }
            bmp.UnlockBits(v);
            byte[] onceki = oncekiOrnek[kanal];
            oncekiOrnek[kanal] = ornek;
            if (onceki == null || onceki.Length != ornek.Length) return true;
            // Belirgin degisen nokta sayisi binde 3'u gecerse yeni bir goruntu say
            int farkli = 0, sinir = Math.Max(4, ornek.Length * 3 / 1000);
            for (int i = 0; i < ornek.Length; i++) {
                if (Math.Abs(ornek[i] - onceki[i]) > 48 && ++farkli > sinir) return true;
            }
            return false;
        }
        public static void DegisimSifirla() { oncekiOrnek[0] = null; oncekiOrnek[1] = null; }

        public static string Normal(string s) {
            if (s == null) return "";
            StringBuilder b = new StringBuilder();
            bool bosluk = false;
            foreach (char c in s.ToLowerInvariant()) {
                if (char.IsLetterOrDigit(c)) { b.Append(c); bosluk = false; }
                else if (!bosluk && b.Length > 0) { b.Append(' '); bosluk = true; }
            }
            return b.ToString().Trim();
        }

        static int Mesafe(string a, string b) {
            int[] onceki = new int[b.Length + 1], simdi = new int[b.Length + 1];
            for (int j = 0; j <= b.Length; j++) onceki[j] = j;
            for (int i = 1; i <= a.Length; i++) {
                simdi[0] = i;
                for (int j = 1; j <= b.Length; j++) {
                    int m = a[i - 1] == b[j - 1] ? 0 : 1;
                    simdi[j] = Math.Min(Math.Min(simdi[j - 1] + 1, onceki[j] + 1), onceki[j - 1] + m);
                }
                int[] t = onceki; onceki = simdi; simdi = t;
            }
            return onceki[b.Length];
        }

        static double Oran(string a, string b) {
            int n = Math.Max(a.Length, b.Length);
            return n == 0 ? 0 : 1.0 - (double)Mesafe(a, b) / n;
        }

        // kisa metni uzun metnin icinde kayan pencereyle arar (OCR'in fazladan okudugu harfleri tolere eder)
        static double Icinde(string kisa, string uzun) {
            if (kisa.Length == 0) return 0;
            if (uzun.Length <= kisa.Length) return Oran(kisa, uzun);
            double en = 0;
            for (int i = 0; i + kisa.Length <= uzun.Length; i++) {
                double o = Oran(kisa, uzun.Substring(i, kisa.Length));
                if (o > en) en = o;
            }
            return en;
        }

        // OCR satiri ile boss adi ne kadar benziyor (0..1)
        public static double Eslesme(string satir, string bossAdi) {
            string s = Normal(satir), a = Normal(bossAdi);
            if (s.Length < 4 || a.Length < 4) return 0;
            double en = Oran(s, a);
            en = Math.Max(en, Icinde(a, s));                                  // ekranda adin etrafinda fazladan yazi var
            if (s.Length >= 8) en = Math.Max(en, Icinde(s, a) * 0.95);        // ekranda adin bir kismi yaziyor
            // "Ornstein and Smough" gibi coklu bosslar: parcalari ayri ayri ara
            foreach (string parca in bossAdi.Split(new string[] { ",", " and ", " & " }, StringSplitOptions.RemoveEmptyEntries)) {
                string p = Normal(parca);
                if (p.Length < 6 || p.StartsWith("the ") || p == a) continue;
                en = Math.Max(en, Icinde(p, s) * 0.92);
            }
            return en;
        }
    }

    // Monitor listesi ve tam ekran (DXGI Desktop Duplication) yakalama.
    // Tam ekran oyunlar normal ekran goruntusunde siyah cikabilir; bu yontem (OBS'in
    // "Ekran Yakalama"si gibi) dogrudan ekran kartindan kare alir.
    public static class TamEkran {
        static TamEkran() { Ekran.DpiAyarla(); }   // gercek piksellerle calis
        [DllImport("user32.dll")] static extern bool EnumDisplayMonitors(IntPtr hdc, IntPtr klip, MonitorGeriCagir cb, IntPtr veri);
        delegate bool MonitorGeriCagir(IntPtr m, IntPtr hdc, ref RECT r, IntPtr veri);
        [StructLayout(LayoutKind.Sequential)] struct RECT { public int Sol, Ust, Sag, Alt; }
        [StructLayout(LayoutKind.Sequential)] struct MONITORINFO { public int cbSize; public RECT Alan, Calisma; public uint Bayrak; }
        [DllImport("user32.dll")] static extern bool GetMonitorInfo(IntPtr m, ref MONITORINFO bilgi);

        // Tum monitorler: ana ekran once, sonra soldan saga
        public static Rectangle[] Ekranlar() {
            var liste = new System.Collections.Generic.List<System.Collections.Generic.KeyValuePair<bool, Rectangle>>();
            EnumDisplayMonitors(IntPtr.Zero, IntPtr.Zero, delegate (IntPtr m, IntPtr hdc, ref RECT r, IntPtr v) {
                MONITORINFO mi = new MONITORINFO(); mi.cbSize = Marshal.SizeOf(typeof(MONITORINFO));
                bool ana = GetMonitorInfo(m, ref mi) && (mi.Bayrak & 1) != 0;
                liste.Add(new System.Collections.Generic.KeyValuePair<bool, Rectangle>(ana, new Rectangle(r.Sol, r.Ust, r.Sag - r.Sol, r.Alt - r.Ust)));
                return true;
            }, IntPtr.Zero);
            liste.Sort(delegate (System.Collections.Generic.KeyValuePair<bool, Rectangle> a, System.Collections.Generic.KeyValuePair<bool, Rectangle> b) {
                if (a.Key != b.Key) return a.Key ? -1 : 1;
                return a.Value.X.CompareTo(b.Value.X);
            });
            Rectangle[] sonuc = new Rectangle[liste.Count];
            for (int i = 0; i < liste.Count; i++) sonuc[i] = liste[i].Value;
            return sonuc;
        }

        // ---- COM: sanal tablo (vtable) uzerinden cagri ----
        static T Fn<T>(IntPtr nesne, int sira) where T : class {
            IntPtr tablo = Marshal.ReadIntPtr(nesne);
            return Marshal.GetDelegateForFunctionPointer(Marshal.ReadIntPtr(tablo, sira * IntPtr.Size), typeof(T)) as T;
        }
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int QIDel(IntPtr s, ref Guid iid, out IntPtr o);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate uint RelDel(IntPtr s);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int EnumDel(IntPtr s, uint i, out IntPtr o);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int DescDel(IntPtr s, IntPtr d);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int DupDel(IntPtr s, IntPtr aygit, out IntPtr o);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int AcqDel(IntPtr s, uint ms, IntPtr bilgi, out IntPtr kaynak);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int RelFrameDel(IntPtr s);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate void TexDescDel(IntPtr s, IntPtr d);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int CreateTexDel(IntPtr s, IntPtr d, IntPtr ilk, out IntPtr o);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate void CopyDel(IntPtr s, IntPtr hedef, IntPtr kaynak);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int MapDel(IntPtr s, IntPtr kaynak, uint alt, uint tur, uint bayrak, IntPtr esleme);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate void UnmapDel(IntPtr s, IntPtr kaynak, uint alt);

        [DllImport("dxgi.dll")] static extern int CreateDXGIFactory1(ref Guid iid, out IntPtr f);
        [DllImport("d3d11.dll")] static extern int D3D11CreateDevice(IntPtr adapter, int tur, IntPtr yazilim, uint bayrak, IntPtr seviyeler, uint sayi, uint sdk, out IntPtr aygit, out int seviye, out IntPtr baglam);

        static Guid IID_Factory1 = new Guid("770aae78-f26f-4dba-a829-253c83d1b387");
        static Guid IID_Output1  = new Guid("00cddea8-939b-4b83-a340-a685226666cc");
        static Guid IID_Tex2D    = new Guid("6f15aaf2-d208-4e89-9ab4-489535d34f9c");
        const int BEKLEME_ASIMI = unchecked((int)0x887A0027);

        static void Birak(ref IntPtr p) { if (p != IntPtr.Zero) { Fn<RelDel>(p, 2)(p); p = IntPtr.Zero; } }

        static IntPtr aygit, baglam, kopya, ara;     // d3d aygiti, baglam, cogaltma, CPU'dan okunabilir doku
        static Rectangle kopyaAlani = Rectangle.Empty; // cogaltilan monitorun masaustu koordinatlari
        static int araW, araH;
        static bool araDolu;
        public static string Hata = "";

        public static void Kapat() { Birak(ref ara); Birak(ref kopya); Birak(ref baglam); Birak(ref aygit); kopyaAlani = Rectangle.Empty; araDolu = false; }

        // Verilen noktayi iceren monitor icin cogaltma baslat (gerekirse)
        static bool Hazirla(Point nokta) {
            if (kopya != IntPtr.Zero && kopyaAlani.Contains(nokta)) return true;
            Kapat();
            IntPtr fabrika;
            if (CreateDXGIFactory1(ref IID_Factory1, out fabrika) < 0) { Hata = "DXGI baslatilamadi"; return false; }
            IntPtr desc = Marshal.AllocHGlobal(128);
            try {
                for (uint a = 0; ; a++) {
                    IntPtr adaptor;
                    if (Fn<EnumDel>(fabrika, 7)(fabrika, a, out adaptor) < 0) break;
                    for (uint o = 0; ; o++) {
                        IntPtr cikis;
                        if (Fn<EnumDel>(adaptor, 7)(adaptor, o, out cikis) < 0) break;
                        Fn<DescDel>(cikis, 7)(cikis, desc);
                        int sol = Marshal.ReadInt32(desc, 64), ust = Marshal.ReadInt32(desc, 68), sag = Marshal.ReadInt32(desc, 72), alt = Marshal.ReadInt32(desc, 76);
                        Rectangle r = new Rectangle(sol, ust, sag - sol, alt - ust);
                        if (r.Contains(nokta)) {
                            int seviye;
                            int hr = D3D11CreateDevice(adaptor, 0, IntPtr.Zero, 0x20, IntPtr.Zero, 0, 7, out aygit, out seviye, out baglam);
                            if (hr >= 0) {
                                IntPtr cikis1;
                                if (Fn<QIDel>(cikis, 0)(cikis, ref IID_Output1, out cikis1) >= 0) {
                                    hr = Fn<DupDel>(cikis1, 22)(cikis1, aygit, out kopya);
                                    Birak(ref cikis1);
                                    if (hr < 0) { kopya = IntPtr.Zero; Hata = "Ekran cogaltilamadi (0x" + hr.ToString("X8") + ")"; }
                                    else { kopyaAlani = r; Hata = ""; }
                                }
                            } else Hata = "Ekran karti aygiti acilamadi (0x" + hr.ToString("X8") + ")";
                            Birak(ref cikis); Birak(ref adaptor);
                            if (kopya == IntPtr.Zero) Kapat();
                            return kopya != IntPtr.Zero;
                        }
                        Birak(ref cikis);
                    }
                    Birak(ref adaptor);
                }
                Hata = "Bu bolgeyi iceren ekran bulunamadi";
                return false;
            } finally { Marshal.FreeHGlobal(desc); Birak(ref fabrika); }
        }

        // Ekranin verilen alanindan oransal bolgeyi yakalar (x0..y1: 0..1)
        public static Bitmap Yakala(Rectangle alan, double x0, double y0, double x1, double y1, out bool karanlik) {
            karanlik = false;
            Rectangle hedef = new Rectangle(alan.X + (int)(alan.Width * x0), alan.Y + (int)(alan.Height * y0),
                                            Math.Max(8, (int)(alan.Width * (x1 - x0))), Math.Max(8, (int)(alan.Height * (y1 - y0))));
            if (!Hazirla(new Point(hedef.X + hedef.Width / 2, hedef.Y + hedef.Height / 2))) return null;

            IntPtr bilgi = Marshal.AllocHGlobal(64), kaynak;
            try {
              // Ilk karelerde sadece fare guncellemesi gelebilir (goruntu yok): gercek kare gelene kadar birkac kez dene
              for (int deneme = 0; deneme < (araDolu ? 1 : 6); deneme++) {
                int hr = Fn<AcqDel>(kopya, 8)(kopya, (uint)(araDolu ? 60 : 150), bilgi, out kaynak);
                if (hr >= 0 && Marshal.ReadInt64(bilgi, 0) == 0) {
                    // LastPresentTime = 0: bu karede ekran goruntusu yok
                    Birak(ref kaynak); Fn<RelFrameDel>(kopya, 14)(kopya);
                    continue;
                }
                if (hr >= 0) {
                    try {
                        IntPtr doku;
                        if (Fn<QIDel>(kaynak, 0)(kaynak, ref IID_Tex2D, out doku) >= 0) {
                            IntPtr d = Marshal.AllocHGlobal(64);   // D3D11_TEXTURE2D_DESC: 11 alan = 44 bayt
                            try {
                                Fn<TexDescDel>(doku, 10)(doku, d);
                                int w = Marshal.ReadInt32(d, 0), h = Marshal.ReadInt32(d, 4), bicim = Marshal.ReadInt32(d, 16);
                                if (bicim != 87) { Hata = "Ekran bicimi desteklenmiyor (HDR acik olabilir)"; }
                                else {
                                    if (ara == IntPtr.Zero || araW != w || araH != h) {
                                        Birak(ref ara);
                                        // CPU'dan okunabilir kopya doku: Width, Height, Mip=1, Array=1, BGRA, Sample=1/0, Usage=STAGING, Bind=0, CPUAccess=READ
                                        IntPtr yeni;
                                        IntPtr d2 = Marshal.AllocHGlobal(64);
                                        int[] alanlar = { w, h, 1, 1, 87, 1, 0, 3, 0, 0x20000, 0 };
                                        for (int i = 0; i < alanlar.Length; i++) Marshal.WriteInt32(d2, i * 4, alanlar[i]);
                                        int hr2 = Fn<CreateTexDel>(aygit, 5)(aygit, d2, IntPtr.Zero, out yeni);
                                        Marshal.FreeHGlobal(d2);
                                        if (hr2 < 0) { Hata = "Kopya doku olusturulamadi"; }
                                        else { ara = yeni; araW = w; araH = h; araDolu = false; }
                                    }
                                    if (ara != IntPtr.Zero) { Fn<CopyDel>(baglam, 47)(baglam, ara, doku); araDolu = true; }
                                }
                            } finally { Marshal.FreeHGlobal(d); Birak(ref doku); }
                        }
                    } finally { Birak(ref kaynak); Fn<RelFrameDel>(kopya, 14)(kopya); }
                } else if (hr != BEKLEME_ASIMI) {
                    // Erisim kaybi (cozunurluk degisti, UAC ekrani vb.): bir sonraki seferde yeniden baslat
                    Hata = "Ekran yakalama yeniden baslatiliyor (0x" + hr.ToString("X8") + ")";
                    Kapat();
                    return null;
                }
                break;
              }
            } finally { Marshal.FreeHGlobal(bilgi); }

            if (!araDolu) { if (Hata.Length == 0) Hata = "Ilk kare bekleniyor"; return null; }

            // Kopya dokuyu oku, istenen bolgeyi Bitmap'e al
            Rectangle yerel = new Rectangle(hedef.X - kopyaAlani.X, hedef.Y - kopyaAlani.Y, hedef.Width, hedef.Height);
            yerel.Intersect(new Rectangle(0, 0, araW, araH));
            if (yerel.Width < 8 || yerel.Height < 8) { Hata = "Bolge ekranin disinda"; return null; }
            IntPtr esleme = Marshal.AllocHGlobal(16);
            try {
                if (Fn<MapDel>(baglam, 14)(baglam, ara, 0, 1, 0, esleme) < 0) { Hata = "Kare okunamadi"; return null; }
                try {
                    IntPtr veri = Marshal.ReadIntPtr(esleme, 0);
                    int adim = Marshal.ReadInt32(esleme, IntPtr.Size);
                    using (Bitmap ham = new Bitmap(yerel.Width, yerel.Height, PixelFormat.Format32bppArgb)) {
                        BitmapData bd = ham.LockBits(new Rectangle(0, 0, yerel.Width, yerel.Height), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
                        byte[] satir = new byte[yerel.Width * 4];
                        for (int y = 0; y < yerel.Height; y++) {
                            Marshal.Copy(new IntPtr(veri.ToInt64() + (long)(yerel.Y + y) * adim + yerel.X * 4), satir, 0, satir.Length);
                            Marshal.Copy(satir, 0, new IntPtr(bd.Scan0.ToInt64() + (long)y * bd.Stride), satir.Length);
                        }
                        ham.UnlockBits(bd);
                        Hata = "";
                        return Ekran.Hazirla(ham, out karanlik);
                    }
                } finally { Fn<UnmapDel>(baglam, 15)(baglam, ara, 0); }
            } finally { Marshal.FreeHGlobal(esleme); }
        }
    }
}
'@

# Boss adinin ekranda yazdigi bolge (pencereye oranla: x0, y0, x1, y1)
$TANIMA_BOLGE = @{
    ds1    = @(0.15, 0.72, 0.80, 0.90)
    ds2    = @(0.15, 0.74, 0.80, 0.91)
    ds3    = @(0.15, 0.72, 0.80, 0.88)
    er     = @(0.15, 0.72, 0.80, 0.88)
    sekiro = @(0.01, 0.02, 0.45, 0.16)
}
# Boss kesilince ortada cikan yazilar (otomatik "kesildi" icin)
$ZAFER_SOZLERI = @('victory achieved', 'enemy felled', 'demigod felled', 'legend felled', 'god slain', 'heir of fire destroyed', 'immortality severed')

$ocrMotor = $null
$ocrHata  = $null
try {
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Globalization.Language, Windows.Foundation, ContentType = WindowsRuntime]
    $asTaskGenel = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
    } | Select-Object -First 1
    # Boss adlari Ingilizce: varsa Ingilizce OCR, yoksa Windows dili
    $ingilizce = New-Object Windows.Globalization.Language 'en-US'
    if ([Windows.Media.Ocr.OcrEngine]::IsLanguageSupported($ingilizce)) { $ocrMotor = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($ingilizce) }
    if ($null -eq $ocrMotor) { $ocrMotor = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages() }
    if ($null -eq $ocrMotor) { $ocrHata = 'Windows yazi tanima dili bulunamadi' }
} catch { $ocrHata = 'Windows yazi tanima kullanilamiyor: ' + $_.Exception.Message }

function Wait-WinRT($islem, [Type]$tur) {
    $gorev = $asTaskGenel.MakeGenericMethod($tur).Invoke($null, @($islem))
    [void]$gorev.Wait(4000)
    return $gorev.Result
}

function Read-Ocr([System.Drawing.Bitmap]$bmp, [bool]$onizle = $true) {
    $ms = New-Object IO.MemoryStream
    try {
        $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
        if ($onizle) { $script:tanimaPng = $ms.ToArray() }   # panel onizlemesi icin (sadece bellekte)
        $ms.Position = 0
        $ras = [System.IO.WindowsRuntimeStreamExtensions]::AsRandomAccessStream($ms)
        $coz = Wait-WinRT ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($ras)) ([Windows.Graphics.Imaging.BitmapDecoder])
        $sb  = Wait-WinRT ($coz.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
        $son = Wait-WinRT ($ocrMotor.RecognizeAsync($sb)) ([Windows.Media.Ocr.OcrResult])
        $sb.Dispose()
        return @($son.Lines | ForEach-Object { $_.Text })
    } finally { $ms.Dispose() }
}

# ---- Arka planda seri okuma --------------------------------------
# Ekran yakalama + yazi tanima ayri bir is parcaciginda surekli calisir (saniyede 3-4 okuma).
# Ana dongu sadece sonuclari eslestirir; boylece kisayol tuslari ve panel takilmaz.
$TANIMA_ISCI = {
    param($p)
    $ErrorActionPreference = 'Continue'
    Add-Type -AssemblyName System.Drawing, System.Runtime.WindowsRuntime
    $null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Globalization.Language, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Graphics.Imaging.SoftwareBitmap, Windows.Foundation, ContentType = WindowsRuntime]
    $asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
    } | Select-Object -First 1
    $dil = New-Object Windows.Globalization.Language 'en-US'
    $motor = $null
    if ([Windows.Media.Ocr.OcrEngine]::IsLanguageSupported($dil)) { $motor = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($dil) }
    if ($null -eq $motor) { $motor = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages() }

    function Bekle($islem, [Type]$tur) {
        $g = $asTask.MakeGenericMethod($tur).Invoke($null, @($islem)); [void]$g.Wait(4000); return $g.Result
    }
    # Pikselleri dogrudan OCR'a ver (PNG'ye cevirip geri acmak gereksiz is). Onizleme icin ham pikseller saklanir.
    function Oku([System.Drawing.Bitmap]$bmp, [ref]$ham) {
        $w = $bmp.Width; $h = $bmp.Height
        $bd = $bmp.LockBits((New-Object System.Drawing.Rectangle 0, 0, $w, $h), [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $bayt = New-Object byte[] ($w * 4 * $h)
        for ($y = 0; $y -lt $h; $y++) { [System.Runtime.InteropServices.Marshal]::Copy([IntPtr]($bd.Scan0.ToInt64() + [long]$y * $bd.Stride), $bayt, $y * $w * 4, $w * 4) }
        $bmp.UnlockBits($bd)
        $ham.Value = @{ w = $w; h = $h; bayt = $bayt }
        $tampon = [System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions]::AsBuffer($bayt)
        $sb = [Windows.Graphics.Imaging.SoftwareBitmap]::CreateCopyFromBuffer($tampon, [Windows.Graphics.Imaging.BitmapPixelFormat]::Bgra8, $w, $h)
        try {
            $son = Bekle ($motor.RecognizeAsync($sb)) ([Windows.Media.Ocr.OcrResult])
            return @($son.Lines | ForEach-Object { $_.Text })
        } finally { $sb.Dispose() }
    }
    function Al($alan, $b, [bool]$tam, [ref]$karanlik) {
        $k = $false
        if ($tam) { $bmp = [Emberlog.TamEkran]::Yakala($alan, $b[0], $b[1], $b[2], $b[3], [ref]$k) }
        else      { $bmp = [Emberlog.Ekran]::Yakala($alan, $b[0], $b[1], $b[2], $b[3], [ref]$k) }
        $karanlik.Value = $k
        return $bmp
    }

    $oncekiTam = $false
    $atlanan = 0; $sonAlan = $null; $sonTam = $false; $sonOrta = @()
    while (-not $p.dur) {
        try {
            if (-not $p.calis) { Start-Sleep -Milliseconds 200; continue }
            $tam = [bool]$p.tamEkran
            if ($oncekiTam -and -not $tam) { [Emberlog.TamEkran]::Kapat() }
            $oncekiTam = $tam

            $alan = [System.Drawing.Rectangle]::Empty
            switch ([string]$p.kaynak) {
                'ekran' {
                    $liste = [Emberlog.TamEkran]::Ekranlar(); $no = [int]$p.ekranNo
                    if ($no -lt $liste.Length) { $alan = $liste[$no]; [Emberlog.Ekran]::OkunanPencere = ('{0}. ekranin tamami' -f ($no + 1)) }
                }
                'onde' { $alan = [Emberlog.Ekran]::OndekiPencere() }
                'pencere' { $alan = [Emberlog.Ekran]::IslemPenceresi([string]$p.islemAdi) }
                default { $alan = [Emberlog.Ekran]::PencereAlani([int]$p.pid) }
            }
            if ($alan.IsEmpty -or $alan.Width -lt 200) {
                $sebep = [Emberlog.Ekran]::AtlanmaSebebi
                $p.hata = if ($p.kaynak -eq 'onde' -and $sebep) { "Test modu: one videoyu al (su an $sebep onde, okunmuyor)" }
                          elseif ($p.kaynak -eq 'oyun') { 'Oyun penceresi gorunmuyor (kucultulmus olabilir)' }
                          elseif ($p.kaynak -eq 'pencere') { "Secilen pencere ($($p.islemAdi)) acik degil ya da kucultulmus" }
                          else { 'Okunacak ekran bulunamadi' }
                $p.pencere = [Emberlog.Ekran]::OkunanPencere
                $p.sira = $p.sira + 1
                Start-Sleep -Milliseconds 300
                continue
            }

            $karanlik = $false
            $bmp = Al $alan $p.bolge $tam ([ref]$karanlik)
            if ($null -eq $bmp) {
                $p.hata = 'Tam ekran yakalama: ' + [Emberlog.TamEkran]::Hata
                $p.sira = $p.sira + 1
                Start-Sleep -Milliseconds 300
                continue
            }
            # Yuk azaltma: siyah ya da bir oncekiyle ayni goruntude OCR calistirilmaz, son sonuc kullanilir.
            # Yine de birkac saniyede bir zorla okunur (gecici bir OCR hatasi takili kalmasin).
            $zorla = (++$atlanan -ge 8) -or ($alan -ne $sonAlan) -or ($tam -ne $sonTam)
            $sonAlan = $alan; $sonTam = $tam
            try {
                if ($karanlik) {
                    $satir = @(); $p.onizleme = $null
                    [Emberlog.Ekran]::DegisimSifirla()
                } elseif ([Emberlog.Ekran]::Degisti($bmp, 0) -or $zorla) {
                    $ham = $null
                    $satir = Oku $bmp ([ref]$ham)
                    $p.onizleme = $ham
                    $atlanan = 0
                } else {
                    $satir = @($p.satirlar)
                }
            } finally { $bmp.Dispose() }

            # Otomatik "kesildi" icin ekranin ortasindaki zafer yazisini da oku (sadece gerektiginde)
            $orta = @()
            if ($p.zaferAra -and -not $karanlik) {
                $k2 = $false
                $ob = Al $alan @(0.10, 0.36, 0.90, 0.64) $tam ([ref]$k2)
                if ($null -ne $ob) {
                    try {
                        if ([Emberlog.Ekran]::Degisti($ob, 1) -or $zorla) { $bos = $null; $orta = Oku $ob ([ref]$bos); $sonOrta = $orta }
                        else { $orta = $sonOrta }
                    } finally { $ob.Dispose() }
                }
            } else { $sonOrta = @() }

            $p.karanlik = $karanlik
            $p.satirlar = $satir
            $p.ortaSatirlar = $orta
            $p.pencere = [Emberlog.Ekran]::OkunanPencere
            $p.hata = $null
            $p.sira = $p.sira + 1
        } catch {
            $p.hata = 'Okuma hatasi: ' + $_.Exception.Message
            $p.sira = $p.sira + 1
        }
        # Parca parca bekle: ana dongu araligi kisaltirsa (boss goruldu) hemen hizlan
        $bekleBas = [Environment]::TickCount
        while (-not $p.dur -and ([Environment]::TickCount - $bekleBas) -lt [int]$p.aralik) { Start-Sleep -Milliseconds 100 }
    }
}

$tanimaPng = $null
$tanima = [ordered]@{
    durum     = 'Kapali'
    metin     = ''
    gorulen   = $null     # en son ekranda gorulen boss (listeden)
    aday      = -1
    adaySayi  = 0
    sonGorus  = [datetime]::MinValue   # aktif bossun adi en son ne zaman goruldu
    olumBas   = $null                  # bar kaybolunca olum sayisi
}

$paylas = [hashtable]::Synchronized(@{
    calis = $false; dur = $false; kaynak = 'oyun'; pid = 0; ekranNo = 0; islemAdi = ''; bolge = @(0.0, 0.0, 1.0, 1.0)
    tamEkran = $false; zaferAra = $false; aralik = 600
    sira = 0; satirlar = @(); ortaSatirlar = @(); onizleme = $null; karanlik = $false; hata = $null; pencere = ''
})
$sonSira = 0
$isci = $null
if (-not $ocrHata) {
    $isciRs = [runspacefactory]::CreateRunspace()
    $isciRs.Open()
    $isci = [powershell]::Create()
    $isci.Runspace = $isciRs
    [void]$isci.AddScript($TANIMA_ISCI).AddArgument($paylas)
    $isciSonuc = $isci.BeginInvoke()
}

function Stop-Tanima {
    $paylas.dur = $true
    if ($isci) { try { [void]$isci.Stop() } catch { }; try { $isci.Runspace.Close(); $isci.Dispose() } catch { } }
}

function Find-Boss([string[]]$satirlar) {
    # En iyi eslesen boss: skoru en yuksek olanlar icinden listede ilk siradaki (ayni adli asamalar icin)
    $skorlar = @{}
    $enYuksek = 0.0
    for ($k = 0; $k -lt $s.hedefler.Count; $k++) {
        $h = $s.hedefler[$k]
        if ($h.durum -eq 'tamam') { continue }
        $en = 0.0
        foreach ($satir in $satirlar) { $en = [Math]::Max($en, [Emberlog.Ekran]::Eslesme($satir, $h.ad)) }
        $skorlar[$k] = $en
        if ($en -gt $enYuksek) { $enYuksek = $en }
    }
    if ($enYuksek -lt 0.8) { return @(-1, $enYuksek) }
    for ($k = 0; $k -lt $s.hedefler.Count; $k++) {
        if ($skorlar.ContainsKey($k) -and $skorlar[$k] -ge ($enYuksek - 0.08)) { return @($k, $skorlar[$k]) }
    }
    return @(-1, $enYuksek)
}

# Ana dongude her turda cagrilir: arka plandaki okuyucuya ayarlari verir, yeni sonuc varsa eslestirir
function Invoke-BossTanima {
    $calis = $s.otoTani -and -not $ocrHata -and ($s.tanimaTest -or $okuyucu.Bagli)
    if ($calis) {
        $paylas.bolge    = if ($s.tanimaTest) { $TANIMA_BOLGE[$s.tanimaTestOyun] } else { $TANIMA_BOLGE[$okuyucu.OyunId] }
        $kay = [string]$s.tanimaKaynak
        if ($kay -match '^ekran:(\d+)$')      { $paylas.kaynak = 'ekran'; $paylas.ekranNo = [int]$Matches[1] }
        elseif ($kay -match '^pencere:(.+)$') { $paylas.kaynak = 'pencere'; $paylas.islemAdi = $Matches[1] }
        elseif ($s.tanimaTest)                { $paylas.kaynak = 'onde' }
        else                                  { $paylas.kaynak = 'oyun' }
        $paylas.pid      = $okuyucu.Pid
        $paylas.tamEkran = [bool]$s.tamEkranYakala
        $paylas.zaferAra = [bool]($s.otoKesildi -and (Get-AktifIndeks) -ge 0 -and ((Get-Date) - $tanima.sonGorus).TotalSeconds -lt 12 -and $script:toplam -eq $tanima.olumBas)
        # Uyarlanabilir hiz: ekranda boss adi varken ya da az once gorulduyse hizli oku (0,6 sn),
        # yoksa yavas oku (1,5 sn). Boss girisi yine 2-3 saniyede yakalanir, bos zamanda islemci dinlenir.
        $sicak = $paylas.zaferAra -or $tanima.aday -ge 0 -or ((Get-Date) - $tanima.sonGorus).TotalSeconds -lt 15
        $paylas.aralik = if ($sicak) { 600 } else { 1500 }
    }
    $paylas.calis = $calis
    if (-not $s.otoTani) { $tanima.durum = 'Kapali'; return }
    if ($ocrHata) { $tanima.durum = $ocrHata; return }
    if (-not $calis) { $tanima.durum = 'Oyun bekleniyor'; return }

    if ($paylas.sira -eq $script:sonSira) { return }   # yeni okuma yok
    $script:sonSira = $paylas.sira
    if ($paylas.hata) { $tanima.durum = $paylas.hata; $tanima.metin = ''; return }
    if ($paylas.karanlik) {
        $tanima.metin = ''
        $tanima.durum = 'Ekran siyah gorunuyor: "Tam ekran yakalama"yi ac ya da oyunu "Kenarliksiz pencere" moduna al'
        return
    }
    $satirlar = @($paylas.satirlar)
    $tanima.metin = ($satirlar -join '  |  ')
    $bulunan = Find-Boss $satirlar
    $k = [int]$bulunan[0]

    if ($k -ge 0) {
        $tanima.gorulen = $s.hedefler[$k].ad
        if ($tanima.aday -eq $k) { $tanima.adaySayi++ } else { $tanima.aday = $k; $tanima.adaySayi = 1 }
        if ($s.hedefler[$k].durum -eq 'aktif') {
            $tanima.sonGorus = Get-Date; $tanima.olumBas = $script:toplam
            $tanima.durum = 'Savasta: ' + $s.hedefler[$k].ad
        } elseif ($tanima.adaySayi -ge 2) {
            # Iki okumada ust uste goruldu: bu bossu aktif yap
            Set-Aktif $k
            Save-Durum
            Show-Durum ('OTO: ' + $s.hedefler[$k].ad)
            $tanima.sonGorus = Get-Date; $tanima.olumBas = $script:toplam
            $tanima.durum = 'Tanindi: ' + $s.hedefler[$k].ad
        } else {
            $tanima.durum = 'Goruldu, dogrulaniyor: ' + $s.hedefler[$k].ad
        }
        return
    }

    $tanima.aday = -1; $tanima.adaySayi = 0; $tanima.gorulen = $null
    $tanima.durum = 'Boss adi gorunmuyor'

    # Otomatik kesildi: boss adi az once kayboldu, olum artmadi ve ekranin ortasinda zafer yazisi var
    $ortaMetin = [Emberlog.Ekran]::Normal((@($paylas.ortaSatirlar) -join ' '))
    if ($s.otoKesildi -and $ortaMetin -and (Get-AktifIndeks) -ge 0 -and ((Get-Date) - $tanima.sonGorus).TotalSeconds -lt 12) {
        foreach ($soz in $ZAFER_SOZLERI) {
            if ($ortaMetin.Contains($soz)) {
                $tanima.sonGorus = [datetime]::MinValue
                $paylas.ortaSatirlar = @()
                Invoke-BossBitir 'tamam' 'OTO KESILDI'
                $tanima.durum = 'Boss kesildi (otomatik)'
                break
            }
        }
    }
}

# Panelde secilebilsin diye acik pencereler: @{ deger = 'pencere:brave'; ad = 'brave — YouTube...' }
$listeOnbellek = @{ zaman = [datetime]::MinValue; pencere = @(); ekran = @() }
function Get-PencereListesi {
    if (((Get-Date) - $listeOnbellek.zaman).TotalSeconds -lt 3) { return $listeOnbellek.pencere }
    $listeOnbellek.pencere = @(Get-PencereListesiTaze)
    $listeOnbellek.ekran   = @(Get-EkranListesiTaze)
    $listeOnbellek.zaman   = Get-Date
    return $listeOnbellek.pencere
}
function Get-EkranListesi { [void](Get-PencereListesi); return $listeOnbellek.ekran }

# Panelde gosterilecek onizleme: ham pikselleri sadece istenince PNG'ye cevir
function Get-OnizlemePng {
    $o = $paylas.onizleme
    if ($null -eq $o) { return $null }
    $bmp = New-Object System.Drawing.Bitmap $o.w, $o.h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $bd = $bmp.LockBits((New-Object System.Drawing.Rectangle 0, 0, $o.w, $o.h), [System.Drawing.Imaging.ImageLockMode]::WriteOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for ($y = 0; $y -lt $o.h; $y++) { [System.Runtime.InteropServices.Marshal]::Copy($o.bayt, $y * $o.w * 4, [IntPtr]($bd.Scan0.ToInt64() + [long]$y * $bd.Stride), $o.w * 4) }
    $bmp.UnlockBits($bd)
    $ms = New-Object IO.MemoryStream
    try { $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); return ,$ms.ToArray() } finally { $ms.Dispose(); $bmp.Dispose() }
}

function Get-PencereListesiTaze {
    foreach ($satir in [Emberlog.Ekran]::Pencereler()) {
        $parca = $satir.Split('|', 2)
        $baslik = $parca[1]; if ($baslik.Length -gt 60) { $baslik = $baslik.Substring(0, 57) + '...' }
        [ordered]@{ deger = 'pencere:' + $parca[0]; ad = $parca[0] + ' — ' + $baslik }
    }
}

# Panelde secilebilsin diye monitor listesi: "1. ekran · ana · 1920x1080"
function Get-EkranListesiTaze {
    $liste = [Emberlog.TamEkran]::Ekranlar()
    for ($i = 0; $i -lt $liste.Length; $i++) {
        $e = $liste[$i]
        '{0}. ekran{1} · {2}x{3}' -f ($i + 1), $(if ($i -eq 0) { ' (ana)' } else { '' }), $e.Width, $e.Height
    }
}

function Get-Toplam {
    # 0) Elle sayim: bellek okunmaz, toplam +1/-1 ile degisir
    if ($s.elleMod) { $script:kaynakAdi = 'elle'; return [int]$s.elleToplam }
    # 1) Yerlesik okuyucu: dogrudan oyunun belleginden
    $v = $okuyucu.Oku()
    if ($null -ne $v) { $script:kaynakAdi = 'bellek'; return [int]$v }
    # 2) Yedek: DSDeaths.exe yine de aciksa onun yazdigi dosya
    if (-not $okuyucu.Bagli -and (Get-Process -Name 'DSDeaths' -ErrorAction SilentlyContinue)) {
        try {
            $metin = [IO.File]::ReadAllText($kaynak)
            if ($metin -match '-?\d+') {
                $n = [int]$Matches[0]
                if ($n -ge 0) { $script:kaynakAdi = 'DSDeaths.txt'; return $n }
            }
        } catch { }
    }
    if ($script:kaynakAdi -eq 'elle') { $script:kaynakAdi = $null }   # elle sayim kapatildi, bellek henuz okunmuyor
    return $null
}

# DSDeaths'in destekledigi oyunlarin islem adlari
$OYUN_ISLEMLERI = @('DARKSOULS', 'DarkSoulsII', 'DarkSoulsIII', 'DarkSoulsRemastered', 'sekiro', 'eldenring')
$oyunAcik     = $false
$oyunIlkGorus = $null
$oyunHazir    = $false   # oyun acik ve DSDeaths'in baglanmasi icin yeterince zaman gecti
$boslukVar    = $false   # oyun kapaliyken 0 goruldu; sonraki ilk deger olum degil esitlemedir

function Update-OyunDurumu {
    $acik = $null -ne (Get-Process -Name $OYUN_ISLEMLERI -ErrorAction SilentlyContinue | Select-Object -First 1)
    if ($acik -and -not $script:oyunAcik) { $script:oyunIlkGorus = Get-Date }
    if (-not $acik) { $script:oyunIlkGorus = $null }
    $script:oyunAcik  = $acik
    $script:oyunHazir = $acik -and ((Get-Date) - $script:oyunIlkGorus).TotalSeconds -ge 8
}

function Test-TusBasildi([int]$vk) {
    $durum = [DS2Sayac.Klavye]::GetAsyncKeyState($vk)
    return (([int]$durum -band 0x8000) -ne 0)
}

$gecerliOyun = @('ds1', 'ds2', 'ds3', 'sekiro', 'er')
function Get-OyunId($v) { if ($gecerliOyun -contains [string]$v) { return [string]$v } return $null }
function Get-OyunGrubu($id) {
    switch ([string]$id) {
        { $_ -in 'ds1', 'ds2', 'ds3' } { return 'ds' }
        'sekiro' { return 'sekiro' }
        'er'     { return 'er' }
    }
    return $null
}
# Yayindaki temayi belirleyen oyun grubu: acik oyun > test modundaki oyun > aktif boss'un oyunu > en son oynanan
function Get-AktifGrup {
    $g = $null
    if ($s.tanimaTest) { $g = Get-OyunGrubu $s.tanimaTestOyun }
    if (-not $g -and $okuyucu) { $g = Get-OyunGrubu $okuyucu.OyunId }
    if (-not $g) {
        foreach ($h in $s.hedefler) { if ($h.durum -eq 'aktif') { $g = Get-OyunGrubu $h.oyun; break } }
    }
    if ($g) {
        if ($s.sonGrup -ne $g) { $s.sonGrup = $g; Save-Durum }
        return $g
    }
    return $s.sonGrup
}

# oyun: bossun hangi oyundan oldugu (panelde satir o oyunun renginde gorunur)
# zaman: boss kesildiginde/basarisiz isaretlendiginde (unix saniye); yayin sonu ozeti icin
function New-Hedef([string]$ad, [string]$durum = 'bekliyor', $olum = $null, $sure = $null, $oyun = $null, $zaman = $null) {
    return [ordered]@{ ad = $ad; durum = $durum; olum = $olum; sure = $sure; oyun = (Get-OyunId $oyun); zaman = $zaman }
}

function Get-UnixZaman { return [int64][DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }

# ---- Durum ----------------------------------------------------
$s = [ordered]@{
    bossBaslangic    = $null
    oturumBaslangic  = $null
    bossNo           = 1
    bossSureSn       = 0
    temalar          = [ordered]@{ ds = 'kul'; sekiro = 'ashina'; er = 'erdtree' }  # her oyun grubunun kendi temasi
    sonGrup          = 'ds'     # en son oynanan oyun grubu (oyun kapaliyken bu grubun temasi gosterilir)
    sayacMod         = 'boss'
    widgetBaslik     = 'ÖLÜM'
    widgetBossGoster = $false
    sureGoster       = $true
    listeLimit       = 0
    otoTani          = $true    # bossu ekrandan otomatik tani
    otoKesildi       = $false   # zafer yazisi gorulunce otomatik kesildi isaretle
    tanimaTest       = $false   # test modu: oyun yerine ondeki pencereyi oku
    tanimaTestOyun   = 'er'
    tanimaKaynak     = 'oto'    # 'oto' (oyun/ondeki pencere) | 'ekran:N' (monitorun tamami) | 'pencere:islem' (secilen program)
    tamEkranYakala   = $false   # deneysel: DXGI ile tam ekran oyunlari da yakala
    elleMod          = $false   # elle sayim: oyunun belleginden okumaz, olumler +1/-1 ile sayilir
    elleToplam       = 0        # elle sayimdaki toplam olum
    tuslar           = (Get-VarsayilanTuslar)
    dil              = 'tr'     # arayuz dili: 'tr' | 'en'
    yayinBaslangicTarih = $null # bu yayinin baslangici (unix saniye)
    yayinGecmisi     = New-Object System.Collections.ArrayList  # biten yayinlarin ozeti (en fazla 50)
    hedefler         = New-Object System.Collections.ArrayList
}
if (-not $Sifirla -and (Test-Path $durumDosyasi)) {
    try {
        $j = [IO.File]::ReadAllText($durumDosyasi, $utf8) | ConvertFrom-Json
        if ($null -ne $j.bossBaslangic)    { $s.bossBaslangic    = [int]$j.bossBaslangic }
        if ($null -ne $j.oturumBaslangic)  { $s.oturumBaslangic  = [int]$j.oturumBaslangic }
        if ($null -ne $j.bossNo)           { $s.bossNo           = [int]$j.bossNo }
        if ($null -ne $j.bossSureSn)       { $s.bossSureSn       = [Math]::Max(0, [int]$j.bossSureSn) }
        # Eski kayitlardaki tek tema Dark Souls grubuna tasinir
        if ($gecerliTema -contains [string]$j.tema)     { $s.temalar.ds = [string]$j.tema }
        if ($null -ne $j.temalar) {
            foreach ($g in $gecerliGrup) {
                if ($gecerliTema -contains [string]$j.temalar.$g) { $s.temalar[$g] = [string]$j.temalar.$g }
            }
        }
        if ($gecerliGrup -contains [string]$j.sonGrup) { $s.sonGrup = [string]$j.sonGrup }
        if ($gecerliMod  -contains [string]$j.sayacMod) { $s.sayacMod = [string]$j.sayacMod }
        if ($null -ne $j.widgetBaslik -and ([string]$j.widgetBaslik).Trim()) { $s.widgetBaslik = ([string]$j.widgetBaslik).Trim() }
        if ($null -ne $j.widgetBossGoster) { $s.widgetBossGoster = [bool]$j.widgetBossGoster }
        if ($null -ne $j.sureGoster)       { $s.sureGoster       = [bool]$j.sureGoster }
        if ($null -ne $j.listeLimit)       { $s.listeLimit       = [Math]::Max(0, [int]$j.listeLimit) }
        if ($null -ne $j.otoTani)          { $s.otoTani          = [bool]$j.otoTani }
        if ($null -ne $j.otoKesildi)       { $s.otoKesildi       = [bool]$j.otoKesildi }
        if ($null -ne $j.tanimaTestOyun -and $gecerliOyun -contains [string]$j.tanimaTestOyun) { $s.tanimaTestOyun = [string]$j.tanimaTestOyun }
        if ($null -ne $j.tanimaKaynak)     { $s.tanimaKaynak     = [string]$j.tanimaKaynak }
        if ($null -ne $j.tamEkranYakala)   { $s.tamEkranYakala   = [bool]$j.tamEkranYakala }
        if ($null -ne $j.elleMod)          { $s.elleMod          = [bool]$j.elleMod }
        if ($null -ne $j.elleToplam)       { $s.elleToplam       = [Math]::Max(0, [int]$j.elleToplam) }
        if ($null -ne $j.tuslar) {
            foreach ($e in $EYLEMLER) {
                $t = $j.tuslar.$e
                if ($null -ne $t -and $null -ne $t.vk) {
                    $s.tuslar[$e] = New-Tus ([int]$t.vk) ([string]$t.ad) ([bool]$t.ctrl) ([bool]$t.shift) ([bool]$t.alt)
                }
            }
        }
        foreach ($h in @($j.hedefler)) {
            if ($null -ne $h -and $h.ad) {
                $d = [string]$h.durum
                if ($gecerliDurum -notcontains $d) { $d = 'bekliyor' }
                $o = $null; if ($null -ne $h.olum) { $o = [int]$h.olum }
                $sr = $null; if ($null -ne $h.sure) { $sr = [int]$h.sure }
                $z = $null; if ($null -ne $h.zaman) { $z = [int64]$h.zaman }
                [void]$s.hedefler.Add((New-Hedef ([string]$h.ad) $d $o $sr $h.oyun $z))
            }
        }
        if (@('tr', 'en') -contains [string]$j.dil) { $s.dil = [string]$j.dil }
        if ($null -ne $j.yayinBaslangicTarih) { $s.yayinBaslangicTarih = [int64]$j.yayinBaslangicTarih }
        foreach ($y in @($j.yayinGecmisi)) {
            if ($null -ne $y -and $null -ne $y.bit) {
                [void]$s.yayinGecmisi.Add([ordered]@{ bas = $y.bas; bit = [int64]$y.bit; olum = [int]$y.olum; kesilen = [int]$y.kesilen; basarisiz = [int]$y.basarisiz })
            }
        }
    } catch { }
}
if ($null -eq $s.yayinBaslangicTarih) { $s.yayinBaslangicTarih = Get-UnixZaman }

function Save-Durum {
    [IO.File]::WriteAllText($durumDosyasi, ($s | ConvertTo-Json -Depth 5 -Compress), $utf8)
}

$toplam = $null
$onceki = $null
$boss   = 0
$oturum = 0

function Update-Sayilar {
    if ($null -eq $script:toplam -or $null -eq $s.bossBaslangic) { return }
    $script:boss   = [Math]::Max(0, $script:toplam - $s.bossBaslangic)
    $script:oturum = [Math]::Max(0, $script:toplam - $s.oturumBaslangic)
}

function Write-Dosyalar {
    Set-Content $bossTxt   $script:boss   -Encoding ASCII
    Set-Content $oturumTxt $script:oturum -Encoding ASCII
}

function Show-Durum([string]$olay) {
    $zaman = Get-Date -Format 'HH:mm:ss'
    Write-Host ("[{0}] {1,-12} Boss #{2}: {3} olum | Oturum: {4} | Oyun toplami: {5}" -f $zaman, $olay, $s.bossNo, $script:boss, $script:oturum, $script:toplam)
}

# ---- Hedefler -------------------------------------------------
function Get-AktifIndeks {
    for ($k = 0; $k -lt $s.hedefler.Count; $k++) {
        if ($s.hedefler[$k].durum -eq 'aktif') { return $k }
    }
    return -1
}

# Aktif bossun o anki olum sayisini ve suresini kendi satirina kaydeder
function Save-AktifSayac([int]$a) {
    if ($a -lt 0 -or $null -eq $script:toplam) { return }
    $s.hedefler[$a].olum = $script:boss
    $s.hedefler[$a].sure = [int]$s.bossSureSn
}

# Boss sayacini sifirdan ya da verilen bossun kayitli degerinden baslatir
function Reset-BossSayac([int]$k = -1) {
    $kayitliOlum = 0; $kayitliSure = 0
    if ($k -ge 0) {
        if ($null -ne $s.hedefler[$k].olum) { $kayitliOlum = [int]$s.hedefler[$k].olum }
        if ($null -ne $s.hedefler[$k].sure) { $kayitliSure = [int]$s.hedefler[$k].sure }
    }
    $s.bossSureSn = $kayitliSure
    $s.bossNo++
    if ($null -ne $script:toplam) {
        $s.bossBaslangic = $script:toplam - $kayitliOlum
        Update-Sayilar; Write-Dosyalar
    }
}

# Bir bossu "Su an" yapar. Onceki aktif bossun olumleri kendi satirinda saklanir,
# yeni boss daha once denendiyse sayac onun kaldigi yerden devam eder.
function Set-Aktif([int]$k) {
    if ($k -lt 0 -or $k -ge $s.hedefler.Count) { return }
    $a = Get-AktifIndeks
    if ($a -eq $k) { return }
    if ($a -ge 0) {
        Save-AktifSayac $a
        $s.hedefler[$a].durum = 'bekliyor'
    }
    $s.hedefler[$k].durum = 'aktif'
    Reset-BossSayac $k
}

function Set-HedefDurum([int]$i, [string]$d) {
    if ($i -lt 0 -or $i -ge $s.hedefler.Count) { return }
    if ($gecerliDurum -notcontains $d) { return }
    $oncekiDurum = $s.hedefler[$i].durum
    if ($d -eq 'aktif') { Set-Aktif $i; return }

    if ($d -eq 'bekliyor') {
        # "Isareti kaldir": bu bossun kaydini sil
        $s.hedefler[$i].durum = 'bekliyor'
        $s.hedefler[$i].olum = $null
        $s.hedefler[$i].sure = $null
        $s.hedefler[$i].zaman = $null
        if ($oncekiDurum -eq 'aktif') { Reset-BossSayac }
        return
    }

    # tamam / basarisiz: aktif bosssa o anki sayaci kaydet, sayaci bir sonraki boss icin sifirla
    if ($oncekiDurum -ne $d) { $s.hedefler[$i].zaman = Get-UnixZaman }
    if ($oncekiDurum -eq 'aktif') {
        Save-AktifSayac $i
        $s.hedefler[$i].durum = $d
        Reset-BossSayac
    } else {
        $s.hedefler[$i].durum = $d
    }
}

function Invoke-BossBitir([string]$durum, [string]$olay) {
    # Listede aktif boss varsa isaretle, siradaki bekleyen bossu aktif yap
    $a = Get-AktifIndeks
    $sonraki = -1
    if ($a -ge 0) {
        Save-AktifSayac $a
        $s.hedefler[$a].durum = $durum
        $s.hedefler[$a].zaman = Get-UnixZaman
        for ($k = $a + 1; $k -lt $s.hedefler.Count; $k++) {
            if ($s.hedefler[$k].durum -eq 'bekliyor') { $sonraki = $k; break }
        }
    }
    if ($sonraki -ge 0) {
        $s.hedefler[$sonraki].durum = 'aktif'
        Reset-BossSayac $sonraki
    } else {
        Reset-BossSayac
    }
    Save-Durum
    Show-Durum $olay
}

function Invoke-HedefGec([int]$yon) {
    $adet = $s.hedefler.Count
    if ($adet -eq 0) { return }
    $a = Get-AktifIndeks
    if ($a -lt 0) {
        $hedef = if ($yon -gt 0) { 0 } else { $adet - 1 }
        if ($yon -gt 0) {
            for ($k = 0; $k -lt $adet; $k++) {
                if ($s.hedefler[$k].durum -eq 'bekliyor') { $hedef = $k; break }
            }
        }
    } else {
        $hedef = $a + $yon
        if ($hedef -lt 0 -or $hedef -ge $adet) { return }
    }
    Set-Aktif $hedef
    Save-Durum
    Show-Durum ("HEDEF: " + $s.hedefler[$hedef].ad)
}

function Invoke-BossSifirla {
    if ($null -eq $script:toplam) { return }
    $s.bossBaslangic = $script:toplam
    $s.bossNo++
    $s.bossSureSn = 0
    Update-Sayilar; Write-Dosyalar; Save-Durum
    Show-Durum 'BOSS SIFIR'
}

function Get-SonrakiSecim([string[]]$liste, [string]$mevcut) {
    $idx = [Array]::IndexOf($liste, $mevcut)
    if ($idx -lt 0) { return $liste[0] }
    return $liste[($idx + 1) % $liste.Length]
}

function Invoke-Duzelt([int]$fark) {
    if ($null -eq $script:toplam) { return }
    if ($s.elleMod) {
        # Elle sayimda toplam dogrudan degisir; boss ve yayin sayilari ondan hesaplanir
        $yeniT = [int]$s.elleToplam + $fark
        # Ekranda gosterilen sayi 0'in altina inmesin (boss modunda -1, yayin toplamini yemesin)
        $gosterilen = switch ($s.sayacMod) { 'boss' { $script:boss } 'oturum' { $script:oturum } default { [int]$s.elleToplam } }
        if ($yeniT -lt 0 -or ($gosterilen + $fark) -lt 0) { return }
        $s.elleToplam = $yeniT; $script:toplam = $yeniT; $script:onceki = $yeniT
        if ($s.bossBaslangic -gt $yeniT)   { $s.bossBaslangic = $yeniT }     # sayilar eksiye dusmesin
        if ($s.oturumBaslangic -gt $yeniT) { $s.oturumBaslangic = $yeniT }
        Save-Durum; Update-Sayilar; Write-Dosyalar
        if ($fark -gt 0) { Show-Durum 'ELLE +1' } else { Show-Durum 'ELLE -1' }
        return
    }
    if (($script:boss + $fark) -lt 0) {
        if ($s.sayacMod -eq 'oturum' -and ($script:oturum + $fark) -ge 0) {
            $s.oturumBaslangic -= $fark
            Save-Durum; Update-Sayilar; Write-Dosyalar
            if ($fark -gt 0) { Show-Durum 'ELLE +1' } else { Show-Durum 'ELLE -1' }
        }
        return
    }
    $s.bossBaslangic   -= $fark
    $s.oturumBaslangic -= $fark
    Save-Durum; Update-Sayilar; Write-Dosyalar
    if ($fark -gt 0) { Show-Durum 'ELLE +1' } else { Show-Durum 'ELLE -1' }
}

function Invoke-Eylem([string]$e) {
    switch ($e) {
        'yeniboss'     { Invoke-BossBitir 'tamam' 'YENI BOSS' }
        'basarisiz'    { Invoke-BossBitir 'basarisiz' 'BASARISIZ' }
        'sonrakiboss'  { Invoke-HedefGec 1 }
        'oncekiboss'   { Invoke-HedefGec -1 }
        'arti'         { Invoke-Duzelt 1 }
        'eksi'         { Invoke-Duzelt -1 }
        'bosssifirla'  { Invoke-BossSifirla }
        'moddegistir'  {
            $s.sayacMod = Get-SonrakiSecim $gecerliMod $s.sayacMod
            Save-Durum; Show-Durum ("MOD: " + $s.sayacMod.ToUpper())
        }
        'temadegistir' {
            # Yalnizca su an oynanan oyunun temasi degisir
            $g = Get-AktifGrup
            $s.temalar[$g] = Get-SonrakiSecim $gecerliTema $s.temalar[$g]
            Save-Durum; Show-Durum ("TEMA: " + $s.temalar[$g].ToUpper())
        }
        'panel'        { Start-Process "http://localhost:$Port/panel" }
    }
}

# Panel yeni tus beklerken kisayollar calismasin (yoksa basilan tus eylemi tetikler)
$duraklatBitis = [datetime]::MinValue

function Set-Tus($b) {
    $e = [string]$b.eylem
    if ($EYLEMLER -notcontains $e) { return }
    $vk = [int]$b.vk
    # Gecersiz ya da tek basina Shift/Ctrl/Alt/Win tuslari kabul edilmez
    if ($vk -le 0 -or $vk -ge 256 -or @(0x10, 0x11, 0x12, 0x5B, 0x5C, 0xA0, 0xA1, 0xA2, 0xA3, 0xA4, 0xA5) -contains $vk) { return }
    $yeni = New-Tus $vk ([string]$b.ad) ([bool]$b.ctrl) ([bool]$b.shift) ([bool]$b.alt)
    # Ayni tus baska bir eylemde kullaniliyorsa oradan kaldir
    foreach ($d in $EYLEMLER) {
        $t = $s.tuslar[$d]
        if ($d -ne $e -and $t.vk -eq $yeni.vk -and $t.ctrl -eq $yeni.ctrl -and $t.shift -eq $yeni.shift -and $t.alt -eq $yeni.alt) {
            $s.tuslar[$d] = New-Tus 0 ''
        }
    }
    $s.tuslar[$e] = $yeni
    Write-Host ("  Kisayol degisti: {0} = {1}" -f $e, (Get-TusAdi $yeni)) -ForegroundColor Cyan
}

function Invoke-Api($b) {
    $i = -1; if ($null -ne $b.i) { $i = [int]$b.i }
    switch ([string]$b.islem) {
        'yakala' {
            if ($b.aktif) { $script:duraklatBitis = (Get-Date).AddSeconds(20) }
            else          { $script:duraklatBitis = (Get-Date).AddMilliseconds(800) }
            return
        }
        'tus' {
            Set-Tus $b
            $script:duraklatBitis = (Get-Date).AddMilliseconds(800)
        }
        'tuskapat' {
            if ($EYLEMLER -contains [string]$b.eylem) { $s.tuslar[[string]$b.eylem] = New-Tus 0 '' }
        }
        'tusvarsayilan' { $s.tuslar = Get-VarsayilanTuslar }
        'durum'    { Set-HedefDurum $i ([string]$b.d) }
        'tema'     {
            $g = [string]$b.grup; if ($gecerliGrup -notcontains $g) { $g = Get-AktifGrup }
            if ($gecerliTema -contains [string]$b.tema) { $s.temalar[$g] = [string]$b.tema }
        }
        'sayacmod' { if ($gecerliMod  -contains [string]$b.mod)  { $s.sayacMod = [string]$b.mod } }
        'ekle'     {
            # Satir sonu varsa sadece satirlara bol (boss adlarinda virgul olabilir: "Gwyn, Lord of Cinder")
            $ayrac = if ([string]$b.ad -match "\r?\n") { "\r?\n" } else { "," }
            foreach ($parca in ([string]$b.ad -split $ayrac)) {
                $ad = $parca.Trim()
                if ($ad) { [void]$s.hedefler.Add((New-Hedef $ad 'bekliyor' $null $null $b.oyun)) }
            }
        }
        'yenidenadlandir' {
            $ad = ([string]$b.ad).Trim()
            if ($ad -and $i -ge 0 -and $i -lt $s.hedefler.Count) { $s.hedefler[$i].ad = $ad }
        }
        'sil'      { if ($i -ge 0 -and $i -lt $s.hedefler.Count) { $s.hedefler.RemoveAt($i) } }
        'tasi'     {
            $j2 = $i + [int]$b.yon
            if ($i -ge 0 -and $i -lt $s.hedefler.Count -and $j2 -ge 0 -and $j2 -lt $s.hedefler.Count) {
                $gecici = $s.hedefler[$i]; $s.hedefler[$i] = $s.hedefler[$j2]; $s.hedefler[$j2] = $gecici
            }
        }
        'sirala'   {
            $hedef = -1; if ($null -ne $b.hedef) { $hedef = [int]$b.hedef }
            if ($i -ge 0 -and $i -lt $s.hedefler.Count -and $hedef -ge 0 -and $hedef -lt $s.hedefler.Count -and $i -ne $hedef) {
                $oge = $s.hedefler[$i]
                $s.hedefler.RemoveAt($i)
                $s.hedefler.Insert($hedef, $oge)
            }
        }
        'hepsibekliyor' {
            foreach ($h in $s.hedefler) { $h.durum = 'bekliyor'; $h.olum = $null; $h.sure = $null; $h.zaman = $null }
            Reset-BossSayac
        }
        'temizle'  { $s.hedefler.Clear(); Reset-BossSayac }
        'yedekyukle' {
            # Panelden yuklenen yedek: listeyi ve boss basina olum/sureleri geri getirir
            $yeniListe = New-Object System.Collections.ArrayList
            foreach ($h in @($b.hedefler)) {
                if ($null -eq $h -or -not ([string]$h.ad).Trim()) { continue }
                $d = [string]$h.durum
                if ($gecerliDurum -notcontains $d) { $d = 'bekliyor' }
                $o = $null; if ($null -ne $h.olum) { $o = [Math]::Max(0, [int]$h.olum) }
                $sr = $null; if ($null -ne $h.sure) { $sr = [Math]::Max(0, [int]$h.sure) }
                $z = $null; if ($null -ne $h.zaman) { $z = [int64]$h.zaman }
                # Birden fazla aktif varsa sadece ilki aktif kalsin
                if ($d -eq 'aktif' -and @($yeniListe | Where-Object { $_.durum -eq 'aktif' }).Count -gt 0) { $d = 'bekliyor' }
                [void]$yeniListe.Add((New-Hedef ([string]$h.ad).Trim() $d $o $sr $h.oyun $z))
            }
            $s.hedefler = $yeniListe
            # Aktif boss varsa sayac onun yedekteki degerinden devam eder
            Reset-BossSayac (Get-AktifIndeks)
            Show-Durum 'YEDEK YUKLENDI'
        }
        'oturumsifirla' {
            # Biten yayinin ozetini gecmise ekle (istatistik sekmesindeki yayin grafigi icin)
            $bas = $s.yayinBaslangicTarih
            $simdi = Get-UnixZaman
            $biten = @($s.hedefler | Where-Object { $null -ne $_.zaman -and $null -ne $bas -and $_.zaman -ge $bas })
            $kesilen = @($biten | Where-Object { $_.durum -eq 'tamam' }).Count
            $basarisiz = @($biten | Where-Object { $_.durum -eq 'basarisiz' }).Count
            if ($script:oturum -gt 0 -or $kesilen -gt 0 -or $basarisiz -gt 0) {
                [void]$s.yayinGecmisi.Add([ordered]@{ bas = $bas; bit = $simdi; olum = [int]$script:oturum; kesilen = $kesilen; basarisiz = $basarisiz })
                while ($s.yayinGecmisi.Count -gt 50) { $s.yayinGecmisi.RemoveAt(0) }
            }
            $s.yayinBaslangicTarih = $simdi
            if ($null -ne $script:toplam) {
                $s.oturumBaslangic = $script:toplam
                Update-Sayilar; Write-Dosyalar; Show-Durum 'OTURUM SIFIR'
            }
        }
        'ayar' {
            if ($null -ne $b.widgetBaslik) {
                $wb = ([string]$b.widgetBaslik).Trim()
                $s.widgetBaslik = if ($wb) { $wb } else { 'ÖLÜM' }
            }
            if (@('tr', 'en') -contains [string]$b.dil) { $s.dil = [string]$b.dil }
            if ($null -ne $b.widgetBossGoster) { $s.widgetBossGoster = [bool]$b.widgetBossGoster }
            if ($null -ne $b.sureGoster)       { $s.sureGoster       = [bool]$b.sureGoster }
            if ($null -ne $b.otoTani)          { $s.otoTani          = [bool]$b.otoTani }
            if ($null -ne $b.otoKesildi)       { $s.otoKesildi       = [bool]$b.otoKesildi }
            if ($null -ne $b.tanimaTest)       { $s.tanimaTest       = [bool]$b.tanimaTest }
            if ($null -ne $b.tanimaTestOyun -and $gecerliOyun -contains [string]$b.tanimaTestOyun) { $s.tanimaTestOyun = [string]$b.tanimaTestOyun }
            if ($null -ne $b.tanimaKaynak -and [string]$b.tanimaKaynak -match '^(oto|ekran:\d+|pencere:[\w .\-]+)$') { $s.tanimaKaynak = [string]$b.tanimaKaynak }
            if ($null -ne $b.elleMod -and [bool]$b.elleMod -ne [bool]$s.elleMod) {
                # Kaynak degisince ilk deger olum sayilmasin, sadece esitlensin
                $s.elleMod = [bool]$b.elleMod
                $script:boslukVar = $true
                Show-Durum $(if ($s.elleMod) { 'ELLE SAYIM' } else { 'OTOMATIK SAYIM' })
            }
            if ($null -ne $b.tamEkranYakala)   { $s.tamEkranYakala   = [bool]$b.tamEkranYakala; if (-not $s.tamEkranYakala) { [Emberlog.TamEkran]::Kapat() } }
            if ($null -ne $b.listeLimit) {
                $lim = [int]$b.listeLimit
                if ($lim -lt 0) { $lim = 0 }
                if ($lim -gt 50) { $lim = 50 }
                $s.listeLimit = $lim
            }
        }
        default {
            $eylem = [string]$b.islem
            if ($EYLEMLER -contains $eylem -and $eylem -ne 'panel') {
                Invoke-Eylem $eylem
                return
            }
        }
    }
    Save-Durum
}

function Get-DurumJson {
    $aktifGrup = Get-AktifGrup
    $veri = [ordered]@{
        hazir            = ($null -ne $script:toplam)
        oyunAcik         = [bool]($script:oyunAcik -or $okuyucu.Bagli)
        oyunAdi          = $okuyucu.OyunAdi
        kaynak           = $script:kaynakAdi
        okuyucuDurum     = $okuyucu.Durum
        elleMod          = [bool]$s.elleMod
        teshis           = [ordered]@{
            oyun     = $okuyucu.OyunAdi
            exe      = $okuyucu.ExeAdi
            surum    = $okuyucu.Surum
            mimari   = $okuyucu.Mimari
            adim     = $okuyucu.Adim
            ham      = $okuyucu.HamDeger
            yonetici = $yoneticiMi
            dsdeaths = [bool](Get-Process -Name 'DSDeaths' -ErrorAction SilentlyContinue)
        }
        otoTani          = [bool]$s.otoTani
        otoKesildi       = [bool]$s.otoKesildi
        tanimaTest       = [bool]$s.tanimaTest
        tanimaTestOyun   = $s.tanimaTestOyun
        tanimaKaynak     = $s.tanimaKaynak
        pencereler       = @(Get-PencereListesi)
        tamEkranYakala   = [bool]$s.tamEkranYakala
        ekranlar         = @(Get-EkranListesi)
        tanima           = [ordered]@{ durum = $tanima.durum; metin = $tanima.metin; gorulen = $tanima.gorulen; onizleme = ($null -ne $paylas.onizleme); pencere = $paylas.pencere }
        boss             = $script:boss
        bossNo           = $s.bossNo
        bossSure         = [int]$s.bossSureSn
        oturum           = $script:oturum
        toplam           = $script:toplam
        sayacMod         = $s.sayacMod
        tema             = $s.temalar[$aktifGrup]
        temaGrup         = $aktifGrup
        temalar          = $s.temalar
        widgetBaslik     = $s.widgetBaslik
        widgetBossGoster = [bool]$s.widgetBossGoster
        sureGoster       = [bool]$s.sureGoster
        listeLimit       = [int]$s.listeLimit
        tuslar           = $s.tuslar
        dil              = $s.dil
        yayinBaslangic   = $s.yayinBaslangicTarih
        yayinGecmisi     = @($s.yayinGecmisi)
        hedefler         = $s.hedefler
    }
    return ($veri | ConvertTo-Json -Depth 5 -Compress)
}

# ---- HTTP sunucu ----------------------------------------------
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
try { $listener.Start() } catch {
    Write-Host "HATA: $Port portu acilamadi. Sayac zaten acik olabilir ya da baska bir program kullaniyor." -ForegroundColor Red
    Read-Host 'Cikmak icin Enter'
    exit 1
}

function Send-Bayt($r, [byte[]]$bayt, [string]$tur, [int]$kod = 200) {
    $r.StatusCode = $kod
    $r.ContentType = $tur
    $r.ContentLength64 = $bayt.Length
    $r.OutputStream.Write($bayt, 0, $bayt.Length)
    $r.Close()
}

function Send-Sayfa($r, [string]$dosyaAdi, [string]$tur = 'text/html; charset=utf-8') {
    $yol = Join-Path $klasor $dosyaAdi
    if (Test-Path $yol) {
        Send-Bayt $r ([IO.File]::ReadAllBytes($yol)) $tur
    } else {
        Send-Bayt $r ($utf8.GetBytes("$dosyaAdi bulunamadi - BossSayac.ps1 ile ayni klasore koyun.")) 'text/plain; charset=utf-8' 404
    }
}

function Send-Yanit($ctx) {
    try {
        $r = $ctx.Response
        $r.Headers.Add('Access-Control-Allow-Origin', '*')
        $r.Headers.Add('Access-Control-Allow-Private-Network', 'true')
        $r.Headers.Add('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        $r.Headers.Add('Access-Control-Allow-Headers', '*')
        $r.Headers.Add('Cache-Control', 'no-store')
        if ($ctx.Request.HttpMethod -eq 'OPTIONS') { $r.StatusCode = 204; $r.Close(); return }

        $yol = $ctx.Request.Url.AbsolutePath.TrimEnd('/').ToLower()
        switch ($yol) {
            '/widget'   { Send-Sayfa $r 'widget.html';   return }
            '/hedefler' { Send-Sayfa $r 'hedefler.html'; return }
            '/panel'    { Send-Sayfa $r 'panel.html';    return }
            '/tema.css' { Send-Sayfa $r 'tema.css' 'text/css; charset=utf-8'; return }
            '/dil.js'   { Send-Sayfa $r 'dil.js' 'text/javascript; charset=utf-8'; return }
            '/logo.svg' { Send-Sayfa $r 'logo.svg' 'image/svg+xml'; return }
            '/tanima.png' {
                # Son okunan bolgenin onizlemesi (sadece bellekte tutulur, diske yazilmaz)
                $png = Get-OnizlemePng
                if ($null -ne $png) { Send-Bayt $r $png 'image/png' } else { Send-Bayt $r ([byte[]]@()) 'image/png' 404 }
                return
            }
            '/api' {
                if ($ctx.Request.HttpMethod -eq 'POST') {
                    # Not: adi $okuyucu OLMAMALI, yoksa oyun okuyucusunu golgeler (tema/oyun yanlis gorunur)
                    $govdeOkuyucu = New-Object IO.StreamReader($ctx.Request.InputStream, $utf8)
                    $govde = $govdeOkuyucu.ReadToEnd(); $govdeOkuyucu.Close()
                    if ($govde) { Invoke-Api ($govde | ConvertFrom-Json) }
                }
            }
            # Stream Deck vb. icin kisa yollar (/yeniboss, /basarisiz, /arti, /eksi, vb.)
            default {
                $kisa = $yol.TrimStart('/')
                if ($EYLEMLER -contains $kisa -and $kisa -ne 'panel') { Invoke-Eylem $kisa }
            }
        }
        Send-Bayt $r ($utf8.GetBytes((Get-DurumJson))) 'application/json; charset=utf-8'
    } catch {
        try { $ctx.Response.Abort() } catch { }
    }
}

Write-Host '=============================================='
Write-Host ' EMBERLOG - Boss Olum Sayaci calisiyor'
Write-Host "  Olum sayaci  : http://localhost:$Port/widget"
Write-Host "  Boss listesi : http://localhost:$Port/hedefler"
Write-Host "  Panel        : http://localhost:$Port/panel"
Write-Host ("  Kisayollar   : yeni boss = {0}   +1 = {1}   -1 = {2}   panel = {3}" -f (Get-TusAdi $s.tuslar.yeniboss), (Get-TusAdi $s.tuslar.arti), (Get-TusAdi $s.tuslar.eksi), (Get-TusAdi $s.tuslar.panel))
Write-Host '  (Kisayollari panelden degistirebilirsin)'
Write-Host '  Kapatmak icin bu pencereyi kapatin.'
Write-Host '=============================================='

$basili = @{}
$sayac  = 0
$sonSureTik = [datetime]::UtcNow
$istek  = $listener.GetContextAsync()

try {
    while ($true) {
        $simdiZaman = [datetime]::UtcNow
        if (($simdiZaman - $sonSureTik).TotalSeconds -ge 1) {
            $gecenSn = [int][Math]::Floor(($simdiZaman - $sonSureTik).TotalSeconds)
            $sonSureTik = $sonSureTik.AddSeconds($gecenSn)
            if ($null -ne $script:toplam -and (-not $s.elleMod -or $script:oyunAcik)) {
                $s.bossSureSn = [int]$s.bossSureSn + $gecenSn
                if (($s.bossSureSn % 15) -eq 0) { Save-Durum }
            }
        }
        # Her 2 sn'de bir oyun acik mi bak (DSDeaths oyun kapaliyken dosyaya 0 yazar)
        if ($sayac % 20 -eq 0) { Update-OyunDurumu }

        # Her 500 ms'de bir dosyayi oku
        if ($sayac % 5 -eq 0) {
            $yeni = Get-Toplam
            # DSDeaths acilista, oyun bulunamazken ve oyun kapaninca 0 yazar. Oyun yeni acildiginda da
            # ilk birkac saniye 0 kalir. Bu 0'lari gercek deger sanma: son bilinen degeri koru.
            # Bellekten okunan 0 gercektir (yeni karakter); bu koruma sadece DSDeaths.txt icin.
            if ($null -eq $yeni -and -not $okuyucu.Bagli -and $null -ne $onceki -and $kaynakAdi -eq 'bellek') {
                # Oyun kapandi: tekrar acilinca ilk deger olum sayilmasin, esitlensin
                $script:boslukVar = $true
            }
            if ($yeni -eq 0 -and $kaynakAdi -notin @('bellek', 'elle') -and -not $script:oyunHazir) {
                if ($null -ne $onceki -and $onceki -ne 0) { $script:boslukVar = $true }
                $yeni = $null
            }
            if ($null -ne $yeni -and $script:boslukVar) {
                # Oyun kapanip acildiktan sonraki ilk deger: olum sayma, sadece esitle
                $script:boslukVar = $false
                if ($null -ne $onceki -and $null -ne $s.bossBaslangic -and $yeni -ne $onceki) {
                    $fark = $yeni - $onceki
                    $s.bossBaslangic += $fark; $s.oturumBaslangic += $fark; Save-Durum
                    $script:toplam = $yeni; $onceki = $yeni
                    Update-Sayilar; Show-Durum 'ESITLENDI'
                }
            }
            if ($null -ne $yeni) {
                if ($null -eq $s.bossBaslangic) {
                    $s.bossBaslangic = $yeni; $s.oturumBaslangic = $yeni; Save-Durum
                    $script:toplam = $yeni; $onceki = $yeni
                    Update-Sayilar; Write-Dosyalar; Show-Durum 'BASLADI'
                }
                elseif ($null -eq $onceki) {
                    $script:toplam = $yeni; $onceki = $yeni
                    if ($yeni -lt $s.bossBaslangic) {
                        $kayma = $yeni - $s.bossBaslangic
                        $s.bossBaslangic += $kayma; $s.oturumBaslangic += $kayma; Save-Durum
                    }
                    Update-Sayilar; Write-Dosyalar; Show-Durum 'DEVAM'
                }
                elseif ($yeni -ne $onceki) {
                    $fark = $yeni - $onceki
                    if ($fark -lt 0 -or $fark -gt 5) {
                        # Karakter degisti ya da DSDeaths yeniden baglandi: sayilari koru
                        $s.bossBaslangic += $fark; $s.oturumBaslangic += $fark; Save-Durum
                        $script:toplam = $yeni; $onceki = $yeni
                        Update-Sayilar; Show-Durum 'ESITLENDI'
                    } else {
                        $script:toplam = $yeni; $onceki = $yeni
                        Update-Sayilar; Write-Dosyalar; Show-Durum 'OLUM!'
                    }
                }
            }
        }

        # Ekrandaki boss adi: arka plan surekli okur, burada yeni sonuclar eslestirilir
        try { Invoke-BossTanima } catch { $tanima.durum = 'Tanima hatasi: ' + $_.Exception.Message }

        # Global kisayollar
        $ctrl  = Test-TusBasildi 0x11
        $shift = Test-TusBasildi 0x10
        $alt   = Test-TusBasildi 0x12
        $duraklat = (Get-Date) -lt $duraklatBitis
        foreach ($e in $EYLEMLER) {
            $t = $s.tuslar[$e]
            if ($null -eq $t -or $t.vk -eq 0) { $basili[$e] = $false; continue }
            $simdi = (Test-TusBasildi $t.vk) -and ($ctrl -eq $t.ctrl) -and ($shift -eq $t.shift) -and ($alt -eq $t.alt)
            if ($simdi -and -not $basili[$e] -and -not $duraklat) { Invoke-Eylem $e }
            $basili[$e] = $simdi
        }

        # Istekler
        while ($istek.IsCompleted) {
            if ($istek.Status -eq 'RanToCompletion') { Send-Yanit $istek.Result }
            $istek = $listener.GetContextAsync()
        }

        $sayac++
        Start-Sleep -Milliseconds 100
    }
}
finally {
    Stop-Tanima
    $listener.Stop()
    $listener.Close()
}
