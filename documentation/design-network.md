# Network Design

Selamat datang di dokumen ini. Di sini saya akan menjelaskan rancangan jaringan BranchLink berdasarkan topologi dan konfigurasi yang sudah diterapkan di GNS3. BranchLink akan mensimulasikan jaringan perusahaan dengan dua lokasi operasional, yaitu Head Office (HQ) dan Branch Office.

HQ menjadi pusat koneksi jaringan. Di lokasi ini terdapat jaringan Staff dan Guest yang dipisahkan ke interface LAN masing-masing. Branch memiliki jaringan LAN sendiri. Kedua router terhubung melalui satu link Ethernet yang digunakan untuk jaringan transit sekaligus membawa sesi PPPoE. Sesi PPPoE menjadi jalur utama komunikasi antar-lokasi, sedangkan alamat transit Ethernet digunakan sebagai jalur cadangan.

## Topologi

Ini adalah topologi secara konseptual, bisa dibilang juga template, sebenarnya bisa diatur sendiri, bebas di mana saja penempatan nodenya, asal tidak membingungkan dan ikuti konfigurasinya saja cukup kok. Topologi ini tersusun dan terdiri dari dua router MikroTik CHR. Pertama dan paling utama adalah CHR-HQ terhubung ke node GNS3 NAT untuk akses jaringan eksternal, ke klien Staff, ke switch Guest, dan ke router Branch. CHR-BRANCH terhubung ke switch yang melayani klien Branch.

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
Jika masih belum terbayang, ini adalah topologi ril yang saya gunakan:
<img width="1216" height="756" alt="Screenshot 2026-12-21 175056" src="https://github.com/user-attachments/assets/bca8f098-89a1-4bbc-94c7-45819a6c6505" />

Node GNS3 Ethernet Switch digunakan untuk menghubungkan beberapa perangkat klien dalam segmen Guest dan Branch. Segmentasi jaringan pada router dilakukan melalui interface yang berbeda. Tidak ada konfigurasi bridge pada CHR dalam implementasi ini.

## Perangkat dan Komponen

| Node | Jumlah | Peran |
|---|---:|---|
| MikroTik CHR | 2 | Router HQ dan Branch yang menjalankan RouterOS. |
| Ethernet Switch | 2 | Menghubungkan perangkat klien pada jaringan Guest dan Branch. |
| VPCS | 5 | Klien virtual untuk pengujian konektivitas dan layanan jaringan. |
| Ubuntu Docker | 2 | Klien tambahan untuk pengujian dari jaringan Guest dan Branch. |
| GNS3 NAT | 1 | Menyediakan koneksi dari simulasi ke jaringan eksternal. |

List Software dan versi (Jika ada, dan tertera):
- GNS3 2.2.63 dan GNS3 VM 2.2.63.
- VMware Workstation Pro 17.
- MikroTik RouterOS 7.24.8.
- WinBox 4.5.
- Image file MikroTik CHR 7.24.8.
- Image Ubuntu Docker (Versi tidak tercantum, download lewat marketplace gns3)

## Pembagian Interface

**DISCLAIMER**: *Nama interface pada tabel berikut adalah nama interface di RouterOS. Nama port Ethernet yang terlihat di GNS3 mengikuti urutan koneksi node dan tidak selalu sama dengan nama interface RouterOS. Sebagai contoh, misal: Tertulis di GUI GNS3 adalah Adapter 0, port nya adalah Ethernet0, tapi, saat dilihat di RouterOS dia akan berubah menjadi interface ether1. Jadi, mohon kebijaksanaan dan membedakan mana Adapter, mana Port, dan mana Interface yang akan tampil di RouterOS.*

### CHR-HQ

| Interface RouterOS | Nama pada konfigurasi | Koneksi | Fungsi |
|---|---|---|---|
| ether1 | WAN-HQ | GNS3 NAT | Mendapatkan alamat WAN melalui DHCP Client. |
| ether2 | STAFF-LAN | PC-Staff | Jaringan lokal Staff. |
| ether3 | GUEST-LAN | SW-GUEST | Jaringan lokal Guest. |
| ether4 | BRANCH-UPLINK | ether1 CHR-BRANCH | Link antar-router untuk transit Ethernet dan PPPoE. |
| ether5 | Tidak digunakan | - | Tidak digunakan dalam topologi saat ini. |

### CHR-BRANCH

| Interface RouterOS | Nama pada konfigurasi | Koneksi | Fungsi |
|---|---|---|---|
| ether1 | HQ-UPLINK | ether4 CHR-HQ | Koneksi ke HQ, membawa transit Ethernet dan sesi PPPoE. |
| ether2 | BRANCH-LAN | SW-BRANCH | Jaringan lokal Branch. |
| ether3-ether5 | Tidak digunakan | - | Tidak digunakan dalam topologi saat ini. |

## Segmentasi dan Pengalamatan Jaringan

Setiap jaringan lokal menggunakan subnet tersendiri. Alamat gateway berada pada interface router yang melayani segmen tersebut.

| Segmen | Network | Gateway / Alamat |
|---|---|---|
| HQ Staff | 10.10.10.0/24 | 10.10.10.1 |
| HQ Guest | 10.10.20.0/24 | 10.10.20.1 |
| Branch LAN | 10.20.10.0/24 | 10.20.10.1 |
| Transit Ethernet | 10.255.0.0/30 | HQ: 10.255.0.1, Branch: 10.255.0.2 |
| PPPoE Link | 10.255.1.0/24 | HQ: 10.255.1.1, Branch: 10.255.1.10 |

Alamat WAN pada CHR-HQ diperoleh secara dinamis dari node GNS3 NAT. HQ menjalankan NAT masquerade untuk menyediakan akses jaringan eksternal bagi jaringan internal, termasuk Branch.

Rincian IP Pool, DHCP Server, dan DHCP Client dibahas lebih lanjut pada dokumen `ip-addressing.md`.

## Jalur Komunikasi Antar-Lokasi

Link antara CHR-HQ dan CHR-BRANCH menggunakan koneksi Ethernet langsung. Pada link ini terdapat dua mekanisme komunikasi:

1. **PPPoE sebagai jalur utama.** HQ menjalankan PPPoE Server, sedangkan Branch menjalankan PPPoE Client. Setelah sesi terbentuk, alamat peer Branch adalah `10.255.1.10` dan alamat lokal HQ adalah `10.255.1.1`.
2. **Transit Ethernet sebagai jalur cadangan.** Kedua router memiliki alamat pada subnet `10.255.0.0/30`. Static route melalui link ini memiliki distance lebih tinggi daripada route melalui PPPoE.

Ketika sesi PPPoE aktif, route dengan distance lebih rendah digunakan. Jika sesi PPPoE terputus, route melalui transit Ethernet dapat menjadi aktif. Pengujian perpindahan jalur sudah dilakukan dengan menonaktifkan sesi PPPoE pada Branch. Pengujian tersebut belum mencakup pemutusan kabel atau kegagalan fisik interface.

## Arah Akses Jaringan

- Klien Staff dan Guest menggunakan gateway masing-masing di CHR-HQ.
- Klien Branch menggunakan CHR-BRANCH sebagai gateway.
- Staff dapat berkomunikasi dengan jaringan Branch sesuai aturan firewall yang diterapkan.
- Guest dapat mengakses internet dan DNS, tetapi aksesnya ke jaringan Staff, Branch, serta alamat lokal PPPoE HQ dibatasi oleh firewall.
- Akses internet untuk jaringan internal keluar melalui CHR-HQ dan node GNS3 NAT.

Rincian aturan akses, firewall, dan NAT dijelaskan pada `firewall-policy.md`. Hasil pemeriksaan konektivitas dan pengujian fitur tersedia pada `testing-results.md`.

## Catatan Lingkup Simulasi

BranchLink dijalankan menggunakan MikroTik CHR lisensi Free di GNS3. Batas throughput CHR Free dan karakteristik node virtual memengaruhi hasil pengujian. VPCS digunakan sebagai klien sederhana, sedangkan Ubuntu Docker menjadi perangkat tambahan untuk pengujian. Karena itu, hasil simulasi ini tidak dapat langsung dianggap sebagai ukuran performa jaringan produksi.

Dokumen ini menjelaskan topologi yang sudah diterapkan. Untuk langkah membuka proyek dan menyiapkan kebutuhan image di lingkungan GNS3 lain, lihat `installation-guide.md`.
