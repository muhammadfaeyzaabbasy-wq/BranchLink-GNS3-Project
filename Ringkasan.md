## Ringkasan Proyek

BranchLink adalah simulasi jaringan perusahaan dengan dua lokasi operasional, yaitu Head Office (HQ) dan Branch Office. Keduanya menggunakan MikroTik Cloud Hosted Router (CHR) dengan RouterOS untuk mengelola jaringan lokal, mengatur komunikasi antar-lokasi, dan menyediakan akses ke jaringan eksternal.

Proyek ini awalnya dirancang sebagai latihan penerapan materi MikroTik MTCNA. Setelah proses konfigurasi dan pengujian dilakukan di GNS3, BranchLink berkembang menjadi simulasi jaringan multi-lokasi yang mencakup segmentasi jaringan, DHCP, routing, firewall, NAT, pembatasan bandwidth, PPPoE, serta pemantauan jaringan.

### Gambaran Jaringan

Secara sederhana, HQ menjadi pusat jaringan. Di lokasi ini terdapat dua segmen LAN dengan kebijakan akses yang berbeda, yaitu Staff Network dan Guest Network. Branch Office memiliki satu segmen LAN sendiri. Kedua router terhubung melalui jaringan transit Ethernet dan juga menggunakan koneksi PPPoE sebagai jalur utama komunikasi antar-lokasi.

Berikut pembagian jaringan yang digunakan:

| Lokasi / Segmen | Network | Gateway / Alamat |
|---|---|---|
| HQ Staff | 10.10.10.0/24 | 10.10.10.1 |
| HQ Guest | 10.10.20.0/24 | 10.10.20.1 |
| Branch LAN | 10.20.10.0/24 | 10.20.10.1 |
| Transit Ethernet | 10.255.0.0/30 | HQ: 10.255.0.1, Branch: 10.255.0.2 |
| PPPoE Link | 10.255.1.0/24 | HQ: 10.255.1.1, Branch: 10.255.1.10 |

Alamat WAN pada HQ diperoleh secara dinamis dari node GNS3 NAT. HQ bertindak sebagai jalur keluar menuju internet untuk jaringan internal, termasuk jaringan Branch.

### Komponen dan Lingkungan

Simulasi dibangun menggunakan GNS3 dan dijalankan melalui GNS3 VM. Perangkat yang digunakan terdiri atas:

| Komponen | Jumlah | Fungsi |
|---|---:|---|
| MikroTik CHR | 2 | Router HQ dan Branch yang menjalankan RouterOS. |
| Ethernet Switch | 2 | Menghubungkan perangkat dalam segmen LAN Guest dan Branch. |
| VPCS | 5 | Klien virtual untuk menguji layanan dan konektivitas jaringan. |
| Ubuntu Docker | 2 | Perangkat tambahan untuk pengujian dari sisi jaringan Guest dan Branch. |
| GNS3 NAT | 1 | Menyediakan konektivitas ke jaringan eksternal. |

Lingkungan perangkat lunak yang digunakan:
- GNS3 2.2.63 dan GNS3 VM 2.2.63.
- VMware Workstation Pro 17.
- MikroTik RouterOS 7.24.8.
- WinBox 4.5.

### Fitur yang Diimplementasikan

Berikut fitur yang sudah dikonfigurasi dan diuji selama pengerjaan proyek:

| Kategori | Implementasi |
|---|---|
| Basic Configuration | Identity router, pengelolaan interface, alamat IP, DNS, dan konfigurasi dasar RouterOS. |
| DHCP | DHCP Client pada WAN HQ serta DHCP Server, IP Pool, dan lease untuk jaringan Staff, Guest, dan Branch. |
| Routing | Static route antarjaringan, default route, dan komunikasi antara HQ dengan Branch. |
| PPPoE | PPPoE Server pada HQ dan PPPoE Client pada Branch sebagai jalur utama antar-lokasi. |
| Failover | Jalur transit Ethernet dengan distance lebih tinggi digunakan sebagai jalur cadangan ketika sesi PPPoE terputus. |
| Firewall | Filter pada chain input dan forward untuk mengatur akses ke router serta komunikasi antarsegmen. |
| NAT | Masquerade pada HQ untuk menyediakan akses internet bagi jaringan internal. |
| Guest Isolation | Pembatasan akses Guest menuju jaringan Staff, Branch, dan alamat lokal PPPoE, tanpa memutus akses internet dan DNS. |
| QoS | Simple Queue dan PCQ untuk membatasi bandwidth jaringan Guest. |
| Monitoring | Ping, Traceroute, Torch, Netwatch, dan Logging untuk pemeriksaan konektivitas serta pemantauan kondisi jaringan. |

### Pengujian

Setiap fitur tidak hanya dikonfigurasi, tetapi juga diperiksa melalui pengujian dari router maupun perangkat klien.

Beberapa hasil pengujian yang sudah diperoleh:
- Klien Staff, Guest, dan Branch mendapatkan alamat IP melalui DHCP.
- Klien pada ketiga segmen dapat mengakses internet dan melakukan resolusi DNS.
- Komunikasi antara jaringan HQ dan Branch berjalan melalui koneksi PPPoE.
- Ketika sesi PPPoE pada Branch dinonaktifkan, routing beralih ke jalur transit Ethernet. Setelah PPPoE aktif kembali, jalur utama digunakan lagi.
- Guest tidak dapat mengakses perangkat Staff dan Branch, tetapi tetap dapat mengakses internet dan DNS.
- Pembatasan bandwidth Guest melalui Simple Queue dan PCQ menghasilkan antrean serta packet drop ketika trafik melampaui batas yang ditentukan.
- Netwatch dapat mendeteksi perubahan status koneksi PPPoE peer.

Pengujian failover di atas dilakukan dengan memutus sesi PPPoE, bukan dengan memutus kabel atau menonaktifkan interface fisik. Karena itu, hasilnya membuktikan perpindahan jalur ketika koneksi PPPoE gagal, bukan seluruh kemungkinan kegagalan link.

### Lingkup dan Batasan

BranchLink berjalan pada MikroTik CHR versi Free di lingkungan virtual GNS3. Ada beberapa batasan yang perlu diperhatikan saat membaca hasil simulasi:
- MikroTik CHR Free memiliki batas throughput 1 Mbps per interface.
- VPCS digunakan untuk merepresentasikan sebagian fungsi klien jaringan, bukan komputer desktop dengan seluruh layanan sistem operasi.
- Ubuntu Docker digunakan sebagai perangkat tambahan untuk pengujian, bukan sebagai server produksi.
- Koneksi internet bergantung pada node NAT dan lingkungan host yang menjalankan GNS3.
- Failover yang diuji mencakup kegagalan sesi PPPoE dengan jalur transit Ethernet sebagai cadangan. Failover akibat kegagalan fisik interface belum diuji.
- Hasil pengujian merupakan hasil simulasi dan tidak secara langsung menggambarkan performa jaringan produksi.

### File dalam Repository

Repository ini menyimpan dokumentasi dan konfigurasi yang berkaitan dengan implementasi BranchLink. File konfigurasi router tersedia dalam folder `configs/`:
- `CHR-HQ-PUBLIC.rsc`: export konfigurasi router Head Office.
- `CHR-BRANCH-PUBLIC.rsc`: export konfigurasi router Branch.

Kedua file tersebut merupakan export konfigurasi untuk dokumentasi dan referensi. Saat digunakan pada perangkat lain, periksa kembali nama interface dan sesuaikan parameter yang bergantung pada lingkungan GNS3 masing-masing.

Untuk gambaran awal dan latar belakang proyek, silakan baca `README.md`. Ringkasan ini berfokus pada kondisi implementasi dan hasil yang sudah dicapai setelah proses konfigurasi serta pengujian selesai.
