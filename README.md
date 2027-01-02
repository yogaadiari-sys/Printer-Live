# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Status 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small aktif. Run #71 lulus CI tetapi hasil visual ditolak. Pendekatan B dihentikan setelah analyzer gagal. Pendekatan C (paper-surface-first) menjadi eksperimen aktif. Tahap 1 geometri belum diterima; Tahap 2 dan gerakan mencetak belum dimulai.

## Sumber kebenaran dan branch

- main berisi source aplikasi M1. README ini adalah catatan proyek; source aplikasi M1 tidak diubah.
- project-notes berisi spesifikasi, keputusan, status, dan instruksi kerja.
- Branch Run #71 m2/task1-grid-canvas2d-clean-20270102 dibekukan pada HEAD 826884467a72cf627e6c5b4b949d2344aea39a4d. Jangan menambal atau melanjutkan.
- Baseline pemulihan d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 sudah diaudit; helper grid 15×11 dengan 165 titik sesuai referensi.
- Branch baseline bersih m2/task1-paper-surface-rebuild-20270102 tetap di d43810d dan tidak boleh menerima commit eksperimen.
- Pendekatan B: m2/task1-approach-b-artwork-mesh-20270102, HEAD dd8b0d237da589741c84a751c2845e6f64ffeee1. Dihentikan/superseded; Actions 53279546557 gagal saat flutter analyze. Test/PNG tidak berjalan. Jangan port implementasinya.
- Pendekatan C aktif: m2/task1-approach-c-paper-surface-first-20270102, dibuat langsung dari d43810d. Source belum diubah.
- Baseline pembanding sebelum helper grid: 40c493bc9db722150f525aff672908ae596ce8da.

Untuk chat baru, ikuti START_HERE dan CURRENT_STATE pada branch project-notes:
https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md
https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md

## Perilaku feed/kartu yang benar

Setelah seluruh slot satu lembar selesai dicetak, printhead/rakitan kembali standby lalu satu feed berlangsung. **Kartu terakhir yang dicetak tetap terlihat dan berhenti di muka curl dalam kotak oranye**, dengan batas atas sekitar Y=1300. Kartu-kartu sebelumnya yang berada di bawah/di belakangnya masuk ke balik body, tertutup progresif, lalu menghilang. Jangan membuat seluruh lembar atau kartu terakhir ikut hilang.

## Pendekatan C — paper-surface-first

Pendekatan aktif menyelesaikan geometri dan material permukaan kertas terlebih dahulu. Tahap 1 menggunakan koordinat material/lokal, mesh/UV kontinu, tekstur kertas dari media kertas pada gambar statis resmi, dan grid/pola diagnostik. Belum ada artwork yang diproyeksikan ke artboard pada tahap ini.

Gambar background resmi tidak diedit. Mesh kertas harus cocok dengan area kertas yang sudah ada pada posisi idle tanpa double-paper, ghost, offset atau seam. Jika deformasi membuka meja yang sebelumnya tertutup, kebutuhan layer lingkungan harus dibuktikan dari aset nyata; jangan mengarang meja.

Setelah geometri diterima, Tahap 2 menempatkan artwork Run #53 pada koordinat material yang sama, tanpa pre-projection ke artboard dan tanpa redraw. Mesh permukaan yang sama memetakan tekstur kertas dan artwork ke layar. Detail ada di TASK1_APPROACH_EXPERIMENTS.md pada project-notes.

## Dua tahap geometri

1. Tahap 1: bentuk permukaan kertas, grid, mapping material/UV, tekstur, transisi, muka curl, underside dan occlusion. PNG berasal dari painter runtime aktual.
2. Tahap 2: integrasi artwork statis Run #53 tanpa menggambar ulang desain; hanya setelah Tahap 1 diterima.

Gerakan mencetak baru dimulai setelah kedua tahap diterima. Kedua tahap PNG-only, BUILD_APK=false, tanpa [device-eval].

## Performa dan batas proyek

- Satu Canvas renderer, satu controller/timebase/Ticker, satu jalur render; cache texture/image sebelum animasi.
- Tidak menambah engine 3D, physics penuh, renderer/controller/Ticker kedua, atau bitmap baru setiap frame.
- Jangan klaim performa APK ringan/lancar sebelum pengukuran nyata pada perangkat sasaran.
- Pertahankan komposisi statis Run #53, layout T1–T6 V3, Gift Large+ V2, Dedication V2, background resmi, dan mekanisme/anchor v2.
- commonMsgIdVerified=false; Gift LIVE produksi dan auto-print tetap fail-closed.
- Task 2/3, M3, M4 bukan cakupan aktif.
