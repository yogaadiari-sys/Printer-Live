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

## 8. Status implementasi Task 1 — checkpoint 2 Januari 2027

- Run #71 ditolak visual; branch dibekukan. Jangan port translasi grid seragam atau clean plate sintetis.
- Baseline eksperimen `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`, branch `m2/task1-paper-surface-rebuild-20270102`, immutable.
- B (artwork pre-projected → mesh) dihentikan. C paper-surface-first aktif di `m2/task1-approach-c-paper-surface-first-20270102`, HEAD `fd22b43388493118bb545e5e60d3a683ae2e9cdc`.
- C memiliki local material coordinates, mesh surface, unwrap texture dari background resmi dan satu painter Canvas. Artwork/feed/occlusion dinamis belum diterima.
- Run #76 `53282350372` SUCCESS: formatter, analyzer, 33 tests. Artifact `18458094821` memuat tiga PNG paper-surface. Idle terlihat selaras, tetapi unwrapped texture masih mengandung gradien lighting/shadow foto di bawah/curl.
- Pekerjaan selanjutnya: pisahkan/estimasi base paper texture dari lighting/shadow dan rekonstruksi idle terhadap background asli. Setelah itu lanjutkan geometri feed, perubahan shading curl, underside dan body occlusion tanpa artwork.
- Tahap 2 baru setelah Tahap 1 diterima: artwork Run #53 pada koordinat material yang sama tanpa pre-projection ke artboard/redraw.
- Tes preview wajib `test()` async biasa, memanggil painter produksi via `Canvas(PictureRecorder)`. Jangan gunakan `testWidgets`/widget scheduler untuk ekspor PNG.
- PNG-only, `BUILD_APK=false`, tanpa [device-eval]. Jangan klaim FPS/RAM tanpa pengukuran.

## 9. Baseline, isolasi dan bukti

- Baseline `d43810d` tidak boleh menerima eksperimen. Setiap metode baru dimulai langsung dari SHA baseline.
- B dihentikan pada `dd8b0d2`; C satu-satunya branch eksperimen aktif.
- PNG berasal dari painter runtime aktual dan diperiksa satu per satu. CI SUCCESS tidak sama dengan penerimaan visual.
- Jangan port metode dari branch lama/arsip atau mengulang strategi yang ditolak.

## 10. Batas teknis dan perilaku produk

Satu Canvas renderer, satu controller/timebase/Ticker, satu jalur gambar, cache resource. Tidak ada decode/komposisi bitmap besar setiap frame, engine 3D/physics penuh, renderer atau ticker kedua. Background resmi dan mekanisme v2 tidak berubah.

Tahap 1 menyelesaikan material/geometri kertas, idle reconstruction, flat→transition→curl→underside, feed dan occlusion dengan PNG tanpa artwork. Tahap 2 mengintegrasikan artwork Run #53 pada koordinat material sama setelah Tahap 1 diterima.

Setelah satu lembar selesai, printhead kembali standby lalu satu feed. Kartu terakhir tetap terlihat di kotak oranye muka curl (batas atas sekitar Y=1300); kartu sebelumnya masuk ke balik body dan menghilang progresif. Tidak ada curl balik keluar. Gerakan mencetak menunggu kedua tahap geometri diterima.
