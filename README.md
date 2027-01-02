# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Status 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small aktif. Run #71 ditolak secara visual. Pendekatan B dihentikan. Pendekatan C (paper-surface-first) aktif di branch `m2/task1-approach-c-paper-surface-first-20270102`.

## Sumber kebenaran dan branch

- `main` berisi source aplikasi M1. README ini adalah catatan proyek; source M1 tidak diubah.
- `project-notes` berisi spesifikasi, keputusan, status, dan instruksi kerja.
- Run #71 `m2/task1-grid-canvas2d-clean-20270102` dibekukan pada HEAD `826884467a72cf627e6c5b4b949d2344aea39a4d`; jangan menambal atau melanjutkan.
- Baseline bersih: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`. Branch `m2/task1-paper-surface-rebuild-20270102` tetap di SHA tersebut dan tidak boleh menerima eksperimen.
- Pendekatan B `m2/task1-approach-b-artwork-mesh-20270102` dihentikan/superseded pada `dd8b0d2`; jangan port kodenya.
- Pendekatan C aktif: `m2/task1-approach-c-paper-surface-first-20270102`, HEAD tervalidasi `fd22b43388493118bb545e5e60d3a683ae2e9cdc`, dibuat langsung dari baseline `d43810d`.
- Baseline pembanding sebelum helper grid: `40c493bc9db722150f525aff672908ae596ce8da`.

Untuk chat baru, ikuti `START_HERE.md` dan `CURRENT_STATE.md` pada branch project-notes:
https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md
https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md

## Perilaku feed/kartu yang benar

Setelah seluruh slot satu lembar selesai dicetak, printhead/rakitan kembali standby lalu satu feed berlangsung. **Kartu terakhir yang dicetak tetap terlihat dan berhenti di muka curl dalam kotak oranye**, dengan batas atas sekitar Y=1300. Kartu-kartu sebelumnya yang berada di bawah/di belakangnya masuk ke balik body, tertutup progresif, lalu menghilang. Jangan membuat seluruh lembar atau kartu terakhir ikut hilang.

## Pendekatan C — paper-surface-first

Pendekatan aktif menyelesaikan geometri dan material permukaan kertas terlebih dahulu. Tahap 1 memakai koordinat material/lokal, mesh/UV kontinu dan grid/pola diagnostik; belum ada artwork kartu di jalur geometri ini. Gambar background resmi tidak diedit.

Fondasi awal C memisahkan koordinat material dari koordinat layar, membuat tekstur lokal dari area kertas background resmi sekali saat load, lalu memetakannya kembali melalui satu mesh pada Canvas 2D. Tes dan preview memakai `test()` async biasa serta `PrinterStagePainter` produksi langsung, bukan `testWidgets` untuk ekspor PNG.

**Run #76 SUCCESS:** formatter, analyzer dan 33 tests lulus; artifact preview ID `18458094821`. APK tidak dibangun. Preview idle menunjukkan overlay mesh selaras secara visual dengan area kertas asli. Tekstur lokal masih membawa gradien pencahayaan curl dari foto, sehingga belum dianggap material/albedo final. Tahap 1 belum selesai/diterima; posisi feed, underside dinamis, dan occlusion feed masih perlu dibuktikan.

Detail lengkap ada di `TASK1_APPROACH_EXPERIMENTS.md`, `TASK1_RECOVERY_PLAN.md` dan `TASK1_PAPER_GEOMETRY.md` di project-notes.

## Dua tahap geometri

1. Tahap 1: geometri permukaan, grid, mapping material/UV, tekstur, transisi, muka curl, underside, serta occlusion. PNG berasal dari painter runtime aktual.
2. Tahap 2: integrasi artwork statis Run #53 tanpa menggambar ulang desain; hanya setelah Tahap 1 diterima.

Gerakan mencetak baru dimulai setelah kedua tahap diterima. Kedua tahap PNG-only, `BUILD_APK=false`, tanpa `[device-eval]`.

## Performa dan batas proyek

- Satu Canvas renderer, satu controller/timebase/Ticker, satu jalur render; cache texture/image sebelum animasi.
- Tidak menambah engine 3D, physics penuh, renderer/controller/Ticker kedua, atau bitmap baru setiap frame.
- Jangan klaim performa APK ringan/lancar sebelum pengukuran nyata pada perangkat sasaran.
- Pertahankan komposisi statis Run #53, layout T1–T6 V3, Gift Large+ V2, Dedication V2, background resmi, dan mekanisme/anchor v2.
- `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap fail-closed.
- Task 2/3, M3, M4 bukan cakupan aktif.
