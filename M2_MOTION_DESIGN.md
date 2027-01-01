# M2 — Rancangan Gerak Printer

**Status:** geometri/standby dan alur operasional Task 1 disetujui. Implementasi gerak produksi Task 1 belum tersedia pada source yang terakhir diaudit. Parameter runtime tidak boleh ditebak.

Dokumen ini menyimpan arahan gerak pengguna. Tidak semua detail pembahasan harus diulang di chat berikutnya. Ketidaklengkapan catatan bukan bukti bahwa pengguna belum pernah menjelaskan detail itu. Periksa riwayat percakapan yang tersedia terlebih dahulu; jangan meminta pengguna mengulang atau menggantinya dengan rancangan generik.

## 1. Arsitektur bersama
Tiga task gerak memakai satu fondasi M2, bukan tiga mesin terpisah:
- Task 1 — Free / Gift Small.
- Task 2 — Gift Large+.
- Task 3 — Dedication.

Pertahankan satu `PrinterEngineCanvas`, satu controller/timebase/Ticker, satu `PrinterStage` Canvas, satu renderer, satu player/decoder, dan satu audio manager. Tidak boleh menambah jalur paralel untuk task tertentu.

## 2. Geometri standby — DISETUJUI
Gunakan `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json` sebagai satu-satunya sumber koordinat, anchor, koneksi mekanik, dan posisi standby. Jangan mengubahnya atau meminta persetujuan ulang.

Posisi komponen dan titik anchor tidak diduplikasi di sini agar tidak ada dua sumber angka. Lampu mati pada standby dan perjalanan non-cetak; menyala hanya selama sapuan cetak.

## 3. Task 1 — Free / Gift Small

### A. Foto profil dan ornamen
- Foto dan ornamen muncul sinkron mengikuti gerakan printhead; tidak boleh tampil penuh lebih dahulu.
- Lima sapuan turun membentuk zig-zag: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan.
- Kelima sapuan mencetak/reveal. Tidak ada sapuan balik kosong.
- Setiap sapuan berada lebih rendah daripada sebelumnya dan menyelesaikan bagian foto/ornamen yang dilaluinya.
- Titik/koordinat, jarak, transisi turun, dan profil gerak rinci harus mengikuti penjelasan teknis pengguna; jangan mengarang nilai.

### B. Nama / username
- Gerakan utama kiri→kanan, mengikuti bentuk tulisan.
- Karakter gerak sedikit tersendat/berdenyut seperti sedang menulis, bukan satu luncuran lurus yang sepenuhnya halus.
- Tulisan muncul sinkron dengan gerakan printhead. Jangan membuat pola micro-stutter atau timing sendiri tanpa dasar arahan pengguna.

### C. Bingkai
- Bingkai dicetak terakhir, setelah foto/ornamen dan nama.
- Lintasan yang diminta: mulai di pojok kiri atas → pojok kanan atas → pojok kanan bawah → pojok kiri bawah → kembali ke pojok kiri atas.
- Gerakan cepat dan bersambung; tidak berhenti pada sudut. Reveal mengikuti lintasan printhead.
- Bentuk tikungan, jumlah putaran, dan profil kecepatannya tidak boleh ditebak.

### D. Return printhead
- Return terjadi setelah seluruh slot pada satu lembar penuh selesai dicetak, bukan setelah setiap kartu.
- Printhead/rakitan kembali ke posisi standby yang disetujui sebelum kertas bergerak.
- Return dan feed berurutan dan tidak overlap.
- Karakter visual mengikuti video referensi secara kualitatif; lintasan dan profil runtime tidak disalin dari video.

## 4. Alur kartu dan kertas — KEPUTUSAN PENGGUNA DIKUNCI
- Satu event cetak langsung menyelesaikan satu kartu: foto+ornamen → nama/username → bingkai. Jangan berpindah ke kartu lain di tengah kartu aktif.
- Setelah satu kartu selesai, tunggu event berikutnya. Ketika event berikutnya datang, cetak kartu pada slot selanjutnya sesuai urutan acak lembar.
- Untuk setiap lembar berkapasitas 4/5/6, buat satu urutan slot acak sebelum pencetakan lembar dimulai. Setiap slot aktif dipakai tepat sekali. Contoh kapasitas empat: 3→2→1→4.
- Pengacakan urutan slot berbeda dari pengacakan pasangan template. Posisi layout tidak berubah; jangan mengurutkan slot berdasarkan jarak terdekat.
- Kertas tidak bergerak antar-kartu. Tidak ada feed parsial/otomatis selama slot lembar belum penuh.
- Setelah semua slot terisi: printhead kembali ke standby, lalu kertas feed tepat satu kali. Lembar penuh dan seluruh kartu yang sudah tercetak bergerak bersama menuju curl dan lembar kosong berikutnya disiapkan.
- Jika tidak ada event berikutnya, lembar tetap parsial dan tidak bergerak ke curl. Jangan mengubah kebijakan tersebut tanpa persetujuan.

## 5. Feed kertas dan hasil cetak di curl
- Lingkungan printer, meja, dan rel pemandu tetap diam. Yang bergerak saat feed adalah kertas dan artwork kartu yang sudah tercetak pada lembar tersebut.
- Kartu harus tetap menempel pada kertas sepanjang feed, masuk ke zona lengkung, dan mengikuti kontur/perspektif muka curl secara realistis. Tidak boleh melayang, tampak seperti gambar datar/tempelan, menembus kertas, atau hilang mendadak.
- Peta pengguna 1536×1536: zona transisi lengkung kira-kira Y=1220–1300; muka curl oranye kira-kira Y=1300–1436. Kartu harus berhenti diam di dalam muka curl dan tidak melewati garis oranye atas (sekitar Y=1300).
- Angka tersebut batas visual 2D dari peta, bukan ukuran fisik 3D. Radius/kedalaman dan metode deformasi final belum ditentukan.

## 6. Task 2 — Gift Large+
- Urutan dasar: foto/ornamen → nama/username → bingkai.
- Gerakan tambahan diperlukan untuk tulisan di bawah bingkai.
- Gerakan menulis menggunakan karakter sedikit tersendat seperti Task 1, dengan lintasan yang mencakup lebar tulisan sebenarnya.
- Jangan mengubah layout atau membuat elemen baru. Sesuaikan gerak pada artwork template yang nyata.

## 7. Task 3 — Dedication
- Dedication memakai profil gerak tulisan tersendiri, tetapi mesin, timeline, dan renderer tetap sama.
- Acuan pengguna adalah satu lembar yang didominasi tulisan, bukan susunan kartu portrait. Gerakan terlihat me-reveal tulisan dari bagian atas ke baris-baris bawah.
- Arah dan urutan baris final, lintasan tiap baris, serta transisi belum dikunci di catatan ini; rujuk percakapan pengguna yang tersedia sebelum meminta klarifikasi.

## 8. Video, lampu, dan suara
- Video referensi: rekaman layar TikTok LIVE yang ada di Library; hanya acuan visual/kualitatif untuk karakter mekanisme, return, feed, dan curl. Jangan menyalin durasi, frame count, lintasan, atau kecepatan ke runtime.
- Lampu mati saat standby/perjalanan non-cetak dan menyala selama sapuan cetak.
- Efek suara harus mengikuti fase nyata pada timeline yang sama melalui satu audio manager. Belum ada file efek printer final yang disetujui; audio insidental dari rekaman LIVE bukan aset efek.
- Video pendamping adalah file milik pengguna yang kelak diimpor melalui Pengaturan M4. Jangan membundel rekaman referensi atau fixture sebagai video produk permanen.

## 9. Fakta implementasi M2 terakhir yang diaudit
- Sudah tersedia `PrinterEngineCanvas`, `SingleTickerPrintController`, `PrintTimeline`, `PrinterStage`, `PrinterArtworkComposer`, dan bridge Media3 ExoPlayer.
- Artwork kartu dipersiapkan sebelum animasi. Jangan membangun ulang artwork, teks, atau bitmap besar pada setiap frame.
- `PrinterStageFrameResolver` masih berupa titik sambung/callback; belum ada profil gerak produksi.
- Background yang diaudit masih satu bitmap gabungan printer/kertas/curl. `PrinterStageFrame` belum memiliki transform feed kertas, transform artwork yang mengikuti kertas, atau occlusion/deformasi curl.
- Dengan demikian, gerak Task 1, return, dan feed/curl belum terbukti di APK.

## 10. Performa dan bukti wajib
- Gunakan satu timebase dan satu renderer untuk gerak mekanik, reveal, feed kertas, lampu, dan event audio.
- Persiapan/decode aset, komposisi artwork, serta geometri/mask statis dilakukan sebelum animasi. Tidak ada decode file, komposisi ulang, atau loop manipulasi piksel per frame.
- Pilih teknik Canvas/mask/clip/deformasi paling sederhana yang benar secara visual. Menggeser raster kartu datar saja tidak boleh dipakai bila tampak melayang atau menembus curl.
- Kualitas artwork, kejernihan, perspektif, dan kelancaran tidak boleh dikorbankan demi angka RAM/CPU yang lebih kecil. Klaim performa hanya berdasarkan APK di HP sasaran.
- Setiap Actions run yang mengimplementasikan, memperbaiki, atau memvalidasi gerakan Task 1 wajib menghasilkan APK debug installable dari SHA yang sama. PNG juga wajib pada run yang sama bila aspek visual ikut dinilai. Dokumentasi-only tidak memerlukan Actions.

## 11. Status dan gerbang berikutnya
- Fokus kerja sekarang hanya Task 1. Alur operasional pada §3–5 di atas telah dikunci pengguna; jangan meminta klarifikasi ulang tentang urutan kartu, zig-zag lima sapuan, slot acak, return sebelum feed, atau feed sekali per lembar.
- Parameter/teknik yang belum didukung penjelasan pengguna atau bukti sumber tidak boleh diisi dengan tebakan. Cari dahulu detail dalam percakapan yang tersedia dan cocokkan dengan source/aset.
- Sebelum coding, pastikan rancangan implementasi Task 1 telah mencakup gerak foto, nama, bingkai, perpindahan antar-slot, return, feed, dan kartu sampai posisi diam di curl; minta persetujuan hanya untuk bagian yang benar-benar belum diputuskan.
- M3 queue/consumer produksi dan M4 UI importer video berada di luar cakupan. `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap nonaktif.
