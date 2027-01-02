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
- Kartu mengikuti kontur dan perspektif permukaan. Hasil akhir kartu berhenti diam di area muka curl dalam batas kotak oranye pengguna; bagian kartu tidak boleh melewati batas atas muka curl sekitar Y=1300.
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

## 8. Status source dan implementasi aktual — 2 Januari 2027

### Branch dan validasi terakhir

- Branch kerja aktif: `m2/task1-grid-canvas2d-clean-20270102`, berdasarkan baseline bersih `40c493bc9db722150f525aff672908ae596ce8da`.
- Source yang memicu Actions Run #66: `a53783f10af16a04c4eee4422dd1ede7a38a6238`. Run #66 (ID `53226829983`) SUCCESS: formatter, Flutter analyze, seluruh Flutter tests, dan ekspor PNG berhasil. APK dilewati karena `BUILD_APK=false`.
- Workflow menyinkronkan formatter/build inputs setelah tes; HEAD branch terakhir diverifikasi `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Perbandingan baseline ke HEAD hanya menunjukkan perubahan workflow, helper grid, dan dua tes grid. Tidak ada perubahan ke painter `PrinterStage`, runtime asset archive, atau registrasi asset Flutter.

### Yang sudah ada

- Helper `app/lib/engine/printer_paper_surface_grid.dart` menyimpan 15 baris × 11 kolom (165 titik), 140 sel, dan 840 indeks segitiga pada artboard 1536×1536.
- Helper menyediakan bilinear material lookup, outline path, triangle mesh, dan diagnostic grid painter.
- Tes struktur grid serta tes ekspor PNG diagnostik lulus pada Run #66.

### Yang belum ada

- Mesh belum terintegrasi ke `PrinterStage`; painter masih menggunakan satu background gabungan yang sudah berisi printer dan kertas.
- Belum ada runtime layer terpisah untuk environment tanpa kertas, tekstur kertas, serta front-lip occlusion.
- `buildVertices(feedOffsetY)` baru menerapkan translasi vertikal seragam. Deformasi transisi, muka curl, underside yang masuk ke dalam, sambungan segmen kertas, dan occlusion dinamis belum selesai.
- Tidak ada PNG render aktual dari painter yang membuktikan permukaan/feed pada beberapa posisi. Run #66 hanya validasi implementasi helper dan preview diagnostik.
- Karena itu Tahap 1 belum selesai/diterima. Tahap 2 belum dimulai.

## 9. Gate validasi dan kriteria penerimaan

- Dua tahap geometri memakai PNG-only; jangan mengaktifkan `[device-eval]` dan jangan membangun APK.
- Penilaian harus memakai PNG aktual dari painter yang akan dijalankan aplikasi, bukan overlay statis terpisah atau hasil komposit yang tidak memakai implementasi runtime.
- Inspeksi keseluruhan gambar dan crop penting sebelum meminta penilaian pengguna. Jelaskan source SHA/run yang menghasilkan bukti.
- CI SUCCESS, analyzer, dan unit tests tidak menggantikan pemeriksaan visual atau persetujuan pengguna.
- Satu batch yang saling terkait → audit source/test/import/workflow → satu commit koheren → satu Actions run. Jangan gunakan Actions untuk mencoba-coba kesalahan yang dapat ditangkap sebelum push.
- APK baru dibutuhkan ketika gerakan aktual siap dinilai di HP. Jika tahap itu tiba, APK debug dan PNG yang relevan harus berasal dari source tervalidasi yang sama.

## 10. Hasil lama yang ditolak atau tidak menjadi acuan

- Run #58 menghasilkan APK dan preview yang kemudian ditolak pengguna. APK dilaporkan gagal saat dicoba; PNG dinilai rusak/tidak layak. Jangan gunakan hasil tersebut sebagai referensi visual, parameter, atau dasar kalibrasi.
- Run #64 gagal analyzer pada branch percobaan Task 1 lama; tidak menghasilkan validasi visual yang sah.
- Branch `m2/engine-player-foundation-20270101` adalah jalur percobaan lama, bukan basis source aktif. Jangan port model delapan penampang atau pendekatan yang telah ditinggalkan.
- Run #53 tetap diterima khusus untuk komposisi artwork statis. Penerimaan tersebut tidak mengesahkan gerakan, geometri feed, curl, atau performa perangkat.

## 11. Titik sambung pekerjaan berikutnya

Lanjutkan integrasi Tahap 1 di branch aktif. Audit grid helper dan source baseline, lalu bangun pemisahan layer dan painter Canvas 2D yang benar-benar merender kertas serta permukaan kontinu. Hasilkan PNG aktual pada beberapa posisi feed dan periksa perspektif, sambungan, tekstur, curl, underside, dan occlusion. Jangan mulai Tahap 2 sampai Tahap 1 diterima; jangan mulai gerakan mencetak sampai kedua tahap diterima. Perbarui `CURRENT_STATE.md` setelah source dan bukti terbaru terverifikasi.
