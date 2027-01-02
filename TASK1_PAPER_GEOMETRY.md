# TASK 1 — Geometri Kertas dan Gerakan Mencetak

Tanggal pembaruan: 2 Januari 2027


## Keputusan terbaru — baseline bersih dan grid final pengguna (2 Januari 2027)

- Branch kerja baru: `m2/task1-grid-canvas2d-clean-20270102`, dibuat langsung dari commit bersih `40c493bc9db722150f525aff672908ae596ce8da`. Perbandingan GitHub menunjukkan branch baru **identik** dengan baseline (0 commit di depan/belakang).
- Branch lama `m2/engine-player-foundation-20270101` berisi 4 commit percobaan Task 1 di atas baseline, termasuk geometri 8 penampang, modifikasi workflow, serta tes terkait. Jangan menambal atau melanjutkan source percobaan itu. Biarkan branch lama sebagai riwayat; implementasi Task 1 yang baru dimulai dari branch bersih.
- Source pada branch bersih belum diubah dan GitHub Actions belum dijalankan. File `printer_paper_surface_geometry.dart` dari percobaan lama tidak ada pada branch bersih.
- Grid pada gambar yang pengguna unggah adalah acuan final. Gunakan grid itu apa adanya; jangan menggantinya dengan overlay/mesh draft buatan asisten dari percobaan sebelumnya. Draft vektor/JSON/preview sebelumnya tidak disetujui sebagai pengganti grid pengguna.
- Permukaan kertas dan seluruh artwork bergerak mengikuti grid tersebut melalui **satu Flutter Canvas 2D**. Tidak boleh menambah renderer 3D, physics engine, controller/Ticker, atau jalur render paralel.
- Arah feed/curl yang benar: kertas terus masuk ke belakang printer dan tertutup bodi secara bertahap sampai menghilang. Tidak ada pembalikan keluar ke sisi depan.
- Hindari tambal-sulam: jangan memperbaiki commit percobaan satu per satu. Lakukan audit baseline bersih, rancang satu implementasi utuh, audit statis dan tes secara menyeluruh, lalu satu commit koheren dan satu validasi PNG-only.

Task 1 Free/Gift Small dikerjakan dalam **dua tahap geometri saja**, kemudian gerakan mencetak baru dimulai setelah kedua tahap itu diterima pengguna.

## Tahap 1 — Rekonstruksi grid dan pembentukan permukaan kertas

Ini adalah prioritas saat ini. Kerjakan sebagai satu rangkaian: rekonstruksi grid, perspektif, layer kertas, mesh, sambungan, transisi, curl, dan underside.

Acuan utama:
- Gambar grid pengguna di Library: `/PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp` (WEBP RGB 1536×1536).
- Baseline bersih: `40c493bc9db722150f525aff672908ae596ce8da`.
- Background printer resmi 1536×1536.
- Grid pengguna adalah acuan visual utama; jangan menggantinya dengan model delapan penampang atau grid seragam yang tidak mengikuti perspektif.
- Arah visual yang dikunci pengguna: grid pada gambar digunakan apa adanya; kertas terus masuk ke belakang printer dan tertutup sampai menghilang. Jangan membuat bagian bawah berbalik keluar.

Pekerjaan dalam satu tahap ini:
- Rekonstruksi seluruh garis horizontal/vertikal, batas kertas, dan titik perpotongannya dari gambar aktual. Pertahankan perubahan jarak grid dan perspektif.
- Bangun bentuk kontinu dari bidang datar ke transisi, bibir depan, muka curl, sampai underside yang berbelok masuk. Semua garis harus tersambung tanpa loncatan.
- Pisahkan layer lingkungan printer/meja/rel yang diam, tekstur kertas, area mulut printer, dan bibir curl. Jangan mengubah latar, pencahayaan, mekanisme standby, atau anchor yang telah disetujui.
- Bentuk koordinat material serta satu mesh permukaan yang mengikuti grid aktual. Data kontrol harus terstruktur dan dapat dilacak; jumlah titik tidak boleh sekadar menyalin percobaan terdahulu.
- Siapkan fungsi pemetaan yang sama untuk kertas, segmen kertas baru dari mulut printer, dan artwork yang akan dipasang pada tahap berikutnya.
- Pastikan batas segmen kertas menyatu tanpa gap, overlap, double edge, ghost edge, transparansi, perubahan lebar, atau perubahan tekstur/pencahayaan.
- Gunakan satu Canvas 2D dan mesh efisien. Jangan menambah renderer, controller/Ticker, player, queue, atau physics engine.

Bukti visual tahap ini:
- Overlay grid hasil rekonstruksi di atas background resmi.
- Perbandingan dengan gambar grid pengguna.
- Crop jelas untuk bidang datar, transisi, bibir, muka curl, dan underside.
- Komposit idle yang tetap cocok dengan background resmi.
- Bagian bawah harus menunjukkan arah masuk ke dalam dengan meyakinkan, sejauh yang didukung referensi.

Jangan mengunci mesh runtime hanya karena angka sudah ditulis ke source. Periksa overlay terlebih dahulu dan tunjukkan kepada pengguna.

## Catatan hasil analisis grid sebelumnya — bukan implementasi yang diterima

- Pernah dibuat ekstraksi kandidat 11 garis vertikal × 15 garis horizontal (165 persilangan / 140 sel), overlay, dan JSON mesh. Hasil turunan asisten tersebut bukan acuan final dan tidak boleh menggantikan gambar grid asli pengguna.
- Pengguna secara eksplisit memilih untuk menggunakan gambar grid yang diunggah apa adanya. Pertahankan bentuk/perspektif grid dari sumber; jangan mengubahnya menjadi grid seragam atau menyimpulkan bentuk berbeda dari overlay draft.
- Klaim lama bahwa referensi tidak menunjukkan lanjutan underside setelah R14 tidak boleh dijadikan batas desain. Arah yang sudah dikunci adalah kertas terus masuk ke belakang printer dan tertutup bodi hingga menghilang.
- Percobaan geometri pada branch lama tidak diteruskan. Branch kerja bersih dibuat dari commit `40c493bc9db722150f525aff672908ae596ce8da`; jangan menambal source atau workflow dari percobaan lama.
- Renderer tetap Flutter Canvas 2D. Tidak membuat renderer 3D atau physics engine. Tahap 1 harus dikerjakan sebagai satu implementasi terintegrasi pada branch bersih.

## Tahap 2 — Integrasi artwork Run #53 dan verifikasi geometri menyeluruh

Tahap ini menggabungkan artwork yang sudah disetujui dengan permukaan baru, lalu memeriksa seluruh hasil kertas/feed/curl sampai pengguna menyetujuinya.

**Artwork Run #53 tidak dibuat ulang.** Run #53 (source `1c76e81c3cde6fbad6103f2888f7cfb4f9922516`) adalah referensi komposisi statis yang diterima, bukan referensi gerakan. Baseline bersih memiliki:
- `PrinterArtworkComposer` yang membuat raster artwork transparan 1536×1536.
- `PrinterStage` yang menggambar background dan raster artwork secara terpisah.

Pertahankan foto, ornamen, font, teks, bingkai, rasio, skala, slot, posisi, dan layout Free/Small T1–T6 V3. Yang diperbaiki adalah cara artwork mengikuti permukaan kertas.

Pekerjaan dan pemeriksaan dalam satu tahap ini:
- Terapkan koordinat material dan mesh yang sama ke kertas serta raster artwork, sehingga titik yang sama selalu menghasilkan posisi yang sama.
- Pastikan komposit idle tetap cocok dengan Run #53.
- Periksa proporsi kartu, avatar, teks, ornamen, bingkai, dan jarak antarkartu pada bidang datar, transisi, dan curl. Tidak boleh ceper, melebar, menyempit aneh, melayang, drift, atau terlihat seperti stiker.
- Periksa kertas lama dan segmen baru di beberapa posisi: tidak boleh ada seam, gap, overlap, lompatan, perubahan lebar, atau beda tekstur/pencahayaan.
- Pastikan underside masuk ke dalam, transisi kontinu, dan bibir curl menutupi kertas/artwork yang masuk ke belakangnya.
- Occlusion sebagian kartu oleh bibir curl secara progresif memang diharapkan. Yang ditolak adalah occlusion tidak mengikuti kontur, artwork menembus bibir, proporsi rusak, atau kartu hilang mendadak.
- Buat satu paket PNG diagnostik: overlay penuh, perbandingan grid referensi, crop underside/curl, komposit idle, artwork pada beberapa posisi geometri/feed, dan detail sambungan segmen.
- Inspeksi seluruh PNG sebelum diserahkan. Catat source SHA dan gunakan background/artwork yang sama.

**Tahap 2 baru selesai setelah pengguna menyetujui bentuk grid, kertas, sambungan, artwork-following, curl, underside, dan occlusion.** Jika ada bagian belum benar, perbaiki sebagai satu rangkaian kerja yang terkait lalu tampilkan ulang bukti visual yang relevan. Tes otomatis atau Actions SUCCESS bukan pengganti persetujuan visual.

## Setelah dua tahap geometri disetujui — gerakan mencetak

Gerakan mencetak Task 1 baru boleh dimulai setelah Tahap 1 dan Tahap 2 diterima pengguna. Perilaku yang sudah dikunci:
- Satu event menyelesaikan satu kartu penuh: foto/ornamen → nama → bingkai.
- Lima sapuan foto/ornamen zig-zag aktif: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan.
- Nama kiri→kanan dengan sedikit stutter, progresif, tanpa gerak mundur acak.
- Bingkai terakhir mengikuti perimeter clockwise.
- Urutan slot acak sekali per lembar; posisi fisik kartu tetap.
- Kertas diam di antara kartu. Setelah semua slot penuh, mekanisme kembali standby, kemudian kertas feed satu kali.
- Satu Canvas, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager.
- Task 2/3, M3, dan M4 tetap di luar cakupan sampai diminta.

## GitHub Actions dan APK

- Kedua tahap geometri adalah PNG-only. Tidak membuat APK dan tidak menggunakan `[device-eval]`.
- Dokumentasi-only tidak memerlukan Actions.
- Selesaikan audit source, test, import, dependency, formatter, workflow, aset, dan output sebelum push.
- Satu batch yang siap → satu commit koheren → satu Actions run.
- Catat trigger SHA dan `VALIDATED_SOURCE_SHA`. Semua tes/PNG harus berasal dari SHA tervalidasi yang sama, termasuk jika formatter membuat commit otomatis.
- Jangan memakai Actions sebagai alat coba-coba atau mengirim commit kecil berturut-turut untuk kesalahan yang bisa ditemukan sebelum push.
- APK baru dipertimbangkan ketika gerakan cetak siap diuji di perangkat dan pengguna siap mengevaluasinya.

## Baseline dan percobaan yang ditolak

- Baseline bersih sebelum implementasi Task 1: `40c493bc9db722150f525aff672908ae596ce8da`.
- Run #53 adalah referensi tampilan statis yang diterima.
- Percobaan Run #63 disimpan pada branch arsip `archive/rejected-m2-task1-attempt-20270102`; jangan digunakan sebagai baseline.
- Model delapan penampang commit `e49d863` / formatter `c7b5dc4` belum disetujui dan bukan geometri final.
- Run #64 (`53219021836`) gagal analyzer pada `printer_paper_surface_geometry.dart:249` karena dua argumen `double` diberikan ke parameter `int?`. Tes/PNG tidak berjalan, APK dilewati. Tidak ada PNG valid dari Run #64.
- Perbaikan lifecycle callback awal engine dari evaluasi Run #58 beserta tes regresinya tetap dipertahankan.

## Untuk chat berikutnya

Baca `START_HERE.md`, `CURRENT_STATE.md`, dan dokumen ini. Periksa HEAD live serta status Actions. Ambil grid dari Library path di atas. Fokus hanya pada Tahap 1 terlebih dahulu; setelah geometri awal benar, lanjut Tahap 2 dengan artwork Run #53 dan verifikasi visual sampai pengguna menyetujui. Jangan membuat daftar subtask tambahan dan jangan mulai gerakan mencetak lebih awal.
