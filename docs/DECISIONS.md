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
| Aset gambar | 7 foto Home diekspor dari Figma ke `frontend/assets/images/` (bukan placeholder) | tampilan identik dengan desain sejak part awal |

## Perubahan yang perlu disinkronkan ke Figma

1. Stat bar Home & sapaan Stylist: angka 28/9/5 (D1).
2. Skala tipe: body 13, card detail 12, card title 14, CTA 15, badge 10, hero 22 (D2).
3. Layar auth dengan tombol Google/Apple (gap #1).
4. Sheet "mark as washed" (gap #2).
