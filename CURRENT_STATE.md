# CURRENT_STATE — PFP Printer Android

Tanggal pembaruan: 2 Januari 2027

## Status kerja

- Repository resmi: \`yogaadiari-sys/Printer-Live\`.
- \`main\`: M1, tidak disentuh.
- \`m2/engine-player-foundation-20270101\`: branch Task 1 M2.
- \`project-notes\`: dokumentasi proyek.
- M1 selesai; M2 Task 1 Free/Gift Small aktif.
- **Fokus saat ini: geometri kertas, diringkas menjadi dua tahap saja.** Gerakan mencetak baru dimulai setelah keduanya disetujui pengguna.
- Dokumen utama: \`TASK1_PAPER_GEOMETRY.md\`. Jangan memecahnya lagi menjadi tahap perantara atau pekerjaan kecil.

## Dua tahap geometri

1. **Tahap 1 — Rekonstruksi grid dan pembentukan permukaan kertas:** rekonstruksi semua garis/persilangan grid dan perspektif dari gambar pengguna; bentuk bidang datar, transisi, muka curl, underside yang masuk ke dalam; pisahkan layer kertas dari lingkungan; bangun koordinat material, mesh bersama, dan kontinuitas segmen kertas. Tampilkan overlay dan crop untuk diperiksa.
2. **Tahap 2 — Integrasi artwork Run #53 dan verifikasi:** pertahankan artwork yang sudah disetujui, terapkan mapping yang sama pada kertas/artwork, periksa proporsi, sambungan, tekstur, feed/curl, underside, dan occlusion. Buat paket PNG, perbaiki hasil sampai pengguna menyetujui.

Pemisahan layer, rincian mesh, seam, artwork, curl, dan PNG adalah checklist internal di dalam dua tahap tersebut, bukan subtask terpisah.

## Progress Tahap 1 — draft grid hasil ekstraksi (2 Januari 2027)

- Kandidat grid dari gambar pengguna: 11 garis vertikal × 15 garis horizontal, 165 titik kontrol, 140 sel. Jarak dan perspektif mengikuti referensi; bukan grid seragam.
- Overlay vektor dibandingkan dengan sumber; garis pusat umumnya berada dalam sekitar 1 px. Perimeter grid mengikuti tepi kertas pada background resmi dalam maksimum 2 px pada 12 baris yang diperiksa.
- Baris paling bawah yang terlihat adalah R14 sekitar Y=1436,47. Referensi tidak menggambar permukaan yang kembali berbelok di bawah/belakang sesudah batas itu. Underside yang lebih menjorok ke dalam masih belum diselesaikan.
- Aset transparan v4 hanya menyediakan mekanisme printer, bukan layer kertas/background bersih. Pemisahan layer belum dilakukan.
- Hasil PNG/JSON review dibuat dalam paket `task1_stage1_grid_review_bundle.zip` pada chat ini. Koordinat masih draft 2D, belum untuk runtime.
- Belum ada perubahan source aplikasi atau Actions. Langkah berikutnya tetap pemeriksaan overlay dan penyelesaian bentuk underside, bukan gerakan mencetak.

## Referensi dan batas yang dipertahankan

- Baseline bersih: \`40c493bc9db722150f525aff672908ae596ce8da\`.
- Run #53, source \`1c76e81c3cde6fbad6103f2888f7cfb4f9922516\`, diterima untuk komposisi statis saja.
- Grid utama pengguna tersimpan di Library: \`/PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp\`, WEBP RGB 1536×1536.
- Pengguna menduga bagian bawah curl mungkin perlu lebih menjorok ke dalam. Belum ada angka kedalaman yang disetujui; tunjukkan lewat overlay.
- Artwork Run #53 dipertahankan, tidak dibuat ulang. Baseline memisahkan raster transparan \`PrinterArtworkComposer\` dari background yang digambar \`PrinterStage\`.
- Background resmi, layout Free/Small T1–T6 V3, Large+ V2, Dedication V2, geometri standby/anchor mekanisme v2 tetap dipertahankan.
- Perbaikan lifecycle callback awal engine dan tes regresi dari evaluasi Run #58 tetap dipertahankan.

## Setelah dua tahap geometri — gerakan mencetak

Gerakan baru dikerjakan setelah pengguna menyetujui geometri. Perilaku cetak yang sudah dikunci tetap di \`M2_MOTION_DESIGN.md\`: satu event satu kartu tuntas, lima sapuan zig-zag aktif, nama kiri→kanan dengan sedikit stutter, bingkai clockwise, slot acak sekali per lembar, kertas tidak feed antar-kartu, return standby sebelum satu feed setelah lembar penuh.

## Riwayat source dan Actions

- M2 README terakhir diperbarui pada commit \`edc4cff2b64d19ecfe4b8ce5a8f182d81e7c8e1d\`; cek HEAD live sebelum bekerja.
- Percobaan Run #63 disimpan pada branch arsip \`archive/rejected-m2-task1-attempt-20270102\`, bukan baseline.
- Source masih memuat model delapan penampang yang belum disetujui.
- Run #64 (\`53219021836\`) gagal analyzer di \`printer_paper_surface_geometry.dart:249\`, dua error tipe \`double\` vs \`int?\`. Tes/PNG dilewati; tidak ada APK atau PNG valid.
- Kedua tahap geometri PNG-only, tanpa APK dan tanpa \`[device-eval]\`.
- Sebelum validasi source, audit penuh dan siapkan satu batch koheren, satu commit, satu Actions run. Periksa trigger SHA dan \`VALIDATED_SOURCE_SHA\`. Jangan menjalankan Actions untuk dokumentasi-only atau sebagai alat coba-coba.

## Batas scope

Satu Canvas, satu controller/timebase/Ticker, satu player/decoder, satu audio manager. Jangan mengubah \`main\`, M1, artwork/layout, mekanisme standby/anchor v2, Task 2/3, M3, atau M4. \`commonMsgIdVerified=false\`; Gift LIVE produksi dan auto-print tetap nonaktif. Video pendamping serta efek suara final belum tersedia.

## Langkah berikutnya

Mulai Tahap 1 dari grid Library. Tampilkan overlay dan underside untuk diperiksa sebelum mengunci geometri. Sesudah bentuk kertas benar, lakukan Tahap 2 dengan artwork Run #53 dan PNG diagnostik lengkap sampai pengguna menyetujui. Jangan memulai gerakan cetak sebelum itu.
