# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android.

- Repository: https://github.com/yogaadiari-sys/Printer-Live
- Branch aplikasi utama: \`main\`
- Branch M2: \`m2/engine-player-foundation-20270101\`
- Branch dokumentasi: \`project-notes\`
- Status: **M1 selesai; M2 aktif dan terpisah dari main.**

## Task 1 — geometri kertas terlebih dahulu

Geometri kertas diringkas menjadi **dua tahap pengerjaan saja**:

1. **Rekonstruksi grid dan pembentukan permukaan kertas:** grid pengguna, perspektif, pemisahan layer, mesh bersama, sambungan segmen, transisi, curl, dan underside yang masuk ke dalam.
2. **Integrasi artwork dan verifikasi:** pertahankan artwork Run #53 tanpa membuat ulang, terapkan mapping yang sama pada kertas/artwork, periksa sambungan, proporsi, curl, occlusion, dan iterasi PNG sampai pengguna menyetujui hasil.

Gerakan mencetak baru dimulai setelah kedua tahap geometri diterima. Checklist rinci pada [TASK1_PAPER_GEOMETRY.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_PAPER_GEOMETRY.md) bukan subtask tambahan.

## Acuan tetap

- Baseline bersih: \`40c493bc9db722150f525aff672908ae596ce8da\`.
- Run #53, source \`1c76e81c3cde6fbad6103f2888f7cfb4f9922516\`, adalah referensi komposisi statis yang diterima.
- Artwork Run #53 dipertahankan; \`PrinterArtworkComposer\` menyiapkan raster transparan terpisah dari background yang digambar \`PrinterStage\`.
- Grid utama pengguna tersimpan di Library: \`/PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp\`, WEBP RGB 1536×1536.
- Percobaan grid delapan penampang commit \`e49d863\` / formatter \`c7b5dc4\` belum disetujui.
- Run #63 diarsipkan pada branch \`archive/rejected-m2-task1-attempt-20270102\`.

## Validasi dan batas scope

Dua tahap geometri menggunakan PNG-only, tanpa APK dan tanpa \`[device-eval]\`. Run #64 gagal analyzer sebelum test/PNG, sehingga tidak ada PNG valid dari run itu. Satu batch source wajib diaudit penuh, di-commit secara koheren, lalu satu Actions run menggunakan \`VALIDATED_SOURCE_SHA\` yang sama.

Pertahankan satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager. Layout Free/Small T1–T6 V3, Large+ V2, Dedication V2, background resmi, serta geometri standby/anchor mekanisme v2 tidak diubah. Task 2/3, M3, M4, dan branch \`main\` tidak disentuh.
