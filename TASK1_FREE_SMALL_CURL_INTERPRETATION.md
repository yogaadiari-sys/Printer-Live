# KLARIFIKASI VISUAL TASK 1 — LEMBAR FREE/SMALL DAN CURL

**Status: keputusan eksplisit pengguna, 2 Januari 2027. Wajib dibaca sebelum mengubah implementasi Task 1.** Dokumen ini mengoreksi asumsi lama yang menyebabkan preview Run #89 salah secara konsep. Bila ada teks lama yang menyebut "kartu terakhir" atau setiap kartu ditransformasikan terpisah, teks lama tersebut batal.

## 1. Isi satu lembar sebelum menggulung

- Free/Gift Small menggunakan salah satu template lembar V3 yang telah disetujui: T1/T2 berisi 4 kartu, T3/T4 berisi 5 kartu, dan T5/T6 berisi 6 kartu.
- Ketika proses cetak selesai, semua kartu sudah berada pada posisi, ukuran, jarak, orientasi, dan geometri slot yang ditetapkan template terpilih. Layout bukan disusun ulang oleh animasi.
- Gerakan curl terjadi setelah satu lembar penuh tercetak, bukan setelah setiap kartu selesai.
- Satu lembar berisi semua artwork tersebut harus terasa seperti satu lembar kertas utuh yang menggulung. Kartu tetap menjadi bagian dari lembar yang sama.

## 2. Cara membaca gerakan dan hasil akhirnya

- Animasi harus memakai satu pemetaan permukaan yang kontinu untuk **seluruh raster artwork lembar**, bukan menggerakkan kartu sebagai objek yang berdiri sendiri.
- Saat lembar menggulung, kartu-kartu di posisi/baris bagian atas template yang masih berada pada sisi curl adalah kartu yang tetap terlihat.
- Kartu-kartu yang berada di bawahnya berangsur tertutup/tergulung dan menghilang dari pandangan. Visibilitas ini harus keluar secara alami dari posisi kartu pada lembar dan pemetaan permukaan, bukan dari pemilihan slot terakhir, nomor indeks, atau kartu yang sengaja disisakan.
- Batas akhir harus terlihat seperti artwork benar-benar mengikuti kontur muka curl. Perspektif dan foreshortening hanya boleh berasal dari permukaan gulungan yang sama.
- Pertahankan ukuran dan proporsi kartu semaksimal mungkin. Jangan mengecilkan kartu secara arbitrer, mengubah skala tiap kartu, atau memaksa kartu menjadi kecil agar muat di curl. Kompresi perspektif harus halus, masuk akal secara visual, dan konsisten pada seluruh lembar.
- Tidak boleh ada kartu melayang di ruang bagian dalam mesin, menembus badan printer, terpisah dari lembar, atau berpindah sendiri ke mulut printer.

## 3. Batas scene dan renderer

- Background resmi 1536×1536, kertas pada background, curl, badan printer, meja, dan rel tetap diam pada koordinat aslinya.
- Ini ilusi visual 2D pada artwork, bukan simulasi fisik lembar kertas. Jangan menggeser, menggulung, mendeformasi, atau mengganti background/kertas statis itu.
- Implementasi menggambar satu komposit raster artwork lembar menggunakan satu transformasi/pemetaan permukaan global (misalnya pemetaan mesh ringan yang dipersiapkan untuk satu raster). Semua slot mengikuti pemetaan yang sama.
- DILARANG: loop transformasi per kartu; jalur khusus untuk kartu terakhir; target titik mulut printer bagi kartu satu per satu; skala berbeda per kartu; pemindahan kartu yang merusak posisi relatif template; generated backing/clean plate; renderer, ticker, controller, atau bitmap besar baru per frame.
- Clip dan occlusion harus membuat artwork hanya tampak pada area kertas/curl yang benar. Artwork yang sudah melewati sisi gulungan tertutup secara alami; tidak boleh muncul di dalam ruang mesin.

## 4. Preview dan penerimaan

- Preview utama harus berupa **GIF animasi**, bukan hanya lima gambar statis.
- Buat enam GIF terpisah, satu per template T1–T6, yang memperlihatkan transisi utuh dari lembar dengan semua kartu terlihat hingga keadaan akhir curl. Animasi perlu memiliki frame perantara yang cukup agar arah gerak dan kontinuitas dapat dinilai.
- Gunakan artwork Free/Small nyata hasil komposisi template dan painter Canvas yang sama dengan jalur aplikasi. Jangan mengganti preview dengan grid kosong atau gambar ilustrasi buatan.
- Sertakan contact sheet/frame still yang membantu membandingkan T1–T6, serta README yang menyatakan template dan parameter frame.
- GIF harus memperlihatkan bahwa tata letak relatif tetap terikat pada satu lembar, kartu bawah berangsur hilang, kartu atas yang tersisa mengikuti kontur curl, skala tidak mengecil secara arbitrer, dan tidak ada kartu di dalam mesin.
- Lulus formatter, analyzer, test, atau CI bukan persetujuan visual pengguna. Status penerimaan preview GIF dicatat pada bagian 5; status penyelesaian seluruh Task 1 dicatat di ACTIVE_WORK.md.
- Preview visual tidak memerlukan APK. Jangan membuat APK sampai gate uji gerakan/audio aktual di perangkat memang diperlukan.

## 5. Status penerimaan preview — 2 Januari 2027

Enam GIF T1–T6 pada Run #120 (SHA `23a1e20666fec4623f28e6c30221b7e675978985`, artifact `18474209338`) telah diperiksa dan **diterima pengguna** pada 2 Januari 2027.

Penerimaan berlaku untuk hasil visual whole-sheet curl yang dirinci pada bagian 1–3. Jadikan hasil Run #120 sebagai baseline visual dan jangan mengulang preview/penilaian tanpa bug konkret atau perubahan perilaku visual. Penerimaan GIF **tidak** berarti keseluruhan Task 1 selesai: gerak mekanik saat mencetak, urutan scan/nama/bingkai, return printhead, timeline runtime, audio, dan performa pada perangkat masih berada dalam cakupan pekerjaan M2.

## 6. Koreksi histori

- Preview Run #89 dan algoritme pada SHA b338cd55b8879c92b610e6ac7b3ba5dfb4916ed5 **tidak diterima dan tidak boleh dijadikan fondasi visual**: implementasinya mentransformasikan slot kartu secara individual, serta memaksa slot terakhir ke curl. Ini penyebab kartu tampak melayang, terlalu kecil, dan tidak mengikuti kontur sebagai satu lembar.
- Jangan mempertahankan asumsi "kartu terakhir tetap terlihat". Itu salah. Gunakan perilaku posisi atas/bawah yang dijelaskan pada dokumen ini.
- Branch M2 tetap tempat kerja terisolasi; jangan mengubah source M1 pada main. Jangan menghidupkan branch eksperimen B/C atau port kode yang ditolak.
