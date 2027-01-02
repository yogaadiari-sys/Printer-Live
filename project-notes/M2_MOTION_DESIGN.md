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

## 8. Status implementasi Task 1 — checkpoint Run #82 (2 Januari 2027)

- Run #71 ditolak visual; branch dibekukan. Jangan port translasi grid seragam atau clean plate sintetis yang ditolak.
- Baseline eksperimen d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 pada m2/task1-paper-surface-rebuild-20270102 tetap immutable.
- B (artwork pre-projected → mesh) dihentikan. C paper-surface-first aktif pada m2/task1-approach-c-paper-surface-first-20270102, SHA 38eefb1c41e17e317395498760e3d66edebd4a09.
- Grid 15×11, 165 titik, material-local coordinates 1536×1187, unwrap/projection dan satu mesh/painter dipertahankan.
- Idle reconstruction lulus Run #82 #53290243791: formatter/analyzer lulus, 33 tests passed, pixel MAE 0.262744086808187, P95=1, P99=1, max=20. Artifact #18462198138.
- Detail compositing: illumination mesh dirasterisasi sebagai satu nested layer sebelum dimodulate sekali terhadap base. Jangan gunakan blend modulate langsung per segitiga; Run #80/#81 membuktikan shared-vertex multiplikasi berulang.
- Lulusnya pixel gate idle bukan penerimaan visual Tahap 1. Feed, deformasi, curl, underside, backing, occlusion dan posisi akhir belum dibuktikan.
- Tidak ada APK atau pengujian HP; BUILD_APK=false.

## 9. Pekerjaan Task 1 berikutnya — tahap geometri dinamis

- Lanjutkan dari source C SHA Run #82; jangan ulang audit grid, sampling idle atau patch Run #80/#81.
- Baca video referensi Library Screenrecorder-2026-12-10-05-44-04-957.mp4; gunakan untuk mengamati jalur paper, transisi flat/curl, underside, feed masuk ke body dan urutan occlusion. Jangan salin angka speed/duration/radius dari video.
- Periksa gambar Library Mekanisme Printer di Atas Meja Kayu.png sebagai kandidat layer backing tanpa kertas. Cocokkan sudut, skala, perspektif, printer/body dan meja ke background resmi sebelum digunakan. Gambar tersebut belum dinyatakan layer backing final sampai alignment dibuktikan.
- Tahap 1 harus membuktikan permukaan dari bidang datar ke transisi (sekitar Y=1220–1300), muka curl (sekitar Y=1300–1436), underside dan bagian yang masuk di balik body.
- Kertas terus bergerak/masuk ke belakang printer hingga tertutup dan hilang di balik body. Tidak ada lipatan balik/curl yang kembali keluar di akhir grid.
- Preview painter produksi harus menunjukkan beberapa state feed, kontinuitas texture/width/perspective, shading, underside, backing saat meja terekspos, serta occlusion body. Hindari seam, gap, overlap, ghost dan distorsi.
- Belum ada artwork final di Tahap 1. Batas kartu hanya untuk Tahap 2: kartu terakhir (raster yang sama, bukan kartu baru) berhenti terlihat pada muka curl dengan top sekitar Y=1300; kartu sebelumnya tertutup dan hilang progresif di balik body.

## 10. Dua tahap dan batas implementasi

Tahap 1 menyelesaikan material/geometri kertas, idle, transisi, curl/underside, feed, shading, backing dan occlusion dengan PNG tanpa artwork final. Tahap 2 menempatkan artwork Run #53 pada koordinat material yang sama tanpa pre-projection ke artboard dan tanpa redraw. Gerakan cetak/reveal menunggu kedua tahap diterima.

Pertahankan satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline dan cache resources. Tidak ada renderer/ticker kedua, decode/komposisi bitmap besar tiap frame, atau physics engine penuh. Tes preview memakai test() async dan Canvas(PictureRecorder) dengan painter produksi. PNG-only, BUILD_APK=false, tanpa [device-eval]. CI SUCCESS bukan penerimaan visual/performa perangkat.

## Checkpoint Run #83 — uji UV feed awal (2 Januari 2027)

- Source test commit: `b131afba3737f06848466d9b43992ee9ba1fb619`; workflow Run #83 ID `53295990430` SUCCESS. Actions kemudian membuat commit sinkronisasi formatter-only `b1dc65523c87cd22167cab1117c005c4c0981b1a`, yang kini menjadi HEAD branch C.
- Formatter, Flutter analyzer, seluruh Flutter tests, dan unggah artifact sukses. `BUILD_APK=false`; APK tidak dibuat. Baseline immutable tetap `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Artifact `pfp-m2-visual-previews-83`, ID `18465380596`, berisi 10 PNG 1536×1536: 5 posisi progress (0%, 25%, 50%, 75%, 100%), masing-masing surface dan diagnostic grid.
- Temuan visual: patch Run #83 hanya menggeser sampling UV material pada screen-space grid yang tetap. Siluet/posisi vertex, boundary, kontur curl dan underside tidak berubah; tidak ada occlusion/feed edge yang bergerak. Grid diagnostik memperlihatkan sebagian garis material bergeser/keluar, tetapi bukan bukti bahwa lembar kertas benar-benar bergerak pada permukaan.
- Karena itu Run #83 adalah uji teknis awal untuk perpindahan sampling material, **bukan implementasi feed geometris dan bukan penerimaan Tahap 1**. Jangan menyebutnya feed kertas selesai atau menggunakannya sebagai hasil visual final.
- Kode `paperFeedProgress` pada branch C adalah scaffolding percobaan. Perbaikan selanjutnya harus menghasilkan posisi mesh dan kontur permukaan yang dinamis; jangan sekadar menggeser UV sambil mempertahankan seluruh permukaan statis.
- Belum ada model underside, lip continuation/occlusion dinamis, atau pembuktian area yang masuk ke belakang body. Jangan membuka meja atau membuat backing/clean plate sintetis.
- PNG Run #83 diserahkan kepada pengguna untuk inspeksi. Tidak ada persetujuan visual yang diasumsikan dari status CI.

## Koreksi status setelah Run #83

Run #83 hanya memvalidasi scaffolding pergeseran UV pada mesh layar yang statis. Belum ada feed geometri, underside atau occlusion dinamis. Tahap 1 belum selesai dan belum diterima.
