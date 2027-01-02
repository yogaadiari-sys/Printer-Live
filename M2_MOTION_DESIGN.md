# M2 — Rancangan Gerak Printer

Dokumen ini menyimpan perilaku Task 1 yang telah ditetapkan. Status branch dan pekerjaan aktif ada di ACTIVE_WORK.md.

## 1. Batas pekerjaan
- Satu mesin dan satu timeline untuk Task 1 Free/Gift Small, Task 2 Gift Large+, dan Task 3 Dedication.
- Fokus saat ini hanya Task 1. Jangan mulai Task 2/3 sebelum Task 1 diterima.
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

## 4. Template dan siklus sheet
- T1/T2 untuk sheet 4 kartu; T3/T4 untuk 5; T5/T6 untuk 6.
- Pilihan layout acak 50:50 sekali saat sheet disiapkan, dikunci selama sheet aktif.
- Urutan slot diacak sekali per sheet; setiap slot dipakai tepat sekali, posisi fisik tidak berubah.
- Tidak ada fase artwork-to-curl antar-kartu.
- Setelah seluruh slot sheet penuh, printhead/rakitan kembali standby. Setelah return selesai, jalankan satu fase visual artwork-to-curl.

## 5. Return printhead — disetujui
- Return ke standby termasuk Task 1 dan terjadi setelah semua slot sheet aktif selesai.
- Rakitan kembali dengan gerakan mekanis wajar; printhead tidak teleport ke parkir.
- Return selesai sebelum fase artwork-to-curl dimulai.
- Detail lintasan/speed/acceleration/timing teknis dipilih tim dan diuji; jangan menyalin angka GIF/eksperimen lama. Konfirmasi pengguna hanya bila aturan perilaku produknya belum jelas.

## 6. Ilusi visual artwork-to-curl — klarifikasi 2 Januari 2027
**Kertas dan seluruh scene tetap diam. Tidak ada feed atau deformasi fisik kertas. Hanya artwork kartu yang ditransformasikan.**
- Background PFP_Printer_Static_Background_With_Paper.png, kertas/curl, printer, meja, dan rel tetap pada posisi piksel yang sama.
- Setelah sheet penuh dan printhead kembali standby, artwork kartu mengalami satu fase visual agar tampak mengikuti kertas yang menggulung.
- Transformasi kontinu: bidang datar → transisi sekitar Y=1220–1300 → muka curl sekitar Y=1300–1436.
- Kartu terakhir tetap terlihat dan berhenti dalam kotak oranye muka curl; tepi atas tidak boleh melewati sekitar Y=1300.
- Kartu sebelumnya yang berada di bawah/di belakang kartu terakhir tertutup progresif oleh badan printer lalu menghilang.
- Bibir curl/body boleh menutupi artwork secara progresif. Hasil tidak boleh tampak seperti stiker datar yang hanya digeser, melayang, menembus, patah perspektif, seam, gap, atau overlap.
- Clipping/occlusion mengikuti aset/background resmi yang disetujui. Background master tidak diedit. Tidak perlu clean plate/backing; aset model-generated tidak digunakan.
- Pilih transformasi perspektif/lengkung 2D yang sederhana dan disiapkan/cache sebelum animasi. Jangan buat paper simulation atau physics engine.

## 7. Sinkronisasi, video, dan audio
- Satu timeline mengendalikan printhead, crossbar-slider, reveal foto/ornamen, nama, bingkai, artwork-to-curl, lampu dan suara.
- Reveal tidak punya timer sendiri; area yang sudah tercetak tetap terlihat.
- Efek suara dipicu pada transisi fase melalui satu audio manager, bukan setiap frame. Suara harus natural dan sinkron.
- Video pendamping diimpor/dikelola pengguna melalui Pengaturan M4; hanya satu player/decoder aktif dan audio video dibisukan.

## 8. Gate validasi Task 1
- Preview harus menampilkan artwork kartu nyata, bukan hanya grid atau surface kosong.
- Ekspor PNG dari painter produksi pada state 0/25/50/75/100%; beberapa template Free/Small nyata (target T1–T6, minimal 4–6 kasus representatif). Sertakan contact sheet dan PNG resolusi penuh.
- Formatter/analyzer/test dan upload preview dijalankan satu Actions run untuk satu batch koheren. Tes engine async memakai test() biasa dan Canvas(PictureRecorder), bukan testWidgets/tester.runAsync.
- Preview artwork-to-curl PNG-only; jangan build APK hanya untuk penilaian visual.
- APK debug diperlukan ketika pengguna akan menguji gerakan/audio aktual di HP. APK dan PNG relevan berasal dari satu SHA tervalidasi pada run gate yang sama.

## 9. Batas performa
- Satu Canvas renderer, satu controller/timebase/Ticker, satu image/artwork pipeline.
- Decode, layout text, komposisi artwork, dan transform dipersiapkan/cache sebelum animasi.
- Tidak ada decode gambar, parse JSON, komposisi artwork besar, atau manipulasi pixel setiap frame.
- Hindari physics engine, paper simulation, renderer/ticker/controller kedua, banyak offscreen layer, atau filter mahal tanpa bukti kebutuhan.
- Performa akhir harus diuji melalui APK pada perangkat sasaran; kelulusan tes desktop bukan bukti performa HP.
