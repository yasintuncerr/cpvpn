# cpvpn

macOS üzerindeki **Check Point Endpoint Security VPN** istemcisini arayüzle uğraşmadan,
komut satırından yöneten küçük bir araç. Check Point'in kendi CLI'ı `trac` üzerine kurulu.

Çözdüğü sorunlar:

- **Arayüz açılmıyor:** Genelde arka plandaki Check Point servisi (`TracSrvWrapper`)
  çalışmıyordur. `cpvpn` gerekirse servisi kendisi başlatır.
- **Sürekli oturum yenileme / şifre isteği:** Gateway, oturumu belirli aralıklarla
  (çoğunlukla 8 saatte bir) yeniden doğrulatır. Bu süre gateway tarafında belirlenir,
  istemciden kapatılamaz. `cpvpn watch` süre dolmadan oturumu sessizce yeniler; bağlantı
  koparsa da Keychain'deki şifreyle kendiliğinden yeniden bağlanır.
- **Arayüz ile çakışma:** Arayüz "always connect" ile kendi bağlantısını başlatıp şifre
  ekranında takılıyor. `cpvpn` bu yarım bağlantıyı iptal edip kendisi bağlanır. İsterseniz
  arayüzün otomatik açılmasını tamamen kapatır.

## Gereksinimler

`cpvpn` kendi başına bir VPN istemcisi değildir, Check Point'in istemcisini yönetir.
Kullanmadan önce:

1. **Check Point Endpoint Security VPN** macOS'a kurulu olmalı. Kurulum dosyasını genelde
   kurumunuzun bilgi işlem birimi verir. `cpvpn` şu aracı kullanır:
   `/Library/Application Support/Checkpoint/Endpoint Connect/trac`
   Bu araç yoksa `cpvpn` hiçbir komutu çalıştırmaz.
2. Bağlanılacak **site (gateway) istemcide bir kez tanımlanmış** olmalı. Bunu arayüzden
   yapabilirsiniz ya da komut satırından:
   ```sh
   "/Library/Application Support/Checkpoint/Endpoint Connect/trac" create -s vpn.sirket.com
   ```
3. Kimlik doğrulama **kullanıcı adı + şifre** ile yapılıyor olmalı (bkz. Sınırlamalar).

Ayarlar ve şifre repoda değil, her bilgisayarın kendi `~/.config/cpvpn` dizininde ve
Keychain'inde tutulur. Yeni bir bilgisayarda `cpvpn setup` komutunu yeniden çalıştırmanız gerekir.

## Kurulum

```sh
git clone git@github.com:yasintuncerr/cpvpn.git
cd cpvpn
./install.sh            # arayüzü açık bırakmak için: ./install.sh --keep-gui
cpvpn setup             # site adı, kullanıcı adı, şifre (Keychain'e)
cpvpn install-agent     # arka plan otomatik yeniden bağlanma
cpvpn connect
```

`install.sh` şunları yapar:

1. `cpvpn`'i `~/.local/bin` altına kopyalar (`PREFIX=` ile değiştirilebilir).
2. `/etc/sudoers.d/cpvpn` dosyasını ekler. Bu kural yalnızca Check Point servisinin
   `launchctl` ile başlatılıp durdurulmasına şifresiz izin verir. Böylece arka plandaki
   watch, servis düştüğünde onu kendisi kaldırabilir.
3. Check Point arayüzünün oturum açılışında başlamasını kapatır. Geri almak için
   `cpvpn gui on`.

## Komutlar

| Komut | Açıklama |
|---|---|
| `cpvpn setup` | Site ve kullanıcı adını kaydeder, şifreyi Keychain'e yazar |
| `cpvpn connect` | Bağlanır; otomatik yeniden bağlanmayı etkinleştirir |
| `cpvpn disconnect` | Bağlantıyı keser; `connect` diyene kadar watch yeniden bağlanmaz |
| `cpvpn status` | Servis, bağlantı, kalan oturum süresi ve watch durumu |
| `cpvpn start-service` / `stop-service` / `restart-service` | Check Point servisini yönetir |
| `cpvpn gui off` / `gui on` | Check Point arayüzünün otomatik açılmasını kapatır/açar |
| `cpvpn install-agent` / `uninstall-agent` | Arka plan watch servisini (LaunchAgent) kurar/kaldırır |
| `cpvpn log [n]` | Check Point servis logu |
| `cpvpn watch-log [n]` | cpvpn watch logu |

### Oturum zaman aşımı

Gateway, oturum açıkken belirli bir süre sonra (`cpvpn status` → `kalan`) şifreyi yeniden
ister. watch kalan süreyi izler ve süre dolmadan **10 dakika önce** oturumu Keychain'deki
şifreyle kendisi yeniler. Arayüz kapalı olduğu için ekrana şifre penceresi gelmez. Yenileme
sırasında bağlantı birkaç saniye kesilir.

| Ortam değişkeni | Varsayılan | Anlamı |
|---|---|---|
| `CPVPN_INTERVAL` | `30` | Kontrol aralığı (saniye) |
| `CPVPN_RENEW_BEFORE` | `600` | Oturum dolmadan kaç saniye önce yenilensin |

## Nerede ne tutuluyor

- Ayar dosyası: `~/.config/cpvpn/config` (yalnızca site adı ve kullanıcı adı)
- Şifre: macOS Keychain, servis adı `cpvpn`
- Watch logu: `~/.config/cpvpn/watch.log`
- LaunchAgent: `~/Library/LaunchAgents/io.github.cpvpn.watch.plist`

## Sınırlamalar

- Yalnızca **kullanıcı adı + şifre** ile kimlik doğrulama desteklenir. SMS/OTP, sertifika
  veya SAML/tarayıcı tabanlı girişte otomatik yeniden bağlanma çalışmaz.
- `trac` şifreyi komut satırı argümanı olarak alır, bu yüzden bağlantı sırasında bir an
  `ps` çıktısında görünebilir.

## Kaldırma

```sh
./uninstall.sh          # ayarları ve Keychain kaydını da silmek için: --purge
```
