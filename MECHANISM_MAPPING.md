# PFP Printer — Peta Mekanik Aset v2

Status: **geometri, posisi standby, dan sambungan mekanik v2 DISETUJUI PENGGUNA 31 Desember 2026**. Dokumen ini menggantikan peta v1. Persetujuan ini mencakup anchor, titik sambungan crossbar ke kuping printhead/lubang slider, dan prinsip mekanis pemanjangan batang saat rakitan turun. Persetujuan ini **tidak** mengesahkan lintasan, urutan fase, speed, acceleration, durasi, jeda, travel/batas gerak, atau reveal runtime. Semua parameter tersebut harus dirancang dari nol, dibahas, dan disetujui pengguna sebelum coding.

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
6. Lingkungan printer, meja, dan rel pemandu tetap statis. Gambar latar resmi menjadi komposit posisi awal; selama fase feed, lembar kertas serta artwork kartu yang telah tercetak bergerak bersama menuju curl.

## Hasil pemeriksaan visual v2

- `PFP_Mechanism_Standby_Composite_v2.png`: posisi standby dengan sambungan yang dikoreksi.
- `PFP_Mechanism_Working_Composite_v2.png`: posisi kerja bawah; crossbar memanjang dan kedua ujung tetap tersambung.
- `PFP_Mechanism_Motion_Study_v2.gif`: GIF 65 frame, sekitar 2,13 detik per putaran.
- `PFP_Mechanism_Motion_Study_v2_Contact_Sheet.jpg`: ringkasan beberapa keadaan gerak.

GIF, contact sheet, dan nilai dalam `MECHANISM_MAPPING_v2.json` bagian `motion_study_only` hanya studi ilustratif. Nilai 65 frame, durasi 2130 ms, delta turun, clearance, jumlah/laju sapuan, dan nilai lain di sana **bukan** parameter runtime dan tidak boleh disalin ke aplikasi. Ketebalan batang pada studi 2D dipertahankan konstan sementara panjangnya mengikuti jarak antarlubang slider.

## Batas integrasi

Ini masih studi komposisi gambar, bukan integrasi APK. Saat coding, seluruh komponen akan masuk ke satu renderer Canvas 2D yang sama. Kecepatan final, percepatan, batas lintasan, dan kelancaran di HP harus dikalibrasi di aplikasi. Jangan membuat renderer atau ticker tambahan.

## Addendum pengguna — gerak feed dan posisi akhir curl (2 Januari 2027)

- Peta tambahan pengguna berukuran 1536×1536 menandai zona transisi lengkung sekitar Y=1220–1300 dan kotak oranye `MUKA CURL / LENGKUNG DEPAN` sekitar Y=1300–1436.
- Setelah tergulung, kartu harus berhenti dan diam di dalam kotak oranye `MUKA CURL / LENGKUNG DEPAN`. Batas tertinggi posisi akhir adalah garis oranye atas kotak muka curl (sekitar Y=1300); kartu tidak boleh melewati garis tersebut ke arah atas.
- Kartu wajib mengikuti kontur, perspektif, dan permukaan curl secara realistis. Tidak boleh tampak seperti gambar datar/tempelan, melayang, menembus kertas, terpotong aneh, atau berubah bentuk secara tidak wajar.
- Addendum ini mengganti aturan lama yang menyatakan kertas/curl selalu statis. Geometri, anchor, dan sambungan mekanik empat aset yang sudah disetujui tidak berubah.
- Geometri ini adalah batas visual 2D, bukan ukuran fisik 3D. Radius/kedalaman dan metode deformasi belum ditetapkan; jangan menyalin parameter gerak dari GIF studi mekanisme.

## Addendum kesinambungan — hubungan dengan grid kertas Task 1 (2 Januari 2027)

- Persetujuan peta mekanisme v2 tetap berlaku dan terpisah dari pekerjaan permukaan kertas.
- Grid helper pada branch Task 1 saat ini belum mengubah anchor, posisi standby, atau empat aset mekanik ini.
- Persetujuan mekanisme v2 tidak berarti grid kertas, deformasi curl, feed, maupun occlusion sudah terimplementasi atau diterima. Status implementasi tersebut hanya dicatat di `CURRENT_STATE.md` dan `TASK1_PAPER_GEOMETRY.md`.


## Addendum pemulihan Task 1 — 2 Januari 2027

Peta mekanisme v2 tetap berlaku apa adanya. Persetujuan mekanisme ini tidak membuktikan atau menyetujui geometri kertas/curl Task 1. Implementasi permukaan kertas setelah Run #71 sedang dibangun ulang melalui satu 2.5D textured mesh pada Canvas 2D; lihat `TASK1_RECOVERY_PLAN.md`. Jangan mengubah anchor, asset bounds, posisi standby, atau sambungan v2 ketika memperbaiki geometri kertas.


## Klarifikasi hasil akhir feed kartu — 2 Januari 2027

Geometri mekanisme v2 dan posisi standby tidak berubah. Untuk perilaku feed lembar Free/Small: setelah semua slot dicetak dan rakitan kembali standby, satu feed dilakukan. Kartu terakhir yang dicetak tetap terlihat dan berhenti di kotak oranye muka curl (batas atas sekitar Y=1300). Kartu-kartu sebelumnya yang berada di bawah/di belakang kartu terakhir masuk ke balik body, tertutup progresif, lalu menghilang. Jangan menafsirkan bahwa seluruh lembar atau kartu terakhir ikut hilang. Klarifikasi ini hanya menjelaskan perilaku kartu/feed; tidak mengubah anchor, bounds, atau posisi mekanisme v2.


## Keputusan terbaru — paper-surface-first (2 Januari 2027)

Arah aktif Task 1 adalah **Pendekatan C: geometri dan material permukaan kertas diselesaikan lebih dahulu; artwork ditempatkan kemudian**. Keputusan ini supersedes deskripsi lebih lama yang mengarahkan raster artwork hasil pre-projection untuk diuji pada Tahap 1.

- Branch C aktif: m2/task1-approach-c-paper-surface-first-20270102, HEAD fd22b43388493118bb545e5e60d3a683ae2e9cdc. Fondasi material mesh sudah ada; Run #76 lulus 33 tests. Geometri feed/curl dinamis belum diterima. Status rinci ada di CURRENT_STATE.md.
- Baseline m2/task1-paper-surface-rebuild-20270102 harus tetap di d43810d. Branch B m2/task1-approach-b-artwork-mesh-20270102 pada dd8b0d2 dihentikan/superseded. Actions 53279546557 gagal saat flutter analyze; test dan preview tidak berjalan. Jangan lanjutkan, tambal, atau port B.
- Tahap 1 memakai sistem koordinat material/lokal kertas, mesh/UV kontinu dan tekstur kertas asli dari area kertas pada background resmi. Background tidak diedit. Uji dengan grid/pola diagnostik, tanpa artwork yang sudah diproyeksikan ke artboard.
- Idle mesh wajib menutup tepat area kertas statis, tanpa double-paper, ghost, offset atau seam. Bila area meja yang tadinya tertutup terekspos oleh deformasi, jangan mengarang meja; buktikan kebutuhan layer lingkungan dari aset asli.
- Tahap 2 baru setelah Tahap 1 diterima: masukkan artwork Run #53 pada koordinat material yang sama, tanpa pre-projection ke artboard dan tanpa redraw. Kertas dan artwork dipetakan oleh mesh permukaan yang sama.
- Kartu terakhir tetap terlihat dan berhenti di kotak oranye muka curl, batas atas sekitar Y=1300; kartu sebelumnya menghilang progresif di balik body.
- Satu Canvas, satu controller/timebase/Ticker, cache asset, PNG-only, BUILD_APK=false, tanpa [device-eval]. Jika C gagal, branch C dibekukan dan pendekatan selanjutnya dibuat dari SHA baseline yang sama.


## Status handoff Task 1 — 2 Januari 2027

Peta mekanisme v2 tetap disetujui dan tidak berubah. Paper-surface-first dikerjakan di branch C `m2/task1-approach-c-paper-surface-first-20270102`. Run #76 membuktikan mapping idle awal; material unwrap masih membawa baked-in lighting/shadow dari latar. Langkah berikutnya memisahkan base paper material dari lighting map, bukan mengubah anchor/standby mekanisme v2. Rujuk `CURRENT_STATE.md` dan `TASK1_PAPER_GEOMETRY.md`.
