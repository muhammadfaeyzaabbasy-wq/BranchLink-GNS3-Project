# Panduan Instalasi dari 0

Ini adalah panduan instalasi setup yang akan digunakan pada proyek ini. Jadi, silakan ikuti panduan yang tersedia.

## 1. Perangkat dan software yang dibutuhkan

Siapkan komputer host Windows dan koneksi internet untuk mengunduh installer serta image yang diperlukan.

| Komponen | Versi yang digunakan dalam proyek | Sumber |
|---|---|---|
| GNS3 Desktop | 2.2.63 | [GNS3 Software Download](https://www.gns3.com/software/download) |
| GNS3 VM | 2.2.63 | [GNS3 VM Download](https://www.gns3.com/software/download-vm) |
| VMware Workstation Pro | 17 | [VIA UPTODOWN]([https://support.broadcom.com](https://vmware-player.en.uptodown.com/windows/download)) |
| MikroTik CHR | RouterOS 7.24.8 | [MikroTik CHR Download](https://mikrotik.com/download) |
| Ubuntu untuk referensi appliance | Tidak ditetapkan | [GNS3 Ubuntu Appliance](https://www.gns3.com/marketplace/appliances/ubuntu) |

**Catatan akun unduhan:** Halaman unduhan GNS3 Desktop meminta pengguna masuk menggunakan akun GNS3 sebelum mengunduh installer. Siapkan akun terlebih dahulu jika belum memilikinya.

**Catatan VMware:** Tautan unduhan pihak ketiga seperti Uptodown tidak digunakan sebagai sumber utama panduan ini. Gunakan portal resmi Broadcom untuk memperoleh VMware Workstation Pro. Nama produk dan alur unduhan dapat berubah mengikuti kebijakan penyedia.

## 2. Instal VMware Workstation Pro

GNS3 VM dijalankan sebagai virtual machine di VMware Workstation Pro.

1. Buka [VIA UPTODOWN]([https://support.broadcom.com](https://vmware-player.en.uptodown.com/windows/download)).
2. Cari tombol download.
3. Buka file, atau jika diarsip silakan ekstrak terlebih dahulu.
4. Jalankan setup layaknya aplikasi normal.
5. Jika ada wizard tambahan, silakan selesaikan (Atau cari tutor YouTube).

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
5. Di beranda dan menu sangat awal Workstation Pro 17, klik *Open a Virtual Machine* atau yang tengah pada gambar berikut:
<img width="1600" height="900" alt="image" src="https://github.com/user-attachments/assets/52698bbd-565e-45e0-a29a-20b0e3284def" />
6. Periksa pengaturan CPU dan RAM GNS3 VM sebelum menjalankannya. Alokasikan sumber daya sesuai kapasitas komputer host dan jumlah perangkat yang akan disimulasikan.
7. Nyalakan GNS3 VM dan tunggu hingga proses boot selesai.

### Hubungkan GNS3 Desktop ke GNS3 VM

1. Buka GNS3 Desktop.
2. klik interface Edit -> Preferences. Atau shortcutnya ctrl+shift+p tekan secara bersamaan.
<img width="373" height="30" alt="image" src="https://github.com/user-attachments/assets/8d709645-f6ee-4f10-8565-a927293d9fc8" />
<img width="307" height="126" alt="image" src="https://github.com/user-attachments/assets/c241bc3d-2d80-4d78-a52f-b081bbed673e" />
3. Pilih penggunaan GNS3 VM.
<img width="125" height="89" alt="image" src="https://github.com/user-attachments/assets/eaf25784-1467-4e31-9270-f7ae212e2712" />
4. Pilih VMware sebagai virtualization engine.
5. Jika diperlukan, atur vCPUs sebanyak 2 core, dan RAM sekitar 4096mb, tapi jika PC tidak mempuni atau melebihi 50% dari kebutuhan tersebut, silakan turunkan antara RAM dan CPU menjadi setengah dari target saya.
<img width="892" height="644" alt="image" src="https://github.com/user-attachments/assets/fbc68b34-31ee-47ed-8941-fab3da5926a3" />
6. Pilih virtual machine GNS3 yang sudah diimpor.
7. klik Apply, dan OK.
<img width="290" height="56" alt="image" src="https://github.com/user-attachments/assets/42924782-f0de-4832-a89b-ad6210ae2155" />

Note: *Silakan tunggu sampai server VM sinkron dengan GNS3*

Jika sudah terkonek dengan VM, biasanya di bagian Server Summary di tab bagian kanan, di bawah nama perangkat, ada GNS3 VM yang aktif ditandai dengan dot berwarna hijau!
<img width="401" height="900" alt="image" src="https://github.com/user-attachments/assets/82e58106-91de-460d-8d32-e7dc3d572967" />

Pastikan versi GNS3 Desktop dan GNS3 VM cocok. Pada lingkungan proyek ini, keduanya menggunakan versi 2.2.63.

## 5. Unduh image MikroTik CHR

CHR (Cloud Hosted Router) adalah image RouterOS yang digunakan sebagai router virtual dalam simulasi.

1. Buka [halaman unduhan MikroTik](https://mikrotik.com/download).
2. Cari bagian **Cloud Hosted Router (CHR)**.
3. Pilih versi RouterOS yang akan digunakan. Proyek BranchLink menggunakan RouterOS 7.24.8.
4. Pilih format image yang sesuai untuk QEMU/GNS3. Untuk penggunaan QEMU, siapkan image disk CHR dalam format yang didukung GNS3, misalnya saya menggunakan RAW Disk, yang mempunyai ekstensi .img.
5. Unduh dan ekstrak arsip jika image masih berada di dalam arsip.
6. Simpan image di folder yang mudah ditemukan.

### Tambahkan CHR ke GNS3

1. Buka GNS3 Desktop.
2. Buka menu **Edit > Preferences**.
3. Masuk ke bagian **QEMU VMs**.
4. Tambahkan QEMU virtual machine baru dan beri nama yang mudah dikenali, misalnya `MikroTik CHR`.
5. Jika disuruh pilih local atau GNS3 VM, pilih GNS3 VM.
6. Pastikan QEMU Binary-nya adalah: *qemu-system-x86_64*.
7. Pilih image CHR yang sudah diunduh.
8. Selesaikan wizard dan pastikan template CHR muncul pada daftar perangkat.
9. Setelah selesai, jangan langsung pakai, tapi konfigurasi lagi. Klik template MikroTik CHR yang baru saja kita buat.
10. Klik tab edit.
11. Di General Settings, atur vCPUs menjadi 2, atau jika tidak kuat, 1 juga cukup.
12. Pergi ke tab network, ganti *Type* menjadi Paravirtualized Network I/o (virtio-net-pci)
13. Klik OK.
14. Apply, lalu OK.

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

**Batas panduan:** Dokumen ini hanya mencakup setup-ing, dan dasar instalasi, bukan masuk ke konfigurasi. Saya sebenarnya ingin untuk melakukan panduan konfigurasi dari nol, tapi karena keterbatasan waktu dan tenaga, serta demi kesehatan mental saya sendiri (Jokes BTW), saya memilih untuk tidak melakukan commit apapun terhadap panduan tersebut. Tapi, ini tidak menutup kemungkinan di masa depan untuk saya bisa melakukan commit panduan konfigurasi dari nol sampai beres.

Terimakasih atas pengertiannya.

BTW, jika pusing dengan arahan di atas, konsultasikan dengan orang berpengalaman atau AI yang bisa diajak ngobrol. Silakan cocokan arahan, dan kirim screenshot kebingungannya dengan orang atau AI-nya dan kirim prompt "Aku bingung di bagian ini, panduan mengatakan "A", tapi aku tidak tahu yang mana/bagaimana."

