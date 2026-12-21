# Network Design

Dokumen ini menjelaskan topologi BranchLink berdasarkan jaringan yang sudah diterapkan di GNS3. BranchLink mensimulasikan perusahaan dengan dua lokasi operasional, yaitu Head Office (HQ) dan Branch Office.

HQ menjadi pusat koneksi jaringan. Di lokasi ini terdapat jaringan Staff dan Guest yang dipisahkan ke interface LAN masing-masing. Branch memiliki jaringan LAN sendiri. Kedua router terhubung melalui satu link Ethernet yang digunakan untuk jaringan transit sekaligus membawa sesi PPPoE. PPPoE menjadi jalur utama komunikasi antar-lokasi, sedangkan transit Ethernet menjadi jalur cadangan.

## 1. Topologi

```mermaid
flowchart LR
    NAT[GNS3 NAT] ---|WAN| HQ[CHR-HQ]
    HQ ---|STAFF-LAN| STAFF[PC-Staff]
    HQ ---|GUEST-LAN| SWG[SW-GUEST]
    SWG --- G1[GUEST1]
    SWG --- G2[GUEST2]
    SWG --- UG[Ubuntu-Guest-Test]
    HQ ---|Ethernet Transit + PPPoE| BR[CHR-BRANCH]
    BR ---|BRANCH-LAN| SWB[SW-BRANCH]
    SWB --- B1[BRANCH1]
    SWB --- B2[BRANCH2]
    SWB --- UB[Ubuntu-Branch-Test]
```

Node GNS3 Ethernet Switch menghubungkan beberapa perangkat klien dalam segmen Guest dan Branch. Segmentasi pada router dilakukan melalui interface yang berbeda. Tidak ada konfigurasi bridge pada CHR dalam implementasi ini.

## 2. Perangkat dan Lingkungan

| Node | Jumlah | Peran |
|---|---:|---|
| MikroTik CHR | 2 | Router HQ dan Branch. |
| Ethernet Switch | 2 | Menghubungkan klien Guest dan Branch. |
| VPCS | 5 | Klien virtual untuk pengujian jaringan. |
| Ubuntu Docker | 2 | Klien tambahan untuk pengujian Guest dan Branch. |
| GNS3 NAT | 1 | Menyediakan koneksi ke jaringan eksternal. |

Lingkungan perangkat lunak:
- GNS3 2.2.63 dan GNS3 VM 2.2.63.
- VMware Workstation Pro 17.
- MikroTik RouterOS 7.24.8.
- WinBox 4.5.

## 3. Pembagian Interface

Nama berikut adalah nama interface di RouterOS. Nama port Ethernet pada GNS3 mengikuti urutan koneksi node.

### CHR-HQ

| Interface | Nama konfigurasi | Koneksi | Fungsi |
|---|---|---|---|
| ether1 | WAN-HQ | GNS3 NAT | WAN melalui DHCP Client. |
| ether2 | STAFF-LAN | PC-Staff | Jaringan Staff. |
| ether3 | GUEST-LAN | SW-GUEST | Jaringan Guest. |
| ether4 | BRANCH-UPLINK | ether1 CHR-BRANCH | Transit Ethernet dan PPPoE. |
| ether5 | - | Tidak digunakan | - |

### CHR-BRANCH

| Interface | Nama konfigurasi | Koneksi | Fungsi |
|---|---|---|---|
| ether1 | HQ-UPLINK | ether4 CHR-HQ | Link ke HQ, membawa transit Ethernet dan PPPoE. |
| ether2 | BRANCH-LAN | SW-BRANCH | Jaringan lokal Branch. |
| ether3-ether5 | - | Tidak digunakan | - |

## 4. Segmentasi Jaringan

| Segmen | Network | Gateway / Alamat |
|---|---|---|
| HQ Staff | 10.10.10.0/24 | 10.10.10.1 |
| HQ Guest | 10.10.20.0/24 | 10.10.20.1 |
| Branch LAN | 10.20.10.0/24 | 10.20.10.1 |
| Transit Ethernet | 10.255.0.0/30 | HQ: 10.255.0.1, Branch: 10.255.0.2 |
| PPPoE Link | 10.255.1.0/24 | HQ: 10.255.1.1, Branch: 10.255.1.10 |

Alamat WAN CHR-HQ diperoleh secara dinamis dari GNS3 NAT. HQ menjalankan NAT masquerade untuk akses jaringan eksternal bagi jaringan internal, termasuk Branch.

Rincian alamat, pool, dan DHCP tersedia pada `ip-addressing.md`.

## 5. Jalur Antar-Lokasi

HQ menjalankan PPPoE Server dan Branch menjalankan PPPoE Client. PPPoE menggunakan alamat lokal HQ `10.255.1.1` dan alamat peer Branch `10.255.1.10`.

Transit Ethernet menggunakan subnet `10.255.0.0/30`. Route melalui PPPoE memiliki distance 1, sedangkan route cadangan melalui Ethernet memiliki distance 5. Ketika sesi PPPoE terputus, route melalui transit Ethernet menjadi jalur aktif.

Failover sudah diuji dengan menonaktifkan sesi PPPoE pada Branch. Pengujian belum mencakup pemutusan kabel atau kegagalan fisik interface.

## 6. Arah Akses

- Staff dan Guest menggunakan gateway masing-masing di CHR-HQ.
- Klien Branch menggunakan CHR-BRANCH sebagai gateway.
- Staff dapat berkomunikasi dengan Branch sesuai aturan firewall.
- Guest tetap dapat mengakses internet dan DNS, tetapi akses ke jaringan Staff, Branch, serta alamat lokal PPPoE HQ dibatasi.
- Akses internet jaringan internal keluar melalui CHR-HQ dan GNS3 NAT.

Rincian firewall dan NAT dijelaskan pada `firewall-policy.md`. Hasil pengujian tersedia pada `testing-results.md`.

## 7. Batasan Simulasi

BranchLink berjalan menggunakan MikroTik CHR lisensi Free di GNS3. Batas throughput CHR Free dan karakteristik node virtual memengaruhi hasil pengujian. VPCS merupakan klien sederhana, sedangkan Ubuntu Docker digunakan sebagai perangkat tambahan untuk pengujian. Hasil simulasi tidak dapat langsung dianggap sebagai ukuran performa jaringan produksi.
