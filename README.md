# BranchLink
### Simulasi dan Implementasi Jaringan Multi-Lokasi Menggunakan MikroTik RouterOS

## Pendahuluan

Perkembangan infrastruktur jaringan komputer memungkinkan sebuah perusahaan mengoperasikan beberapa lokasi kerja yang saling terhubung melalui jaringan komunikasi. Dalam lingkungan seperti ini, pengelolaan jaringan tidak hanya berfokus pada penyediaan akses internet, tetapi juga mencakup pengaturan lalu lintas data, pembagian hak akses, keamanan jaringan, serta pengelolaan bandwidth agar setiap bagian dapat menggunakan sumber daya jaringan sesuai kebutuhannya.

**BranchLink** merupakan proyek simulasi dan implementasi jaringan komputer yang dirancang untuk menggambarkan infrastruktur jaringan sebuah perusahaan dengan dua lokasi operasional, yaitu kantor pusat (*Head Office*) dan kantor cabang (*Branch Office*). Kedua lokasi tersebut memiliki jaringan lokal masing-masing dan terhubung melalui infrastruktur jaringan berbasis MikroTik RouterOS.

Dalam simulasi ini, kantor pusat menyediakan beberapa segmen jaringan dengan kebijakan akses yang berbeda, termasuk jaringan karyawan (*Staff Network*) dan jaringan tamu (*Guest Network*). Sementara itu, kantor cabang memiliki jaringan lokal tersendiri yang dapat berkomunikasi dengan jaringan kantor pusat melalui mekanisme routing. Pengelolaan akses antarjaringan, konektivitas internet, serta pembatasan lalu lintas data dilakukan menggunakan fitur-fitur yang tersedia pada MikroTik RouterOS.

Proyek ini dikembangkan menggunakan **GNS3** sebagai lingkungan simulasi jaringan, **MikroTik Cloud Hosted Router (CHR)** sebagai perangkat router virtual, dan **WinBox** sebagai antarmuka untuk melakukan konfigurasi serta pengelolaan router. Perangkat Virtual PC Simulator (VPCS) digunakan untuk merepresentasikan komputer klien pada masing-masing jaringan.

## Tujuan Proyek

BranchLink dikembangkan sebagai sarana penerapan materi pembelajaran MikroTik Certified Network Associate (MTCNA) ke dalam sebuah skenario jaringan yang terintegrasi. Melalui proyek ini, beberapa fungsi utama RouterOS akan diterapkan dan diuji, meliputi:

- Pengelolaan interface dan konfigurasi dasar RouterOS.
- Bridging dan segmentasi jaringan lokal.
- Pengalamatan IP serta pengelolaan DHCP.
- Routing antarjaringan dan antar-lokasi.
- Network Address Translation (NAT) dan konfigurasi firewall.
- Pengaturan bandwidth menggunakan Quality of Service (QoS).
- Pemantauan jaringan serta troubleshooting menggunakan tools RouterOS.
- Pengelolaan dan pencadangan konfigurasi router.

Selain sebagai implementasi teknis, proyek ini juga bertujuan untuk mendokumentasikan proses perancangan, konfigurasi, dan pengujian jaringan agar hasil simulasi dapat dipelajari serta direproduksi kembali.

## Lingkup Implementasi

Implementasi BranchLink berfokus pada pembangunan jaringan multi-lokasi berskala kecil hingga menengah dengan memanfaatkan perangkat virtual yang tersedia di GNS3. Seluruh fungsi routing, pengelolaan lalu lintas, dan keamanan jaringan dijalankan menggunakan MikroTik CHR.

Proyek ini disusun secara bertahap, dimulai dari konfigurasi dasar perangkat, pembangunan konektivitas antarjaringan, penerapan kebijakan keamanan, hingga pengujian dan pemantauan jaringan. Beberapa fitur lanjutan juga dapat ditambahkan sebagai pengembangan, menyesuaikan kebutuhan simulasi dan materi pembelajaran.

Dengan pendekatan tersebut, BranchLink diharapkan dapat menjadi dokumentasi implementasi jaringan berbasis MikroTik RouterOS yang mencakup penerapan konsep-konsep utama MTCNA dalam satu lingkungan simulasi yang dapat dijalankan secara mandiri.
