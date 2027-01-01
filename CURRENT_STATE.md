# CURRENT_STATE — PFP Printer Android

Tanggal checkpoint: 2 Januari 2027

## Status proyek
- Repository resmi: `yogaadiari-sys/Printer-Live`.
- M1 selesai pada `main`; M2 aktif pada `m2/engine-player-foundation-20270101`; catatan berada di `project-notes`.
- M2 belum digabung ke `main`.
- Periksa HEAD live semua branch sebelum bekerja. SHA di bawah adalah bukti terakhir yang tersimpan, bukan asumsi HEAD saat chat baru.

## Bukti terakhir
- Baseline source/test M2 yang diformat dan lulus Actions Run #53: `2b2c87e4eb12b31543f365f11bbec9661e2f3532`.
- Run #53: formatter PASS, analyzer PASS, 23 tes Flutter PASS.
- Artifact preview `pfp-m2-visual-previews-53` berisi 15 PNG full-scene untuk T1–T6, Large+ 04–09, Dedication 10–12, serta contact sheet.
- Pengguna menerima komposisi statis Run #53. Jangan minta penilaian ulang atau mengulang pembuatan preview tanpa perubahan visual yang diminta.
- Run #53 tidak membuat APK dan tidak menguji gerakan, audio, atau performa pada HP.
- Tidak ada perubahan source, APK, atau Actions baru dari checkpoint konsultasi Task 1.

## Cakupan aktif
**M2 Task 1 — Free/Gift Small saja.** Task 2 Large+, Task 3 Dedication, M3, dan M4 tidak dibuka kecuali pengguna meminta.

### Alur Task 1 yang sudah dikunci
1. Satu event cetak langsung menyelesaikan satu kartu: foto profil + ornamen → nama/username → bingkai. Jangan pindah ke kartu lain di tengah kartu aktif.
2. Foto/ornamen dicetak dengan lima sapuan zig-zag turun: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. Semua sapuan mencetak; tidak ada lintasan balik kosong.
3. Setelah satu kartu selesai, tunggu event berikutnya. Slot berikutnya mengikuti urutan acak yang dibuat sekali untuk satu lembar; setiap slot aktif dipakai tepat sekali. Contoh kapasitas empat: 3→2→1→4. Jangan mengubahnya menjadi urutan slot terdekat.
4. Template 4/5/6 kartu dan geometri setiap template tetap. Pemilihan template sheet 50:50 (T1/T2, T3/T4, T5/T6) terpisah dari pengacakan urutan slot.
5. Kertas tidak bergerak di antara kartu. Sebelum semua slot terisi, tidak ada feed parsial/otomatis.
6. Setelah lembar penuh: printhead kembali ke standby, kemudian kertas feed tepat satu kali. Return dan feed berurutan serta tidak overlap. Semua kartu tetap melekat pada lembar, mengikuti perspektif/curl, dan berhenti di dalam kotak oranye muka curl; tidak melewati batas atasnya.

Rincian gerakan nama, bingkai, mekanik, return, feed/curl, serta hal yang masih harus ditetapkan ada di `M2_MOTION_DESIGN.md`. Jangan mengulang pertanyaan yang sudah dijawab di sana.

## Geometri dan tampilan yang sudah diterima
- Layout Free/Small T1–T6 V3 dan komposisi statis Run #53 diterima; jangan dibuka ulang.
- Geometri, anchor, sambungan crossbar-slider-printhead, dan posisi standby disetujui. Satu-satunya sumber koordinat mekanik adalah `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`.
- Latar resmi 1536×1536 tetap utuh pada posisi awal. Lingkungan printer, meja, dan rel tetap diam.
- Zona transisi curl kira-kira Y=1220–1300; area akhir muka curl kira-kira Y=1300–1436. Ini batas visual 2D dari peta pengguna, bukan ukuran fisik 3D.

## Fakta source M2 terakhir yang diaudit
- Sudah ada satu `PrinterEngineCanvas`, satu `SingleTickerPrintController`/timebase/Ticker, satu `PrinterStage` Canvas, satu `PrintTimeline`, `SyntheticPrintJob`, `PrinterArtworkComposer`, satu bridge Media3 ExoPlayer, dan satu audio manager.
- Artwork kartu disiapkan sebelum animasi; jangan membangun ulang artwork atau decode aset pada setiap frame.
- `PrinterStageFrameResolver` belum berisi profil/lintasan gerak produksi.
- Background saat audit masih satu bitmap gabungan printer/kertas/curl. Jalur feed kertas, transform artwork yang mengikuti kertas, serta occlusion/deformasi curl belum tersedia.
- Karena itu gerak Task 1, return, dan feed/curl belum terbukti di APK. Jangan menyatakan fitur tersebut sudah diterapkan.

## Batas keselamatan dan media
- `commonMsgIdVerified=false` tetap wajib. Gift LIVE produksi dan auto-print tetap nonaktif; jangan membuka gate ini tanpa bukti dan keputusan terpisah.
- Video pendamping dan efek suara printer final belum tersedia. Rekaman LIVE hanya referensi visual; audionya bukan aset efek printer.
- Video pendamping adalah file milik pengguna yang kelak diimpor melalui Pengaturan M4, bukan video produk permanen yang dibundel.

## Langkah berikutnya
Lanjutkan pembahasan teknis Task 1 berdasarkan arahan pengguna yang sudah diberikan, lalu cocokkan dengan batas source M2 di atas. Jangan memulai rancangan generik atau meminta pengguna mengulang penjelasan. Jika rincian dari percakapan sebelumnya tidak tersedia pada konteks kerja, nyatakan batas akses itu dengan jujur; jangan mengarang lintasan atau menganggap pengguna belum pernah menjelaskannya.

Belum boleh coding atau menetapkan parameter runtime yang belum disetujui. Setelah rancangan yang sesuai arahan pengguna disetujui, gabungkan perubahan yang saling terkait dalam satu batch yang dapat diuji. Setiap Actions run untuk mengimplementasikan/mengubah/memvalidasi gerakan Task 1 wajib menghasilkan APK debug installable dari SHA yang sama; sertakan PNG pada run yang sama bila visual ikut dinilai.
