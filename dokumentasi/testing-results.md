# Testing Results

Dokumen ini mencatat hasil pengujian BranchLink berdasarkan output terminal, konfigurasi RouterOS, statistik queue, dan log yang tersedia dalam catatan sesi pengujian. Bukti disajikan sebagai kutipan output CLI dan ringkasan hasil. Screenshot tidak dijadikan prasyarat dan tidak dicantumkan sebagai file bukti apabila memang tidak tersimpan.

Status hanya diberikan pada perilaku yang benar-benar diverifikasi. Pengujian yang memiliki batasan dijelaskan pada bagian terkait.

## 1. Konektivitas Antarjaringan dan Internet

### Tujuan

Memastikan routing antara jaringan HQ dan Branch berjalan, serta klien Guest dapat mengakses internet.

### Hasil pengujian

| Sumber | Tujuan | Hasil | Status |
|---|---|---|---|
| PC-Staff | Gateway Branch (`10.20.10.1`) | 5 ping berhasil | Lulus |
| GUEST1 | Internet (`1.1.1.1`) | 5 ping berhasil | Lulus |
| BRANCH1 | Gateway Staff HQ (`10.10.10.1`) | 5 ping berhasil | Lulus |

Semua ping menerima balasan. Hasil ini memverifikasi konektivitas antarjaringan HQ-Branch dan akses internet Guest pada saat pengujian.

### Bukti tekstual

Ringkasan hasil ping yang dicatat selama pengujian:

- PC-Staff ke `10.20.10.1`: 5/5 paket diterima.
- GUEST1 ke `1.1.1.1`: 5/5 paket diterima.
- BRANCH1 ke `10.10.10.1`: 5/5 paket diterima.

## 2. Failover PPPoE ke Ethernet

### Tujuan

Memastikan koneksi Branch tetap berjalan melalui jalur Ethernet ketika koneksi PPPoE sebagai jalur utama tidak tersedia, lalu kembali menggunakan PPPoE setelah koneksi dipulihkan.

### Kondisi awal

Pada CHR-BRANCH, interface PPPoE client `PPPOE-HQ` berstatus `R - RUNNING`. Route PPPoE menuju default route, jaringan Staff HQ, dan jaringan Guest HQ aktif dengan distance `1`. Route Ethernet melalui `10.255.0.1` tersedia dengan distance `5` sebagai jalur cadangan.

### Prosedur pengujian

PPPoE client dinonaktifkan secara administratif pada CHR-BRANCH:

```routeros
/interface pppoe-client disable PPPOE-HQ
/ip route print
```

Setelah route Ethernet menjadi aktif, konektivitas diuji dari CHR-BRANCH:

```routeros
/ping 10.255.0.1 count=5
/ping 10.10.10.1 count=5
/ping 1.1.1.1 count=5
```

Setelah pengujian jalur cadangan, PPPoE diaktifkan kembali:

```routeros
/interface pppoe-client enable PPPOE-HQ
/interface pppoe-client print
/ip route print
```

### Hasil pengujian jalur cadangan

| Tujuan | Sent/Received | Packet loss | Average RTT |
|---|---:|---:|---:|
| HQ Transit (`10.255.0.1`) | 5/5 | 0% | 2,473 ms |
| HQ Staff Gateway (`10.10.10.1`) | 5/5 | 0% | 1,626 ms |
| Internet (`1.1.1.1`) | 5/5 | 0% | 6,689 ms |

Ketika PPPoE dinonaktifkan, route Ethernet dengan distance `5` menjadi aktif. Ketiga tujuan berhasil dijangkau tanpa packet loss.

### Pemulihan jalur utama

Setelah PPPoE diaktifkan kembali, `PPPOE-HQ` kembali berstatus `R - RUNNING`. Route PPPoE dengan distance `1` kembali aktif, sedangkan route Ethernet dengan distance `5` kembali menjadi cadangan.

### Interpretasi dan batas pengujian

**Status: failover route berhasil diuji.**

Pengujian dilakukan dengan menonaktifkan PPPoE client secara administratif. Pengujian ini memverifikasi perpindahan route ketika sesi PPPoE tidak tersedia, bukan simulasi putusnya kabel atau kegagalan fisik interface.

### Bukti tekstual

Bukti yang dicatat berupa perintah disable/enable PPPoE, output tabel routing, status interface PPPoE, serta hasil ping ke tiga tujuan di atas. Screenshot pengujian tidak tersedia.

## 3. Firewall dan Guest Isolation

### Tujuan

Memastikan jaringan Guest tidak dapat menjangkau endpoint pada jaringan Staff dan Branch yang diuji, tetapi tetap dapat mengakses internet dan layanan DNS.

### Perangkat dan alamat pengujian

| Perangkat | IP Address | Gateway |
|---|---|---|
| PC-Staff | `10.10.10.198/24` | `10.10.10.1` |
| BRANCH1 | `10.20.10.196/24` | `10.20.10.1` |
| GUEST1 | `10.10.20.197/24` | `10.10.20.1` |

### Hasil pengujian konektivitas

Pengujian dilakukan dari GUEST1:

| Tujuan | Hasil | Status |
|---|---|---|
| PC-Staff (`10.10.10.198`) | 5 ping timeout | Lulus |
| BRANCH1 (`10.20.10.196`) | 5 ping timeout | Lulus |
| Internet (`1.1.1.1`) | 5/5 ping berhasil | Lulus |

### Verifikasi counter firewall

Setelah pengujian ping, counter pada CHR-HQ menunjukkan:

| Firewall rule | Packets | Bytes |
|---|---:|---:|
| `FORWARD - Block Guest to Staff` | 5 | 420 |
| `FORWARD - Block Guest to Branch` | 5 | 420 |
| `FORWARD - Guest to Internet` | 10 | 840 |

Counter tersebut sesuai dengan trafik pengujian: lima paket menuju Staff dan lima paket menuju Branch dijatuhkan oleh rule firewall, sedangkan trafik ICMP Guest menuju internet diterima.

### Pengujian DNS Guest

Dari GUEST1, perintah `ping google.com` berhasil me-resolve nama domain menjadi `74.125.24.100`. Lima paket ping ke alamat hasil resolusi juga menerima balasan.

### Interpretasi dan batas pengujian

**Status: kebijakan Guest Isolation pada endpoint yang diuji berjalan sesuai rancangan.**

Pengujian membuktikan bahwa GUEST1 tidak mendapat respons ICMP dari endpoint Staff dan Branch yang dituju, serta counter rule pemblokiran bertambah sesuai jumlah paket uji. Guest tetap dapat mengakses internet dan melakukan resolusi DNS.

Hasil ini tidak dimaksudkan sebagai bukti bahwa seluruh protokol, port, layanan, atau semua perangkat internal telah diuji.

### Bukti tekstual

Bukti yang tersedia berupa hasil ping dari GUEST1, hasil resolusi nama domain, dan output counter firewall CHR-HQ. Screenshot pengujian tidak tersedia.

## 4. QoS Guest Network

### Tujuan

Memastikan trafik dari jaringan Guest (`10.10.20.0/24`) diproses oleh Simple Queue dan mengamati perilaku PCQ ketika satu atau lebih klien menghasilkan trafik download.

### Konfigurasi yang diuji

Simple Queue pada CHR-HQ:

| Parameter | Nilai |
|---|---|
| Name | `QOS-GUEST` |
| Target | `10.10.20.0/24` |
| Queue upload | `PCQ-GUEST-UP` |
| Queue download | `PCQ-GUEST-DOWN` |
| Max-limit upload/download | `256k/512k` |

PCQ Type:

| Parameter | Upload | Download |
|---|---:|---:|
| Name | `PCQ-GUEST-UP` | `PCQ-GUEST-DOWN` |
| PCQ rate | `128k` | `256k` |
| Classifier | `src-address` | `dst-address` |

### Pengujian satu klien

Ubuntu-Guest-Test menggunakan alamat IP statis sementara `10.10.20.250/24`, gateway `10.10.20.1`, dan DNS `10.10.20.1`. Alamat tersebut berada di luar rentang DHCP Guest `10.10.20.100-10.10.20.199`.

Download dijalankan menggunakan:

```bash
curl -4 -k -L --max-time 60 -o /dev/null -w "Download: %{size_download} bytes\\nSpeed: %{speed_download} bytes/sec\\nTime: %{time_total} sec\\n" "https://speed.cloudflare.com/__down?bytes=50000000"
```

Opsi `-k` digunakan hanya untuk pengujian ini karena trust store sertifikat CA pada Ubuntu-Guest-Test menghasilkan error. Opsi tersebut menonaktifkan verifikasi sertifikat TLS, sehingga tidak disarankan untuk penggunaan normal.

Hasil download:

| Parameter | Hasil |
|---|---:|
| Data diterima | 1.121.483 bytes |
| Kecepatan rata-rata | 18.681 bytes/sec |
| Kecepatan dalam bit | sekitar 149,4 kbit/s |
| Durasi | 60,03 detik |

Transfer mencapai batas waktu 60 detik. Ini merupakan batas waktu yang ditentukan pada perintah curl, bukan bukti bahwa koneksi jaringan terputus.

Sampel statistik Simple Queue ketika download berlangsung:

| Parameter | Sampel pertama | Sampel berikutnya |
|---|---:|---:|
| Upload rate | 5,8 kbps | 6,2 kbps |
| Download rate | 215,6 kbps | 228,3 kbps |
| Download queued-bytes | 93.519 | 60.325 |
| Download queued-packets | 2 | 8 |
| Download dropped | 1.974 | 3.374 |
| PCQ queues | 1/1 | 1/1 |

Counter dropped merupakan nilai kumulatif. Nilainya bertambah dari 1.974 menjadi 3.374 paket selama pengamatan. Nilai queued-bytes dan queued-packets merupakan kondisi antrean pada saat sampel diambil.

### Pengujian dua klien secara bersamaan

Untuk pengujian multi-client, Ubuntu-Branch-Test sementara dipindahkan dari SW-BRANCH ke SW-GUEST. Alamat statis sementara yang digunakan adalah `10.10.20.251/24`, sedangkan Ubuntu-Guest-Test menggunakan `10.10.20.250/24`. Kedua klien berada dalam subnet Guest yang sama dan menggunakan gateway `10.10.20.1`.

Kedua klien menjalankan download secara bersamaan. Sampel statistik Simple Queue ketika keduanya aktif:

| Parameter | Hasil pengamatan |
|---|---:|
| Upload rate | 12,4 kbps |
| Download rate | 469,9 kbps |
| Packet rate upload/download | 38/41 |
| Download queued-bytes | 115.939 |
| Download queued-packets | 15 |
| PCQ queues | 2/2 |

Sampel lain ketika kedua klien masih aktif menunjukkan:

| Parameter | Hasil pengamatan |
|---|---:|
| Upload rate | 7,9 kbps |
| Download rate | 291,5 kbps |
| Packet rate upload/download | 24/24 |
| Download queued-bytes | 88.159 |
| Download queued-packets | 14 |
| PCQ queues | 2/2 |

Hasil curl masing-masing klien:

| Klien | Data diterima | Kecepatan rata-rata | Durasi |
|---|---:|---:|---:|
| Ubuntu-Branch-Test (`10.10.20.251`) | 819.200 bytes | 13.643 bytes/sec (sekitar 109,1 kbit/s) | 60,041 detik |
| Ubuntu-Guest-Test (`10.10.20.250`) | 704.494 bytes | 11.741 bytes/sec (sekitar 93,9 kbit/s) | 60,002 detik |

Kedua proses mencapai batas waktu 60 detik yang ditentukan pada perintah curl. Keduanya berhasil menerima sebagian data selama pengujian. Kecepatan terukur relatif berdekatan, tetapi hasil ini tidak cukup untuk menyatakan pembagian bandwidth benar-benar adil atau sama besar.

### Verifikasi konfigurasi dan statistik akhir

Konfigurasi yang diperiksa kembali pada CHR-HQ:

```routeros
/queue simple print detail where name="QOS-GUEST"
/queue type print detail where name~"PCQ-GUEST"
```

Hasil konfigurasi menunjukkan:

- Simple Queue `QOS-GUEST` menargetkan `10.10.20.0/24`.
- Queue upload/download menggunakan `PCQ-GUEST-UP/PCQ-GUEST-DOWN`.
- Simple Queue max-limit upload/download adalah `256k/512k`.
- `PCQ-GUEST-UP` menggunakan `pcq-rate=128k` dan classifier `src-address`.
- `PCQ-GUEST-DOWN` menggunakan `pcq-rate=256k` dan classifier `dst-address`.

Setelah trafik berhenti, statistik akhir menunjukkan `rate=0bps/0bps` dan `pcq-queues=0/0`. Ini sesuai dengan tidak adanya klien yang sedang menghasilkan trafik pada saat statistik tersebut dibaca. Counter dropped akhir bersifat kumulatif dan tidak dapat dianggap seluruhnya berasal dari satu sesi pengujian.

### Interpretasi dan batas pengujian

**Status: konfigurasi Simple Queue dan PCQ terverifikasi; trafik satu dan dua klien berhasil diamati.**

Pengamatan `pcq-queues=2/2` ketika dua klien aktif menunjukkan adanya dua subqueue PCQ pada masing-masing arah. Hasil throughput kedua klien juga tercatat selama pengujian bersamaan.

Namun, pengujian ini belum membuktikan:
- Bahwa batas maksimum Simple Queue `256k/512k` tercapai secara presisi.
- Bahwa setiap klien selalu memperoleh pembagian bandwidth yang sama.
- Bahwa hasil throughput hanya dipengaruhi oleh konfigurasi queue.

Kecepatan server tujuan, kondisi jaringan, dan batas throughput CHR Free dapat memengaruhi hasil pengukuran. Karena itu, angka throughput dicatat sebagai hasil observasi, bukan sebagai pengukuran kapasitas maksimum queue.

### Pemulihan Ubuntu-Branch-Test

Setelah pengujian multi-client, Ubuntu-Branch-Test dipindahkan kembali ke SW-BRANCH dan dikonfigurasi menggunakan IP statis `10.20.10.251/24`, gateway `10.20.10.1`, serta DNS `10.20.10.1`.

Hasil verifikasi setelah pemulihan:

| Tujuan | Hasil | Packet loss | Average RTT |
|---|---:|---:|---:|
| Branch Gateway (`10.20.10.1`) | 5/5 | 0% | 2,169 ms |
| Internet (`1.1.1.1`) | 5/5 | 0% | 10,344 ms |
| DNS dan internet (`google.com`) | 5/5 | 0% | 29,802 ms |

Nama `google.com` berhasil di-resolve menjadi `74.125.130.138`. Hasil ini memastikan Ubuntu-Branch-Test kembali memiliki konektivitas ke jaringan Branch dan internet setelah pengujian multi-client.

