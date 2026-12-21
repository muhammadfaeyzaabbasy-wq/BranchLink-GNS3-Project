# IP Addressing

Dokumen ini mencatat skema pengalamatan IP BranchLink yang diterapkan pada CHR-HQ dan CHR-BRANCH. Alamat jaringan lokal menggunakan subnet terpisah untuk Staff, Guest, dan Branch. Link antar-router memiliki subnet transit Ethernet, sedangkan sesi PPPoE menggunakan alamat tersendiri.

## 1. Ringkasan Alamat Jaringan

| Segmen | Network | Gateway / Alamat Router | Keterangan |
|---|---|---|---|
| HQ Staff | `10.10.10.0/24` | `10.10.10.1` | Gateway pada STAFF-LAN di CHR-HQ. |
| HQ Guest | `10.10.20.0/24` | `10.10.20.1` | Gateway pada GUEST-LAN di CHR-HQ. |
| Branch LAN | `10.20.10.0/24` | `10.20.10.1` | Gateway pada BRANCH-LAN di CHR-BRANCH. |
| Transit Ethernet | `10.255.0.0/30` | HQ: `10.255.0.1`, Branch: `10.255.0.2` | Jalur antar-router untuk route cadangan. |
| PPPoE | `10.255.1.0/24` | HQ: `10.255.1.1`, Branch: `10.255.1.10` | Alamat lokal dan peer pada sesi PPPoE. |
| WAN HQ | DHCP | Dinamis | Alamat diperoleh dari node GNS3 NAT. |

Alamat WAN yang pernah teramati pada CHR-HQ adalah `192.168.122.17/24` dengan gateway `192.168.122.1`. Karena alamat ini diperoleh melalui DHCP dari node NAT, nilainya dapat berubah mengikuti lingkungan GNS3.

## 2. Alamat Interface Router

### CHR-HQ

| Interface | Network / Address | Fungsi |
|---|---|---|
| WAN-HQ | DHCP Client | Koneksi ke GNS3 NAT. |
| STAFF-LAN | `10.10.10.1/24` | Gateway Staff. |
| GUEST-LAN | `10.10.20.1/24` | Gateway Guest. |
| BRANCH-UPLINK | `10.255.0.1/30` | Alamat transit Ethernet ke Branch. |
| PPPoE Server | Local address `10.255.1.1` | Alamat lokal sesi PPPoE. |

### CHR-BRANCH

| Interface | Network / Address | Fungsi |
|---|---|---|
| HQ-UPLINK | `10.255.0.2/30` | Alamat transit Ethernet ke HQ. |
| BRANCH-LAN | `10.20.10.1/24` | Gateway Branch. |
| PPPOE-HQ | Peer `10.255.1.1`, local `10.255.1.10` | Sesi PPPoE ke HQ. |

Alamat PPPoE pada Branch merupakan alamat dinamis yang diberikan melalui PPPoE profile di HQ.

## 3. DHCP Pool dan DHCP Server

Semua DHCP Server menggunakan lease time 1 hari.

| Router | DHCP Server | Interface | Network | IP Pool |
|---|---|---|---|---|
| CHR-HQ | DHCP-STAFF | STAFF-LAN | `10.10.10.0/24` | `10.10.10.100-10.10.10.199` |
| CHR-HQ | DHCP-GUEST | GUEST-LAN | `10.10.20.0/24` | `10.10.20.100-10.10.20.199` |
| CHR-BRANCH | DHCP-BRANCH | BRANCH-LAN | `10.20.10.0/24` | `10.20.10.100-10.20.10.199` |

Setiap DHCP network memberikan gateway dan DNS router lokal:
- Staff: gateway dan DNS `10.10.10.1`.
- Guest: gateway dan DNS `10.10.20.1`.
- Branch: gateway dan DNS `10.20.10.1`.

CHR-HQ juga menjalankan DHCP Client pada interface WAN-HQ untuk memperoleh alamat WAN dari GNS3 NAT.

## 4. Pool dan Parameter PPPoE

PPPoE Server berjalan pada CHR-HQ dengan parameter berikut:

| Parameter | Nilai |
|---|---|
| Server interface | BRANCH-UPLINK |
| Service name | `BRANCHLINK` |
| PPP profile | `PROFILE-BRANCH` |
| Local address | `10.255.1.1` |
| Remote address pool | `POOL-PPPOE` |
| Pool range | `10.255.1.2-10.255.1.10` |
| Only one | Yes |
| Encryption | Disabled |
| Authentication | PAP dan CHAP |

Akun PPPoE yang digunakan Branch bernama `branch-link`. Password tidak dicantumkan dalam dokumen maupun export konfigurasi publik.

PPPoE Client pada CHR-BRANCH menggunakan interface HQ-UPLINK dan service name `BRANCHLINK`. Client tidak menambahkan default route secara otomatis dan tidak menggunakan DNS dari peer. Routing diatur melalui static route yang sudah dikonfigurasi pada router.

## 5. Routing Antar-Lokasi

Route utama menggunakan PPPoE dengan distance 1. Route melalui transit Ethernet menggunakan distance 5 sebagai jalur cadangan.

### CHR-HQ

| Destination | Gateway | Distance | Fungsi |
|---|---|---:|---|
| `10.20.10.0/24` | `10.255.1.10` | 1 | Route utama ke Branch LAN melalui PPPoE. |
| `10.20.10.0/24` | `10.255.0.2` | 5 | Route cadangan ke Branch LAN melalui Ethernet. |

### CHR-BRANCH

| Destination | Gateway | Distance | Fungsi |
|---|---|---:|---|
| `10.10.10.0/24` | `10.255.1.1` | 1 | Route utama ke Staff melalui PPPoE. |
| `10.10.20.0/24` | `10.255.1.1` | 1 | Route utama ke Guest melalui PPPoE. |
| `0.0.0.0/0` | `10.255.1.1` | 1 | Default route utama melalui PPPoE. |
| `10.10.10.0/24` | `10.255.0.1` | 5 | Route cadangan ke Staff melalui Ethernet. |
| `10.10.20.0/24` | `10.255.0.1` | 5 | Route cadangan ke Guest melalui Ethernet. |
| `0.0.0.0/0` | `10.255.0.1` | 5 | Default route cadangan melalui Ethernet. |

Ketika sesi PPPoE aktif, route dengan distance 1 dipilih. Ketika sesi PPPoE terputus, route dengan distance 5 dapat mengambil alih. Pengujian failover dilakukan dengan menonaktifkan sesi PPPoE Client di Branch.

## 6. DNS

Kedua router menggunakan DNS upstream berikut dan mengaktifkan `allow-remote-requests`:

- `1.1.1.1`
- `8.8.8.8`

Klien menggunakan alamat gateway router lokal sebagai DNS. Dengan demikian, permintaan DNS klien diterima oleh router dan diteruskan ke DNS upstream.

## 7. Catatan

- Alamat WAN HQ menggunakan DHCP, sehingga jangan menganggap `192.168.122.17` sebagai alamat permanen.
- Alamat IP Pool DHCP dapat berubah pada lease klien. Gunakan tabel DHCP Lease di RouterOS untuk memeriksa alamat yang sedang digunakan.
- Pool PPPoE menyediakan rentang `10.255.1.2-10.255.1.10`; alamat peer Branch yang teramati saat pengujian adalah `10.255.1.10`.
- Sesuaikan nama interface dan parameter WAN jika konfigurasi digunakan pada topologi GNS3 yang berbeda.
- File export konfigurasi tersedia di folder `konfigurasi/`.
