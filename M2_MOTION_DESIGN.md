# M2 — Rancangan Gerak Printer

Dokumen ini menyimpan keputusan perilaku gerak yang sudah disetujui pengguna. Parameter teknis runtime yang belum disetujui tidak boleh diperlakukan sebagai keputusan. Status implementasi saat ini dijelaskan pada §8–11.

## 1. Batas pekerjaan

- Tiga task gerak memakai mesin/timeline yang sama. Fokus pengembangan aktif adalah Task 1 Free/Gift Small.
- Task 2 Gift Large+ dan Task 3 Dedication menunggu giliran; jangan mulai sebelum Task 1 selesai sesuai gate.
- M2 tidak mengaktifkan queue/consumer produksi atau auto-print LIVE. PrintJob sintetis dipakai untuk pengujian mesin.
- Semua profil memakai satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager.

## 2. Geometri standby — DISETUJUI

- Gunakan geometri standby, asset bounds, anchor, dan sambungan dari `MECHANISM_MAPPING.md` serta `MECHANISM_MAPPING_v2.json`.
- Jangan mengubah background resmi, posisi komponen, ataupun titik sambungan yang telah diterima tanpa keputusan baru.
- Lampu di bawah printhead mati saat standby dan selama perpindahan non-cetak; aktif hanya ketika printhead benar-benar mencetak.

## 3. Task 1 — urutan cetak satu kartu

- Satu event menyelesaikan satu kartu penuh dengan urutan foto profil/ornamen → nama/username → bingkai.
- Setelah kartu selesai, tunggu event berikutnya. Jangan berpindah ke slot lain sebelum kartu aktif selesai.

### 3A. Foto profil dan ornamen — lima sapuan zig-zag aktif

- Lima sapuan aktif: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan.
- Kelima arah menghasilkan reveal/cetakan; tidak ada sapuan balik kosong.
- Scan turun bertahap mengikuti bentuk foto dan ornamen; setiap bagian yang sudah tercetak tetap terlihat sesudah printhead lewat.

### 3B. Nama / username

- Dicetak setelah foto/ornamen, kiri→kanan.
- Gerak terasa sedikit tersendat seperti tulisan yang sedang dibuat; reveal mengikuti printhead.
- Progres harus monoton dan tidak boleh bergerak mundur secara acak.

### 3C. Bingkai

- Dicetak terakhir, mengitari perimeter clockwise: kiri atas → kanan atas → kanan bawah → kiri bawah → kembali kiri atas.
- Gerak cepat dan berkesinambungan, tanpa jeda visual yang tampak pada sudut.

## 4. Template, urutan slot acak, dan siklus lembar

- Free/Small memakai layout T1–T6 yang telah disetujui. Kapasitas 4 memakai T1/T2, kapasitas 5 T3/T4, kapasitas 6 T5/T6.
- Pilihan layout dibuat acak 50:50 sekali saat lembar baru dibuka dan dikunci selama lembar aktif.
- Urutan cetak slot diacak sekali untuk setiap lembar. Setiap slot digunakan tepat satu kali; posisi fisik template tidak berubah.
- Kertas tidak feed antar-kartu. Setelah seluruh slot lembar penuh, printhead/rakitan kembali standby; sesudah return selesai, kertas feed satu kali. Return dan feed tidak overlap.

## 5. Return printhead setelah lembar penuh — DISETUJUI

- Return ke standby termasuk Task 1 dan terjadi setelah semua slot pada lembar aktif selesai.
- Rakitan kembali dengan gerakan mekanis yang wajar; printhead tidak boleh sekadar teleport ke posisi parkir.
- Return selesai sebelum kertas mulai feed.
- Bentuk lintasan dan parameter runtime tetap harus dirancang untuk implementasi baru; jangan menyalin durasi/angka dari GIF studi atau eksperimen lama.

## 6. Feed kertas, kartu, dan hasil akhir curl — WAJIB

- Lingkungan printer, meja, dan rel tetap statis.
- Kertas beserta seluruh artwork/kartu yang sudah dicetak bergerak bersama menuju curl saat feed.
- Kartu terakhir yang dicetak pada lembar aktif mengikuti kontur dan perspektif permukaan, tetap terlihat, lalu berhenti diam di area muka curl dalam batas kotak oranye; bagian atasnya tidak boleh melewati batas sekitar Y=1300. Kartu-kartu sebelumnya yang berada di bawah/di belakangnya terus masuk ke balik body dan menghilang progresif.
- Bibir curl boleh menutupi bagian kartu secara progresif saat kertas masuk. Itu efek yang disengaja, bukan clipping rusak, selama kontur dan proporsi benar.
- Tidak boleh terlihat seam, gap, overlap, perubahan lebar, tekstur yang tidak menyatu, atau kartu melayang/menembus/terlihat seperti stiker.
- Semua angka feed, lintasan, timing, speed, acceleration, radius, dan deformasi yang belum disetujui harus dirancang serta diuji dari nol.

### 6A. Geometri-first dan batas performa — instruksi pengguna 2 Januari 2027

- Sebelum implementasi gerakan, geometri permukaan kertas harus dituntaskan dalam dua tahap: (1) rekonstruksi grid dan pembentukan permukaan kertas; (2) integrasi artwork Run #53 dan verifikasi.
- Selama kedua tahap geometri, validasi memakai PNG diagnostik dan tidak membuat APK.
- Gerakan mencetak baru dimulai setelah kedua tahap disetujui.
- Performa ringan adalah syarat mutlak tanpa mengurangi kualitas visual, kejernihan, perspektif, atau kelancaran. Pilih metode Canvas 2D paling sederhana yang memenuhi mutu; hindari simulasi fisika penuh dan pekerjaan besar setiap frame.

## 7. Sinkronisasi, lampu, dan audio

- Satu timebase/timeline mengendalikan posisi printhead, crossbar-slider, reveal foto/ornamen, reveal nama, reveal bingkai, feed kertas/kartu, lampu, dan pemicu suara.
- Reveal tidak mempunyai timer sendiri dan tidak bergantung pada jumlah frame. Area yang sudah tercetak tetap terlihat setelah printhead lewat.
- Geometri gerak dan clipping mengikuti area kartu sebenarnya pada layout yang diproyeksikan ke kertas, bukan kotak generik yang keluar dari bidang cetak.
- Lampu mati saat standby dan gerak non-cetak; lampu aktif hanya ketika printhead benar-benar menghasilkan cetakan/reveal.
- Efek suara harus dipicu pada transisi fase melalui satu audio manager, bukan dipanggil tiap frame. Suara printer final yang natural/realistis belum tersedia; audio insidental dari screen recording LIVE bukan aset efek printer dan bukan alasan menghentikan pekerjaan geometri.
- Tidak ada video pendamping maupun aset audio efek printer final saat ini. Video pendamping nantinya diimpor/dikelola pengguna melalui Pengaturan M4, bukan dibundel sebagai konten permanen.

## 8. Status implementasi terbaru — 2 Januari 2027

- Branch `m2/task1-grid-canvas2d-clean-20270102` mencapai HEAD `826884467a72cf627e6c5b4b949d2344aea39a4d` setelah Run #71.
- Run #71 (ID `53267999723`) PASS formatter, analyzer, dan 30 Flutter tests; artifact `pfp-m2-visual-previews-71` (ID `18453297723`) berisi 32 PNG.
- Preview Run #71 sudah diperiksa dan **tidak diterima**. Mesh memakai translasi vertikal seragam; permukaan tidak benar-benar berubah menjadi transisi, curl face, dan underside kontinu yang masuk ke balik body.
- Run #71 juga menggunakan clean plate meja sintetis yang belum divalidasi dan pendekatan crop untuk front-lip/occlusion. Jangan jadikan implementasi tersebut basis final.
- Tidak ada APK dan belum ada hasil pengukuran perangkat.

## 9. Pemulihan yang disetujui

- Jangan menambal branch Run #71. Bekukan branch tersebut pada HEAD `8268844`.
- Bangun ulang pada branch baru dari checkpoint pre-Run #71 `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`, setelah audit read-only. Checkpoint ini memuat helper grid 15×11/tes Run #66 dan bukan baseline kosong; validasi titik terukurnya terhadap grid asli. Baseline pembanding `40c493bc9db722150f525aff672908ae596ce8da`.
- Branch m2/task1-paper-surface-rebuild-20270102 sudah dibuat dari SHA d43810d sebagai baseline bersih dan dibekukan; jangan commit percobaan ke sana.
- Branch m2/task1-approach-b-artwork-mesh-20270102 sudah dibuat dari SHA d43810d untuk eksperimen B; belum ada perubahan source.
- Jangan port kode dari `m2/engine-player-foundation-20270101` atau `archive/rejected-m2-task1-attempt-20270102`.

## 10. Metode geometri dan batas performa

- Pendekatan B yang sedang diuji: satu raster artwork transparan dipetakan melalui satu 2.5D textured mesh pada Flutter Canvas 2D, sedangkan background resmi tetap utuh dan statis. Ini eksperimen, bukan keputusan teknis final.
- Mesh harus memakai pemetaan koordinat material dan posisi titik yang benar-benar berubah; translasi seragam seluruh raster bukan solusi.
- Uji apakah artwork dapat tampak tercetak menyatu pada bidang kertas dan mengikuti transisi/muka curl tanpa mengubah background. Occlusion harus membuat kartu-kartu sebelumnya menghilang di balik body, tetapi kartu terakhir tetap terlihat di kotak oranye curl.
- Tidak diperlukan clean plate pada pendekatan B. Jangan edit, pisahkan atau buat ulang background resmi.
- Cache gambar/tekstur setelah load/decode. Jangan membuat bitmap, decode asset, atau raster ulang artwork setiap frame. Tidak menambah renderer, controller/timebase/Ticker, physics engine, blur/saveLayer mahal, atau jalur gambar paralel.
- Pilih kerapatan mesh secukupnya berdasarkan grid asli. Tidak perlu engine 3D atau simulasi fisika penuh.
- Metode ini dipilih karena berpotensi menjaga biaya rendering tetap rendah, tetapi performa APK **belum terbukti**. Jangan membuat klaim FPS/RAM tanpa pengukuran pada HP.
- Dua tahap geometri tetap PNG-only; APK/device evaluation dilakukan hanya pada tahap yang sudah mengizinkannya.

## 11. Validasi dan efisiensi Actions

- PNG harus berasal dari painter runtime aktual pada beberapa posisi feed dan diperiksa seluruhnya sebelum dikirim kepada pengguna.
- CI SUCCESS dan tes otomatis tidak menggantikan penerimaan visual.
- Satu batch implementasi koheren → audit source/import/assets/tests/workflow → satu commit → satu Actions run. Hindari micro-commit dan run untuk masalah yang dapat ditangkap sebelum push.
- Jangan mengubah konfigurasi concurrency workflow untuk mengatasi eksperimen yang saling tumpang tindih.
- `BUILD_APK=false`, tanpa `[device-eval]` selama Tahap 1/2.
- Status rinci, branch/checkpoint, dan urutan langkah berikutnya berada pada `CURRENT_STATE.md` dan `TASK1_RECOVERY_PLAN.md`.

## 12. Gerbang penerimaan yang tetap berlaku

- Tahap 1 diterima hanya setelah grid, komposit idle, transisi, curl, underside, arah feed, dan occlusion terlihat benar dalam PNG dari painter runtime aktual.
- Tahap 2 baru dimulai setelah Tahap 1 diterima; artwork Run #53 harus dipertahankan tanpa redraw.
- Gerakan mencetak baru dimulai setelah kedua tahap geometri diterima.
- Urutan gerak, parameter runtime, dan geometri mekanisme yang sudah disetujui tetap mengikuti dokumen ini dan peta mekanisme v2; keputusan teknis baru tidak boleh membuka ulang desain yang sudah diterima.


## 13. Isolasi pendekatan eksperimen Task 1

- Baseline bersih d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 ditandai branch m2/task1-paper-surface-rebuild-20270102 dan harus dibiarkan tidak berubah.
- Eksperimen B hanya di branch m2/task1-approach-b-artwork-mesh-20270102, dibuat langsung dari baseline tersebut. Pendekatan baru setelah B gagal juga harus dibuat dari SHA baseline, bukan dari branch gagal.
- Pendekatan B memetakan raster artwork transparan dengan mesh di atas background resmi statis; background tidak diubah dan tidak diperlukan clean plate.
- Kartu terakhir di lembar tetap terlihat dan berhenti di kotak oranye muka curl; kartu sebelumnya yang masuk ke balik body menghilang progresif.
- Dua tahap geometri tetap PNG-only; Tahap 2 menunggu penerimaan Tahap 1. Gerakan mencetak menunggu kedua tahap diterima.


## Keputusan terbaru — paper-surface-first (2 Januari 2027)

Arah aktif Task 1 adalah **Pendekatan C: geometri dan material permukaan kertas diselesaikan lebih dahulu; artwork ditempatkan kemudian**. Keputusan ini supersedes deskripsi lebih lama yang mengarahkan raster artwork hasil pre-projection untuk diuji pada Tahap 1.

- Branch C aktif: m2/task1-approach-c-paper-surface-first-20270102, dibuat langsung dari SHA baseline d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65; source belum diubah.
- Baseline m2/task1-paper-surface-rebuild-20270102 harus tetap di d43810d. Branch B m2/task1-approach-b-artwork-mesh-20270102 pada dd8b0d2 dihentikan/superseded. Actions 53279546557 gagal saat flutter analyze; test dan preview tidak berjalan. Jangan lanjutkan, tambal, atau port B.
- Tahap 1 memakai sistem koordinat material/lokal kertas, mesh/UV kontinu dan tekstur kertas asli dari area kertas pada background resmi. Background tidak diedit. Uji dengan grid/pola diagnostik, tanpa artwork yang sudah diproyeksikan ke artboard.
- Idle mesh wajib menutup tepat area kertas statis, tanpa double-paper, ghost, offset atau seam. Bila area meja yang tadinya tertutup terekspos oleh deformasi, jangan mengarang meja; buktikan kebutuhan layer lingkungan dari aset asli.
- Tahap 2 baru setelah Tahap 1 diterima: masukkan artwork Run #53 pada koordinat material yang sama, tanpa pre-projection ke artboard dan tanpa redraw. Kertas dan artwork dipetakan oleh mesh permukaan yang sama.
- Kartu terakhir tetap terlihat dan berhenti di kotak oranye muka curl, batas atas sekitar Y=1300; kartu sebelumnya menghilang progresif di balik body.
- Satu Canvas, satu controller/timebase/Ticker, cache asset, PNG-only, BUILD_APK=false, tanpa [device-eval]. Jika C gagal, branch C dibekukan dan pendekatan selanjutnya dibuat dari SHA baseline yang sama.
