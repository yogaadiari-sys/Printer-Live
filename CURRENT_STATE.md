# CURRENT_STATE — PFP Printer Android

Tanggal pembaruan: 2 Januari 2027

## Status utama

- Repository: `yogaadiari-sys/Printer-Live`.
- M1 selesai. M2 Task 1 Free/Gift Small aktif.
- Tahap 1 geometri kertas **belum selesai dan belum diterima pengguna**. Tahap 2 artwork belum dimulai. Gerakan mencetak belum dimulai.
- Status pemulihan setelah Run #71: keputusan sudah disetujui pengguna dan dicatat di `TASK1_RECOVERY_PLAN.md`; branch pemulihan baru belum dibuat.
- Branch `main` tidak berubah pada source aplikasi selama Run #67–#71.

## Branch dan checkpoint — diverifikasi 2 Januari 2027

| Branch/ref | HEAD / SHA | Status |
|---|---|---|
| `main` | `f32b37aca6b1b616ad2e575b2c61530b91cb8288` (README-only docs commit) | Source aplikasi M1 tetap identik dengan tree `af425987886ab975c95d4b1d1b9694a16dcd0b08`; jangan ubah source aplikasi. |
| `project-notes` | Periksa live HEAD | Branch dokumentasi. |
| `m2/task1-grid-canvas2d-clean-20270102` | `826884467a72cf627e6c5b4b949d2344aea39a4d` | Berisi implementasi Run #71 yang tidak diterima secara visual. Bekukan; jangan tambal atau lanjutkan. |
| Checkpoint pre-Run #71 | `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65` | Titik pemulihan terpilih; helper grid/tes Run #66 perlu diaudit. |
| Baseline pembanding | `40c493bc9db722150f525aff672908ae596ce8da` | Leluhur dua commit dari checkpoint; tanpa helper grid Run #66. |
| `archive/rejected-m2-task1-attempt-20270102` | `4d6e884303bc26dde3867d6463d2ea55daeb7c33` | Arsip percobaan terdahulu; berbeda dari branch Run #71. |
| `m2/engine-player-foundation-20270101` | `cd5f5d52ddc61222b4ab3a819a1d17c8b797eb9e` | Percobaan lama; jangan port implementasinya. |

## Run #71 — status teknis dan visual terpisah

- Workflow run ID `53267999723`, [GitHub Actions Run #71](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53267999723).
- Source commit pemicu: `398a683bcdf719bf48252d25279b4309da4028`.
- Hasil Actions: **SUCCESS** — formatter, analyzer, dan 30 Flutter tests lulus.
- Sesudah run, workflow membuat auto-sync commit `826884467a72cf627e6c5b4b949d2344aea39a4d`; itulah HEAD branch saat ini.
- Artifact: `pfp-m2-visual-previews-71`, ID `18453297723`, 32 PNG, ZIP sekitar 31,7 MB. Artifact dipakai dan seluruh preview penting telah diperiksa.
- Visual **tidak diterima**. Mesh menggeser semua titik secara seragam, bukan mendeformasi permukaan menjadi transisi/curl/underside. Preview hanya menunjukkan pergeseran kertas dan occlusion, bukan permukaan kontinu yang benar-benar masuk ke belakang body.
- Layer hasil Run #71 juga belum dianggap final: clean plate meja dibuat dengan rekonstruksi sintetis yang belum terbukti menyatu, sementara front-lip/occlusion masih didekati dengan crop, bukan layer/mask independen yang mengikuti geometri.
- `BUILD_APK=false`; tidak ada APK dan tidak ada tes performa pada perangkat.

**Makna:** Run #71 lulus pemeriksaan kode/tes, tetapi gagal sebagai bukti geometri visual Tahap 1. Jangan menganggap Actions SUCCESS sebagai persetujuan visual.

## Titik pemulihan

- Pilihan yang disetujui: mulai ulang Task 1 pada branch baru dari `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`, bukan menambal HEAD Run #71.
- SHA `d43810d` merupakan checkpoint tepat sebelum Run #71, bukan baseline kosong. Perbandingan terhadap `40c493b` menunjukkan dua commit pre-Run #71: helper measured grid/tes pada `a53783f` dan auto-format/build-input sync pada `d43810d`.
- Helper 15×11 pada checkpoint hanya kandidat data pengukuran. Audit terhadap file grid referensi pengguna sebelum reuse. Jika pengukurannya keliru, bangun ulang dari data acuan; gunakan `40c493b` sebagai pembanding, bukan memaksa mempertahankan helper yang salah.
- Branch baru yang direncanakan: `m2/task1-paper-surface-rebuild-20270102`. Belum dibuat oleh pembaruan dokumentasi ini.
- Biarkan branch Run #71 pada HEAD `8268844` untuk rekam jejak. Jangan force-reset atau menghapus branch.

## Metode implementasi yang dipilih

Gunakan satu 2.5D textured mesh di dalam Canvas 2D yang sama. Pemetaan koordinat material harus kontinu; posisi node mesh berubah secara nonlinier mengikuti bidang datar → transisi (sekitar Y=1220–1300) → curl face (sekitar Y=1300–1436) → underside masuk ke belakang printer. Seluruh lembar tetap kontinu dan tertutup body hingga hilang; jangan membalikkan kertas keluar di baris terakhir.

Tidak boleh menambah engine 3D, physics engine penuh, renderer/controller/timebase/Ticker kedua. Load/decode texture satu kali dan cache; jangan membuat bitmap/texture baru atau mengomposisi ulang artwork setiap frame. Hindari blur/saveLayer/allocations mahal yang tidak diperlukan. Gunakan titik mesh secukupnya; 15×11 bukan angka final wajib sebelum dicocokkan dengan grid asli.

Run #71 menggunakan rekonstruksi sintetis meja yang belum tervalidasi. Clean plate harus diturunkan dari aset nyata dan diperiksa terhadap seam/tekstur/cahaya. Front-lip/body occlusion harus dapat dikontrol sebagai layer/mask yang benar, bukan crop tetap yang tidak mengikuti bentuk.

## Dua tahap geometri yang tetap berlaku

1. **Tahap 1:** rekonstruksi grid dan pembentukan permukaan kontinu, termasuk layer environment/paper/front-lip, material mapping, transisi, curl face, underside, dan occlusion. PNG aktual dari painter runtime wajib.
2. **Tahap 2:** integrasi artwork statis Run #53 tanpa menggambar ulang; gunakan mapping yang sama dan verifikasi artwork/paper pada beberapa posisi feed.

Tahap 2 baru dimulai setelah Tahap 1 diterima. Gerakan mencetak baru dimulai setelah kedua tahap diterima.

## Satu langkah berikutnya

Lakukan audit read-only terhadap `d43810d`, `8268844`, grid reference, helper, sumber gambar, assets, tests, dan workflow. Tentukan bagian checkpoint yang benar-benar dapat dipertahankan. Setelah audit, buat branch pemulihan baru dari `d43810d` bila helper/data valid, atau gunakan `40c493b` sebagai titik dasar jika tidak. Implementasikan Tahap 1 sebagai satu batch koheren, audit semua sumber kesalahan yang dapat ditemukan sebelum commit, lalu satu Actions run. Jangan mulai Tahap 2, gerakan mencetak, APK, atau ubah `main`.
