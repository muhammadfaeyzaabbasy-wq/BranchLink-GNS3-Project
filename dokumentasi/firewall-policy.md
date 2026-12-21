# Firewall Policy

Dokumen ini menjelaskan kebijakan firewall yang diterapkan pada CHR-HQ dan CHR-BRANCH. Aturan firewall digunakan untuk membatasi akses ke router, mengatur komunikasi antarsegmen, dan menentukan trafik yang boleh diteruskan ke jaringan lain.

BranchLink menggunakan dua chain utama pada `/ip firewall filter`:

- `input` memeriksa paket yang tujuannya adalah router itu sendiri, misalnya akses DNS, ICMP, DHCP, dan WinBox.
- `forward` memeriksa paket yang melewati router menuju jaringan lain, misalnya komunikasi Staff ke Branch atau akses klien ke internet.

Urutan rule berpengaruh terhadap hasil pemeriksaan. RouterOS memproses rule dari atas ke bawah dan menjalankan tindakan pada rule yang pertama kali cocok.

## 1. Kebijakan Firewall CHR-HQ

### Chain Input

CHR-HQ menerima beberapa jenis akses yang memang diperlukan oleh jaringan internal dan pengelolaan router.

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

Rule `INPUT - Block Guest to PPPoE Local` ditempatkan sebelum rule accept lainnya. Tujuannya mencegah jaringan Guest mengakses alamat lokal PPPoE HQ, yaitu `10.255.1.1`.

Guest tetap diizinkan mengirim ICMP ke alamat router HQ dan menggunakan DNS router. Jadi, pembatasan ini bukan berarti Guest kehilangan seluruh akses ke router. Akses yang dibatasi secara khusus adalah akses Guest ke alamat lokal PPPoE tersebut.

Akses WinBox dari GNS3 VM digunakan untuk administrasi selama pengembangan dan pengujian. Rule ini dibatasi berdasarkan alamat sumber dan tujuan, bukan dibuka untuk seluruh jaringan WAN.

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

Rule Guest ke jaringan internal ditempatkan sebelum rule yang mengizinkan akses internet. Dengan urutan tersebut, trafik Guest menuju subnet internal yang dibatasi akan di-drop, sedangkan trafik Guest yang keluar melalui WAN-HQ tetap dapat diteruskan.

Rule WinBox menuju Branch diperlukan karena koneksi administrasi dari GNS3 VM melewati CHR-HQ sebelum mencapai alamat PPPoE Branch.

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

Akses WinBox ke Branch dibatasi pada alamat peer PPPoE `10.255.1.10` dan sumber GNS3 VM `192.168.122.1`. Rule ini mendukung pengelolaan router melalui SSH tunnel yang dibuat dari komputer host ke GNS3 VM.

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

Rule Branch ke Internet melalui PPPoE mengizinkan trafik LAN Branch keluar melalui sesi PPPoE. Rule berikutnya mengizinkan trafik Branch melalui interface HQ-UPLINK sebagai jalur cadangan ketika routing menggunakan transit Ethernet.

## 3. NAT pada CHR-HQ

CHR-HQ menjalankan satu rule source NAT:

| Chain | Action | Out-interface | Fungsi |
|---|---|---|---|
| srcnat | masquerade | WAN-HQ | Mengubah alamat sumber trafik internal saat keluar menuju jaringan eksternal. |

Masquerade diterapkan pada trafik yang keluar melalui WAN-HQ. Dengan demikian, jaringan Staff, Guest, dan Branch dapat menggunakan koneksi eksternal melalui HQ tanpa memerlukan alamat publik pada masing-masing klien.

CHR-BRANCH tidak menjalankan rule NAT. Trafik Branch diteruskan ke HQ, lalu menggunakan NAT masquerade yang ada pada CHR-HQ.

## 4. Kebijakan Akses Antarsegmen

Ringkasan kebijakan akses yang diterapkan:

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

Kebijakan Guest Isolation membatasi akses Guest menuju jaringan internal, tetapi tidak memutus akses internet dan DNS. Perlu dibedakan antara akses ke router dan akses yang melewati router: paket menuju alamat router diperiksa pada chain input, sedangkan paket menuju perangkat atau jaringan lain diperiksa pada chain forward.

## 5. Hasil Pengujian yang Terkait

Pengujian firewall dilakukan dari klien dan router untuk memeriksa apakah rule menghasilkan perilaku yang diharapkan.

- Klien Guest tidak dapat mengakses endpoint Staff.
- Klien Guest tidak dapat mengakses gateway Branch.
- Trafik Guest menuju peer PPPoE Branch diblokir oleh rule forward di HQ.
- Trafik Guest menuju alamat lokal PPPoE HQ `10.255.1.1` diblokir oleh rule input khusus.
- Guest tetap dapat mengakses internet dan melakukan resolusi DNS.
- Counter pada rule drop Guest ke alamat lokal PPPoE HQ bertambah saat pengujian, menunjukkan rule tersebut menerima paket yang sesuai.

Ping Guest ke alamat gateway HQ `10.10.20.1` dapat berhasil karena ICMP dari subnet Guest memang diizinkan pada chain input. Hal tersebut tidak berarti Guest dapat mengakses jaringan Staff atau Branch.

## 6. Catatan dan Batasan

- Rule WinBox dari GNS3 VM merupakan akses administrasi untuk lingkungan simulasi. Jika topologi dipindahkan, alamat sumber dan tujuan pada rule tersebut perlu disesuaikan atau rule dihapus jika tidak diperlukan.
- Kebijakan firewall yang didokumentasikan adalah rule yang terdapat pada export konfigurasi publik BranchLink.
- Dokumen ini merangkum fungsi dan cakupan rule, bukan panduan lengkap untuk membangun firewall dari konfigurasi kosong.
- Sebelum menerapkan export pada jaringan lain, periksa kembali interface, alamat IP, dan kebutuhan akses administrasi.

Export konfigurasi tersedia pada folder `konfigurasi/`:
- `CHR-HQ-PUBLIC.rsc`
- `CHR-BRANCH-PUBLIC.rsc`

Skema jaringan dan pengalamatan dijelaskan pada `network-design.md` dan `ip-addressing.md`.
