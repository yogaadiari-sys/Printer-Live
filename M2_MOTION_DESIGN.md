# M2 — Rancangan Gerak Printer (Tiga Task)

**Status: ARAHAN PENGGUNA TERCATAT — RANCANGAN BELUM FINAL / BELUM DISETUJUI UNTUK CODING**

Tanggal pencatatan: 2 Januari 2027  
Repository: `yogaadiari-sys/Printer-Live`  
Branch dokumentasi: `project-notes`  
Branch source M2: `m2/engine-player-foundation-20270101`

Dokumen ini adalah catatan khusus untuk pekerjaan gerakan M2. Baca sebelum melanjutkan diskusi, membuat rancangan final, atau mengubah source gerak. Tujuannya agar arahan pengguna tidak perlu dijelaskan ulang bila chat terputus.

## 1. Pembagian kerja menjadi tiga task gerakan

Pengguna meminta pekerjaan gerak dibagi berdasarkan tiga kelompok kartu. Ketiganya merupakan tiga profil/tugas gerak berbeda, **bukan** tiga mesin, renderer, controller, atau Ticker terpisah.

1. **Task 1 — Free / Gift Small**
2. **Task 2 — Gift Large+**
3. **Task 3 — Dedication**

Ketiga task tetap harus berjalan melalui fondasi M2 yang sama: satu `PrinterEngineCanvas`, satu controller/timebase/Ticker, satu `PrinterStage` Canvas, satu renderer, satu player/decoder, dan satu audio manager. Tidak boleh membangun tiga mesin paralel.

## 2. Posisi standby — DISETUJUI ULANG OLEH PENGGUNA

Pengguna menyatakan setuju dengan posisi standby yang telah dipetakan. Gunakan kembali posisi dan sambungan dari `MECHANISM_MAPPING.md` serta `MECHANISM_MAPPING_v2.json`; jangan meminta persetujuan ulang atau mengubah geometri.

Koordinat standby pada kanvas 1536×1536 yang sudah tercatat:
- Crossbar: (206, 215), ukuran 1125×41.
- Slider kiri: (107, 176), ukuran 113×119.
- Slider kanan: (1318, 178), ukuran 110×115.
- Printhead: (670, 200), ukuran 195×127.
- Printhead berada di tengah crossbar dan lampu mati.

Persetujuan standby/geometri ini **bukan** persetujuan terhadap lintasan kerja, urutan fase, kecepatan, akselerasi, durasi, jeda, batas gerak, atau gerakan return.

## 3. Task 1 — Free / Gift Small

Pengguna meminta tepat tiga gerakan utama dengan urutan berikut.

### Gerakan 1 — cetak foto profil dan ornamen
- Printhead melakukan **lima sapuan** untuk mencetak foto profil, dari bagian atas menuju bagian bawah foto.
- Keluaran foto profil harus muncul sinkron dengan posisi/progres printhead.
- Ornamen pada area yang sama juga harus muncul bersama sapuan printhead: ketika sapuan melewati bagian atas, bagian atas foto dan ornamen terkait ikut terlihat; proses berlanjut ke bawah sampai foto serta ornamen seluruhnya muncul.
- Foto profil dan ornamen tidak boleh muncul lebih dahulu secara penuh lalu printhead menyusul. Reveal harus mengikuti gerakan cetak yang sedang berlangsung.
- **Interpretasi sementara yang perlu dikonfirmasi:** lima sapuan tersebut dimaksudkan sebagai lima lintasan horizontal kiri-ke-kanan, dengan posisi setiap lintasan berikutnya bergeser semakin ke bawah. Arah/lintasan lima sapuan belum dikunci sebelum pengguna mengonfirmasi.

### Gerakan 2 — cetak nama / username
- Printhead bergerak dari kiri ke kanan mengikuti tulisan.
- Gerakan dibuat sedikit tersendat/berdenyut agar terasa seperti sedang menulis atau mencetak karakter, bukan satu luncuran halus tanpa karakter.
- Reveal tulisan harus mengikuti gerakan printhead. Detail pola jeda mikro, akselerasi, dan lintasan karakter belum ditetapkan.

### Gerakan 3 — cetak bingkai
Urutan lintasan yang diminta:
1. Mulai dari pojok kiri atas bingkai.
2. Bergerak ke pojok kanan atas.
3. Bergerak turun ke pojok kanan bawah.
4. Bergerak ke kiri menuju pojok kiri bawah.
5. Bergerak naik kembali ke pojok kiri atas, yaitu titik awal.

Karakter gerak:
- Cepat, terasa seperti gerakan memutar/menelusuri bingkai.
- Tidak boleh ada jeda berhenti pada sudut-sudut bingkai; perubahan arah harus berlangsung menyambung.
- Bingkai muncul mengikuti printhead menelusuri lintasannya, dan merupakan bagian terakhir setelah foto/ornamen serta nama.
- Jumlah putaran, profil tikungan, dan parameter geraknya belum ditetapkan.

## 4. Task 2 — Gift Large+

Urutan dasar sama dengan Task 1:
1. Cetak foto profil dan ornamen.
2. Cetak tulisan nama/username.
3. Cetak bingkai terakhir.

Perbedaan yang diminta:
- Gift Large+ mempunyai tulisan tambahan di bawah bingkai.
- Gerakan menulis nama/username pada Gerakan 2 juga digunakan untuk tulisan di bawah bingkai.
- Lintasan disesuaikan dengan lebar tulisan tambahan yang lebih besar; tidak boleh memaksakan panjang sapuan Free/Small bila teks membutuhkan rentang yang lebih lebar.
- Karakter geraknya tetap sedikit tersendat seperti menulis, dengan reveal sinkron terhadap printhead.
- Detail apakah nama di area lain juga ada pada template tertentu harus mengikuti isi komposisi template yang sebenarnya; jangan membuat elemen baru atau mengubah layout yang telah disetujui.
- Bingkai tetap menjadi tahap terakhir sesuai arahan pengguna.

## 5. Task 3 — Dedication

- Dedication memiliki profil gerak tersendiri, bukan menyalin tiga gerakan Task 1.
- Pengguna menunjuk bagian video referensi yang memperlihatkan **satu lembar dengan isi utama berupa tulisan**, bukan lembar yang berisi susunan beberapa kartu foto/gift.
- Gerakan Dedication diminta kurang lebih mengikuti karakter contoh video tersebut.
- Pemeriksaan video menemukan bagian lembar teks yang reveal-nya berlangsung berurutan dari teks bagian atas menuju baris-baris bawah. Printhead/rakitan terlihat berpindah mengikuti progres penulisan ke bagian yang lebih bawah.
- Ini hanya deskripsi visual kualitatif untuk menyamakan pemahaman. Urutan baris final, arah sapuan per baris, pola perpindahan antarbaris, bentuk akselerasi, jeda, dan batas gerak masih perlu dibahas bersama pengguna.

Video referensi yang diperiksa:
`/Screenrecorder-2026-12-10-05-44-04-957.mp4` (Library root). Bagian lembar teks/Dedication dapat dikenali dari satu halaman yang didominasi tulisan kutipan dan teks tambahan, bukan susunan kartu portrait. Jangan menganggap setiap bagian video sebagai Dedication; gunakan lembar teks tersebut sebagai referensi visual yang dimaksud pengguna.

## 6. Kecepatan dan sinkronisasi reveal

Arahan pengguna:
- Gerakan yang diinginkan **cepat**, kurang lebih seperti kecepatan yang terlihat dalam video referensi.
- Video hanya menjadi pembanding visual/kualitatif untuk rasa cepat dan karakter gerak. Jangan menyalin angka, durasi, frame count, lintasan, atau timing video ke runtime.
- Belum ada angka kecepatan, percepatan, durasi, jeda, travel, batas gerak, atau jumlah sapuan runtime yang disetujui.

Ketentuan reveal:
- Hasil cetak wajib sinkron dengan gerakan printhead.
- Khusus foto profil, reveal berjalan dari bagian atas ke bawah sesuai sapuan printhead.
- Ornamen pada area foto muncul bersama bagian foto yang sedang dilewati printhead, sampai keseluruhan foto dan ornamen selesai terlihat.
- Nama/username muncul mengikuti gerakan menulis kiri-ke-kanan.
- Bingkai muncul paling akhir ketika printhead menelusuri lintasan bingkai.
- Task 2 mengikuti aturan yang sama, termasuk tulisan di bawah bingkai.
- Task 3 mengikuti urutan reveal tulisan Dedication yang akan disepakati berdasarkan pemahaman video.

Seluruh gerakan, reveal, lampu, suara, serta perpindahan fase harus berasal dari satu timebase. Tidak boleh ada ticker atau timer terpisah untuk reveal. Kertas, curl, latar, dan rel tetap statis sesuai keputusan sebelumnya.

## 7. Lampu, suara, standby, return, dan media

- Pertahankan keputusan yang sudah ada: lampu mati pada standby dan perjalanan non-cetak; lampu hanya menyala selama fase pencetakan yang sesuai.
- Suara mekanis harus mengikuti fase dan gerakan aktual melalui satu audio manager. Audio final belum tersedia; jangan mengarang atau menganggap sampel final sudah ada.
- Video pendamping tetap merupakan file milik pengguna yang kelak diimpor melalui Pengaturan M4, bukan video permanen bawaan aplikasi. Satu ExoPlayer/decoder tetap dipakai.
- Gerakan return ke standby harus menjadi bagian dari rancangan akhir; lintasan dan timing return belum disetujui hanya karena posisi standby sudah diterima.

## 8. Fakta implementasi M2 saat ini

- `PrinterEngineCanvas`, `SingleTickerPrintController`, `PrintTimeline`, dan `PrinterStage` sudah tersedia dan terhubung.
- `PrinterStageFrameResolver` masih merupakan callback/titik sambung; belum ada lintasan/pose/reveal produksi.
- `PrinterStageFrame` sudah menyediakan posisi empat komponen, satu raster artwork transparan siap gambar, `revealClip`, dan input glow lampu.
- Artwork sudah disiapkan sebelum animasi melalui `PrinterArtworkComposer`; jangan membangun ulang artwork setiap frame.
- Source/test M2 terakhir yang divalidasi Run #53 tetap `2b2c87e4eb12b31543f365f11bbec9661e2f3532`. Run #53 lulus formatter, analyzer, dan 23 tes Flutter, tetapi tidak menguji gerakan atau menghasilkan APK.

## 9. Hal yang belum disetujui — jangan diisi dengan tebakan

- Makna arah lima sapuan foto pada Task 1 (konfirmasi pengguna diperlukan).
- Lintasan tepat dan pola pembalikan untuk lima sapuan tersebut.
- Detail gerakan menulis yang sedikit tersendat: bentuk gerak mikro dan transisi antarhuruf.
- Jumlah putaran bingkai dan bentuk tikungan tanpa berhenti di sudut.
- Urutan/lintasan tepat untuk baris-baris teks Dedication.
- Profil akselerasi, kecepatan, durasi, jeda, travel, batas gerak, lampu per subfase, event audio, dan return.
- Strategi uji serta parameter final yang harus dikalibrasi melalui APK debug di perangkat.

## 10. Gerbang sebelum implementasi

1. Selesaikan klarifikasi arah lima sapuan foto.
2. Bahas rancangan penuh tiga task beserta fase bersama: standby, persiapan posisi, perpindahan vertikal, scan, reveal, lampu, suara, dan return.
3. Jelaskan fakta terverifikasi, usulan, kelebihan, dan kelemahan metode yang direkomendasikan.
4. Dapatkan persetujuan eksplisit pengguna atas rancangan lengkap.
5. Baru setelah itu implementasikan resolver/profil pada fondasi M2 yang ada. Jangan membuat mesin, renderer, controller, Ticker, player, audio manager, atau komposer artwork baru.
6. Saat gerakan/audio akan dinilai di HP, satu run yang sama wajib menghasilkan APK debug installable. Sertakan PNG preview pada run yang sama bila aspek visual juga dinilai.

M3 (queue/consumer produksi) dan M4 (UI importer video) tetap di luar cakupan. `commonMsgIdVerified=false` wajib dipertahankan; Gift LIVE produksi dan auto-print tetap nonaktif.
