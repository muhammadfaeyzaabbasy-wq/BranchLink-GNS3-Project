# Testing Results

Selamat datang di dokumen **Testing Results**. Di sini saya mencatat hasil pengujian BranchLink berdasarkan output terminal, konfigurasi RouterOS, statistik queue, dan log yang tersedia selama sesi pengujian.

Sebagian bukti disajikan sebagai kutipan output CLI dan ringkasan hasil. Nah, screenshot tidak dijadikan syarat utama atau dicantumkan sebagai bukti jika memang tidak tersimpan, jadi anda akan melihat beberapa part hanya dijelaskan melalui result nya saja, sementara lainnya punya bukti screenshot.

"Lho, kenapa kok setengah-setengah?"
yaa, jawabannya karena command sebanyak itu susah dicari  bro, config sambil ss satu-satu makan banyak waktu menurut saya, jadi.. Maklumkan.

Status hanya saya berikan untuk perilaku yang benar-benar sudah diverifikasi. Kalau pengujian memiliki batasan tertentu, akan dijelaskan pada bagian yang terkait.

## 1. Konektivitas Antarjaringan dan Internet

### Tujuan

Memastikan routing antar-jaringan HQ dan Branch berjalan, serta klien Guest bisa mengakses internet.

### Perintah pengujian

Perintah yang saya jalankan pada masing-masing VPCS adalah sebagai berikut:

```text
PC-Staff> ping 10.20.10.1
GUEST1> ping 1.1.1.1
BRANCH1> ping 10.10.10.1
```

### Hasil pengujian
<img width="560" height="202" alt="Screenshot 2026-12-21 193755" src="https://github.com/user-attachments/assets/b73d9c6e-4d5e-4729-bb33-f9f8adac5fe9" />



<img width="407" height="139" alt="Screenshot 2026-12-21 193829" src="https://github.com/user-attachments/assets/9cf57c9c-b22a-4b78-920e-f78b6a2e0559" />




<img width="422" height="142" alt="Screenshot 2026-12-21 193841" src="https://github.com/user-attachments/assets/148c8175-f1f0-4215-94f3-491742d906e3" />

| Sumber | Tujuan | Paket diterima | Packet loss | Average RTT hasil perhitungan | Status |
|---|---|---:|---:|---:|---|
| PC-Staff | Gateway Branch (`10.20.10.1`) | 5/5 | 0% | 3,361 ms | Lulus |
| GUEST1 | Internet (`1.1.1.1`) | 5/5 | 0% | 8,554 ms | Lulus |
| BRANCH1 | Gateway Staff HQ (`10.10.10.1`) | 5/5 | 0% | 7,875 ms | Lulus |

Average RTT dihitung dari lima nilai waktu yang tercantum pada output ping asli. Semua ping menerima balasan. Jadi, hasil ini sudah memverifikasi konektivitas antar-jaringan HQ-Branch dan akses internet Guest pada saat pengujian.

### Bukti tekstual

Output VPCS mencatat lima balasan untuk setiap pengujian. Nilai RTT per paket yang tercantum pada log adalah sebagai berikut:

- PC-Staff: 3,053; 2,638; 4,788; 3,530; 2,795 ms.
- GUEST1: 13,822; 6,565; 6,222; 7,287; 8,874 ms.
- BRANCH1: 3,852; 3,065; 26,868; 2,983; 2,605 ms.

## 2. Failover PPPoE ke Ethernet

### Tujuan

Memastikan koneksi Branch tetap berjalan melalui jalur Ethernet saat jalur utama PPPoE tidak tersedia, lalu kembali menggunakan PPPoE setelah koneksi dipulihkan.

### Kondisi awal
<img width="968" height="359" alt="Screenshot 2026-12-21 194137" src="https://github.com/user-attachments/assets/594850fb-4eee-4535-9729-a911c5faacd6" />

Pada CHR-BRANCH, interface PPPoE client `PPPOE-HQ` berstatus `R - RUNNING`. Route PPPoE menuju default route, jaringan Staff HQ, dan jaringan Guest HQ aktif dengan distance `1`. Nah, route Ethernet melalui `10.255.0.1` tersedia dengan distance `5` sebagai jalur cadangan.

### Prosedur pengujian

Untuk pengujian ini, PPPoE client dinonaktifkan secara administratif pada CHR-BRANCH:

```routeros
/interface pppoe-client disable PPPOE-HQ
/ip route print
```
<img width="526" height="301" alt="Screenshot 2026-12-21 194405" src="https://github.com/user-attachments/assets/5d590ca7-55fa-4922-b2f6-826fd57a9b1b" />

Setelah route Ethernet menjadi aktif, saya menguji konektivitas dari CHR-BRANCH:

```routeros
/ping 10.255.0.1 count=5
/ping 10.10.10.1 count=5
/ping 1.1.1.1 count=5
```
<img width="669" height="423" alt="Screenshot 2026-12-21 194448" src="https://github.com/user-attachments/assets/f8ff2c3d-50be-4b13-8307-9d66d25dc7ce" />

Setelah pengujian jalur cadangan selesai, PPPoE saya aktifkan kembali:

```routeros
/interface pppoe-client enable PPPOE-HQ
/interface pppoe-client print
/ip route print
```
<img width="469" height="298" alt="Screenshot 2026-12-21 194620" src="https://github.com/user-attachments/assets/14da9a78-1aaa-4400-a30a-d9ece7c13468" />

### Hasil pengujian jalur cadangan

| Tujuan | Sent/Received | Packet loss | Average RTT |
|---|---:|---:|---:|
| HQ Transit (`10.255.0.1`) | 5/5 | 0% | 2,473 ms |
| HQ Staff Gateway (`10.10.10.1`) | 5/5 | 0% | 1,626 ms |
| Internet (`1.1.1.1`) | 5/5 | 0% | 6,689 ms |

Ketika PPPoE dinonaktifkan, route Ethernet dengan distance `5` menjadi aktif. Ketiga tujuan berhasil dijangkau tanpa packet loss. Jadi, jalur cadangan sudah terbukti bisa dipakai untuk komunikasi tersebut.

### Pemulihan jalur utama

Setelah PPPoE diaktifkan kembali, `PPPOE-HQ` kembali berstatus `R - RUNNING`. Route PPPoE dengan distance `1` kembali aktif, sedangkan route Ethernet dengan distance `5` kembali menjadi jalur cadangan.

### Interpretasi dan batas pengujian

**Status: failover route berhasil diuji.**

Pengujian ini dilakukan dengan menonaktifkan PPPoE client secara administratif. Dengan cara itu, saya bisa memverifikasi perpindahan route saat sesi PPPoE tidak tersedia. Pengujian ini bukan simulasi putusnya kabel atau kegagalan fisik interface.

### Bukti tekstual

Bukti yang dicatat berupa perintah disable/enable PPPoE, output tabel routing, status interface PPPoE, serta hasil ping ke tiga tujuan di atas. Screenshot pengujian tidak tersedia.

## 3. Firewall dan Guest Isolation

### Tujuan

Memastikan jaringan Guest tidak bisa menjangkau endpoint pada jaringan Staff dan Branch yang diuji, tetapi tetap bisa mengakses internet dan layanan DNS.

### Perangkat dan alamat pengujian

*Bukti pengujian*: 

<img width="298" height="181" alt="Screenshot 2026-12-21 194813" src="https://github.com/user-attachments/assets/5db98e62-1896-4966-a87f-e2fe388cc1d5" />


| Perangkat | IP Address | Gateway |
|---|---|---|
| PC-Staff | `10.10.10.198/24` | `10.10.10.1` |
| BRANCH1 | `10.20.10.196/24` | `10.20.10.1` |
| GUEST1 | `10.10.20.197/24` | `10.10.20.1` |

### Hasil pengujian konektivitas

Pengujian saya lakukan dari GUEST1:


<img width="431" height="380" alt="Screenshot 2026-12-21 194920" src="https://github.com/user-attachments/assets/7f48fb26-f7f8-4907-90cd-224e10fd92f3" />

| Tujuan | Hasil | Status |
|---|---|---|
| PC-Staff (`10.10.10.198`) | 5 ping timeout | Lulus |
| BRANCH1 (`10.20.10.196`) | 5 ping timeout | Lulus |
| Internet (`1.1.1.1`) | 5/5 ping berhasil | Lulus |

### Verifikasi counter firewall

Setelah pengujian ping selesai, counter pada CHR-HQ menunjukkan hasil berikut:


<img width="516" height="799" alt="Screenshot 2026-12-21 195039" src="https://github.com/user-attachments/assets/f9c83003-e5c6-45b7-bbdc-a00645f55d0b" />

Perhatikan pada:
| Firewall rule | Packets | Bytes |
|---|---:|---:|
| `FORWARD - Block Guest to Staff` | 5 | 420 |
| `FORWARD - Block Guest to Branch` | 5 | 420 |
| `FORWARD - Guest to Internet` | 10 | 840 |

Counter tersebut sesuai dengan trafik pengujian: lima paket menuju Staff dan lima paket menuju Branch dijatuhkan oleh rule firewall, sedangkan trafik ICMP Guest menuju internet tetap diterima.

### Pengujian DNS Guest

Dari GUEST1, perintah `ping google.com` berhasil me-resolve nama domain menjadi `74.125.24.100`. Lima paket ping ke alamat hasil resolusi juga menerima balasan.


<img width="457" height="127" alt="Screenshot 2026-12-21 195123" src="https://github.com/user-attachments/assets/b2157b73-1382-4b10-8ffb-10f0a3acfa35" />

### Interpretasi dan batas pengujian

**Status: kebijakan Guest Isolation pada endpoint yang diuji berjalan sesuai rancangan.**

Pengujian ini membuktikan bahwa GUEST1 tidak mendapat respons ICMP dari endpoint Staff dan Branch yang dituju, serta counter rule pemblokiran bertambah sesuai jumlah paket uji. Nah, Guest tetap bisa mengakses internet dan melakukan resolusi DNS.

Hasil ini tidak dimaksudkan sebagai bukti bahwa seluruh protokol, port, layanan, atau semua perangkat internal sudah diuji.

### Bukti tekstual

Bukti yang tersedia berupa hasil ping dari GUEST1, hasil resolusi nama domain, dan output counter firewall CHR-HQ. Screenshot pengujian untuk bagian ini tidak tersedia.

## 4. Netwatch PPPoE Branch

### Tujuan

Memastikan Netwatch pada CHR-HQ bisa mendeteksi ketika peer PPPoE Branch tidak dapat dijangkau dan mencatat pemulihan setelah koneksi PPPoE diaktifkan kembali. Pengujian ini memang terpisah dari pengujian perpindahan route failover pada bagian sebelumnya.

### Konfigurasi yang diperiksa

Perintah pada CHR-HQ:

```routeros
/tool netwatch print detail
/log print where topics~"netwatch"
```

Konfigurasi yang terbaca:

| Parameter | Nilai |
|---|---|
| Comment | `NETWATCH - Branch PPPoE` |
| Host | `10.255.1.10` |
| Type | `simple` |
| Interval | `10s` |
| Timeout | `2s` |
| Status setelah koneksi pulih | `up` |

### Prosedur pengujian terkontrol

Pada CHR-BRANCH, saya menonaktifkan sesi PPPoE sebagai berikut:

```routeros
/interface pppoe-client disable PPPOE-HQ
```

Setelah menunggu lebih dari satu interval pemeriksaan, saya memeriksa status dan log pada CHR-HQ:

```routeros
/tool netwatch print detail
/log print where topics~"netwatch"
```

Output menunjukkan:

```text
host=10.255.1.10 type=simple interval=10s timeout=2s status=down
2026-12-21 20:30:01 netwatch,info event down [ type: simple, host: 10.255.1.10 ]
```

Sesi PPPoE kemudian saya aktifkan kembali pada CHR-BRANCH:

```routeros
/interface pppoe-client enable PPPOE-HQ
```

Setelah menunggu sekitar 15 detik, pemeriksaan diulang pada CHR-HQ. Output menunjukkan:

```text
host=10.255.1.10 type=simple interval=10s timeout=2s status=up
2026-12-21 20:31:37 netwatch,info event up [ type: simple, host: 10.255.1.10 ]
```

Log juga memuat riwayat event sebelumnya pada 19:39:42 (`up`), 19:41:58 (`down`), dan 19:45:12 (`up`). Dua event pukul 20:30:01 dan 20:31:37 merupakan hasil pengujian terkontrol yang dilakukan dalam sesi ini.

### Interpretasi dan batas pengujian

**Status: deteksi kondisi down dan pemulihan oleh Netwatch berhasil diverifikasi.**

Netwatch pada CHR-HQ mendeteksi peer `10.255.1.10` tidak terjangkau setelah PPPoE client di CHR-BRANCH dinonaktifkan. Setelah PPPoE diaktifkan kembali, Netwatch mencatat status `up`.

Pengujian ini memverifikasi fungsi pemantauan Netwatch. Namun, pengujian ini tidak dengan sendirinya membuktikan perpindahan route failover. Perpindahan route dan konektivitas melalui jalur Ethernet cadangan sudah diuji secara terpisah pada bagian failover.

### Bukti tekstual

Bukti berupa output `/tool netwatch print detail`, perintah disable/enable PPPoE client, serta log event `down` dan `up` pada CHR-HQ. Screenshot tidak tersedia.

## 5. QoS Guest Network

### Tujuan

Memastikan trafik dari jaringan Guest (`10.10.20.0/24`) diproses oleh Simple Queue dan mengamati perilaku PCQ saat satu atau lebih klien menghasilkan trafik download.

### Konfigurasi yang diuji

Simple Queue pada CHR-HQ:
<img width="1063" height="55" alt="Screenshot 2026-12-21 214607" src="https://github.com/user-attachments/assets/ecf8a50d-34d2-47fb-8d86-9a3edb9c2983" />

| Parameter | Nilai |
|---|---|
| Name | `QOS-GUEST` |
| Target | `10.10.20.0/24` |
| Queue upload | `PCQ-GUEST-UP` |
| Queue download | `PCQ-GUEST-DOWN` |
| Max-limit upload/download | `256k/512k` |

PCQ Type:
<img width="1038" height="264" alt="Screenshot 2026-12-21 214716" src="https://github.com/user-attachments/assets/34ebf1ee-f9a2-419a-a61d-8e63842432bf" />

| Parameter | Upload | Download |
|---|---:|---:|
| Name | `PCQ-GUEST-UP` | `PCQ-GUEST-DOWN` |
| PCQ rate | `128k` | `256k` |
| Classifier | `src-address` | `dst-address` |

### Persiapan dan diagnosis Ubuntu-Guest-Test
<img width="1072" height="96" alt="image" src="https://github.com/user-attachments/assets/7431072f-858e-4bc0-a678-fea0c8e1ae4a" />

Sebelum pengujian throughput, saya memeriksa Ubuntu-Guest-Test karena percobaan download pertama gagal dengan pesan `curl: (6) Could not resolve host: speed.cloudflare.com`. Dari pemeriksaan, masalahnya ternyata bukan pada QoS, melainkan Ubuntu belum memiliki konfigurasi IPv4 dan route:


<img width="364" height="46" alt="Screenshot 2026-12-21 214854" src="https://github.com/user-attachments/assets/361eeeeb-c1c6-41b3-b52b-c29d36917e9d" />

<img width="342" height="49" alt="Screenshot 2026-12-21 214940" src="https://github.com/user-attachments/assets/a7e46a5e-b3ef-4c54-8676-e022de05ee01" />

<img width="327" height="31" alt="Screenshot 2026-12-21 214920" src="https://github.com/user-attachments/assets/83cdf62b-3a2b-46dc-828a-7ba6cfeb71d4" />

- `ip route` tidak menampilkan rute.
- `/etc/resolv.conf` kosong.
- `ping -c 4 1.1.1.1` menghasilkan `Network is unreachable`.
- `eth0` berstatus `UP, LOWER_UP`, tetapi hanya memiliki IPv6 link-local.
- `dhclient -v eth0` menghasilkan `command not found`; `udhcpc`, `dhcpcd`, dan `nmcli` juga tidak ditemukan.

Nah, untuk kebutuhan pengujian saja, Ubuntu-Guest-Test saya beri alamat statis di luar DHCP pool Guest:
<img width="576" height="136" alt="Screenshot 2026-12-21 200802" src="https://github.com/user-attachments/assets/7e416dc6-d331-4d99-bdee-be17bb687c56" />

```bash
ip addr add 10.10.20.250/24 dev eth0
ip route add default via 10.10.20.1
echo "nameserver 10.10.20.1" > /etc/resolv.conf
```

Verifikasi setelah konfigurasi sementara:


<img width="460" height="351" alt="Screenshot 2026-12-21 200851" src="https://github.com/user-attachments/assets/cec95031-eb11-4802-90da-0108ab145d68" />

| Pemeriksaan | Hasil |
|---|---|
| IPv4 | `10.10.20.250/24` |
| Default route | `via 10.10.20.1` |
| Ping gateway | 4/4 berhasil, loss 0%, average RTT 3,570 ms |
| Ping internet `1.1.1.1` | 4/4 berhasil, loss 0%, average RTT 8,334 ms |
| Resolusi `speed.cloudflare.com` | Berhasil melalui `getent hosts` |

<img width="1074" height="107" alt="Screenshot 2026-12-21 215206" src="https://github.com/user-attachments/assets/6cc99283-d4e1-4a4f-9704-cf2bb023ff88" />

Percobaan download berikutnya menggunakan IPv4 berhenti dengan `curl: (77) error adding trust anchors from file: /etc/ssl/certs/ca-certificates.crt`. Karena trust store CA pada image Ubuntu tersebut tidak tersedia dengan benar, pengujian sementara saya lanjutkan menggunakan opsi `-k` untuk melewati verifikasi sertifikat TLS. Ini cuma workaround untuk lab dan bukan rekomendasi untuk penggunaan normal.

### Pengujian satu klien

Ubuntu-Guest-Test menggunakan alamat IP statis sementara `10.10.20.250/24`, gateway `10.10.20.1`, dan DNS `10.10.20.1`. Alamat tersebut berada di luar rentang DHCP Guest `10.10.20.100-10.10.20.199`.

Download dijalankan menggunakan:

```bash
curl -4 -k -L --max-time 60 -o /dev/null -w "Download: %{size_download} bytes\\nSpeed: %{speed_download} bytes/sec\\nTime: %{time_total} sec\\n" "https://speed.cloudflare.com/__down?bytes=50000000"
```

Opsi `-k` saya gunakan hanya untuk pengujian ini karena trust store sertifikat CA pada Ubuntu-Guest-Test menghasilkan error. Opsi tersebut menonaktifkan verifikasi sertifikat TLS, jadi tidak disarankan untuk penggunaan normal.

Hasil download:
<img width="1076" height="156" alt="Screenshot 2026-12-21 215337" src="https://github.com/user-attachments/assets/d8d63247-3cb5-47f1-8f9d-f3a381327bda" />

| Parameter | Hasil |
|---|---:|
| Data diterima | 1.121.483 bytes |
| Kecepatan rata-rata | 18.681 bytes/sec |
| Kecepatan dalam bit | sekitar 149,4 kbit/s |
| Durasi | 60,03 detik |

Transfer mencapai batas waktu 60 detik. Nah, ini memang batas waktu yang ditentukan pada perintah curl, bukan bukti bahwa koneksi jaringan terputus.

Sebelum dua sampel yang dicatat di bawah ini, saya juga merekam beberapa pengamatan awal. Nilai berikut adalah rate sesaat dari Simple Queue, bukan hasil throughput rata-rata dari klien:

| Waktu pengamatan | Upload rate | Download rate | Download queued-bytes | Download queued-packets | Download dropped kumulatif | PCQ queues |
|---|---:|---:|---:|---:|---:|---:|
| 20:02:48 | 8,4 kbps | 311,9 kbps | 62.819 | 1 | 1.679 | 1/1 |
| 20:13:07 | 8,4 kbps | 317,6 kbps | 39.580 | 4 | 2.860 | 1/1 |
| 20:14:51 | 9,2 kbps | 337,7 kbps | 42.580 | 6 | 298 setelah reset counter | 1/1 |

Sebelum pengukuran ulang, saya mereset counter pada CHR-HQ dengan perintah:

```routeros
/queue simple reset-counters QOS-GUEST
```

Sampel pukul 20:14:51 diambil setelah perintah reset counter queue dijalankan. Nilai `dropped` pada tabel adalah counter arah download.

Perbedaan angka kumulatif sebelum dan sesudah reset perlu dibaca sesuai waktu pengambilan masing-masing sampel. Rate sesaat 311,9, 317,6, dan 337,7 kbps berada di atas nilai `pcq-rate=256k` yang dikonfigurasi, jadi angka-angka itu tidak boleh dipakai sendirian untuk menyatakan limit PCQ berhasil atau gagal. Nah, pengamatan lanjutan pada dua sampel berikutnya ternyata berada di bawah 256 kbps.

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

Percobaan awal untuk memakai GUEST1 sebagai klien kedua hanya menghasilkan lima ping ke `1.1.1.1`. Statistik saat itu menunjukkan `pcq-queues=1/1`, jadi belum membuktikan bahwa dua klien benar-benar aktif. GUEST1 adalah VPCS dan tidak menyediakan `curl`, karena itu ping tersebut tidak saya hitung sebagai pengujian download multi-client. Pengujian dua klien yang valid dilakukan kemudian menggunakan dua Ubuntu test node dengan alamat IP berbeda, seperti dijelaskan di bawah.

### Pengujian dua klien secara bersamaan

Untuk pengujian multi-client, Ubuntu-Branch-Test sementara dipindahkan dari SW-BRANCH ke SW-GUEST. Alamat statis sementara yang digunakan adalah `10.10.20.251/24`, sedangkan Ubuntu-Guest-Test menggunakan `10.10.20.250/24`. Kedua klien berada dalam subnet Guest yang sama dan menggunakan gateway `10.10.20.1`.

Kedua klien menjalankan download secara bersamaan. Sampel statistik Simple Queue ketika keduanya aktif:
<img width="906" height="90" alt="Screenshot 2026-12-21 215758" src="https://github.com/user-attachments/assets/9882b699-e03d-4fc6-af76-cb642a44fcc3" />

| Parameter | Hasil pengamatan |
|---|---:|
| Upload rate | 12,4 kbps |
| Download rate | 469,9 kbps |
| Packet rate upload/download | 38/41 |
| Download queued-bytes | 115.939 |
| Download queued-packets | 15 |
| PCQ queues | 2/2 |

Sampel lain ketika kedua klien masih aktif menunjukkan:
<img width="1060" height="65" alt="Screenshot 2026-12-21 215848" src="https://github.com/user-attachments/assets/782ea643-67b4-439a-a7a5-e25707667058" />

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

Kedua proses mencapai batas waktu 60 detik yang ditentukan pada perintah curl. Keduanya berhasil menerima sebagian data selama pengujian. Kecepatan yang terukur memang relatif berdekatan, tetapi hasil ini belum cukup untuk menyatakan pembagian bandwidth benar-benar adil atau sama besar.

### Verifikasi konfigurasi dan statistik akhir

Konfigurasi yang diperiksa kembali pada CHR-HQ:
<img width="1058" height="108" alt="Screenshot 2026-12-21 220112" src="https://github.com/user-attachments/assets/5ee45866-b16f-412e-b9fa-a7bf609b673c" />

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

Setelah trafik berhenti, statistik akhir menunjukkan `rate=0bps/0bps` dan `pcq-queues=0/0`. Ini sesuai dengan kondisi saat tidak ada klien yang sedang menghasilkan trafik. Counter dropped akhir bersifat kumulatif dan tidak bisa dianggap seluruhnya berasal dari satu sesi pengujian.

### Interpretasi dan batas pengujian

**Status: konfigurasi Simple Queue dan PCQ terverifikasi; trafik satu dan dua klien berhasil diamati.**

Pengamatan `pcq-queues=2/2` ketika dua klien aktif menunjukkan adanya dua subqueue PCQ pada masing-masing arah. Hasil throughput kedua klien juga tercatat selama pengujian bersamaan.

Namun, pengujian ini belum membuktikan:
- Bahwa batas maksimum Simple Queue `256k/512k` tercapai secara presisi.
- Bahwa setiap klien selalu memperoleh pembagian bandwidth yang sama.
- Bahwa hasil throughput hanya dipengaruhi oleh konfigurasi queue.

Kecepatan server tujuan, kondisi jaringan, dan batas throughput CHR Free dapat memengaruhi hasil pengukuran. Karena itu, angka throughput dicatat sebagai hasil observasi, bukan sebagai pengukuran kapasitas maksimum queue.

### Pemulihan Ubuntu-Branch-Test
<img width="546" height="182" alt="Screenshot 2026-12-21 220300" src="https://github.com/user-attachments/assets/73b31b90-d841-4d1d-8d54-1fc03033b4d2" />

Setelah pengujian multi-client, Ubuntu-Branch-Test dipindahkan kembali ke SW-BRANCH dan dikonfigurasi menggunakan IP statis `10.20.10.251/24`, gateway `10.20.10.1`, serta DNS `10.20.10.1`.

Hasil verifikasi setelah pemulihan:


<img width="634" height="490" alt="Screenshot 2026-12-21 220223" src="https://github.com/user-attachments/assets/57c33adb-e56b-4b7c-9bce-c1709989f694" />

| Tujuan | Hasil | Packet loss | Average RTT |
|---|---:|---:|---:|
| Branch Gateway (`10.20.10.1`) | 5/5 | 0% | 2,169 ms |
| Internet (`1.1.1.1`) | 5/5 | 0% | 10,344 ms |
| DNS dan internet (`google.com`) | 5/5 | 0% | 29,802 ms |

Nama `google.com` berhasil di-resolve menjadi `74.125.130.138`. Hasil ini memastikan Ubuntu-Branch-Test kembali memiliki konektivitas ke jaringan Branch dan internet setelah pengujian multi-client.

