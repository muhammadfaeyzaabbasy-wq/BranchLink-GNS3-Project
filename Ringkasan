## Ringkasan Proyek

BranchLink merupakan simulasi jaringan perusahaan dengan dua lokasi operasional yang saling terhubung melalui MikroTik RouterOS. Setiap lokasi memiliki infrastruktur jaringan lokal yang dikelola secara terpisah, tetapi tetap dapat berkomunikasi melalui mekanisme routing yang dikonfigurasi pada masing-masing router.

Secara umum, sistem terdiri dari dua bagian utama:

- **Head Office (HQ):** Berfungsi sebagai pusat pengelolaan jaringan perusahaan. HQ memiliki jaringan karyawan dan jaringan tamu dengan kebijakan akses yang berbeda, serta menyediakan konektivitas menuju jaringan eksternal.
- **Branch Office:** Merepresentasikan kantor cabang dengan jaringan lokal tersendiri. Perangkat di lokasi ini dapat berkomunikasi dengan jaringan kantor pusat melalui koneksi antar-router.

Pengelolaan jaringan dilakukan menggunakan MikroTik CHR yang menjalankan RouterOS. Setiap router bertanggung jawab atas pengalamatan jaringan, pengaturan lalu lintas, serta penerapan kebijakan keamanan pada segmen jaringan yang dikelolanya.

### Komponen Utama

| Komponen | Fungsi |
|---|---|
| MikroTik CHR | Perangkat router virtual untuk mengelola jaringan dan menjalankan RouterOS. |
| GNS3 | Lingkungan simulasi untuk membangun dan menguji topologi jaringan. |
| WinBox | Antarmuka administrasi untuk konfigurasi dan pemantauan MikroTik. |
| VPCS | Simulasi perangkat klien untuk menguji konektivitas dan layanan jaringan. |
| Ethernet Switch | Menghubungkan beberapa perangkat dalam satu segmen jaringan lokal. |
| GNS3 NAT | Menyediakan konektivitas jaringan eksternal untuk simulasi akses internet. |

### Fitur yang Diimplementasikan

BranchLink dirancang untuk menerapkan beberapa fitur utama MikroTik RouterOS yang berkaitan dengan materi MTCNA.

| Kategori | Fitur |
|---|---|
| Basic Configuration | Identity, interface management, user management, dan backup konfigurasi. |
| Bridging | Penggabungan beberapa interface ke dalam satu jaringan Layer 2. |
| IP Addressing | Pengaturan alamat IP dan subnetting. |
| DHCP | DHCP Server, DHCP Client, IP Pool, dan pengelolaan lease. |
| Routing | Static routing, default route, dan komunikasi antarjaringan. |
| Firewall | Firewall Filter, Address List, Connection Tracking, dan NAT. |
| QoS | Simple Queue, PCQ, dan pembatasan bandwidth. |
| Network Tools | Ping, Traceroute, Torch, Netwatch, dan Logging. |

Beberapa fitur tambahan seperti PPPoE dan VPN dapat dikembangkan setelah implementasi utama selesai.

### Lingkup dan Batasan

Implementasi proyek ini menggunakan MikroTik CHR versi Free yang berjalan di lingkungan simulasi GNS3. Seluruh pengujian dilakukan menggunakan perangkat virtual yang tersedia tanpa memerlukan perangkat jaringan fisik tambahan.
Terdapat beberapa batasan dalam lingkungan implementasi:
- MikroTik CHR Free memiliki batas throughput 1 Mbps per interface.
- VPCS digunakan sebagai perangkat klien sehingga tidak merepresentasikan seluruh fungsi komputer desktop.
- Simulasi jaringan wireless secara langsung tidak termasuk dalam lingkup implementasi utama.
- Konektivitas internet bergantung pada konfigurasi dan ketersediaan node NAT pada GNS3.
- Hasil pengujian merupakan hasil simulasi dan tidak secara langsung merepresentasikan performa jaringan produksi.

### Status Pengembangan

BranchLink dikembangkan secara bertahap. Setiap fitur akan dikonfigurasi, diuji, dan didokumentasikan sebelum dilanjutkan ke tahap berikutnya.
Status implementasi setiap fitur juga akan diperbarui seiring perkembangan proyek.
