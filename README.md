# TekTikDPI

[GoodbyeDPI-Turkey](https://github.com/cagritaskn/GoodbyeDPI-Turkey) için tek tıkla kurulum: hizmeti kurar ve Windows DNS ayarını da yapar.

Her internet sağlayıcısında çalışmayabilir.

## Kurulum

1. **Code > Download ZIP** ile indirip kalıcı bir klasöre çıkarın (ör. `C:\TekTikDPI`).
2. `install.cmd` dosyasını çalıştırın ve yönetici iznini onaylayın.
3. Siteler hâlâ açılmıyorsa bilgisayarı yeniden başlatın.

Hizmet Windows ile birlikte başlar. Klasörü taşırsanız `install.cmd` dosyasını yeniden çalıştırın.

**Kaldırmak için:** `uninstall.cmd`. DNS otomatiğe döner; önceden elle girdiğiniz bir DNS varsa yeniden girmeniz gerekir.

## Ne yapıyor?

- GoodbyeDPI'ı `-5 --set-ttl 5` ve Yandex DNS yönlendirmesiyle hizmet olarak kurar.
- Bağlı ağ bağdaştırıcılarında IPv4 DNS'i ayarlar:

| DNS | DNS over HTTPS |
|---|---|
| 1.1.1.1 | Kapalı |
| 1.0.0.1 | Açık (otomatik şablon), düz metne dönüş kapalı |

> **Gizlilik:** GoodbyeDPI şifresiz DNS sorgularını Yandex DNS'e (77.88.8.8:1253) yönlendirir. DoH ile giden sorgular Cloudflare'e ulaşır.

## Elle DNS ayarı

Ayarlar > Ağ ve internet > bağlantınız > DNS sunucusu ataması > Düzenle:

![DNS ayarları](docs/dns-ayarlari.png)

## Sorun giderme

- **Hizmet başlamıyor / dosyalar eksik:** Antivirüs WinDivert dosyalarını engellemiş olabilir.
- **Bazı siteler yavaş veya açılmıyor:** `install.cmd` içinden `--set-ttl 5` kısmını silip yeniden kurun.
- **Windows 10:** Hizmet ve DNS kurulur, DoH adımı atlanır.
- **ARM64 Windows:** Desteklenmez.

## Kaynaklar ve lisans

- [GoodbyeDPI](https://github.com/ValdikSS/GoodbyeDPI) (ValdikSS), Apache 2.0
- [GoodbyeDPI-Turkey](https://github.com/cagritaskn/GoodbyeDPI-Turkey) (cagritaskn), hizmet parametreleri
- [WinDivert](https://github.com/basil00/WinDivert) (basil00)

`x86` ve `x86_64` klasörlerindeki dosyalar GoodbyeDPI 0.2.3rc3 sürümünden değiştirilmeden alınmıştır. Bu repo yalnızca kurulum betiklerini ekler. Lisanslar: `LICENSE` ve `licenses/`.

Kullanım sorumluluğu kullanıcıya aittir.
