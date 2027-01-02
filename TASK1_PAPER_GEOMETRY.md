# TASK 1 — Geometri Kertas dan Gerakan Mencetak

Status: **Tahap 1 sedang berjalan; belum selesai/diterima. Tahap 2 belum dimulai.**

## Repository dan acuan

- Repository: `yogaadiari-sys/Printer-Live`.
- Branch kerja: `m2/task1-grid-canvas2d-clean-20270102`.
- Baseline bersih: `40c493bc9db722150f525aff672908ae596ce8da`.
- Grid acuan pengguna: Library `/PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp`, WEBP RGB 1536×1536.
- Artwork/komposisi statis Run #53 diterima pengguna dan harus dipertahankan; Run #53 bukan referensi gerakan.
- Mekanisme standby/anchor v2 tetap disetujui dan tidak diubah oleh pekerjaan grid kertas.

## Ruang lingkup — dua tahap geometri saja

Task 1 geometri dikerjakan dalam dua tahap besar. Jangan membuat tahap antara, daftar micro-task, atau gate persetujuan tambahan.

### Tahap 1 — Rekonstruksi grid dan pembentukan permukaan kertas

Bentuk satu permukaan kertas 2D yang kontinu dan sesuai grid/perspektif acuan pengguna. Tahap ini mencakup pemisahan layer environment/paper/front-lip, koordinat material, mesh Canvas, kesinambungan segmen kertas, transisi bidang datar ke curl, bagian muka curl, underside yang masuk ke belakang printer, dan occlusion. Gunakan implementasi paling ringan yang tetap menjaga mutu visual; tidak menambah renderer/physics/controller/ticker paralel.

Bukti wajib berupa PNG aktual dari painter aplikasi yang menunjukkan overlay grid terhadap acuan, komposit idle, crop bagian transisi/curl/underside, dan beberapa posisi feed. Periksa sambungan, perubahan lebar, tekstur/pencahayaan, kontinuitas, proporsi, dan bagaimana kertas tertutup bodi. Inspeksi seluruh PNG sebelum menyerahkan kepada pengguna.

### Tahap 2 — Integrasi artwork Run #53 dan verifikasi geometri menyeluruh

Jangan membuat ulang artwork atau layout yang sudah diterima. Gunakan mapping material/mesh yang sama bagi tekstur kertas dan raster artwork Run #53. Periksa komposit idle terhadap hasil statis yang diterima, kemudian tampilkan artwork pada beberapa posisi geometri/feed. Pastikan foto, ornamen, teks, bingkai, proporsi kartu, tekstur, seam, curl, underside, dan occlusion tetap konsisten. Buat paket PNG yang relevan dan perbaiki hasil sampai pengguna menyetujuinya.

Tahap 2 baru dimulai setelah pengguna menerima Tahap 1. Gerakan mencetak baru boleh dimulai setelah pengguna menerima kedua tahap geometri.

## Progres source aktual — 2 Januari 2027

Branch aktif sudah memiliki helper `app/lib/engine/printer_paper_surface_grid.dart`:
- 15 baris × 11 kolom, 165 titik kontrol pada artboard 1536×1536.
- 140 sel dan 840 indeks segitiga.
- Bilinear lookup koordinat material, triangle mesh, outline, dan painter diagnostik.
- Saat ini `buildVertices` hanya menggeser seluruh mesh dengan offset Y seragam. Deformasi transisi/curl/underside belum diterapkan.

GitHub Actions [Run #66](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53226829983) lulus formatter, Flutter analyzer, seluruh Flutter tests, dan ekspor PNG diagnostik. APK dilewati (`BUILD_APK=false`). Artifact `pfp-m2-visual-previews-66` tersedia pada run tersebut.

**Batas penting:** helper mesh belum terhubung ke `PrinterStage`. Stage masih menggambar background gabungan dengan kertas menyatu di dalamnya. Loader archive dan `pubspec.yaml` belum memuat asset environment/paper/front-lip terpisah. Belum ada PNG render dinamis dari painter aktual pada berbagai feed offset. Karena itu Run #66 bukan bukti bahwa permukaan kertas sudah terintegrasi atau diterima secara visual.

Kandidat tiga layer dan preview komposisi statis pernah dibuat lokal, tetapi tidak dikomit, tidak didaftarkan sebagai runtime asset, dan tidak menjadi bukti gerak/feed. Jangan menganggap file lokal itu sebagai source repository; verifikasi ulang kebutuhan dan alignment terhadap aset asli saat mengimplementasikan.

## Ketentuan visual dan teknis

- Grid pada referensi pengguna adalah acuan. Jangan menggantinya dengan grid seragam, model delapan penampang dari branch lama, atau bentuk baru yang tidak mengikuti gambar aktual.
- Kertas harus terus masuk ke belakang printer dan tertutup bodi secara bertahap sampai menghilang. Jangan membalik bagian bawah curl keluar ke sisi depan.
- Lingkungan printer, meja, dan rel tetap diam. Kertas serta artwork yang telah tercetak bergerak bersama saat feed.
- Bibir curl boleh menutupi bagian kartu secara progresif bila occlusion mengikuti kontur kertas; jangan membuat kartu tampak seperti stiker, melayang, menembus, ceper, atau berubah proporsi tidak wajar.
- Pertahankan background resmi, layout Free/Small T1–T6 V3, artwork statis Run #53, serta geometri/anchor mekanisme v2.
- Gunakan satu Flutter Canvas 2D dan satu sistem waktu/renderer yang sudah ada. Jangan membuat renderer, physics engine, controller, atau ticker kedua.
- Kualitas visual tidak boleh dikorbankan demi optimasi yang belum diukur. Hindari kerja ulang per frame dan buktikan performa di HP ketika gate APK/perangkat memang tiba.
- Tahap 1 dan 2 menggunakan PNG-only. Jangan membuat APK dan jangan menggunakan `[device-eval]` pada tahap geometri.
- Jangan mengubah `main`, M1, Task 2/3, M3, atau M4.

## Branch dan percobaan lama

Branch `m2/engine-player-foundation-20270101` berisi percobaan Task 1 yang tidak menjadi basis implementasi bersih. Jangan melanjutkan atau menyalin model delapan penampang maupun solusi yang ditolak dari sana. Run #58 APK/PNG ditolak pengguna; Run #64 gagal analyzer pada branch percobaan lama. Branch bersih sekarang telah divalidasi pada Run #66, tetapi hanya untuk helper grid/tes/preview diagnostik.

## Langkah kerja berikutnya

Teruskan Tahap 1 sebagai satu implementasi koheren: hubungkan layer kertas dan mesh ke painter Canvas 2D aktual, selesaikan proyeksi/kelengkungan/underside serta kontinuitas segmen, dan hasilkan PNG aktual dari beberapa posisi feed. Audit source, aset, tes, dan workflow sebelum satu commit dan satu Actions run. Setelah bukti visual yang benar-benar berasal dari painter tersedia, serahkan untuk penilaian pengguna. Jangan mulai Tahap 2 atau gerakan mencetak lebih awal.
