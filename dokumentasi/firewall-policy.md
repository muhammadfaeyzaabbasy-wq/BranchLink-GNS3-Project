# Firewall Policy

Di dokumen **Firewall Policy** ini saya akan menjelaskan kebijakan firewall yang sudah diterapkan pada CHR-HQ dan CHR-BRANCH. Nah, aturan firewall ini dipakai untuk mengatur siapa boleh mengakses router, jaringan mana yang boleh saling berkomunikasi, dan trafik mana yang boleh diteruskan ke jaringan lain.

Pada proyek ini, firewall BranchLink menggunakan dua chain utama di `/ip firewall filter`:

- Chain `input` memeriksa paket yang tujuannya adalah router itu sendiri. Contohnya akses DNS, ICMP, DHCP, dan WinBox.
- Chain `forward` memeriksa paket yang melewati router menuju jaringan lain. Contohnya komunikasi dari Staff ke Branch atau akses klien ke internet.

Jadi, urutan rule perlu diperhatikan. RouterOS memproses rule dari atas ke bawah, lalu menjalankan tindakan pada rule yang paling pertama cocok.

## 1. Kebijakan Firewall CHR-HQ

### Chain Input

Pada CHR-HQ, saya mengizinkan beberapa jenis akses yang memang diperlukan oleh jaringan internal dan untuk pengelolaan router.

| Kebijakan | Sumber / Tujuan | Protokol atau Port | Tindakan |
|---|---|---|---|
| Established, Related | Koneksi yang sudah terbentuk atau terkait | Connection state | Accept |
| Invalid | Paket dengan connection state invalid | - | Drop |
| ICMP Staff | `10.10.10.0/24` | ICMP | Accept |
| ICMP Guest | `10.10.20.0/24` | ICMP | Accept |
| ICMP Branch | `10.20.10.0/24` | ICMP | Accept |
| DNS Staff | `10.10.10.0/24` | UDP/TCP 53 | Accept |
| DNS Guest | `10.10.20.0/24` | UDP/TCP 53 | Accept |
| DNS Branch | `10.20.10.0/24` | UDP/TCP 53 | Accept |
| WinBox Staff | `10.10.10.0/24` | TCP 8291 | Accept |
| WinBox Branch | `10.20.10.0/24` | TCP 8291 | Accept |
| ICMP Transit | `10.255.0.0/30` | ICMP | Accept |
| ICMP PPPoE | `10.255.1.0/24` | ICMP | Accept |
| WinBox GNS3 VM | Sumber `192.168.122.1`, tujuan `192.168.122.17` | TCP 8291 | Accept |
| Guest ke alamat lokal PPPoE HQ | Sumber `10.10.20.0/24`, tujuan `10.255.1.1` | Semua | Drop |
| Trafik lainnya | Semua sumber yang tidak cocok dengan rule sebelumnya | Semua | Drop |

Rule `INPUT - Block Guest to PPPoE Local` saya tempatkan sebelum rule accept lainnya. Tujuannya sederhana: supaya jaringan Guest tidak bisa mengakses alamat lokal PPPoE HQ, yaitu `10.255.1.1`.

Guest tetap boleh mengirim ICMP ke alamat router HQ dan menggunakan DNS router. Jadi, bukan berarti Guest kehilangan seluruh akses ke router. Pembatasan ini hanya ditujukan khusus untuk akses Guest ke alamat lokal PPPoE tersebut.

Akses WinBox dari GNS3 VM dipakai untuk administrasi saat pengembangan dan pengujian. Rule-nya dibatasi berdasarkan alamat sumber dan tujuan, jadi tidak dibuka untuk seluruh jaringan WAN.

### Chain Forward

| Kebijakan | Sumber | Tujuan / Kondisi | Tindakan |
|---|---|---|---|
| Established, Related | Koneksi yang sudah terbentuk atau terkait | Semua tujuan | Accept |
| Invalid | Paket dengan connection state invalid | - | Drop |
| Guest ke Staff | `10.10.20.0/24` | `10.10.10.0/24` | Drop |
| Guest ke Branch | `10.10.20.0/24` | `10.20.10.0/24` | Drop |
| Guest ke Transit | `10.10.20.0/24` | `10.255.0.0/30` | Drop |
| Guest ke PPPoE | `10.10.20.0/24` | `10.255.1.0/24` | Drop |
| Staff ke Branch | `10.10.10.0/24` | `10.20.10.0/24` | Accept |
| Branch ke Staff | `10.20.10.0/24` | `10.10.10.0/24` | Accept |
| Staff ke Internet | `10.10.10.0/24` | Keluar melalui WAN-HQ | Accept |
| Guest ke Internet | `10.10.20.0/24` | Keluar melalui WAN-HQ | Accept |
| Branch ke Internet | `10.20.10.0/24` | Keluar melalui WAN-HQ | Accept |
| Transit ke Internet | `10.255.0.0/30` | Keluar melalui WAN-HQ | Accept |
| DNS Branch melalui PPPoE | `10.255.1.10` | UDP/TCP 53, keluar melalui WAN-HQ | Accept |
| WinBox GNS3 VM ke Branch | Sumber `192.168.122.1` | Tujuan `10.255.1.10`, TCP 8291 | Accept |
| Trafik lainnya | Semua sumber yang tidak cocok dengan rule sebelumnya | Semua | Drop |

Saya menempatkan rule Guest ke jaringan internal sebelum rule yang mengizinkan akses internet. Dengan urutan seperti ini, trafik Guest menuju subnet internal yang dibatasi akan di-drop, tetapi trafik Guest yang keluar melalui WAN-HQ tetap bisa diteruskan.

Rule WinBox menuju Branch diperlukan karena koneksi administrasi dari GNS3 VM melewati CHR-HQ terlebih dahulu sebelum mencapai alamat PPPoE Branch.

## 2. Kebijakan Firewall CHR-BRANCH

### Chain Input

| Kebijakan | Sumber / Kondisi | Protokol atau Port | Tindakan |
|---|---|---|---|
| Established, Related | Koneksi yang sudah terbentuk atau terkait | Connection state | Accept |
| Invalid | Paket dengan connection state invalid | - | Drop |
| ICMP Staff | `10.10.10.0/24` | ICMP | Accept |
| ICMP Branch | `10.20.10.0/24` | ICMP | Accept |
| DNS Branch | `10.20.10.0/24` | UDP/TCP 53 | Accept |
| DHCP Branch | Masuk melalui BRANCH-LAN | UDP 67 | Accept |
| ICMP Transit | `10.255.0.0/30` | ICMP | Accept |
| ICMP PPPoE | `10.255.1.0/24` | ICMP | Accept |
| WinBox GNS3 VM | Sumber `192.168.122.1`, tujuan `10.255.1.10` | TCP 8291 | Accept |
| Trafik lainnya | Semua sumber yang tidak cocok dengan rule sebelumnya | Semua | Drop |

Akses WinBox ke Branch dibatasi pada alamat peer PPPoE `10.255.1.10` dan sumber GNS3 VM `192.168.122.1`. Jadi, pengelolaan router tetap bisa dilakukan melalui SSH tunnel dari komputer host ke GNS3 VM, tetapi tidak dibuka secara bebas.

### Chain Forward

| Kebijakan | Sumber | Tujuan / Kondisi | Tindakan |
|---|---|---|---|
| Established, Related | Koneksi yang sudah terbentuk atau terkait | Semua tujuan | Accept |
| Invalid | Paket dengan connection state invalid | - | Drop |
| Guest ke Branch | `10.10.20.0/24` | `10.20.10.0/24` | Drop |
| Branch ke Guest | `10.20.10.0/24` | `10.10.20.0/24` | Drop |
| Staff ke Branch | `10.10.10.0/24` | `10.20.10.0/24` | Accept |
| Branch ke Staff | `10.20.10.0/24` | `10.10.10.0/24` | Accept |
| Branch ke Internet melalui PPPoE | `10.20.10.0/24` | Keluar melalui PPPOE-HQ | Accept |
| Branch melalui jalur Ethernet | `10.20.10.0/24` | Keluar melalui HQ-UPLINK | Accept |
| Trafik lainnya | Semua sumber yang tidak cocok dengan rule sebelumnya | Semua | Drop |

Rule Branch ke Internet melalui PPPoE mengizinkan trafik LAN Branch keluar melalui sesi PPPoE. Nah, rule berikutnya digunakan sebagai jalur cadangan, yaitu mengizinkan trafik Branch melalui interface HQ-UPLINK ketika routing memakai transit Ethernet.

## 3. NAT pada CHR-HQ

CHR-HQ menjalankan satu rule source NAT:

| Chain | Action | Out-interface | Fungsi |
|---|---|---|---|
| srcnat | masquerade | WAN-HQ | Mengubah alamat sumber trafik internal saat keluar menuju jaringan eksternal. |

Masquerade diterapkan pada trafik yang keluar melalui WAN-HQ. Dengan cara ini, jaringan Staff, Guest, dan Branch bisa menggunakan koneksi eksternal melalui HQ tanpa perlu alamat publik tersendiri pada masing-masing klien.

Untuk CHR-BRANCH, saya tidak menambahkan rule NAT. Trafik Branch diteruskan ke HQ, lalu menggunakan NAT masquerade yang sudah ada pada CHR-HQ.

## 4. Kebijakan Akses Antarsegmen

Untuk ringkasnya, kebijakan akses yang diterapkan pada proyek ini adalah sebagai berikut:

| Sumber | Tujuan | Kebijakan |
|---|---|---|
| Staff | Branch LAN | Diizinkan |
| Branch LAN | Staff | Diizinkan |
| Guest | Staff | Diblokir |
| Guest | Branch LAN | Diblokir |
| Guest | Transit Ethernet | Diblokir |
| Guest | Jaringan PPPoE | Diblokir |
| Guest | Internet | Diizinkan |
| Guest | DNS router HQ | Diizinkan |
| Guest | ICMP ke router HQ | Diizinkan |
| Guest | Alamat lokal PPPoE HQ | Diblokir |
| Branch LAN | Internet | Diizinkan melalui PPPoE atau jalur Ethernet cadangan |

Kebijakan Guest Isolation membatasi akses Guest menuju jaringan internal, tetapi tidak memutus akses internet dan DNS. Nah, yang perlu dibedakan di sini adalah akses ke router dan akses yang melewati router: paket menuju alamat router diperiksa pada chain input, sedangkan paket menuju perangkat atau jaringan lain diperiksa pada chain forward.

## 5. Hasil Pengujian yang Terkait

Pengujian firewall dilakukan dari klien dan router untuk memastikan apakah rule menghasilkan perilaku yang memang diharapkan.

- Klien Guest tidak dapat mengakses endpoint Staff.
- Klien Guest tidak dapat mengakses gateway Branch.
- Trafik Guest menuju peer PPPoE Branch diblokir oleh rule forward di HQ.
- Trafik Guest menuju alamat lokal PPPoE HQ `10.255.1.1` diblokir oleh rule input khusus.
- Guest tetap dapat mengakses internet dan melakukan resolusi DNS.
- Counter pada rule drop Guest ke alamat lokal PPPoE HQ bertambah saat pengujian, menunjukkan rule tersebut menerima paket yang sesuai.

Ping Guest ke alamat gateway HQ `10.10.20.1` bisa berhasil karena ICMP dari subnet Guest memang diizinkan pada chain input. Tapi, hasil ini tidak berarti Guest bisa mengakses jaringan Staff atau Branch.

## 6. Catatan dan Batasan

- Rule WinBox dari GNS3 VM merupakan akses administrasi khusus untuk lingkungan simulasi. Jika topologi dipindahkan, alamat sumber dan tujuannya perlu disesuaikan atau rule-nya dihapus jika sudah tidak diperlukan.
- Kebijakan firewall yang didokumentasikan adalah rule yang terdapat pada export konfigurasi publik BranchLink.
- Dokumen ini merangkum fungsi dan cakupan rule, bukan panduan lengkap untuk membangun firewall dari konfigurasi kosong.
- Sebelum menerapkan export pada jaringan lain, periksa kembali interface, alamat IP, dan kebutuhan akses administrasi.

Export konfigurasi tersedia pada folder `konfigurasi/`:
- `CHR-HQ-PUBLIC.rsc`
- `CHR-BRANCH-PUBLIC.rsc`

Skema jaringan dan pengalamatan dijelaskan pada `network-design.md` dan `ip-addressing.md`.
