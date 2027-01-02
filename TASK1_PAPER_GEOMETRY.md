# TASK 1 — Geometri Permukaan Kertas, Sambungan, dan Curl

Tanggal pembaruan: 2 Januari 2027

Status: **SUBTASK PRIORITAS / BLOCKING GATE.** Task 1 belum boleh masuk ke gerakan mencetak sebelum seluruh subtask geometri kertas selesai dan hasil visual disetujui pengguna.

## 1. Tujuan dan urutan besar Task 1

Task 1 dibagi menjadi dua tahap utama yang wajib berurutan:

1. **Tahap A — KERTAS (prioritas sekarang):** membuktikan bentuk permukaan kertas, mesh/grid, pemisahan layer kertas dari lingkungan printer, sambungan segmen kertas, pemetaan artwork ke permukaan, geometri tekukan, bagian bawah curl yang masuk ke dalam, dan occlusion bibir curl. Tahap ini berakhir hanya setelah hasil PNG benar-benar disetujui pengguna.
2. **Tahap B — GERAKAN MENCETAK (belum boleh dimulai):** lintasan dan reveal foto/ornamen, nama, bingkai, gerakan printhead/crossbar/slider, return, feed runtime, lampu, suara, dan timing. Pekerjaan ini menunggu persetujuan akhir Tahap A. Jangan menggabungkan pengerjaan Tahap B ke dalam validasi geometri kertas.

**Aturan penghenti:** selama Tahap A belum diterima secara visual oleh pengguna, jangan mengimplementasikan atau mengkalibrasi gerakan printhead untuk mencetak. Jangan menganggap tes otomatis, PNG yang hanya berhasil diekspor, atau status Actions SUCCESS sebagai persetujuan visual pengguna.

## 2. Referensi dan hal yang sudah dikunci

### 2.1 Grid permukaan yang menjadi acuan utama

- Gambar grid yang diberikan pengguna dan disetujui sebagai acuan utama: /PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp.
- Format sebenarnya: WEBP, RGB, 1536 × 1536 piksel.
- Gambar ini berasal dari unggahan/pilihan pengguna di percakapan 2 Januari 2027. Jangan menyebutnya sebagai gambar yang dibuat oleh implementasi grid Task 1 saat ini.
- Grid ini lebih representatif untuk bentuk keseluruhan kertas daripada model sebelumnya yang hanya memakai delapan penampang horizontal. Model delapan penampang dari percobaan sebelumnya bukan geometri final dan tidak boleh dipertahankan hanya karena sudah ditulis ke source.
- Garis grid pada gambar adalah acuan bentuk visual. Koordinat setiap persilangan, batas sisi, jalur di area transisi, dan bagian underside curl masih harus direkonstruksi serta diverifikasi; jangan mengasumsikan jarak grid seragam atau mengarang titik yang tidak terukur.
- Pengguna menduga bagian paling bawah curl pada gambar referensi mungkin perlu lebih menjorok ke dalam. Ini adalah catatan untuk diselidiki dan divisualisasikan, bukan angka atau kedalaman yang sudah disetujui.

### 2.2 Latar, artwork, layout, dan mekanisme yang harus dipertahankan

- Latar resmi printer/kertas: 1536 × 1536. Tampilan awal/standby harus tetap cocok dengan latar resmi dan komposisi statis yang telah diterima.
- Run #53, source 1c76e81c3cde6fbad6103f2888f7cfb4f9922516, adalah referensi yang diterima untuk **komposisi statis**. Bukan referensi gerakan atau bentuk curl bergerak.
- Artwork Run #53 tidak boleh dibuat ulang tanpa bukti bahwa raster sumber memang rusak. Pertahankan konten, komposisi, skala, rasio, posisi slot, font, foto, ornamen, nama, dan bingkai.
- Source M2 baseline sudah memiliki PrinterArtworkComposer yang menghasilkan raster artwork transparan 1536 × 1536 terpisah dari gambar background. PrinterStage menggambar background dan raster artwork sebagai input terpisah. Manfaatkan pemisahan ini; jangan meratakan ulang printer + kertas + artwork menjadi satu gambar bergerak.
- Layout Free/Small T1–T6 V3, Large+ V2, Dedication V2, latar resmi, serta geometri standby/anchor mekanisme v2 tetap dipertahankan. Task A hanya menyentuh permukaan/layer kertas dan cara artwork yang sudah jadi mengikuti permukaan tersebut.
- Arsitektur tetap satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, satu audio manager, serta satu jalur queue/consumer saat milestone-nya diaktifkan. Tahap A tidak menambahkan engine, renderer, ticker, player, queue, atau physics engine baru.

## 3. Subtask terurut — Tahap A: KERTAS

### A0 — Bekukan baseline dan sumber visual

Tujuan:
- Menetapkan satu baseline source bersih dan menghindari pengulangan implementasi yang ditolak.
- Menyimpan sumber visual yang akan dipakai chat berikutnya.

Pekerjaan:
- Pertahankan baseline kode sebelum implementasi Task 1: 40c493bc9db722150f525aff672908ae596ce8da.
- Pertahankan komposisi statis Run #53 sebagai pembanding visual.
- Simpan dan gunakan gambar grid pengguna dari Library dengan nama persis seperti pada §2.1.
- Pertahankan perbaikan lifecycle callback awal engine dari evaluasi Run #58 dan tes regresinya; jangan menghapus perbaikan ini saat pemulihan source.
- Simpan percobaan yang ditolak pada branch arsip agar dapat ditelusuri, tetapi jangan memakai geometri Run #63 atau percobaan delapan penampang sebagai target.

Kriteria selesai:
- Sumber gambar, background resmi, raster artwork Run #53, layout, dan peta mekanisme v2 sudah teridentifikasi.
- Tidak ada ambiguitas tentang file acuan yang dipakai.
- Tidak ada perubahan pada main.

### A1 — Rekonstruksi grid permukaan dari gambar pengguna

Tujuan:
- Menghasilkan jaringan kontrol yang benar-benar mengikuti permukaan kertas pada gambar referensi, termasuk jalur melengkung bagian depan dan underside.

Pekerjaan:
- Identifikasi batas kiri/kanan kertas dan setiap persilangan garis horizontal/vertikal yang terlihat.
- Rekonstruksi setiap baris/kolom berdasarkan posisi aktual pada gambar. Simpan koordinat titik kontrol dalam data terstruktur, bukan angka tersebar atau faktor persentase yang ditebak di painter.
- Pertahankan variasi perspektif antarbaris dan perubahan jarak garis yang memang tampak pada referensi; jangan memaksakan grid persegi seragam.
- Telusuri garis dari bidang datar ke area transisi, bibir depan, permukaan muka curl, lalu bagian kertas yang berbelok masuk ke bawah. Pastikan garis vertikal dan horizontal tetap tersambung dan tidak meloncat.
- Periksa khusus dugaan pengguna bahwa underside curl harus lebih menjorok ke dalam. Tampilkan bentuk yang didukung gambar acuan dan perbandingan visual; jangan menetapkan kedalaman tersembunyi yang tidak terlihat sebagai fakta.
- Beri identitas titik/garis/row supaya titik yang sama dapat dilacak pada overlay dan source.

Kriteria selesai:
- Grid mengikuti batas kertas dan seluruh garis pada gambar referensi, bukan hanya beberapa penampang.
- Tidak ada titik kontrol yang dikarang atau disamarkan sebagai pengukuran.
- Transisi dari bidang datar sampai bagian bawah curl mempunyai alur kontinu.
- Overlay grid dapat diperiksa pengguna pada resolusi 1536 × 1536 dan crop detail curl.

### A2 — Pisahkan layer bergerak tanpa mengubah tampilan standby

Tujuan:
- Membuat kertas dapat bergerak sementara printer, meja, rel, dan komponen lingkungan tetap diam.

Pekerjaan:
- Audit gambar background gabungan dan tentukan bagian yang termasuk lingkungan statis, kertas/tekstur, area bukaan printer, serta bibir/lip curl di depan.
- Pisahkan hanya layer yang dibutuhkan untuk simulasi kertas. Jangan mendesain ulang printer, rel, meja, pencahayaan, atau tekstur.
- Bentuk komposit posisi awal dari layer-layer tersebut dan cocokkan dengan background resmi serta referensi statis Run #53.
- Periksa area bekas kertas yang dipisahkan agar tidak meninggalkan lubang, ghost edge, bayangan ganda, atau sambungan terlihat.

Kriteria selesai:
- Pada posisi diam, hasil komposit tampak sama dengan background resmi dan Run #53.
- Lingkungan printer/meja/rel tidak berubah.
- Tidak ada seam atau perbedaan pencahayaan/tekstur di area pemisahan.

### A3 — Model koordinat material dan mesh bersama

Tujuan:
- Memastikan kertas kosong/segmen baru dan seluruh artwork berada pada satu permukaan yang sama.

Pekerjaan:
- Tetapkan koordinat material kertas yang stabil. Satu titik material harus mempunyai identitas yang sama saat ditampilkan pada kertas dan saat ditempeli artwork.
- Bangun mesh dengan baris/kolom yang mengikuti hasil A1; jumlah segmen mengikuti kebutuhan bentuk yang terukur, bukan angka arbitrer untuk menyesuaikan percobaan lama.
- Gunakan fungsi pemetaan permukaan yang sama untuk kertas, segmen kertas baru yang keluar dari mulut printer, dan raster artwork.
- Tetapkan sambungan antarsegmen yang identik: posisi ujung, lebar, arah tekstur, skala, serta pencahayaan tidak boleh berbeda.
- Hindari gap, overlap, double edge, perbedaan lebar kiri/kanan, dan lompatan posisi saat segmen baru menggantikan posisi awal lembar lama.

Kriteria selesai:
- Titik material yang sama menghasilkan posisi sama pada layer kertas dan artwork.
- Sambungan segmen tetap tertutup dan menyatu sepanjang transisi.
- Tidak ada frame yang membuat kertas baru muncul sebagai bidang transparan atau lembar terpisah.
- Jumlah titik/segmen mesh cukup untuk mengikuti kontur, tetapi tidak dibuat berlebihan tanpa manfaat visual.

### A4 — Pasang artwork Run #53 pada permukaan tanpa membuat ulang artwork

Tujuan:
- Memastikan artwork kartu melekat pada kertas secara geometris.

Pekerjaan:
- Gunakan raster transparan yang dibuat oleh PrinterArtworkComposer; pertahankan data layout dan urutan slot fisik yang sudah disetujui.
- Pada transformasi identitas/posisi awal, hasil harus cocok dengan Run #53. Jangan mengubah komposisi untuk menyesuaikan grid.
- Terapkan mesh/koordinat material yang sama seperti A3 sehingga semua kartu dan bagian artwork bergerak bersama kertas.
- Periksa rasio kartu, lingkaran/avatar, teks, ornament, bingkai, dan jarak antar-kartu di bidang datar serta sepanjang transisi.
- Jangan memindahkan kartu ke slot baru, mengubah ukuran layout, atau membuat raster baru setiap frame.

Kriteria selesai:
- Tampilan awal sama dengan Run #53.
- Tidak ada drift antara artwork dan tekstur/tepi kertas.
- Proporsi kartu tetap wajar; tidak ceper, melebar, menyempit secara aneh, atau tampak seperti stiker.
- Raster artwork disiapkan sebelum gerakan; tidak ada komposisi/decode/bitmap besar setiap frame.

### A5 — Transisi curl, underside, dan occlusion bibir curl

Tujuan:
- Membentuk kertas yang benar-benar terlihat berbelok ke depan dan masuk ke dalam curl, bukan berhenti sebagai bidang yang hanya ditekuk.

Pekerjaan:
- Sambungkan geometri bidang datar ke transisi curl dan muka depan secara halus.
- Bentuk underside dengan arah menjorok ke bagian dalam printer sesuai bukti visual. Bagian paling bawah harus diperiksa terhadap gambar grid pengguna; jangan menebak ukuran fisik/radius dari koordinat 2D.
- Pertahankan ketebalan visual/tepi kertas dan tekstur agar tidak tampak transparan, berlipat tajam, atau terputus.
- Tempatkan lip curl di depan untuk menutupi bagian kertas dan artwork yang memang masuk ke belakangnya.
- Occlusion sebagian kartu oleh bibir curl secara progresif adalah perilaku yang diinginkan. Jangan salah menganggapnya kerusakan clipping; yang harus ditolak adalah batas occlusion yang tidak mengikuti bentuk curl, artwork menembus bibir, proporsi rusak, atau hilang mendadak.
- Tetapkan posisi akhir lembar/kartu di dalam area muka curl sesuai batas visual yang telah disetujui. Kartu berhenti diam setelah posisi akhir tercapai.

Kriteria selesai:
- Tidak ada celah, bagian kertas yang melayang, permukaan yang saling menembus, atau lipatan yang tidak masuk akal.
- Underside benar-benar masuk ke bagian dalam secara visual dan tidak tampak seperti lembar hanya melengkung ke luar.
- Lip menutup kartu secara progresif sesuai permukaan.
- Posisi akhir stabil dan seluruh kartu berada pada batas curl yang disetujui.

### A6 — Paket PNG diagnostik dan pemeriksaan silang

Tujuan:
- Membuktikan hasil geometri sebelum menyentuh gerakan printhead.

PNG wajib:
1. Grid referensi pengguna dan hasil rekonstruksi ditampilkan berdampingan atau ditumpuk secara terukur.
2. Overlay grid penuh di atas background resmi.
3. Detail/crop bidang datar, titik transisi, bibir depan, dan underside curl.
4. Komposit idle tanpa overlay untuk dibandingkan dengan Run #53.
5. Komposit dengan raster artwork Run #53 pada beberapa posisi permukaan: awal, selama perpindahan, masuk transisi, occlusion sebagian, dan posisi akhir. Ini adalah uji kertas/feed secara visual, bukan animasi gerakan mencetak.
6. Diagnostik sambungan segmen kertas pada beberapa posisi, sehingga seam/overlap dapat terlihat.

Kriteria selesai:
- Setiap PNG berasal dari source SHA yang tercatat dan background/artwork resmi yang sama.
- Seluruh tahap di atas tersedia; tidak hanya satu gambar yang tampak baik.
- Gambar detail underside curl cukup besar untuk dinilai.
- Hasil diperiksa secara visual sebelum disampaikan. Status file berhasil dibuat tidak sama dengan hasil visual benar.

### A7 — Persetujuan pengguna sebagai gate akhir Tahap A

Pengguna akan menilai:
- akurasi grid terhadap gambar referensi;
- batas dan perspektif kertas;
- bentuk bagian bawah curl/arah masuk ke dalam;
- kesinambungan tekstur dan sambungan segmen;
- kesatuan artwork dengan permukaan;
- proporsi kartu;
- lip/occlusion dan posisi akhir.

Tahap A hanya berstatus **SELESAI/DISETUJUI** setelah pengguna secara jelas menerima hasil PNG. Perbaikan dilakukan pada aspek yang ditolak, lalu seluruh tampilan terkait diperiksa lagi. Jangan lanjut ke Tahap B hanya karena asisten merasa hasilnya cukup baik.

## 4. Tahap B — Gerakan mencetak (TERKUNCI / MENUNGGU A7)

Setelah A0–A7 selesai dan disetujui pengguna, baru lanjut ke rancangan dan implementasi gerakan mencetak Task 1:
- satu event menyelesaikan satu kartu penuh;
- foto/ornamen lima sapuan zig-zag aktif;
- nama dari kiri ke kanan dengan karakter sedikit tersendat;
- bingkai terakhir mengikuti perimeter;
- urutan slot acak satu kali per lembar sesuai keputusan pengguna;
- kertas tidak bergerak di antara kartu;
- setelah lembar penuh, mekanisme kembali standby lalu kertas feed satu kali;
- lampu dan suara sinkron dengan satu timeline/audio manager.

Detail gerakan lengkap tetap berada di M2_MOTION_DESIGN.md. Jangan mengubah keputusan operasional tersebut dan jangan mulai Task 2/3.

## 5. Arsitektur dan batas performa

- Satu PrinterStage Canvas renderer.
- Satu PrinterEngineCanvas, controller/timebase/Ticker, dan PrintTimeline.
- Satu player/decoder dan satu audio manager.
- Tidak menggunakan physics engine untuk kertas.
- Decode gambar, komposisi artwork, pembentukan mesh, mask, dan cache dipersiapkan sebelum frame animasi; per-frame cukup memakai transformasi/vertex dan raster yang sudah tersedia.
- Jangan membuat bitmap besar atau mengomposisi ulang artwork pada setiap frame.
- Kualitas gambar, tekstur, proporsi, dan realisme tidak boleh dikorbankan demi klaim ringan. Pengukuran perangkat baru dilakukan pada tahap uji gerakan setelah gate geometri.

## 6. Aturan GitHub Actions khusus tahap ini

- Tahap A adalah PNG-only. Jangan membuat APK dan jangan menambahkan [device-eval].
- Dokumentasi-only tidak boleh memicu Actions.
- Sebelum satu push validasi, audit lengkap source, test, import, dependency, formatter, workflow, file output, dan sumber aset. Jangan gunakan Actions untuk menemukan typo/analyzer error yang bisa ditemukan sebelumnya.
- Satu batch source yang saling terkait → satu commit koheren → satu Actions run.
- Wajib mencatat trigger SHA dan VALIDATED_SOURCE_SHA. Jika workflow membuat commit formatter otomatis, SHA hasil format itulah source yang harus dipakai semua tes dan PNG.
- Periksa bahwa hanya satu run baru terpicu. Jangan mendorong commit kecil berturut-turut untuk memperbaiki kesalahan yang semestinya ditemukan sebelum run.
- APK hanya boleh dibuat pada tahap berikutnya ketika pengguna memang siap menguji gerakan aktual di perangkat. APK dan PNG harus berasal dari satu SHA yang sama.

## 7. Catatan kegagalan dan larangan mengulang

- Pendekatan grid delapan penampang yang ditambahkan pada commit e49d863 dan diformat menjadi c7b5dc4 belum mendapat persetujuan visual dan bukan mesh final.
- Actions Run #64 (53219021836) gagal pada Flutter analyzer, pada printer_paper_surface_geometry.dart:249 karena dua argumen double diberikan ke parameter bertipe int?. Tes/PNG tidak berjalan; APK dilewati. Jangan menganggap ada PNG diagnostik valid dari Run #64.
- Run #63 dan percobaan geometri sebelumnya ditolak pengguna sebagai tambal sulam. Simpan hanya sebagai riwayat, bukan referensi geometri atau gerak.
- Perbaikan lifecycle callback awal engine dari evaluasi Run #58 tetap dipertahankan; jangan buang saat memperbarui geometri.
- Jangan menyalin angka, grid, koordinat, atau faktor perkiraan dari percobaan yang ditolak.
- Jangan menyatakan kertas, mesh, sambungan, artwork-following, atau curl sudah selesai sebelum A7.

## 8. Status chat berikutnya

Mulai dengan membaca START_HERE.md, CURRENT_STATE.md, dan dokumen ini. Ambil gambar referensi dari Library pada path §2.1. Periksa HEAD M2 dan status Actions terbaru. Langkah implementasi berikutnya adalah rekonstruksi visual/overlay grid berdasarkan referensi pengguna, bukan gerakan printhead. Tampilkan overlay untuk diperiksa pengguna sebelum mengunci koordinat/mesh dan sebelum mengubah source runtime. Jangan mengulang diskusi layout Run #53 atau geometri standby mekanisme v2.
