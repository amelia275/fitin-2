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
| Sheet item | aksi worn / washed / laundry / ready / hapus + undo; belum ada desain 05a–05d | R-4.8 mewajibkan "tandai dicuci" agar status bisa kembali Ready |
| Tambah item cepat | nama + kategori + harga; foto & warna default kategori | alur kamera 03/10/11 dan deteksi warna 04/04a masuk Part 4 |

## Perubahan yang perlu disinkronkan ke Figma

1. Stat bar Home & sapaan Stylist: angka 28/9/5 (D1).
2. Skala tipe: body 13, card detail 12, card title 14, CTA 15, badge 10, hero 22 (D2).
3. Layar auth dengan tombol Google/Apple (gap #1).
4. Sheet "mark as washed" (gap #2).
5. Closet 02: pill status memakai angka 28/9/5 dan tab `Outerwear` ikut ditampilkan.
