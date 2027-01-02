# M2 — Rancangan Gerak Printer

Dokumen ini menyimpan perilaku Task 1 yang telah ditetapkan. Status branch dan pekerjaan aktif ada di ACTIVE_WORK.md. Untuk koreksi visual Task 1, TASK1_FREE_SMALL_CURL_INTERPRETATION.md adalah spesifikasi terperinci dan wajib dibaca.

## 1. Batas pekerjaan
- Satu mesin dan satu timeline untuk Task 1 Free/Gift Small, Task 2 Gift Large+, dan Task 3 Dedication.
- Fokus aktif adalah review gerakan runtime Task 1 pada perangkat dan penyelesaian audio/player M2. Runtime dasar Free/Small telah diimplementasikan pada SHA 00775d130609181c9d6d591976cb5d88ec630f00 dan lulus [Actions run #5](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53333101571): analyzer bersih, 17 tes engine, 1 tes diagnostik T1–T6, debug APK, pemeriksaan aset, serta upload artifact berhasil. APK masih menunggu review HP pengguna. Audio belum diintegrasikan; player/decoder 16:9 dan test catalog M2 belum selesai. Task 1 belum diterima penuh; jangan mulai Task 2/3.
- M2 diuji memakai PrintJob sintetis; tidak mengaktifkan queue/consumer produksi, LIVE, atau auto-print.
- Semua profil memakai satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager.

## 2. Geometri standby — disetujui
- Gunakan posisi, bounds, anchor, dan sambungan mekanik v2 di MECHANISM_MAPPING.md dan MECHANISM_MAPPING_v2.json.
- Jangan ubah background resmi, komponen standby, atau titik sambungan yang sudah disetujui.
- Lampu bawah printhead mati saat standby/perjalanan non-cetak; menyala hanya ketika printhead benar-benar mencetak.

## 3. Urutan cetak kartu
- Satu event menyelesaikan satu kartu penuh: foto profil/ornamen → nama/username → bingkai. Setelah selesai, tunggu event berikutnya.
- Foto/ornamen lima sapuan aktif: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan; semua reveal, tanpa sapuan balik kosong.
- Nama setelah foto/ornamen, kiri→kanan, sedikit tersendat seperti tulisan; progres monoton mengikuti printhead.
- Bingkai terakhir mengitari perimeter clockwise, cepat dan berkesinambungan tanpa jeda di sudut.

## 3.1 Implementasi runtime Task 1 — baseline terintegrasi, menunggu review perangkat

Baseline runtime berada di branch M2 pada SHA 00775d130609181c9d6d591976cb5d88ec630f00.

- Fase artwork berisi lima sapuan aktif L→R, R→L, L→R, R→L, L→R; printhead berpindah turun bertahap di antara sapuan tanpa sapuan balik kosong.
- Nama dan footer di-reveal L→R dengan stutter ringan. Frame di-reveal terakhir dan dilalui clockwise.
- Batas antar-kartu adalah event awaitingNextCard: Ticker yang sama berhenti dan dilanjutkan ketika pemanggil memberi sinyal kartu berikutnya. Tidak ada timer tunggu tetap atau curl antar-kartu.
- Setelah semua slot penuh, return berjalan dua tahap: naik mengikuti rel, lalu bergerak ke tengah standby. Hanya setelah return selesai satu fase whole-sheet curl dijalankan.
- Reveal memakai klip geometri slot pada raster global. Tidak ada komposisi artwork atau decode aset per frame. Lampu mati pada positioning/transfer/wait/return/curl dan aktif hanya pada fase cetak.
- Actions run #5 lulus analyzer dan 17 tes engine; satu tes diagnostik khusus merender contact sheet T1–T6; APK debug dibuat dan diverifikasi bersama runtime asset archive dari SHA yang sama. Ini bukti validasi kode/deliverable, bukan penerimaan gerak atau performa HP.
- APK tersedia untuk penilaian gerakan di HP, tetapi belum diuji/dinyatakan diterima pada perangkat. Durasi dan rail slope masih harus dinilai dari hasil gerak nyata, bukan dari lulusnya CI.
- Audio manager, audio natural final, player/decoder 16:9, dan test catalog belum diimplementasikan. Gate [device-eval] sudah diterapkan dan berhasil dipakai pada Run #5. APK Run #5 tidak memuat integrasi audio.

## 4. Template dan siklus sheet
- T1/T2 untuk sheet 4 kartu; T3/T4 untuk 5; T5/T6 untuk 6.
- Pilihan layout acak 50:50 sekali saat sheet disiapkan, dikunci selama sheet aktif.
- Urutan slot diacak sekali per sheet; setiap slot dipakai tepat sekali, posisi fisik tidak berubah.
- Tidak ada fase artwork-to-curl antar-kartu.
- Setelah seluruh slot sheet penuh, printhead/rakitan kembali standby. Setelah return selesai, jalankan satu fase visual artwork-to-curl atas seluruh lembar.

## 5. Return printhead — disetujui
- Return ke standby termasuk Task 1 dan terjadi setelah semua slot sheet aktif selesai.
- Rakitan kembali dengan gerakan mekanis wajar; printhead tidak teleport ke parkir.
- Return selesai sebelum fase artwork-to-curl dimulai.
- Detail lintasan/speed/acceleration/timing teknis dipilih tim dan diuji; jangan menyalin angka GIF/eksperimen lama. Konfirmasi pengguna hanya bila aturan perilaku produknya belum jelas.

## 6. Ilusi visual artwork-to-curl — koreksi eksplisit pengguna 2 Januari 2027

**Spesifikasi lengkap dan prioritas: TASK1_FREE_SMALL_CURL_INTERPRETATION.md.** Semua frasa lama tentang kartu terakhir atau transformasi per kartu batal.

- T1/T2: empat kartu; T3/T4: lima kartu; T5/T6: enam kartu. Masing-masing adalah satu lembar penuh dengan posisi/ukuran/gap/urutan slot V3 yang sudah disetujui.
- Setelah satu lembar penuh dicetak dan printhead/rakitan kembali standby, jalankan satu fase visual curl terhadap **satu komposit raster seluruh artwork lembar**.
- Satu pemetaan permukaan kontinu berlaku pada seluruh raster. Posisi relatif kartu tetap terikat pada tata letak lembar; tidak ada perpindahan, proyeksi khusus, atau skala mandiri tiap kartu.
- Kartu-kartu di posisi/baris atas layout adalah yang tersisa terlihat mengikuti muka curl. Kartu di bawahnya berangsur tergulung/tertutup dan menghilang. Visibilitas diturunkan dari koordinat lembar dan pemetaan global, bukan dari slot terakhir atau indeks array.
- Perspektif/foreshortening harus mengikuti kontur curl yang sama untuk seluruh lembar. Pertahankan lebar dan skala visual kartu; jangan mengecilkan kartu secara arbitrer. Perubahan proporsi hanya karena perspektif permukaan yang wajar.
- Semua artwork harus tetap tampak menempel pada kertas. Tidak boleh ada kartu melayang, muncul di ruang mesin, menembus badan printer, atau bergeser sendiri menuju mulut printer.
- Background resmi, kertas, curl, printer, meja dan rel tetap diam. Ini ilusi visual 2D pada artwork, bukan simulasi gerakan fisik kertas.
- Gunakan Canvas 2D satu painter. Boleh menggunakan pemetaan raster/mesh global ringan yang dipersiapkan; dilarang loop transformasi per kartu, cabang kartu terakhir, beberapa target terpisah, physics engine, generated backing, atau renderer/controller/ticker kedua.
- Preview wajib enam GIF animasi T1–T6 dari lembar penuh hingga keadaan akhir, dengan frame perantara. GIF berasal dari komposit artwork nyata dan jalur painter yang sama dengan aplikasi. Contact sheet/still pembanding boleh mendampingi, tetapi PNG statis bukan pengganti GIF.

**Implementasi lama Run #89 dibatalkan secara visual:** algoritme pada SHA b338cd55b8879c92b610e6ac7b3ba5dfb4916ed5 mentransformasikan tiap slot terpisah dan memaksa slot terakhir menuju kotak curl. Jangan gunakan sebagai fondasi.

**Status penerimaan subdeliverable visual:** enam GIF T1–T6 pada Run #120 / SHA `23a1e20666fec4623f28e6c30221b7e675978985` telah diterima pengguna pada 2 Januari 2027. Pertahankan whole-sheet mapping tersebut sebagai baseline. Penerimaan ini tidak menghapus pekerjaan printhead, crossbar-slider, reveal, name/frame, return, audio, atau uji perangkat yang tercakup dalam Task 1 secara keseluruhan.

## 7. Sinkronisasi, video, dan audio
- Satu timeline mengendalikan printhead, crossbar-slider, reveal foto/ornamen, nama, bingkai, artwork-to-curl, lampu dan suara.
- Reveal tidak punya timer sendiri; area yang sudah tercetak tetap terlihat.
- Efek suara dipicu pada transisi fase melalui satu audio manager, bukan setiap frame. Suara harus natural dan sinkron.
- Video pendamping diimpor/dikelola pengguna melalui Pengaturan M4; hanya satu player/decoder aktif dan audio video dibisukan.

## 8. Gate validasi Task 1
- Preview harus menampilkan artwork kartu nyata, bukan hanya grid atau surface kosong.
- Ekspor enam GIF T1–T6 dari painter produksi dengan frame perantara yang cukup dari 0% hingga 100%. Sertakan contact sheet/still pembanding dan README.
- Formatter/analyzer/test dan upload preview dijalankan satu Actions run untuk satu batch koheren. Tes engine async memakai test() biasa dan Canvas(PictureRecorder), bukan testWidgets/tester.runAsync.
- Preview artwork-to-curl berupa GIF; jangan build APK hanya untuk penilaian visual.
- APK debug diperlukan ketika pengguna akan menguji gerakan/audio aktual di HP. APK dan PNG relevan berasal dari satu SHA tervalidasi pada run gate yang sama.

## 9. Batas performa
- Satu Canvas renderer, satu controller/timebase/Ticker, satu image/artwork pipeline.
- Decode, layout text, komposisi artwork, dan kalkulasi transform disiapkan/cache sebelum animasi.
- Tidak ada decode gambar, parse JSON, komposisi artwork besar, atau manipulasi pixel setiap frame.
- Hindari physics engine, paper simulation, renderer/ticker/controller kedua, banyak offscreen layer, atau filter mahal tanpa bukti kebutuhan.
- Performa akhir harus diuji melalui APK pada perangkat sasaran; kelulusan tes desktop bukan bukti performa HP.
