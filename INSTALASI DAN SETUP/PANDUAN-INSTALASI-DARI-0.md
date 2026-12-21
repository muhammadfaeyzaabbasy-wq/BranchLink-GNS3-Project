# Panduan Instalasi dari 0

Dokumen ini menjelaskan persiapan lingkungan untuk menjalankan GNS3 dan perangkat virtual yang digunakan dalam proyek BranchLink. Panduan dibatasi pada instalasi aplikasi, penyiapan GNS3 VM, serta penambahan image MikroTik CHR. Konfigurasi jaringan BranchLink dibahas pada dokumen lain.

## 1. Perangkat dan software yang dibutuhkan

Siapkan komputer host Windows dan koneksi internet untuk mengunduh installer serta image yang diperlukan.

| Komponen | Versi yang digunakan dalam proyek | Sumber |
|---|---|---|
| GNS3 Desktop | 2.2.63 | [GNS3 Software Download](https://www.gns3.com/software/download) |
| GNS3 VM | 2.2.63 | [GNS3 VM Download](https://www.gns3.com/software/download-vm) |
| VMware Workstation Pro | 17 | [Broadcom Support Portal](https://support.broadcom.com) |
| MikroTik CHR | RouterOS 7.24.8 | [MikroTik CHR Download](https://mikrotik.com/download) |
| Ubuntu untuk referensi appliance | Tidak ditetapkan | [GNS3 Ubuntu Appliance](https://www.gns3.com/marketplace/appliances/ubuntu) |

**Catatan akun unduhan:** Halaman unduhan GNS3 Desktop meminta pengguna masuk menggunakan akun GNS3 sebelum mengunduh installer. Siapkan akun terlebih dahulu jika belum memilikinya.

**Catatan VMware:** Tautan unduhan pihak ketiga seperti Uptodown tidak digunakan sebagai sumber utama panduan ini. Gunakan portal resmi Broadcom untuk memperoleh VMware Workstation Pro. Nama produk dan alur unduhan dapat berubah mengikuti kebijakan penyedia.

## 2. Instal VMware Workstation Pro

GNS3 VM dijalankan sebagai virtual machine di VMware Workstation Pro.

1. Buka [Broadcom Support Portal](https://support.broadcom.com) dan masuk atau buat akun Broadcom jika diminta.
2. Cari halaman unduhan VMware Workstation Pro untuk Windows.
3. Unduh installer yang sesuai dengan sistem operasi host.
4. Jalankan installer dan ikuti petunjuk instalasi.
5. Selesaikan instalasi, kemudian buka VMware Workstation Pro untuk memastikan aplikasi dapat dijalankan.

Pada proyek BranchLink, lingkungan yang digunakan adalah VMware Workstation Pro 17.

## 3. Instal GNS3 Desktop

1. Buka [halaman unduhan GNS3](https://www.gns3.com/software/download).
2. Masuk ke akun GNS3. Akun diperlukan untuk mengakses unduhan pada halaman tersebut.
3. Unduh installer GNS3 untuk Windows.
4. Jalankan installer dengan hak administrator jika diperlukan.
5. Ikuti petunjuk instalasi. Untuk penggunaan bersama GNS3 VM, pastikan komponen GNS3 Desktop dan integrasi VMware yang ditawarkan installer tersedia.
6. Setelah instalasi selesai, buka GNS3.

Jika installer menawarkan beberapa pilihan komponen, baca deskripsinya sebelum memilih. Nama atau susunan pilihan dapat berbeda antarversi installer.

## 4. Unduh dan siapkan GNS3 VM

GNS3 VM menjalankan perangkat virtual yang membutuhkan backend virtualisasi, termasuk node QEMU.

1. Buka [halaman unduhan GNS3 VM](https://www.gns3.com/software/download-vm).
2. Pilih paket GNS3 VM yang sesuai dengan versi GNS3 Desktop dan VMware yang digunakan.
3. Unduh paket untuk VMware.
4. Jika berkas unduhan berbentuk arsip, ekstrak terlebih dahulu ke folder yang mudah ditemukan.
5. Di VMware Workstation Pro, buka atau impor file virtual machine GNS3 sesuai format paket yang disediakan.
6. Periksa pengaturan CPU dan RAM GNS3 VM sebelum menjalankannya. Alokasikan sumber daya sesuai kapasitas komputer host dan jumlah perangkat yang akan disimulasikan.
7. Nyalakan GNS3 VM dan tunggu hingga proses boot selesai.

### Hubungkan GNS3 Desktop ke GNS3 VM

1. Buka GNS3 Desktop.
2. Jalankan wizard konfigurasi server jika muncul.
3. Pilih penggunaan GNS3 VM.
4. Pilih VMware sebagai virtualization engine.
5. Pilih virtual machine GNS3 yang sudah diimpor.
6. Selesaikan wizard dan tunggu sampai status GNS3 VM terdeteksi aktif.

Pastikan versi GNS3 Desktop dan GNS3 VM cocok. Pada lingkungan proyek ini, keduanya menggunakan versi 2.2.63.

## 5. Unduh image MikroTik CHR

CHR (Cloud Hosted Router) adalah image RouterOS yang digunakan sebagai router virtual dalam simulasi.

1. Buka [halaman unduhan MikroTik](https://mikrotik.com/download).
2. Cari bagian **Cloud Hosted Router (CHR)**.
3. Pilih versi RouterOS yang akan digunakan. Proyek BranchLink menggunakan RouterOS 7.24.8.
4. Pilih format image yang sesuai untuk QEMU/GNS3. Untuk penggunaan QEMU, siapkan image disk CHR dalam format yang didukung GNS3, misalnya QCOW2.
5. Unduh dan ekstrak arsip jika image masih berada di dalam arsip.
6. Simpan image di folder yang mudah ditemukan.

### Tambahkan CHR ke GNS3

1. Buka GNS3 Desktop.
2. Buka menu **Edit > Preferences**.
3. Masuk ke bagian **QEMU VMs**.
4. Tambahkan QEMU virtual machine baru dan beri nama yang mudah dikenali, misalnya `MikroTik CHR`.
5. Atur jenis dan kapasitas perangkat sesuai kebutuhan simulasi.
6. Pilih image CHR yang sudah diunduh.
7. Selesaikan wizard dan pastikan template CHR muncul pada daftar perangkat.
8. Uji dengan menambahkan satu node CHR ke project kosong, lalu nyalakan node dan pastikan console RouterOS dapat dibuka.

Nama menu atau urutan wizard dapat sedikit berbeda menurut versi GNS3. Jangan mengubah konfigurasi jaringan BranchLink pada tahap instalasi dasar ini.

## 6. Ubuntu dan GNS3 Marketplace

[Halaman Ubuntu di GNS3 Marketplace](https://www.gns3.com/marketplace/appliances/ubuntu) dicantumkan sebagai referensi appliance Ubuntu.

**Disclaimer:** Implementasi Ubuntu pada proyek BranchLink menggunakan node Ubuntu Docker sebagai perangkat pengujian. Node tersebut bukan Ubuntu VM berbasis QEMU. Halaman Marketplace merupakan referensi template appliance dan tidak berarti image Ubuntu otomatis tersedia setelah template ditambahkan. Ketersediaan image serta metode pemasangannya bergantung pada lingkungan GNS3 dan Docker yang digunakan.

Karena panduan ini berfokus pada instalasi dasar GNS3 dan CHR, proses pembuatan atau pemasangan node Ubuntu Docker tidak dijadikan langkah wajib di sini.

## 7. Pemeriksaan instalasi

Sebelum melanjutkan ke pembuatan topologi, periksa hal-hal berikut:

- [ ] VMware Workstation Pro dapat dibuka.
- [ ] GNS3 Desktop dapat dibuka.
- [ ] GNS3 VM berhasil dijalankan di VMware.
- [ ] GNS3 Desktop berhasil terhubung ke GNS3 VM.
- [ ] Template MikroTik CHR muncul di daftar perangkat GNS3.
- [ ] Satu node CHR dapat dinyalakan dan console RouterOS dapat diakses.

Jika seluruh pemeriksaan di atas berhasil, lingkungan dasar sudah siap untuk membuat project GNS3 dan menyusun topologi.

## 8. Referensi unduhan

- [GNS3 Desktop](https://www.gns3.com/software/download)
- [GNS3 VM](https://www.gns3.com/software/download-vm)
- [MikroTik CHR](https://mikrotik.com/download)
- [Ubuntu Appliance di GNS3 Marketplace](https://www.gns3.com/marketplace/appliances/ubuntu)
- [Broadcom Support Portal untuk VMware](https://support.broadcom.com)

---

**Batas panduan:** Dokumen ini hanya mencakup instalasi dan persiapan lingkungan. Pembuatan topologi BranchLink, konfigurasi interface, IP addressing, DHCP, routing, PPPoE, firewall, NAT, QoS, serta pengujian jaringan tidak termasuk dalam panduan ini.
