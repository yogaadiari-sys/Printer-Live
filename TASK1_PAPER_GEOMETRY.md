# TASK 1 — Geometri Kertas dan Gerakan Mencetak

Status: **Tahap 1 belum selesai/diterima. Tahap 2 belum dimulai.** Setelah Run #71, implementasi aktif diputuskan untuk dibangun ulang; lihat `TASK1_RECOVERY_PLAN.md`.

## Repository dan acuan

- Repository: `yogaadiari-sys/Printer-Live`.
- Branch Run #71 yang dibekukan: `m2/task1-grid-canvas2d-clean-20270102`, HEAD `826884467a72cf627e6c5b4b949d2344aea39a4d`.
- Checkpoint pre-Run #71 untuk pemulihan: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`; bukan baseline kosong, helper gridnya harus diaudit.
- Baseline pembanding: `40c493bc9db722150f525aff672908ae596ce8da`.
- Grid acuan pengguna: Library `/PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp`, WEBP RGB 1536×1536. Jangan menggantinya dengan grid generik.
- Komposisi statis Run #53 diterima dan harus dipertahankan. Run #53 bukan referensi deformasi/feed.
- Geometri standby/anchor mekanisme v2 tetap diterima dan tidak diubah.

## Dua tahap geometri — tidak boleh ditambah

### Tahap 1 — Rekonstruksi grid dan pembentukan permukaan kertas

Bangun satu permukaan kertas kontinu yang benar-benar berubah bentuk sesuai grid/perspektif acuan. Termasuk layer environment, paper texture, front-lip/occlusion, koordinat material, kontinuitas mesh, transisi datar ke curl, muka curl, underside yang masuk ke belakang body printer, shading, dan occlusion. Metode terpilih adalah satu 2.5D textured mesh pada satu Canvas 2D; lihat `TASK1_RECOVERY_PLAN.md` untuk algoritme, guardrail performa, dan pemulihan branch.

Arah material tidak ambigu: kertas terus bergerak ke belakang printer dan tertutup body sampai menghilang. Tidak ada lengkungan yang kembali keluar di baris grid terakhir.

Bukti wajib berasal dari painter runtime aktual, berupa overlay grid terhadap acuan, komposit idle, crop transisi/curl/underside/occlusion, dan beberapa posisi feed. Inspeksi semua PNG sebelum menyerahkan kepada pengguna.

### Tahap 2 — Integrasi artwork statis Run #53 dan verifikasi

Jangan membuat ulang artwork atau layout. Gunakan mapping material/mesh yang sama untuk tekstur kertas dan raster artwork. Verifikasi komposisi idle, proporsi, foto, ornamen, teks, bingkai, tekstur, sambungan, transisi, curl, underside, dan occlusion melalui PNG dari painter aktual.

Tahap 2 baru dimulai setelah Tahap 1 diterima pengguna. Gerakan mencetak baru boleh dimulai setelah kedua tahap geometri diterima.

## Hasil Run #71 — tidak diterima

- Run #71 Actions SUCCESS untuk formatter/analyzer/30 tes, tetapi preview visual tidak diterima.
- Implementasi menggeser seluruh titik mesh dengan translasi Y seragam; tidak membentuk transisi, curl face, atau underside sebagai permukaan kontinu.
- Pemisahan background menghasilkan clean plate meja sintetis yang belum tervalidasi; front-lip/occlusion menggunakan pendekatan crop yang bukan layer/mask independen mengikuti geometri.
- Artifact `pfp-m2-visual-previews-71`, ID `18453297723`, dipertahankan sebagai bukti kegagalan. Jangan gunakan sebagai referensi desain final atau port implementasinya.
- Tidak ada APK dari Run #71.

## Persyaratan visual/teknis

- Ikuti grid referensi dan pertahankan perspektif/lebar kertas; jangan mengganti dengan mesh seragam yang tidak sesuai.
- Kertas, tekstur, dan artwork nantinya bergerak sebagai satu material. Tidak ada gap, seam, overlap, stretch, atau perubahan lebar.
- Lingkungan printer/meja/rel statis; front-lip/body menutupi kertas sesuai urutan layer dan kontur.
- Underside adalah kelanjutan kertas yang sama, masuk ke belakang printer dan menghilang; jangan diarahkan kembali keluar.
- Pertahankan background resmi, layout Free/Small T1–T6 V3, artwork Run #53, Gift Large+ V2, Dedication V2, serta mekanisme/anchor standby v2.
- Satu Canvas 2D, satu renderer, satu controller/timebase/Ticker. Tanpa engine 3D, physics engine, atau renderer paralel.
- Cache image/texture yang sudah di-decode. Jangan decode, generate bitmap, atau raster ulang artwork pada setiap frame. Jumlah titik mesh harus secukupnya mengikuti acuan.
- Clean plate berasal dari aset nyata dan harus dibandingkan visual; jangan menerima rekonstruksi sintetis meja Run #71 tanpa verifikasi.
- Tidak boleh menyatakan APK ringan/lancar tanpa pengukuran pada perangkat sasaran.

## Gate dan cara kerja

- Tahap 1 dan 2 **PNG-only**. Tidak ada APK dan tidak ada `[device-eval]`.
- Satu batch koheren → audit statis source/import/asset/test/workflow → satu commit → satu Actions run.
- Jangan membuat micro-commit atau Actions berulang untuk masalah yang semestinya ditemukan lewat preflight.
- Inspeksi PNG seluruhnya sebelum meminta persetujuan pengguna. CI SUCCESS tidak menggantikan penerimaan visual.
- Jangan mengubah source `main`, M1, Task 2/3, M3, atau M4 untuk menyelesaikan Task 1.

## Keputusan yang tetap terkunci

- Kertas dan artwork feed menuju belakang printer dan tertutup body sampai hilang; tidak kembali keluar.
- Run #53 hanya mengunci komposisi artwork statis.
- Mekanisme standby v2 tetap disetujui; peta v1 tidak dipakai.
- `commonMsgIdVerified=false`; Gift LIVE dan auto-print tetap fail-closed.
