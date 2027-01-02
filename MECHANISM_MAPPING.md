# PFP Printer — Peta Mekanik Aset v2

Status: **geometri, posisi standby, dan sambungan mekanik v2 DISETUJUI PENGGUNA 31 Desember 2026**. Dokumen ini menggantikan peta v1. Persetujuan ini mencakup anchor, titik sambungan crossbar ke kuping printhead/lubang slider, dan prinsip mekanis pemanjangan batang saat rakitan turun. Persetujuan geometri ini tidak menetapkan lintasan, urutan fase, speed, acceleration, durasi, jeda, travel/batas gerak, atau reveal runtime. Nilai teknis tersebut adalah tanggung jawab tim implementasi: tentukan dari referensi dan pengukuran, audit serta uji; jangan menyalin angka studi GIF. Minta keputusan pengguna hanya bila perilaku produk yang dimaksud memang belum jelas. Pengguna tidak perlu memilih algoritme, koordinat, atau detail parameter teknis.

## Aset sumber

- Latar resmi: `PFP_Printer_Static_Background_With_Paper.png`, 1536×1536, tidak diubah.
- Aset gerak asli, tidak diubah: `01_crossbar.png`, `02_slider_left.png`, `03_slider_right.png`, `04_print_head.png`.
- Susunan standby horizontal mengikuti preview v4 yang telah dikonfirmasi pengguna.
- File v1 salah menentukan posisi batang berdasarkan tepi badan slider. Jangan gunakan peta v1 untuk coding.

## Titik sambungan pada PNG sumber

- Lubang besar bagian dalam slider kiri: `(221.5, 132.5)`.
- Lubang besar bagian dalam slider kanan: `(31.5, 132.5)`.
- Kuping hitam kiri pada printhead: `(37, 87)`.
- Kuping hitam kanan pada printhead: `(438, 87)`.

Garis tengah crossbar harus melewati pusat dua lubang slider dan pusat kedua kuping hitam printhead. Ujung batang masuk ke lubang slider, bukan berhenti di luar badan slider.

## Posisi standby hasil koreksi (kanvas 1536×1536)

| Komponen | X | Y | Lebar | Tinggi |
|---|---:|---:|---:|---:|
| Crossbar | 206 | 215 | 1125 | 41 |
| Slider kiri | 107 | 176 | 113 | 119 |
| Slider kanan | 1318 | 178 | 110 | 115 |
| Printhead | 670 | 200 | 195 | 127 |

Pusat lubang kedua slider berada pada sekitar `(206.3, 235.5)` dan `(1331.7, 235.5)`. Titik tengah kuping printhead berada pada garis Y sekitar `235.76`.

## Aturan gerak yang wajib dipertahankan

1. Crossbar masuk ke lubang besar yang saling menghadap ke dalam pada slider kiri dan kanan.
2. Crossbar terpasang pada dua kuping hitam di sisi printhead; printhead bergerak mendatar di sepanjang batang itu.
3. Crossbar dan kedua slider bergerak bersama di atas rel samping yang merupakan bagian latar statis.
4. Ketika rakitan turun, kedua rel tampak semakin berjauhan karena perspektif. Posisi kedua ujung crossbar harus dihitung ulang dari pusat lubang slider pada setiap frame. Batang harus memanjang saat turun dan memendek saat kembali, sehingga kedua ujung tetap masuk ke lubang.
5. Lampu di bawah printhead mati saat standby dan perjalanan non-cetak; hanya menyala selama sapuan cetak mendatar.
6. Lingkungan printer, meja, rel, background, kertas, dan curl tetap statis. Setelah sheet penuh, hanya artwork kartu ditransformasikan agar tampak menggulung menuju curl.

## Hasil pemeriksaan visual v2

- `PFP_Mechanism_Standby_Composite_v2.png`: posisi standby dengan sambungan yang dikoreksi.
- `PFP_Mechanism_Working_Composite_v2.png`: posisi kerja bawah; crossbar memanjang dan kedua ujung tetap tersambung.
- `PFP_Mechanism_Motion_Study_v2.gif`: GIF 65 frame, sekitar 2,13 detik per putaran.
- `PFP_Mechanism_Motion_Study_v2_Contact_Sheet.jpg`: ringkasan beberapa keadaan gerak.

GIF, contact sheet, dan nilai dalam `MECHANISM_MAPPING_v2.json` bagian `motion_study_only` hanya studi ilustratif. Nilai 65 frame, durasi 2130 ms, delta turun, clearance, jumlah/laju sapuan, dan nilai lain di sana **bukan** parameter runtime dan tidak boleh disalin ke aplikasi. Ketebalan batang pada studi 2D dipertahankan konstan sementara panjangnya mengikuti jarak antarlubang slider.

## Batas integrasi

Ini masih studi komposisi gambar, bukan integrasi APK. Saat coding, seluruh komponen akan masuk ke satu renderer Canvas 2D yang sama. Kecepatan final, percepatan, batas lintasan, dan kelancaran di HP harus dikalibrasi di aplikasi. Jangan membuat renderer atau ticker tambahan.

## Hubungan dengan Task 1 — koreksi whole-sheet 2 Januari 2027
- Peta mekanisme v2, empat aset, anchor, ukuran, posisi standby, dan sambungan crossbar-slider-printhead tetap disetujui tanpa perubahan.
- Kertas/curl pada background, printer, meja, dan rel tetap diam. Fase curl adalah ilusi 2D pada satu komposit raster seluruh artwork lembar; tidak ada gerakan fisik kertas.
- Free/Small menggunakan T1/T2 empat kartu, T3/T4 lima kartu, dan T5/T6 enam kartu. Setelah satu lembar penuh selesai dicetak, semua slot sudah terisi pada posisi V3 yang disetujui.
- Preview enam GIF whole-sheet curl T1–T6 Run #120 (SHA `23a1e20666fec4623f28e6c30221b7e675978985`, artifact `18474209338`) diterima pengguna pada 2 Januari 2027. Penerimaan ini mencakup visual whole-sheet artwork saja; lintasan dan parameter gerak mekanik tetap menjadi tanggung jawab implementasi M2.
- Satu pemetaan permukaan kontinu/global berlaku untuk seluruh raster artwork. Kartu pada posisi/baris atas layout tetap terlihat pada curl; kartu di bawahnya berangsur tertutup/tergulung. Tidak ada aturan khusus kartu/slot terakhir dan tidak ada transformasi per kartu.
- Jangan mengubah ukuran/proporsi kartu secara arbitrer atau membiarkan kartu melayang di dalam printer. Perspektif harus berasal dari pemetaan permukaan yang sama serta mengikuti kontur curl.
- Persetujuan mapping mekanisme tidak menetapkan parameter speed/timing printhead. Status implementasi hanya dicatat di ACTIVE_WORK.md.
