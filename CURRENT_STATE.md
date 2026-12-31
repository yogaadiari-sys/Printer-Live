# CURRENT_STATE — PFP Printer Android

## Ringkasan status

- Proyek: PFP Printer Android.
- Repository: `yogaadiari-sys/Printer-Live`.
- Branch aplikasi: `main`.
- Branch catatan: `project-notes`.
- Tahap: inisialisasi dokumentasi selesai; pembangunan aplikasi belum dimulai.
- Pendekatan: pembangunan baru dari nol, bukan migrasi source code lama.
- Fokus sesi terakhir: menetapkan aturan kesinambungan, metode cetak, arsitektur ringan, dan disiplin GitHub Actions.

## Status repository pada saat catatan ini dibuat

- Repository sebelumnya kosong.
- `main` dibuat hanya dengan `.gitignore` dasar Flutter/Android agar tersedia commit awal untuk membuat branch dokumentasi.
- Empat dokumen proyek disimpan pada `project-notes`.
- Belum ada source Flutter, konfigurasi aplikasi, aset runtime, tes, workflow Actions, atau APK pada repository ini.
- Tidak ada GitHub Actions yang dijalankan untuk membuat catatan ini.

Perbarui bagian ini setelah perubahan repository benar-benar diperiksa. Jangan mengarang commit SHA, run ID, atau status build.

## Pembagian sumber

| Sumber | Isi dan fungsi |
|---|---|
| GitHub `main` | Source code aplikasi, aset runtime yang sudah dipilih, tes, dan konfigurasi build. |
| GitHub `project-notes` | Empat catatan kesinambungan proyek. |
| Dropbox | Artwork master, layer, video referensi, dan aset visual sumber dari pengguna. |

Aset Dropbox belum diperiksa pada tahap inisialisasi catatan ini. Path, nama file, dimensi, dan mapping artwork belum diverifikasi. Jangan mengklaim aset telah tersedia di `main` sebelum benar-benar diimpor dan diperiksa.

## Persyaratan yang sudah disepakati

- Aplikasi harus ringan, stabil, dan realistis secara visual.
- Satu queue, satu consumer, satu alur Canvas renderer, satu controller/timebase, satu ticker.
- Artwork dipersiapkan menjadi raster siap gambar sebelum animasi; jangan decode/compose ulang setiap frame.
- Bingkai wajib berasal dari piksel artwork asli, bukan stroke buatan atau ketebalan tebakan.
- Printhead, area reveal, ornamen, dan bingkai harus sinkron.
- Efek cetak berasal dari area nozzle/inner printhead yang benar.
- Kertas keluar dari mulut printer dan curl tersambung tanpa seam, transparansi tak sengaja, overlap, atau beda lebar.
- Gift Large+ memerlukan sapuan natural untuk area tambahan di bawah frame.
- Dedication memiliki urutan teks tersendiri tetapi memakai timebase/renderer yang sama.
- Kecepatan sapuan SCAN Run #63/64 menjadi acuan kalibrasi; geometri/lintasan lama tidak otomatis dipertahankan.
- Prinsip sambungan kertas crop-based yang diterima pada Run #179 boleh menjadi acuan perilaku, bukan kode.
- Setiap run visual wajib menghasilkan GIF.
- APK diberikan langsung ketika diperlukan untuk uji perangkat atau diminta pengguna.
- GitHub Actions harus digunakan secara hemat dan bukan untuk eksperimen.

Detail dan kriteria lengkap berada di `SPEC.md`. Keputusan lama yang tidak boleh diulang berada di `DECISION_LOG.md`.

## Pekerjaan aktif

**Belum ada implementasi aplikasi yang aktif.** Langkah berikutnya adalah pekerjaan persiapan aset dan spesifikasi visual yang faktual:

1. Inventarisasi aset Dropbox dengan memeriksa folder, daftar file, metadata, dan preview yang relevan. Hindari mengunduh seluruh arsip bila tidak diperlukan.
2. Identifikasi artwork master dan layer untuk Free Classic, Small Rose, Small Ribbon, Gift Small, Gift Large+, serta dedication.
3. Identifikasi video/referensi gerakan printer, kertas, printhead, dan curl. Tandai mana yang merupakan referensi yang diterima.
4. Buat mapping aset ke setiap template: file sumber, dimensi, alpha, artboard, posisi layer, dan urutan komposisi.
5. Setelah sumber visual jelas, buat fondasi Flutter minimal di `main` dan implementasikan pipeline Canvas 2D yang paling sederhana.
6. Buat GIF preview untuk evaluasi gerakan sebelum meminta pengguna menguji APK. Build APK saat siap untuk evaluasi perangkat.

Jangan memulai dengan menulis simulasi fisika, shader, renderer tambahan, atau workflow CI kompleks.

## Gerbang sebelum perubahan kode besar

Sebelum implementasi yang memengaruhi visual cetak:

- Pastikan file master yang benar telah diidentifikasi.
- Pastikan bingkai tidak digambar dua kali.
- Pastikan dimensi dan transformasi bersumber dari artwork/layout.
- Tentukan bukti visual yang akan menunjukkan perubahan berhasil.
- Tentukan tes yang relevan dan apakah CI memang diperlukan.

Jika salah satu sumber belum tersedia, lanjutkan inspeksi atau jelaskan blocker; jangan mengisi kekosongan dengan angka tebakan.

## Status pengujian dan rilis

- Formatter: belum dijalankan karena source belum ada.
- Analyzer: belum dijalankan karena source belum ada.
- Unit/integration test: belum ada.
- GIF proyek baru: belum ada.
- APK proyek baru: belum ada.
- GitHub Actions: belum ada workflow aplikasi dan tidak dijalankan untuk dokumentasi.

## Aturan memperbarui status

Setiap chat yang membuat kemajuan nyata harus memperbarui file ini sebelum menyerahkan pekerjaan:
- branch dan commit yang benar-benar berubah;
- file/fungsi utama yang dibuat atau diubah;
- tes yang benar-benar dijalankan beserta hasilnya;
- tautan/path GIF dan APK yang sudah diverifikasi;
- status diterima, ditolak, atau belum dinilai;
- satu langkah berikutnya yang paling berguna.

Jangan menyalin seluruh riwayat chat. Catat hanya keadaan yang dibutuhkan chat berikutnya untuk langsung bekerja.


---

## Pembaruan roadmap dan aturan bisnis — 31 Desember 2026

Bagian ini adalah snapshot terbaru dan mengesampingkan pernyataan status yang lebih lama bila ada perbedaan.

### Roadmap resmi pembangunan ulang

Enam milestone berurutan:
1. M1 — Fondasi proyek dan penguncian kebutuhan.
2. M2 — Mesin cetak dan hasil visual inti.
3. M3 — Sistem gift, coin, dan prioritas antrean.
4. M4 — Integrasi alur aplikasi secara utuh.
5. M5 — Validasi menyeluruh dan optimasi.
6. M6 — APK final dan kesiapan rilis.

Status saat ini:
- M1: **belum dimulai**. Repository dan catatan sudah disiapkan, tetapi fondasi Flutter, inventaris aset, kontrak data, dan konfigurasi build aplikasi belum selesai.
- M2–M6: **belum dimulai**.
- Pembuatan empat catatan GitHub adalah persiapan proyek, bukan penyelesaian M1.

Jangan mengubah status milestone hanya karena file dokumentasi dibuat. Gerbang tiap milestone berada di `SPEC.md`.

### Aturan bisnis antrean/gift yang sudah tercatat

- Gift dengan nilai/kelas lebih besar harus didahulukan daripada gift lebih kecil yang masih menunggu.
- Tetap hanya satu queue dan satu consumer.
- Prioritas diterapkan pada job yang menunggu; aturan default yang diusulkan tidak memotong job yang sedang dicetak.
- FIFO direkomendasikan untuk gift dengan prioritas sama.
- Event duplikat tidak boleh menghasilkan cetakan ganda.
- Threshold coin harus berbentuk tabel konfigurasi yang teruji, bukan magic number.
- Nilai threshold, mapping gift ke profil kartu, mode akumulasi coin, dan aturan kuantitas masih belum terverifikasi. Jangan mengarangnya atau mengaktifkan mapping produksi sebelum ada sumber yang benar.

### Pekerjaan aktif berikutnya — M1

1. Inventarisasi Dropbox secara terarah: daftar file/folder, metadata, preview, dan pilih hanya artwork/video yang diperlukan.
2. Catat master artwork, dimensinya, layer, mapping template, dan sumber frame asli.
3. Pastikan definisi gift, ambang koin, jenis kartu, dan perilaku kuantitas dari sumber terdahulu atau ketentuan pengguna. Jika tidak ditemukan, tandai sebagai pertanyaan bisnis yang benar-benar diperlukan sebelum M3.
4. Buat fondasi Flutter minimal dan kontrak data yang telah dapat dipastikan.
5. Siapkan tes lokal; jangan membuat workflow Actions sebelum ada kebutuhan CI yang nyata.

Jangan mulai implementasi animasi penuh atau integrasi event sebelum dependensi M1 yang relevan selesai.

### Aturan skala pekerjaan

- Jangan membagi milestone menjadi banyak task administratif.
- Kelompokkan komponen yang saling bergantung menjadi satu implementasi utuh.
- Selesaikan dan verifikasi satu milestone sebelum menggeser fokus ke milestone berikutnya.
- Update status cukup sekali pada kemajuan bermakna atau penutupan milestone, bukan setelah tiap file/fungsi.
