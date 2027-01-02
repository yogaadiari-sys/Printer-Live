# TASK 1 — Rencana Pemulihan Implementasi Geometri Kertas

Tanggal keputusan: 2 Januari 2027

Dokumen ini adalah instruksi implementasi aktif setelah pemeriksaan visual GitHub Actions Run #71. Ikuti dokumen ini bersama `START_HERE.md`, `CURRENT_STATE.md`, `TASK1_PAPER_GEOMETRY.md`, `SPEC.md`, dan `DECISION_LOG.md`. Bila ringkasan chat bertentangan dengan repository, repository yang berlaku.

## 1. Keputusan yang sudah disetujui pengguna

- Preview Run #71 sudah diperiksa. **Hasil visual Tahap 1 tidak diterima** dan tidak boleh dianggap sebagai fondasi implementasi final.
- Penyebab teknis utamanya: implementasi mesh memindahkan seluruh titik dengan translasi Y seragam. Itu bukan deformasi permukaan kertas dan tidak dapat membentuk transisi, muka curl, serta underside secara benar.
- Metode yang dipilih untuk pembangunan ulang adalah **2.5D textured mesh pada satu Flutter Canvas 2D**: titik mesh dipetakan secara nonlinier dari koordinat material kertas ke koordinat layar agar satu lembar yang kontinu berubah dari bidang datar, melewati transisi/curl, lalu masuk ke balik body printer.
- Ini bukan keputusan untuk menambah engine 3D atau simulasi fisika. Pertahankan satu renderer, satu sistem waktu/controller/Ticker yang sudah ada, dan hindari jalur render paralel.
- Pengguna menyetujui strategi pemulihan dari checkpoint sebelum Run #71, bukan menambal implementasi Run #71. Jangan mengubah atau force-reset branch lama; simpan riwayatnya.

## 2. Peta repository dan checkpoint yang terverifikasi

Repository resmi: `yogaadiari-sys/Printer-Live`.

| Ref | SHA | Makna dan aturan |
|---|---|---|
| `main` | `f32b37aca6b1b616ad2e575b2c61530b91cb8288` (README-only docs commit) | Source aplikasi M1 tetap identik dengan tree `af425987886ab975c95d4b1d1b9694a16dcd0b08`; jangan ubah source aplikasi. |
| `project-notes` | verifikasi HEAD live | Branch seluruh catatan proyek. |
| `m2/task1-grid-canvas2d-clean-20270102` | `826884467a72cf627e6c5b4b949d2344aea39a4d` | Branch implementasi yang berisi perubahan Run #67–#71. Bekukan sebagai rekam jejak hasil yang ditolak; jangan menambah perbaikan di atasnya. |
| Checkpoint pre-Run #71 | `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65` | Titik pemulihan yang dipilih. Ini bukan baseline kosong: berisi helper grid 15×11 dan tes diagnostik dari Run #66. Audit helper dan pengukurannya sebelum dipakai ulang. |
| Baseline sebelum helper grid | `40c493bc9db722150f525aff672908ae596ce8da` | Leluhur `d43810d`; gunakan sebagai pembanding atau titik dasar alternatif bila helper grid pre-Run #71 ternyata tidak sesuai acuan. |

Rincian Run #71:

- Workflow Run #71: ID `53267999723`; validasi source commit `398a683bcdf719bf48252d25279b4309da4028`; hasil Actions **SUCCESS** untuk formatter, analyzer, dan 30 tes Flutter.
- Workflow menyinkronkan formatting/build inputs setelah run melalui commit `826884467a72cf627e6c5b4b949d2344aea39a4d`; itulah HEAD branch saat ini.
- Artifact preview: `pfp-m2-visual-previews-71`, artifact ID `18453297723`, 32 PNG (termasuk contact sheet), ZIP sekitar 31,7 MB. Artifact dipakai sebagai bukti kegagalan visual, bukan referensi desain yang disetujui.
- `BUILD_APK=false`; tidak ada APK dan tidak ada pengukuran performa perangkat dari Run #71.
- PASS CI hanya membuktikan pemeriksaan kode/tes lolos. Itu bukan penerimaan visual Tahap 1.

Branch `archive/rejected-m2-task1-attempt-20270102` (HEAD `4d6e884303bc26dde3867d6463d2ea55daeb7c33`) merupakan arsip percobaan yang lebih lama dan berbeda dari branch Run #71. Branch `m2/engine-player-foundation-20270101` juga merupakan percobaan terdahulu. Jangan cherry-pick atau menyalin model geometri/implementasi dari kedua branch tersebut.

## 3. Cara memulai ulang tanpa tambal sulam

1. Mulai dengan audit **read-only** terhadap HEAD live, workflow, source, tes, asset archive, dan hasil Run #71. Bandingkan `d43810d` dengan `8268844` agar batas perubahan yang ditolak terlihat jelas.
2. Periksa helper grid dan 15×11 measured points pada `d43810d` terhadap file referensi pengguna `/PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp` (1536×1536). Jangan mengasumsikan helper benar hanya karena pernah lulus tes.
3. Setelah audit memastikan checkpoint masih sesuai, buat branch implementasi baru dari SHA `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65` dengan nama yang disarankan: `m2/task1-paper-surface-rebuild-20270102`. Pastikan nama branch belum ada sebelum membuatnya.
4. Biarkan `m2/task1-grid-canvas2d-clean-20270102` pada HEAD `8268844` sebagai rekam jejak Run #71. Jangan force-push, reset, atau menambahkan commit perbaikan ke sana.
5. Pakai baseline `40c493b` sebagai pembanding. Jika audit membuktikan helper pada `d43810d` tidak konsisten dengan grid asli, jangan mempertahankannya hanya demi menghemat pekerjaan; ambil data grid yang benar dari aset acuan dan bangun ulang pada branch pemulihan.
6. Jangan port code dari branch arsip/eksperimen. Yang boleh dipakai adalah keputusan produk/aset yang memang telah disetujui dan diverifikasi, bukan implementasi yang gagal.

Branch baru belum dibuat oleh pembaruan dokumentasi ini. Pembuatan branch dan audit sumber menjadi pekerjaan awal chat lanjutan.

## 4. Metode implementasi yang dipilih

Gunakan satu **2.5D textured mesh** pada painter Canvas 2D yang sudah ada. Mesh merepresentasikan satu lembar kertas kontinu; bukan beberapa gambar kertas yang digeser dan bukan beberapa renderer yang saling menumpuk.

- Pertahankan koordinat material (UV) yang kontinu pada lembar. Untuk setiap posisi feed, hitung posisi layar tiap node mesh berdasarkan pemetaan permukaan; titik tidak boleh hanya menerima offset Y yang sama.
- Permukaan bergerak dari bidang datar menuju transisi berdasarkan grid acuan (sekitar Y=1220–1300), melewati muka curl (sekitar Y=1300–1436), lalu meneruskan sisi bawah/underside ke belakang body printer.
- Jalur akhir selalu masuk ke belakang printer dan menghilang tertutup body. **Tidak ada pembalikan keluar ke sisi depan di baris grid terakhir.**
- Transisi, muka curl, dan underside harus merupakan satu permukaan yang kontinu: tidak ada gap, overlap, seam, perubahan lebar, stretch tekstur, atau potongan material yang tidak tersambung.
- Urutkan layer dengan benar: environment statis/clean plate, permukaan kertas bertekstur, lalu front-lip/body occluder yang menutupi kertas sesuai kontur. Pastikan front-lip/occlusion benar-benar memiliki data/layer yang dapat dikontrol; jangan menggantinya dengan crop tetap yang tidak mengikuti geometri.
- Tekstur dan shading harus mengikuti kontur serta perspektif. Pertahankan identitas tekstur kertas dan cahaya. Jangan clamp semua baris tambahan ke satu baris tekstur sehingga terjadi stretch.
- Gunakan aset sumber yang nyata untuk clean plate. Generator Run #71 membuat rekonstruksi meja sintetis melalui interpolasi/noise; hasil itu belum terbukti cocok dan tidak boleh dipakai sebagai clean plate final tanpa pemeriksaan seam/tekstur/cahaya.
- Grid 15×11 pada checkpoint pre-Run #71 adalah data kandidat, bukan resolusi atau bentuk final yang wajib. Tambahkan titik hanya bila bentuk acuan memerlukannya; jangan menaikkan kepadatan mesh tanpa manfaat visual yang nyata.
- Jangan mengarang radius, dimensi fisik, atau model 3D. Referensi pengguna adalah geometri visual 2D pada artboard 1536×1536.

## 5. Batas performa APK

Metode mesh kecil tidak otomatis membuat APK berat, tetapi kinerja tidak boleh dijanjikan tanpa pengukuran.

Wajib menjaga:
- Satu Canvas renderer/painter yang ada; tanpa engine 3D, physics engine penuh, renderer kedua, ticker kedua, atau controller/timebase kedua.
- Image/texture di-load dan di-decode sekali lalu di-cache selama runtime; jangan decode file, buat bitmap/texture baru, atau komposisi ulang artwork pada setiap frame.
- Per frame, batasi pekerjaan pada perhitungan koordinat sejumlah titik mesh yang diperlukan dan operasi gambar terukur. Hindari blur, `saveLayer`, alokasi objek besar, dan efek mahal yang tidak memberi peningkatan visual sepadan.
- Gunakan jumlah titik yang cukup untuk mengikuti grid dan curl, bukan mesh yang dibuat sangat rapat tanpa alasan.
- Jaga gambar statis dan artwork sebagai raster siap gambar; jangan raster ulang desain pada setiap frame.

Selama Tahap 1 dan Tahap 2, validasi tetap **PNG-only** tanpa APK. Klaim performa baru boleh dibuat setelah APK evaluasi benar-benar diuji dan diprofilkan pada perangkat sasaran di tahap yang memang mengizinkan evaluasi perangkat. Kelulusan CI atau preview komputer tidak membuktikan FPS, CPU, atau RAM di HP.

## 6. Anggaran GitHub Actions dan aturan perubahan

- Implementasikan seluruh pekerjaan teknis yang saling bergantung sebagai satu batch koheren; jangan memecahnya menjadi commit eksperimen/micro-fix.
- Sebelum commit, audit import, tipe, test fixture, analyzer/formatter, asset manifest/archive, workflow, serta jalur ekspor PNG. Perbaiki kesalahan yang dapat ditemukan secara statis sebelum mengirim kode.
- Setelah audit bersih, buat satu commit implementasi Tahap 1 dan jalankan satu GitHub Actions validation pada SHA yang sama. Periksa apakah workflow melakukan auto-sync commit dan catat final HEAD yang sebenarnya.
- Jangan mengubah aturan concurrency/cancel workflow hanya untuk menangani run yang sedang berjalan.
- Jangan menjalankan Actions untuk perubahan dokumentasi saja. Pembaruan catatan ini tidak membutuhkan Actions.
- Selalu `BUILD_APK=false`; jangan pakai `[device-eval]` pada dua tahap geometri.
- Jika run gagal karena kesalahan kode yang sebenarnya bisa ditemukan saat preflight, itu kesalahan proses. Hindari pola memperbaiki satu error, commit, dan menjalankan Actions berulang.

## 7. Dua tahap Task 1 — tetap dan tidak bertambah

**Tahap 1 — rekonstruksi grid dan permukaan kertas:** satu mesh kontinu yang benar-benar terdeformasi; layer environment/paper/front-lip; material mapping; bidang datar → transisi → curl face → underside masuk ke belakang body; occlusion yang benar. Bukti harus berasal dari painter aplikasi aktual, bukan overlay statis yang berdiri sendiri.

**Tahap 2 — integrasi artwork statis Run #53:** jangan menggambar ulang artwork atau mengganti layout. Terapkan mapping material yang sama ke tekstur kertas dan artwork, lalu verifikasi komposisi idle, proporsi, seam, tekstur, curl, underside, dan occlusion.

Jangan mulai Tahap 2 sebelum Tahap 1 diterima pengguna. Gerakan mencetak, lintasan printhead, timing, speed, acceleration, feed runtime, audio/video, dan pengujian APK bukan pekerjaan pada dua tahap geometri ini. Gerakan baru dimulai setelah kedua tahap geometri diterima.

## 8. Bukti dan penerimaan visual

PNG harus diekspor dari **painter runtime yang sama** yang nantinya dipakai aplikasi. Paket PNG harus mencakup grid terhadap acuan, komposit idle, crop transisi/curl/underside/occlusion, serta beberapa posisi feed dari awal sampai kertas hilang di balik body.

Sebelum diberikan ke pengguna:
- inspeksi seluruh PNG satu per satu dan contact sheet;
- periksa sisi kiri/kanan, lebar kertas, UV/tekstur, sambungan, arah feed, bentuk underside, bayangan, dan occlusion;
- pastikan pada posisi terakhir tidak ada bagian kertas yang kembali menonjol ke depan;
- catat source SHA dan Actions run yang menghasilkan PNG.

CI SUCCESS adalah validasi teknis. Persetujuan visual tetap keputusan terpisah dari pengguna.

## 9. Hal yang harus dipertahankan

- Source M1 dan branch `main` tidak diubah.
- Komposisi/artwork statis Run #53 tetap diterima; jangan membuat ulang.
- Layout Free/Small T1–T6 V3, Gift Large+ V2, Dedication V2, background resmi, posisi standby, dan mekanisme/anchor v2 tetap dipertahankan.
- Kertas dan artwork pada feed nanti bergerak bersama menuju belakang printer.
- `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap fail-closed.
- Scope aktif hanya Task 1 Free/Gift Small. Task 2/3, M3, dan M4 jangan dimulai.

## 10. Instruksi untuk chat lanjutan

Mulai dengan membaca repository live sesuai urutan di `START_HERE.md`, lalu lakukan audit read-only yang dijelaskan di §3. Jangan bertanya ulang hal yang telah diputuskan, jangan meminta pengguna menentukan detail teknis mesh, dan jangan mulai dari branch Run #71. Tentukan detail implementasi secara teknis berdasarkan grid/aset asli. Persetujuan pengguna hanya diperlukan ketika PNG aktual Tahap 1 siap dinilai.