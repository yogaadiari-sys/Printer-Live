# CURRENT_STATE — PFP Printer Android

Tanggal pembaruan: 2 Januari 2027


## Keputusan terbaru — baseline bersih dan grid final pengguna (2 Januari 2027)

- Branch kerja baru: `m2/task1-grid-canvas2d-clean-20270102`, dibuat langsung dari commit bersih `40c493bc9db722150f525aff672908ae596ce8da`. Perbandingan GitHub menunjukkan branch baru **identik** dengan baseline (0 commit di depan/belakang).
- Branch lama `m2/engine-player-foundation-20270101` berisi 4 commit percobaan Task 1 di atas baseline, termasuk geometri 8 penampang, modifikasi workflow, serta tes terkait. Jangan menambal atau melanjutkan source percobaan itu. Biarkan branch lama sebagai riwayat; implementasi Task 1 yang baru dimulai dari branch bersih.
- Source pada branch bersih belum diubah dan GitHub Actions belum dijalankan. File `printer_paper_surface_geometry.dart` dari percobaan lama tidak ada pada branch bersih.
- Grid pada gambar yang pengguna unggah adalah acuan final. Gunakan grid itu apa adanya; jangan menggantinya dengan overlay/mesh draft buatan asisten dari percobaan sebelumnya. Draft vektor/JSON/preview sebelumnya tidak disetujui sebagai pengganti grid pengguna.
- Permukaan kertas dan seluruh artwork bergerak mengikuti grid tersebut melalui **satu Flutter Canvas 2D**. Tidak boleh menambah renderer 3D, physics engine, controller/Ticker, atau jalur render paralel.
- Arah feed/curl yang benar: kertas terus masuk ke belakang printer dan tertutup bodi secara bertahap sampai menghilang. Tidak ada pembalikan keluar ke sisi depan.
- Hindari tambal-sulam: jangan memperbaiki commit percobaan satu per satu. Lakukan audit baseline bersih, rancang satu implementasi utuh, audit statis dan tes secara menyeluruh, lalu satu commit koheren dan satu validasi PNG-only.

## Status kerja

- Repository resmi: \`yogaadiari-sys/Printer-Live\`.
- \`main\`: M1, tidak disentuh.
- \`m2/task1-grid-canvas2d-clean-20270102\`: branch kerja bersih Task 1 M2; basisnya tepat commit \`40c493bc9db722150f525aff672908ae596ce8da\`.
- \`project-notes\`: dokumentasi proyek.
- M1 selesai; M2 Task 1 Free/Gift Small aktif.
- **Fokus saat ini: geometri kertas, diringkas menjadi dua tahap saja.** Gerakan mencetak baru dimulai setelah keduanya disetujui pengguna.
- Dokumen utama: \`TASK1_PAPER_GEOMETRY.md\`. Jangan memecahnya lagi menjadi tahap perantara atau pekerjaan kecil.

## Dua tahap geometri

1. **Tahap 1 — Rekonstruksi grid dan pembentukan permukaan kertas:** rekonstruksi semua garis/persilangan grid dan perspektif dari gambar pengguna; bentuk bidang datar, transisi, muka curl, underside yang masuk ke dalam; pisahkan layer kertas dari lingkungan; bangun koordinat material, mesh bersama, dan kontinuitas segmen kertas. Tampilkan overlay dan crop untuk diperiksa.
2. **Tahap 2 — Integrasi artwork Run #53 dan verifikasi:** pertahankan artwork yang sudah disetujui, terapkan mapping yang sama pada kertas/artwork, periksa proporsi, sambungan, tekstur, feed/curl, underside, dan occlusion. Buat paket PNG, perbaiki hasil sampai pengguna menyetujui.

Pemisahan layer, rincian mesh, seam, artwork, curl, dan PNG adalah checklist internal di dalam dua tahap tersebut, bukan subtask terpisah.

## Progress Tahap 1 — belum diimplementasikan pada branch bersih

- Ekstraksi 165 titik dan overlay vektor yang dibuat sebelumnya adalah bahan analisis, bukan grid final yang diterima. Jangan memakai paket preview/JSON lama sebagai pengganti gambar grid pengguna.
- Gambar grid asli pengguna tetap menjadi peta visual final; gunakan bentuk dan arah garis pada gambar tersebut secara langsung untuk implementasi Canvas 2D.
- Pekerjaan layer/paper split dan pemetaan Canvas 2D belum dilakukan pada branch bersih.
- Belum ada perubahan source pada branch bersih dan belum ada Actions baru.
- Langkah berikutnya: implementasi ulang geometri kertas secara utuh dari baseline bersih, kemudian hasilkan PNG diagnostik untuk pemeriksaan. Jangan mulai gerakan mencetak.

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
- Model delapan penampang hanya berada pada branch percobaan lama; tidak menjadi bagian branch kerja bersih.
- Run #64 (\`53219021836\`) gagal analyzer di \`printer_paper_surface_geometry.dart:249\`, dua error tipe \`double\` vs \`int?\`. Tes/PNG dilewati; tidak ada APK atau PNG valid.
- Kedua tahap geometri PNG-only, tanpa APK dan tanpa \`[device-eval]\`.
- Sebelum validasi source, audit penuh dan siapkan satu batch koheren, satu commit, satu Actions run. Periksa trigger SHA dan \`VALIDATED_SOURCE_SHA\`. Jangan menjalankan Actions untuk dokumentasi-only atau sebagai alat coba-coba.

## Batas scope

Satu Canvas, satu controller/timebase/Ticker, satu player/decoder, satu audio manager. Jangan mengubah \`main\`, M1, artwork/layout, mekanisme standby/anchor v2, Task 2/3, M3, atau M4. \`commonMsgIdVerified=false\`; Gift LIVE produksi dan auto-print tetap nonaktif. Video pendamping serta efek suara final belum tersedia.

## Langkah berikutnya

Mulai Tahap 1 pada branch \`m2/task1-grid-canvas2d-clean-20270102\` dari baseline bersih. Pakai gambar grid pengguna apa adanya dan Flutter Canvas 2D; kertas harus terus masuk ke belakang hingga tertutup bodi printer. Implementasikan satu batch utuh tanpa tambal-sulam, lalu tampilkan PNG diagnostik. Setelah Tahap 1 disetujui, lanjut Tahap 2 dengan artwork Run #53. Jangan memulai gerakan cetak sebelum keduanya disetujui.
