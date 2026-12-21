# BranchLink
## Nama: M. Faeyza Abbasy.
## Kelas: X-TJKT (10 TJKT).
### Simulasi dan Implementasi Jaringan Multi-Lokasi Menggunakan MikroTik RouterOS

## Pendahuluan

BACKSTORY singkat.
Halo, dan selamat datang di repository GitHub saya, Faeyza Abbasy. Mungkin sebagian yang bisa akses ini ke publik akan bertanya kenapa saya mencantumkan nama dan kelas saya di atas... Yap, karena sebenarnya ini adalah bagian dari tugas sekolah, dan kalau anda melihat ini, saya commit repo ini di kelas 10. Awalnya juga saya tidak akan buat repo ini sebegini niatnya (Awalnya cuma mau taruh konfigurasi, beres). Tapi, karena saya melihat ada potensi ini dijadikan portofolio pribadi, dan publik juga bisa akses, ya kenapa enggak sekalian dibuat rapi.

Ini adalah file README, jadi saya taruh isinya untuk pendahuluan proyek ini. Jadi, ini **Pendahuluan** yang sebenarnya:

Perkembangan internet, infrastruktur jaringan komputer saat ini memungkinkan sebuah perusahaan mengoperasikan beberapa lokasi kerja yang saling terhubung melalui jaringan komunikasi. Dalam lingkungan seperti ini, pengelolaan jaringan tidak hanya berfokus pada penyediaan akses internet, tetapi juga mencakup pengaturan lalu lintas data, pembagian hak akses, keamanan jaringan, serta pengelolaan bandwidth agar setiap bagian dapat menggunakan sumber daya jaringan sesuai kebutuhannya.

Maka Dari itu *BranchLink* pada proyek ini akan mensimulasikan bagaimana implementasi jaringan komputer yang dirancang untuk infrastuktur jaringan lewat skenario sebuah perusahaan yang memiliki dua lokasi operasional, yang terdiri atas Kantor Pusat (Head Office), dan kantor cabang (Branch office). Tentu kedua lokasi ini akan memiliki jaringannya masing-masing yang terhubung melalui infrastruktur jaringan berbasis MikroTik RouterOS *(Dalam simulasi GNS3)*.

Dalam simulasi ini kantor pusat menyediakan beberapa segmen jaringan dengan  akses yang berbeda-beda, termasuk jaringan karyawan (Staff Network) dan jaringan guest/tamu (Guest Network). Sementara itu, kantor cabang memiliki jaringan lokalnya sendiri yang dapat berkomunikasi dengan jaringan kantor pusat melalui mekanisme routing. Pengelolaan akses antarjaringan, konektivitas internet, serta pembatasan lalu-lintas data dengan menggunakan fitur-fitur yang tersedia pada MikroTik RouterOS.

Proyek ini dikembangkan menggunakan software GNS3 sebagai wadah simulasi jaringan utamanya, selain basis GNS3, saya juga menggunakan image MikroTik Cloud Hosted Router (Mikrotik CHR) sebagai perangkat router virtual, dan image Ubuntu docker. Perangkat lain seperti Virtual PC Simulator GNS3 (VPCS) juga akan digunakan proyek ini untuk merepresentasikan komputer klien.

## Tujuan Proyek

Proyek ini dikembangkan sebagai sebuah sarana untuk penerapan pembelajaran MikroTik kelas MTCNA. Yang diimplementasi ke dalam sebuah skenario jaringan terintegrasi.

Nah, di proyek ini juga akan menggunakan beberapa fungsi utama dari RouterOS, yang akan menerapkan dan menguji fungsi sebagai berikut:
- Pengelolaan interface dan konfigurasi dasar RouterOS.
- Bridging dan segmentasi jaringan lokal.
- Pengalamatan IP serta pengelolaan DHCP.
- Routing antarjaringan dan antar-lokasi.
- Network Address Translation (NAT) dan konfigurasi firewall.
- Pengaturan bandwidth menggunakan Quality of Service (QoS).
- Pemantauan jaringan serta troubleshooting menggunakan tools RouterOS.
- Pengelolaan dan pencadangan konfigurasi router.

## Topologi
<img width="1216" height="756" alt="Screenshot 2026-12-21 175056" src="https://github.com/user-attachments/assets/e633a910-fbcc-41e6-82ff-a198274a05b6" />
Seperti yang bisa kita lihat pada gambar topologi ini. Saya menggunakan konfigurasi 2 Router CHR, 2 Switch, 2 Ubuntu Docker, dan 5 VPCS yang masing-masing tersegmen antar-divisi.

Untuk ringkasan proyek, dokumentasi, dan lain-lain silakan cek file-file di repo ini.

Sekian, Terimakasih telah membaca README.
