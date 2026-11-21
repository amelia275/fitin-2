# DECISIONS — FitIn

Catatan keputusan yang mengikat implementasi. Format: tanggal, keputusan, alasan, dampak.

## v0.2 — 18 Nov 2026 (PRD disetujui)

| ID | Keputusan | Alasan | Dampak |
|---|---|---|---|
| D1 | Angka status **menjumlah**: 42 = 28 ready + 9 needs wash + 5 in laundry | desain lama `9+3+2 = 14 ≠ 42`; angka yang tidak menjumlah akan terlihat seperti bug | seed & API konsisten; copy Stylist dinamis; copy Figma diperbarui menyusul |
| D2 | Pakai **skala tipe produksi** (body 13, card detail 12, card title 14, CTA 15, badge 10) | ukuran Figma (11/10.5/9.5) di bawah ambang nyaman baca | deviasi ±1–2 px dari Figma bukan bug; Figma diperbarui |
| D3 | Auth = email+password **+ Google + Apple** | ekspektasi pasar & aturan App Store | `/auth/social`, Socialite + Apple provider, `social_identities`, tombol di layar auth (gap desain #1) |
| D4 | Repo tunggal `fitin/` dengan `frontend/`, `backend/`, `database/`, `docs/` | satu tempat, batas jelas antar proyek | path build & Laragon di PRD §11–§13 |
| D5 | Foto **privat**: private disk + signed URL | UI menjanjikan foto pribadi | route `/media/{id}` bertanda tangan + policy |
| D6 | Deteksi warna **di server** | konsisten antar perangkat, mudah diuji & diubah | `ColorNamer` (palet ~24 nama, nearest di Lab) + confidence; override lewat 04a |

## Keputusan teknis (ditetapkan PRD, bukan pilihan user)

| Area | Keputusan | Alasan |
|---|---|---|
| AI Stylist | engine deterministik dulu, LLM hanya copy di fase 2 | hasil bisa diuji, tanpa biaya API di MVP |
| Cuaca | Open-Meteo (gratis, tanpa key), cache 30 menit, fallback non-blokir | tidak ada dependensi kredensial |
| Idempotensi | wear log & purchase pakai `client_event_id` / `Idempotency-Key` | retry jaringan tidak menggandakan data |
| Offline | baca 5 layar + antrean wear log | nilai tinggi, biaya rendah |
| Uang | integer rupiah, tanpa sen | IDR tidak punya pecahan praktis |
| Uji | Pest (API) + widget test per layar | AC epic bisa diverifikasi otomatis |
| Copy UI | mengikuti Figma apa adanya (Inggris) sebagai locale default; terjemahan Indonesia ada di `app_id.arb` | PRD §0: Figma menang untuk tampilan; ganti satu baris `locale` untuk versi ID |
| Aset gambar | 14 foto produk & hero diekspor dari Figma ke `frontend/assets/images/` (bukan placeholder) | tampilan identik dengan desain sejak part awal |
| Angka Closet | **selalu dihitung** dari `closetProvider` (bukan konstanta): stat, Home, tab All, dan "recently worn" | permintaan user: jumlah item menyesuaikan kondisi asli aplikasi |
| Seed Closet | 42 item (12 tops · 10 bottoms · 8 shoes · 5 bags · 7 outerwear) dengan status 28/9/5 dan aturan cuci per kategori | mempertahankan angka Figma/D1, tapi sebagai data yang bisa berubah |
| Sumber isi Closet | **penyimpanan lokal** (`shared_preferences`, JSON `closet.items` v1). Seed hanya ditulis **sekali** saat perangkat belum punya data | konsep produk: isi lemari masuk lewat kamera; item user tidak boleh hilang saat app ditutup, dan demo tidak boleh muncul lagi setelah user punya data |
| Foto item | `ItemPhoto` memilih `Image.asset` (demo) atau `Image.file` (hasil kamera) dari satu field path | alur kamera Part 4 tinggal mengisi path file; Home, grid, dan detail otomatis ikut |
| State memuat | `closetProvider` = `AsyncNotifier`; widget membaca `closetItemsProvider` + `closetLoadingProvider`, Closet menampilkan skeleton | membedakan "sedang memuat" dari "closet kosong" (02b tidak berkedip saat start) |
| Foto item mock | 4 foto produk Figma dipakai ulang + tint warna sesuai `colorName`; foto asli menyusul di alur kamera | desain hanya menyediakan 4 foto; tint menjaga variasi tanpa aset palsu baru |
| Filter Closet | state lokal layar (query + kategori) dengan debounce 300 ms | 42 item cukup difilter di klien; tidak perlu state global |
| Aksi item | 05/05a/05b/05c menggantikan sheet sementara; tap tile membuka detail; hapus item ikut menghapus wear log | sesuai desain Part 4 & R-4.5 |
| Tambah item | alur 03 foto → 11 review/crop → 04 detail dalam satu route `/closet/add`; foto disalin ke dokumen aplikasi | konsep produk: isi lemari lewat kamera; state tidak hilang saat user mundur |

## Part 4 — detail, log wear, tambah item (20–21 Nov 2026)

| Area | Keputusan | Alasan / deviasi |
|---|---|---|
| Hapus item | Item + seluruh `WearLog`-nya dihapus dari daftar & Insights (R-4.5). Copy 05c diubah menjadi "…are removed from Insights too." | Figma menulis riwayat tetap di Insights; PRD menang untuk perilaku, copy disesuaikan agar tidak menipu |
| Weather 05b | Baris cuaca dihapus | tidak ada di PRD dan datanya palsu; PRD menang |
| Kamera 10 | Live camera preview diganti kamera OS lewat `image_picker` | tidak perlu membangun preview kamera sendiri; foto tetap privat di perangkat |
| Foto tersimpan | `PhotoPicker` menyalin hasil kamera/galeri ke `closet_photos/` di dokumen app; path disimpan di JSON | path cache bisa hilang setelah app ditutup |
| Deteksi warna | Placeholder lokal: `ColourDetector` mengambil rata-rata area tengah foto lalu memetakan ke palet 32 nama di ruang Lab | D6 tetap server; antarmuka provider memudahkan penggantian ke endpoint nanti |
| Crop 11 | `PhotoCropper` memotong di perangkat (`dart:ui`); rasio Original / 1:1 / 4:5. Pada Original, sudut kotak bisa ditarik | Figma hanya menampilkan bingkai; crop nyata diperlukan agar foto yang disimpan sesuai pilihan user |
| Langkah tambah | Satu route dengan tiga langkah (03→11→04); back antar-langkah tanpa kehilangan foto/isian | menghindari `state.extra` yang hilang saat route di-refresh |
| 03 state terpilih | Setelah foto dipilih, surface menampilkan foto + tombol `Change photo`; `Continue` baru aktif | Figma hanya mendesain state kosong; state terpilih perlu solusi sendiri |
| Label availability 04 | `Ready` / `Needs washing` / `In laundry` (copy pendek) | mengikuti Figma 04; badge detail 05 tetap `Ready to wear` |
| Footer 03/11 | Privacy + CTA dipin ke dasar layar, tetap bisa digulir di layar pendek | posisi Figma (734/772) hanya tercapai jika footer tidak ikut mengalir |
| Form edit 05a | Harga memakai pemisah ribuan (`312.000`); `Ready` mereset hitungan cuci; `Needs washing` minimal setara ambang kategori | input uang konsisten dengan tampilan; status tidak boleh langsung kembali Ready |
| Worn with 05b | Sheet multi-select; tap thumbnail companion menghapusnya | Figma tidak mendesain picker; pola sheet yang ada dipakai ulang |
| Hapus sheet tambah lama | `closet_sheets.dart` (form tambah cepat Part 3) dihapus | sudah digantikan alur 03→11→04 |
| Tool preview | `test/preview_test.dart` merender PNG ke `docs/preview/` memakai font asli | memeriksa hasil tanpa emulator |

## Perubahan yang perlu disinkronkan ke Figma

1. Stat bar Home & sapaan Stylist: angka 28/9/5 (D1).
2. Skala tipe: body 13, card detail 12, card title 14, CTA 15, badge 10, hero 22 (D2).
3. Layar auth dengan tombol Google/Apple (gap #1).
4. Sheet "mark as washed" (gap #2).
5. Closet 02: pill status memakai angka 28/9/5 dan tab `Outerwear` ikut ditampilkan.
6. 05c: copy menjadi "Its N wears are removed from Insights too." (R-4.5).
7. 05b: hapus baris weather `AUTO`.
8. 03: tambahkan state "foto sudah dipilih" (foto + `Change photo`, `Continue` aktif).
9. 04: label availability `Ready` (bukan `Ready to wear`); 05/05a tetap memakai label panjang.
