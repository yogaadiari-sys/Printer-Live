# PFP Printer — Peta Mekanik Aset v2

Status: **komposisi dan sambungan mekanik v2 DISETUJUI PENGGUNA 31 Desember 2026**. Dokumen ini menggantikan peta v1. Posisi standby, titik sambungan crossbar pada kuping printhead dan lubang slider, serta prinsip pemanjangan batang saat rakitan turun sudah diterima. Kecepatan/percepatan final dan batas gerak runtime tetap dikalibrasi dalam APK.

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
6. Latar, rel, kertas dan curl tetap statis.

## Hasil pemeriksaan visual v2
- `PFP_Mechanism_Standby_Composite_v2.png`: posisi standby dengan sambungan yang dikoreksi.
- `PFP_Mechanism_Working_Composite_v2.png`: posisi kerja bawah; crossbar memanjang dan kedua ujung tetap tersambung.
- `PFP_Mechanism_Motion_Study_v2.gif`: GIF 65 frame, sekitar 2,13 detik per putaran. Versi pertama 6 detik; GIF v2 sekitar 2,8 kali lebih cepat.
- `PFP_Mechanism_Motion_Study_v2_Contact_Sheet.jpg`: ringkasan beberapa keadaan gerak.

Durasi GIF dan jarak turun pada studi ini hanya untuk pemeriksaan hubungan mekanik, bukan angka final APK. Ketebalan batang ditahan tetap pada studi 2D ini, sementara panjangnya mengikuti jarak antar-lubang slider.

## Batas integrasi
Ini masih studi komposisi gambar, bukan integrasi APK. Saat coding, seluruh komponen akan masuk ke satu renderer Canvas 2D yang sama. Kecepatan final, percepatan, batas lintasan, dan kelancaran di HP harus dikalibrasi di aplikasi. Jangan membuat renderer atau ticker tambahan.