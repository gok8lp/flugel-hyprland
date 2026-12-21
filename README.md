# flugel-hyprland

Lenovo ThinkBook 16p'deki Arch Linux masaüstüm: Lua ile yazılmış Hyprland ayarları, sıfırdan yazılmış yedi Quickshell paneli, Dux (DankMaterialShell) için kendi yamalarım ve masaüstünü bir arada tutan betikler.

*My Arch Linux + Hyprland desktop: a Lua Hyprland config, seven Quickshell panels, runtime patches for Dux (DankMaterialShell), and the scripts that tie it together.*

![Masaüstü: Dux çubuğu, sol düzen paneli, Bluetooth yörünge widget'ı ve Depthscape derinlikli duvar kâğıdı](ekran/masaustu.png)

![Döşeli pencereler, sol kenardaki düzen paneli ve cava](ekran/pencereler.png)

| Sağ panel (dashboard) | Kulaklık paneli |
|---|---|
| ![Sağ panel: hava, profil, takvim, sistem kaynakları, medya, ses ve parlaklık](ekran/sag-panel.png) | ![Kulaklık paneli: surround, sinema, bass boost ve stereo profilleri](ekran/kulaklik-panel.png) |

| Müzik paneli |
|---|
| ![Müzik paneli: kapak, ilerleme dalgası ve oynatma denetimleri (örnek parçayla)](ekran/muzik-panel.png) |

![Ekran görüntüsü aracı: alan, ekran ve serbest seçim, kayıt, kopyala, düzenle, OCR](ekran/ekran-goruntusu.png)

## İçindekiler

- [Ne var, ne yok (Features)](#ne-var-ne-yok-features)
- [Hyprland (Lua)](#hyprland-lua)
- [Quickshell panelleri](#quickshell-panelleri)
- [Dux yamaları](#dux-yamalari)
- [DMS eklentileri](#dms-eklentileri)
- [Betikler](#betikler)
- [Tema ve uygulama ayarları](#tema-ve-uygulama-ayarlari)
- [Sistem parçaları](#sistem-parcalari)
- [Gereksinimler (Requirements)](#gereksinimler-requirements)
- [Kurulum (Install / Usage)](#kurulum-install--usage)
- [Kısayollar](KISAYOLLAR.md)

## Ne var, ne yok (Features)

| Katman | Kaynak |
|---|---|
| Pencere yöneticisi | Hyprland 0.57 (Lua yapılandırma) |
| Kabuk (bar, başlatıcı, dock, bildirim, kilit) | [Dux](https://github.com/duxlabs-dev/dux-shell) (eski adı DankMaterialShell), `pacman -S dux-shell` |
| Dux üstündeki değişiklikler | `dux-yamalari/` altındaki 4 yama |
| Paneller | `quickshell/` altındaki 7 panel |
| Hyprland ayarları | `hypr/` (dosya düzeni Caelestia'nınkine benzer, içerik bu kurulum için yazıldı) |
| Betikler ve servisler | `bin/`, `systemd/`, `sistem/` |
| Renkler | Duvar kağıdından [matugen](https://github.com/InioX/matugen) ile; `bin/tema-oto` açık/koyu geçişi yapar |

Dux'un kendi kodu bu depoda yok. Yamalar, kurulu Dux sürümüne çalışma anında uygulanır.

## Hyprland (Lua)

`hypr/hyprland.lua` giriş noktasıdır; ayarlar konulara göre ayrı dosyalarda:

| Dosya | İçerik |
|---|---|
| `hyprland/general.lua` | Boşluklar (`gaps_out` 10), kenarlık 0, düzen |
| `hyprland/input.lua`, `gestures.lua` | Klavye ve touchpad; yatay kaydırmayla alan değiştirme, yukarı/aşağı kaydırmayla gizli alanı açma |
| `hyprland/keybinds.lua` | Ana kısayollar; Dux işlevleri `dms ipc call …` ile çağrılır |
| `hyprland/rules.lua` | Pencere ve katman kuralları (bulanıklık, PiP, özel alanlar) |
| `hyprland/ozel-alanlar.lua` | Gizli (special) alanlar: müzik, iletişim, yapılacaklar, sistem izleyici |
| `hyprland/group.lua`, `misc.lua` | Pencere grupları, çeşitli ayarlar |
| `hyprland/shellOverrides/main.lua` | Kabuğa özel geçersiz kılmalar |
| `user.lua` | Kişisel ekler: NVIDIA/Intel ortam değişkenleri, dinamik imleç eklentisi (eğilme modu), pencere taşıma/boyutlandırma, kapak kapanınca kilit, Alt+Tab (MRU), Chrome küçült düğmesi, Super+O ile Dux genel görünümü, PiP penceresinin konumunu koruma, video oynarken (YouTube, Netflix, VLC vb.) saydamlığı kapatma, VRR kapalı |
| `user-vars.lua`, `variables.lua` | Uygulamalar (terminal, tarayıcı, dosya yöneticisi) ve kısayol tuşları |
| `toggles.json` | Özel alanlarda hangi uygulamanın açılacağı (müzik: Spotify; iletişim: WhatsApp/ZapZap, Telegram, Discord; yapılacaklar: Obsidian, Notion web uygulaması; Mullvad VPN) |
| `utils/functions.lua`, `hafiza.lua`, `json.lua` | Yardımcılar: alan aç/kapa, pencere boyutlandırma, durum hafızası, JSON |
| `scheme/` | matugen renk şeması (Lua ve conf) |
| `dms-binds-user.lua` | Dux'un kendi kısayol dosyasına eklenen kullanıcı kısayolları |

Dux'un ürettiği diğer parçalar (`~/.config/hypr/dms/colors.lua`, `cursor.lua`, `windowrules.lua`) `hyprland.lua`'nın sonunda içeri alınır. `dms/layout.lua` ve `dms/binds.lua` bilerek alınmaz, çünkü kendi boşluklarım ve kısayollarım korunuyor. `dms setup` çalıştırılmaz; o komut `hyprland.lua`'yı baştan yazar.

## Quickshell panelleri

Yedi panel `quickshell/paneller` altında **tek bir Quickshell sürecinde** çalışır (`qs -c paneller`). Her biri ayrı süreç olsa yaklaşık 100-150 MB ek RAM harcardı. Her panel kendi klasöründe tek başına da denenebilir: `qs -c <klasör>`.

Sağ, sol ve kulaklık panelleri **her monitörde** açılır. İki monitörün birleştiği iç kenarda panel, fare yaklaşık 350 ms durunca açılır; böylece monitörler arasında geçen fare paneli tetiklemez. Kısayolla açılan panel yalnız odaktaki monitörde açılır.

| Panel | Ne yapar |
|---|---|
| `sag-panel` | Ekranın sağ kenarında: ses ve parlaklık dikey kaydırıcıları, ortada animasyonlu bir karakter. Tıklayınca **dashboard** açılır: hava durumu, profil (kullanıcı, dağıtım, uptime), saat, takvim, CPU/RAM/disk halkaları, medya oynatıcı. Medya, Performans ve Hava sekmeleri var. Panel açıkken Dux'un ses/parlaklık bildirimi bastırılır. |
| `sol-panel` | Sol kenarda pencere düzeni paneli: alanlardaki pencereleri döşeme düzenine yerleştirir (`yerlesim.py`), hızlı eylemler (`hizli.py`). |
| `muzik-panel` | MPRIS uyumlu her oynatıcı için kapak, başlık, ilerleme ve GLSL gölgelendiriciyle (`dalga.frag`) çizilen ses dalgası. |
| `kulaklik-panel` | Ses çıkışı/profil seçimi: kulaklık profilleri, Stereo seçeneği, sanal surround anahtarı ([headset-surround-linux](https://github.com/gok8lp/headset-surround-linux) ile çalışır). |
| `ekran-goruntusu` | Bölge seçmeli ekran görüntüsü: dikdörtgen/daire seçim, imleç kılavuzu, araç çubuğu (kaydet, kopyala, düzenle). `ekran-islem.sh` grim ile yakalar. |
| `ekran-koseleri` | Ekranın dört köşesini siyah ve kavisli gösterir (yarıçap 22 px), dizüstü ekranı telefon ekranı gibi görünür. |
| `paneller` | Yukarıdakileri tek süreçte toplayan kabuk; panellere sembolik bağlantılarla erişir. |

Paneller Material Symbols Rounded simge fontunu kullanır. Font 15 MB olduğu için depoda yok; `kur.sh` indirir.

## Dux yamaları

`dux-yamalari/yamalar/` altındaki yamalar, Dux'un çalışma anında açtığı arayüz koduna uygulanır.

| Yama | Değişiklik |
|---|---|
| `01-dock-onizleme.patch` | Dock'ta uygulama adı yerine **canlı pencere önizlemesi**; önizlemeye tıklayınca pencereye gider. Odaktaki uygulamanın simgesine tıklamak pencereyi küçültür (`special:kucuk`), tekrar tıklamak geri getirir. Açılış/kapanışta sönümlü yay animasyonu; açık temada simge çizgisi kalınlaşır. |
| `02-kilit-numpad.patch` | Kilit ekranı NumLock durumunu kaçırınca sayı tuşları çalışmıyordu; düzeltildi. |
| `03-kilit-yuz.patch` | Kilit ekranı açılır açılmaz parmak izi okuyucu dinler. Yüz tanıma (Howdy) boş parola alanında Enter ile çalışır (`sistem/pam.d/dankshell-yuz`). |
| `04-kilit-animasyon.patch` | Kilit ekranına açılış/kapanış animasyonu. |

Nasıl çalışır (`baslat.sh`, `yamala.sh`):
1. `dms.service`, `systemd/ozel.conf` eki sayesinde `baslat.sh` ile başlar.
2. Yamalı arayüz kurulu Dux sürümüne uyuyorsa onu açar.
3. Dux güncellenmişse önce **orijinal** Dux açılır. 20 saniye sonra yamalar yeni sürüme uygulanır ve bildirim gelir. Bir yama uymazsa hiçbir şey değişmez, orijinal Dux kalır.

Geri almak: `rm ~/.config/systemd/user/dms.service.d/ozel.conf && systemctl --user daemon-reload && systemctl --user restart dms`.

## DMS eklentileri

Eklentiler Dux'un eklenti mağazasından kurulur; tam liste ve sürümleri `dms/plugins.lock.json` dosyasında. Kullandıklarım: modern saat, Material hava durumu, albüm kapağı ve ses görselleştirici widget'ları, Orbit Bluetooth, KDE Connect, Tailscale paneli, ekran kaydı ve yakalama araç çubuğu, akıllı zamanlayıcı, hesap makinesi, emoji ve kaomoji seçici, Obsidian, SSH bağlantıları, son dosyalar, USB yöneticisi, duvar kağıdı karuseli ve Wallarchy, Depthscape (duvar kağıdına 3B derinlik), Battery Plus ve Lenovo pil ayarları (şarj eşiği), tam ekran güç menüsü, DankTranslate, müziğe göre tema, anime takvimi, Bongo Cat ve Claude Code kullanım göstergesi. Çubuktaki CPU ve RAM göstergeleri Dux'un yeni `sysmon` widget'ıdır.

`eklenti-yamalari/depthscape-hyprland.patch`: Depthscape'in büyük modelleri bu dizüstünde "ön plan bulunamadı" hatası veriyordu. Yama küçük modele geçirir ve Hyprland'e uyarlar.

## Betikler

`bin/` → `~/.local/bin/`

| Betik | Ne yapar |
|---|---|
| `alanlari-baslat` | Açılışta `toggles.json`'daki uygulamaları kendi gizli alanlarında döşeli başlatır |
| `alan-yerlesim` | Gizli alanlardaki pencerelerin yüzen değil döşeli kalmasını sağlar |
| `pencere-gec` | Alt+Tab: en son kullanılan pencereye geçer (MRU), başka alandaysa oraya gider |
| `pencere-dongu` | Tüm pencereler arasında sırayla dolaşır |
| `pencere-kucult` | Pencereyi küçültür/geri getirir (dock'taki `special:kucuk` ile uyumlu) |
| `pencere-duzenle` | Eski çağrıları sol paneldeki döşeme motoruna yönlendirir |
| `kulaklik-degistir` | Ses çıkışını sırayla değiştirir: kablolu kulaklık → Bluetooth kulaklık → hoparlör |
| `tema-oto` | Duvar kâğıdının parlaklığına göre açık/koyu modu, renkliliğine göre matugen şemasını (nötr/içerik/tonal) seçer; duvar kâğıdı değişince kendiliğinden uygular (`tema-oto.service`) |
| `arka-uyut` | macOS App Nap benzeri: pildeyken bir süredir gizli duran özel alan uygulamalarını dondurur (SIGSTOP); alan açılınca, şarj takılınca ya da medya tuşuna basılınca uyandırır. Çalan Spotify ve mesajlaşma uygulamaları dondurulmaz (`arka-uyut.service`) |
| `hypr-eklenti-derle` | `dynamic-cursors` eklentisini yükler; Hyprland güncellenince sürüm uyuşmazlığında yeniden derler |
| `google-chrome-stable` | Chrome'u Intel VA-API donanım video çözme bayraklarıyla açan sarmalayıcı (Super+W bunu açar) |
| `notion` | Notion'ı Chrome uygulama penceresi olarak açar (yapılacaklar gizli alanı) |
| `depth-model` | Depthscape'in karakter ayırma modelini duvar kâğıdı başına seçer: fotoğraf için BiRefNet, anime/çizim için IS-Net Anime |

## Tema ve uygulama ayarları

`config/` → `~/.config/`

- `qt6ct/`: Qt uygulamaları için **FlugelSiyah** paleti (siyah ama okunur). Yalnız Dolphin bu temayı kullanır (bkz. `sistem/usr-local-bin/dolphin`), oturumun geri kalanı GTK temasında kalır.
- `ghostty/`: Terminal ayarları, tema ve gölgelendiriciler. `kdeglobals.parca`, KDE uygulamalarının terminal olarak Ghostty'yi açmasını sağlar (`--gtk-single-instance=false`, yoksa klasör kaçıyor).
- `gtk-3.0/`, `gtk-4.0/`: matugen renklerine bağlanan GTK tema dosyaları.
- `environment.d/`: Oturum ortam değişkenleri (terminal, portal).

## Sistem parçaları

`sistem/` altındakiler kök yetkisi ister; `kur.sh --sistem` ile kurulur, varsayılan kurulumda dokunulmaz.

| Dosya | Hedef | Ne yapar |
|---|---|---|
| `usr-local-bin/dolphin` | `/usr/local/bin/` | Dolphin'i qt6ct + FlugelSiyah ile açan sarmalayıcı |
| `usr-local-bin/guc-profili` | `/usr/local/bin/` | Pilde güç tasarrufu ve parlaklık en çok %50; prizde dengeli profil ve eski parlaklık |
| `udev/81-guc-profili.rules` | `/etc/udev/rules.d/` | Şarj kablosu takılınca/çıkınca `guc-profili`yi çalıştırır |
| `udev/80-nvidia-guc.rules`, `82-pci-guc.rules` | `/etc/udev/rules.d/` | NVIDIA GPU (RTD3), Intel yonga aygıtları ve NVMe için çalışma zamanı güç yönetimi. Wi-Fi, klavye denetleyicisi, USB ve I2C (touchpad) bilerek dışarıda |
| `systemd/guc-profili.service` | `/etc/systemd/system/` | Açılışta güç profilini ayarlar |
| `greetd/` | `/etc/greetd/` | Giriş ekranı: Dux'un kendi karşılama ekranı (`dms-greeter`) |
| `pam.d/dankshell-yuz` | `/etc/pam.d/` | Kilit ekranında önce Howdy yüz tanıma, sonra parola |

## Gereksinimler (Requirements)

Gereken paketler (Arch Linux):

```sh
sudo pacman -S hyprland dux-shell dux-gop quickshell matugen cava wtype wl-clipboard cliphist \
  qt6ct hyprpicker grim slurp xdg-desktop-portal-gtk playerctl brightnessctl power-profiles-daemon \
  ghostty dolphin python
```

İsteğe bağlı: `howdy` (yüz tanıma, AUR), `hyprland` başlık dosyaları (`dynamic-cursors` derlemek için).

## Kurulum (Install / Usage)

```sh
git clone https://github.com/gok8lp/flugel-hyprland
cd flugel-hyprland
./kur.sh            # kullanıcı dosyaları (~/.config, ~/.local)
./kur.sh --sistem   # ayrıca /etc ve /usr/local/bin parçaları (sudo ister)
```

`kur.sh`, üzerine yazacağı her klasörü önce `~/yedekler/flugel-hyprland-<tarih>/` altına yedekler. Kurulumdan sonra Hyprland'den çıkıp tekrar girin.

Kendi bilgisayarınıza göre değiştirmeniz gerekenler: `hypr/monitors.lua` (ekran), `hypr/user-vars.lua` (uygulamalar), `hypr/toggles.json` (gizli alan uygulamaları), `bin/kulaklik-degistir` (ses aygıtı adları).

## Nasıl yapıldı

Bu masaüstünü yapay zekâ kodlama ajanlarıyla (Claude Code, Codex, Gemini) birlikte kurdum. Neyin nasıl görüneceğine ve çalışacağına ben karar verdim, her değişikliği kendi bilgisayarımda deneyerek ilerledim ve günlük olarak kullanıyorum.

## Lisans

MIT, bkz. [LICENSE](LICENSE). Dux yamaları MIT lisanslı [dux-shell](https://github.com/duxlabs-dev/dux-shell) koduna uygulanır.
