# BranchLink
### Simulasi dan Implementasi Jaringan Multi-Lokasi Menggunakan MikroTik RouterOS

## Pendahuluan

Perkembangan infrastruktur jaringan komputer memungkinkan sebuah perusahaan mengoperasikan beberapa lokasi kerja yang saling terhubung melalui jaringan komunikasi. Dalam lingkungan seperti ini, pengelolaan jaringan tidak hanya berfokus pada penyediaan akses internet, tetapi juga mencakup pengaturan lalu lintas data, pembagian hak akses, keamanan jaringan, serta pengelolaan bandwidth agar setiap bagian dapat menggunakan sumber daya jaringan sesuai kebutuhannya.

Maka Dari itu *BranchLink* pada proyek ini akan mensimulasikan bagaimana implementasi jaringan komputer yang dirancang untuk infrastuktur jaringan lewat skenario sebuah perusahaan yang memiliki dua lokasi operasional, yang terdiri atas Kantor Pusat (Head Office), dan kantor cabang (Branch office). Tentu kedua lokasi ini akan memiliki jaringannya masing-masing yang terhubung melalui infrastruktur jaringan berbasis MikroTik RouterOS *(Dalam simulasi GNS3)*.

Dalam simulasi ini kantor pusat menyediakan beberapa segmen jaringan dengan kebijakan akses yang berbeda, termasuk jaringan karyawan (*Staff Network*) dan jaringan guest/tamu (*Guest Network*). Sementara itu, kantor cabang memiliki jaringan lokalnya sendiri yang dapat berkomunikasi dengan jaringan kantor pusat melalui mekanisme routing. Pengelolaan akses antarjaringan, konektivitas internet, serta pembatasan lalu lintas data dilakukan menggunakan fitur-fitur yang tersedia pada MikroTik RouterOS.

Proyek ini dikembangkan menggunakan software GNS3 sebagai wadah simulasi jaringan utamanya, selain GNS3, saya juga menggunakan **MikroTik Cloud Hosted Router** *(Mikrotik CHR)* sebagai perangkat router virtual, serta WinBox sebagai interface untuk konfigurasi dan pengelolaan router. Perangkat lain seperti Virtual PC Simulator GNS3 (VPCS) juga akan digunakan proyek ini untuk merepresentasikan komputer klien.

## Tujuan Proyek

Proyek ini dikembangkan sebagai sebuah sarana untuk penerapan pembelajaran MikroTik kelas MTCNA. Yang diimplementasikan ke dalam sebuah skenario jaringan terintegrasi.

Proyek ini juga akan menggunakan beberapa fungsi utama dari RouterOS, yang akan menerapkan dan menguji fungsi sebagai berikut:

- Pengelolaan interface dan konfigurasi dasar RouterOS.
- Bridging dan segmentasi jaringan lokal.
- Pengalamatan IP serta pengelolaan DHCP.
- Routing antarjaringan dan antar-lokasi.
- Network Address Translation (NAT) dan konfigurasi firewall.
- Pengaturan bandwidth menggunakan Quality of Service (QoS).
- Pemantauan jaringan serta troubleshooting menggunakan tools RouterOS.
- Pengelolaan dan pencadangan konfigurasi router.


Implementasi BranchLink akan berfokus pada pembangunan jaringan multi-lokasi berskala kecil hingga menengah dengan memanfaatkan perangkat virtual yang tersedia di GNS3. Seluruh fungsi routing, pengelolaan lalu lintas, dan keamanan jaringan dijalankan menggunakan MikroTik CHR.

Proyek ini disusun secara bertahap, dimulai dari konfigurasi dasar perangkat, pembangunan konektivitas antarjaringan, penerapan kebijakan keamanan, hingga pengujian dan pemantauan jaringan. Beberapa fitur lanjutan juga dapat ditambahkan sebagai pengembangan, menyesuaikan kebutuhan simulasi dan materi pembelajaran.

Dengan pendekatan tersebut, BranchLink diharapkan dapat menjadi dokumentasi implementasi jaringan berbasis MikroTik RouterOS yang mencakup penerapan konsep-konsep utama MTCNA dalam satu lingkungan simulasi yang dapat dijalankan secara mandiri.
