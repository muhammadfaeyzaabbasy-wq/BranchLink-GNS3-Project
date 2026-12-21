# Testing Results

Dokumen ini mencatat hasil pengujian BranchLink berdasarkan output yang benar-benar diperoleh selama pengujian. Status hanya diberikan pada perilaku yang sudah diverifikasi.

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

### Bukti pengujian

- `../bukti-pengujian/connectivity/connectivity-test.png`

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

### Bukti pengujian

- `../bukti-pengujian/failover/primary-active.png`
- `../bukti-pengujian/failover/backup-active.png`
- `../bukti-pengujian/failover/primary-restored.png`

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

### Bukti pengujian

- `../bukti-pengujian/firewall/guest-isolation.png`
- `../bukti-pengujian/firewall/firewall-counters.png`
- `../bukti-pengujian/firewall/guest-dns.png`

## 4. QoS Guest Network

### Tujuan

Memastikan trafik dari jaringan Guest (`10.10.20.0/24`) diproses oleh Simple Queue dan melihat perilaku antrean ketika klien melakukan download.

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

### Perangkat dan alamat pengujian

| Perangkat | Alamat IP | Peran |
|---|---|---|
| Ubuntu-Guest-Test | `10.10.20.250/24` | Klien yang menghasilkan trafik download |
| CHR-HQ, Guest Gateway | `10.10.20.1` | Router dan pemroses queue |

Ubuntu-Guest-Test menggunakan alamat IP statis sementara `10.10.20.250/24`, gateway `10.10.20.1`, dan DNS `10.10.20.1`. Alamat tersebut berada di luar rentang DHCP Guest `10.10.20.100-10.10.20.199`.

### Prosedur pengujian

1. Pastikan Ubuntu-Guest-Test dapat mencapai gateway `10.10.20.1`.
2. Pastikan konektivitas internet tersedia dengan melakukan ping ke `1.1.1.1`.
3. Reset counter queue menggunakan:

   ```routeros
   /queue simple reset-counters QOS-GUEST
   ```

4. Jalankan download dari Ubuntu-Guest-Test:

   ```bash
   curl -4 -k -L --max-time 60 -o /dev/null -w "\\nDownloaded: %{size_download} bytes\\nSpeed: %{speed_download} bytes/sec\\nTime: %{time_total} sec\\n" "https://speed.cloudflare.com/__down?bytes=50000000"
   ```

5. Saat download berlangsung, amati statistik queue pada CHR-HQ:

   ```routeros
   /queue simple print stats interval=1
   ```

6. Ambil kembali statistik setelah pengamatan berlangsung.

Opsi `-k` digunakan hanya untuk pengujian ini karena trust store sertifikat CA pada Ubuntu-Guest-Test menghasilkan error. Opsi tersebut menonaktifkan verifikasi sertifikat TLS, sehingga tidak disarankan untuk penggunaan normal.

### Hasil pengujian

Hasil download dari Ubuntu-Guest-Test:

| Parameter | Hasil |
|---|---:|
| Data diterima | 1.121.483 bytes |
| Kecepatan rata-rata | 18.681 bytes/sec |
| Durasi | 60,03 detik |

Transfer mencapai batas waktu 60 detik. Kecepatan rata-rata tersebut setara dengan sekitar 149,4 kbit/s berdasarkan konversi desimal.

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

### Interpretasi

- Simple Queue `QOS-GUEST` menerima dan memproses trafik dari jaringan Guest.
- Rate download yang teramati adalah 215,6 kbps dan 228,3 kbps. Keduanya berada di bawah nilai PCQ download `256k`.
- Queue menunjukkan paket yang sedang menunggu dan paket yang dibuang selama trafik berlangsung.
- `pcq-queues=1/1` menunjukkan satu subqueue aktif pada masing-masing arah dalam pengujian ini. Hanya satu alamat IP klien yang menghasilkan trafik.

Hasil ini mendukung kesimpulan bahwa Simple Queue dan PCQ memproses trafik Guest. Namun, pengujian ini belum membuktikan bahwa batas maksimum selalu tepat pada 256 kbps. Kecepatan server tujuan, kondisi jaringan, dan batas throughput CHR Free dapat memengaruhi hasil pengukuran.

### Status dan batas pengujian

**Status: pengujian pemrosesan trafik satu klien berhasil.**

Pengujian pembagian bandwidth PCQ antar-klien belum dilakukan. GUEST1 merupakan VPCS dan tidak digunakan untuk menghasilkan download HTTP. Karena itu, belum ada bukti bahwa dua alamat IP menerima pembagian bandwidth secara bersamaan.

Untuk menguji fairness PCQ, diperlukan minimal dua klien Guest dengan alamat IP berbeda yang menghasilkan trafik secara bersamaan. Hasil `pcq-queues=1/1` pada pengujian ini tidak boleh ditafsirkan sebagai keberhasilan pembagian bandwidth multi-klien.

### Bukti pengujian

- `../bukti-pengujian/qos/qos-download-client.png`
- `../bukti-pengujian/qos/qos-queue-stats.png`

## 5. Pengujian yang Belum Dicatat

Berdasarkan catatan sesi pengujian yang tersedia, dokumen ini belum mencatat hasil pengujian terpisah untuk:

- Pembagian bandwidth PCQ dengan dua atau lebih klien Guest aktif bersamaan.
- Pengujian throughput maksimum secara terkontrol untuk memverifikasi batas queue secara presisi.
- Pemantauan Netwatch saat PPPoE putus dan pulih, termasuk perubahan status dan log yang dihasilkan.

Pengujian tersebut tidak dinyatakan lulus sampai output atau bukti pengujiannya tersedia.
