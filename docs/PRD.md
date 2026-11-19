# PRD — FitIn

**Versi** 0.2 (keputusan v0.2 disetujui) · **Tanggal** 18 Nov 2026
**Produk** FitIn — digital closet, cost per wear, AI stylist, wishlist checker, wear insights
**Platform** Android + iOS (Flutter 3.3x+) · REST API (Laravel 12.x) · pengembangan lokal via Laragon
**Sumber kebenaran UI** Figma `xEPYF4nLPfKRCBiJUg7O2W` — 35 layar, board 7 baris
**Status** Desain UI: selesai · PRD: **disetujui, siap dieksekusi** · Kode: M0 siap dimulai

---

## 0. Cara memakai dokumen ini

| Dokumen | Isi | Dipakai oleh |
|---|---|---|
| **PRD (ini)** | masalah, scope, requirement per-epic, aturan bisnis, model data, API, arsitektur, milestone | semua |
| Figma | tampilan final, copy, spacing, warna | Flutter dev, QA |
| `docs/API.md` (M0) | OpenAPI 3.1 hasil generate dari Laravel | FE + BE |
| `docs/DECISIONS.md` (M0) | catatan keputusan & perubahan scope | semua |

Aturan: **bila PRD dan Figma berbeda, Figma menang untuk tampilan, PRD menang untuk perilaku dan data.** Setiap perbedaan dicatat di `DECISIONS.md`.

### 0.1 Keputusan v0.2 (final)

| # | Keputusan | Dampak implementasi |
|---|---|---|
| D1 | **Angka status menjumlah (Opsi A)** — 42 item = 28 ready + 9 needs wash + 5 in laundry | seed & API selalu mengembalikan 4 angka konsisten; copy Stylist "9 ready pieces" menjadi dinamis. Copy di Figma perlu diperbarui (follow-up desain, tidak memblokir kode) |
| D2 | **Skala tipe produksi dipakai** (body 13, card detail 12, card title 14, CTA 15, dll.) | implementasi langsung memakai §5.2 kolom "Produksi"; deviasi ±1–2 px dari Figma diterima; Figma diperbarui menyusul |
| D3 | **Auth: email+password + Google + Apple** | endpoint `/auth/social`, Socialite (Google) + Apple provider, tombol di layar sign in. **Wajib**: Apple Sign In harus ada di iOS karena Google hadir (aturan App Store) |
| D4 | **Struktur repo `fitin/`**: `frontend/`, `backend/`, `database/`, `docs/` | path di §11–§13 diperbarui; `database/` menyimpan dump SQL, ERD, dan aset seed |
| D5 | **Foto privat**: private disk + signed URL | `storage/app/private/photos`, route `/media/{id}` bertanda tangan, policy per user |
| D6 | **Deteksi warna di server** | `ColorNamer` (palet ~24 nama, nearest di ruang Lab) + confidence; klien hanya menampilkan & mengizinkan override |

---

## 1. Latar belakang & masalah

Orang punya banyak pakaian tapi memakai sebagian kecil saja, dan tidak punya angka untuk membuktikan apakah sebuah pembelian layak. Aplikasi closet yang ada umumnya hanya katalog: menyimpan foto, bukan membantu keputusan.

FitIn menjawab tiga pertanyaan yang mahal kalau salah:

1. **Apa yang sebenarnya saya punya?** → closet dengan kategori, warna, status ketersediaan.
2. **Berapa biaya nyata tiap kali pakai?** → cost per wear otomatis dari harga dan jumlah pemakaian.
3. **Apakah pembelian ini menambah nilai?** → verdict wishlist berbasis isi lemari, bukan rating orang lain.

Pembeda utama: **verdict dihitung dari 42 potong yang sudah kamu miliki**, plus **gaya harian dari barang sendiri** (bukan rekomendasi belanja).

---

## 2. Tujuan & metrik keberhasilan

| # | Objektif | Metrik | Target MVP |
|---|---|---|---|
| O1 | Lemari aktif dipakai | item tercatat per user dalam 7 hari pertama | ≥ 10 item |
| O2 | Kebiasaan mencatat | wear log per user aktif | ≥ 3 / minggu |
| O3 | Membantu keputusan beli | save yang dicek sebelum membeli | ≥ 1 / user / bulan |
| O4 | Verdict dipercaya | porsi save berakhir `skip` | 25–40% |
| O5 | Bertahan | retensi D7 / D30 | ≥ 25% / ≥ 10% |
| O6 | Cepat | cold start app (mid-range Android) | < 2 s |

Metrik hipotesis, diukur lewat event di §15. Tidak ada target monetisasi di MVP.

---

## 3. Persona & jobs to be done

**Ayu, 22 — mahasiswa tingkat akhir + magang.** 42 item, cuci seminggu sekali, sering beli karena "lagi diskon". Butuh cepat: foto → simpan → tahu layak atau tidak.

| JTBD | Kalimat user | Fitur penjawab |
|---|---|---|
| Mencatat | "Aku mau tahu isi lemari tanpa buka semua" | Closet, kategori, pencarian |
| Menghitung | "Baju ini worth it nggak?" | Cost per wear di detail item |
| Memutuskan | "Aku mau beli ini, tapi jangan-jangan sudah punya" | Wishlist checker + verdict |
| Berpakaian | "Hari ini pakai apa?" | AI Stylist dari barang sendiri |
| Merefleksi | "Yang mana yang tidak pernah kupakai?" | Insights, idle pieces |

---

## 4. Ruang lingkup

### 4.1 MVP (yang dibangun sekarang)

E1 Akun & profil · E2 Closet · E3 Tambah item (foto) · E4 Detail item · E5 AI Stylist · E6 Wishlist checker · E7 Insights · E8 Home

### 4.2 Fase 2 (tidak dibangun di MVP, tapi arsitektur disiapkan)

- Background removal otomatis penuh (MVP: potong manual + crop).
- Push notification (FCM) untuk pengingat mencatat dan "3 item menganggur".
- Multi-wardrobe / lemari bersama.
- Ekspor data, integrasi kalender, widget home screen.
- LLM untuk copy "Why this works" (MVP: template deterministik).
- Offline write penuh (MVP: offline read + antrean wear log).

### 4.3 Non-goals

Marketplace/checkout, harga produk live dari e-commerce, rating/review publik, sosial feed, AR try-on, laundry service, multi-bahasa selain `id` (struktur i18n disiapkan, `en` menyusul).

---

## 5. Design system & token

Diimplementasikan sebagai `lib/app/theme/` (Flutter) — **bukan** hardcode per layar.

### 5.1 Warna

| Peran | Hex | Pemakaian |
|---|---|---|
| Page | `#FFFFFF` | latar utama |
| Surface 1 | `#F7F1EB` | kartu, halo, tile |
| Surface 2 | `#FBF8F4` | kartu sekunder |
| Surface 3 | `#F1EEEB` | tombol sekunder, chip |
| Surface 4 | `#EEE7DF` | track, divider tebal |
| Ink 1 | `#211C29` | judul besar |
| Ink 2 | `#49352B` | judul kartu |
| Ink 3 | `#3F2B20` | teks utama |
| Ink 4 | `#503A30` | CTA gelap, stat bar |
| Support 1 | `#7C6859` | body sekunder |
| Support 2 | `#6C5747` | body sekunder gelap |
| Label | `#6E635E` / `#655044` / `#8A7361` / `#9C8C7C` | label 10 px |
| Accent | `#6B4933` / `#73533E` / `#D1AA86` / `#EFE0D2` / `#E8D6C7` / `#B79C86` / `#B0795A` | link, badge, ikon |
| Border | `#E4D6C9` / `#DED3CA` / `#D9CEC4` / `#E8DDD3` / `#EFE6DE` / `#C39F7E` | garis |
| Destructive | `#9E4A36` | hapus, keluar, batalkan |
| Scrim/Toast | `#2B1F18` | overlay 38%, toast |

### 5.2 Tipografi — Plus Jakarta Sans (bundled, bukan Google Fonts runtime)

Desain memakai ukuran kecil. **Skala produksi** (kolom kanan) adalah **spesifikasi implementasi** (keputusan D2) — Figma akan diperbarui menyusul, dan deviasi ±1–2 px dari Figma tidak dihitung bug.

| Peran | Figma (px/lh) | Produksi (sp/lh) | Berat |
|---|---|---|---|
| Title layar | 24/30, ls −0.5 | 24/30 | SemiBold |
| Hero title | 19/24, ls −0.3 | 22/28 | SemiBold |
| Section title | 16/22 | 17/23 | SemiBold |
| Card title | 12.5/17 | 14/20 | SemiBold |
| Body | 11/16 | 13/19 | Regular |
| Support | 12/18 | 13/19 | Regular |
| Card detail | 10.5/15 | 12/17 | Regular |
| Section label | 10/15, ls 0.7 | 11/16, ls 0.7 | Medium |
| Chip | 11/16 | 12/17 | Medium |
| Badge | 9/12, ls 0.5 | 10/13, ls 0.5 | SemiBold |
| CTA | 13/18 | 15/20 | SemiBold |

**Default build:** pakai kolom **Produksi** (bukan 1:1 Figma). Flutter memakai `sp` mengikuti text scale OS; 1 design px = 1 logical px @ 390 lebar sebagai basis layout.

### 5.3 Layout

- Referensi lebar 390, margin 22, konten 346.
- Grid 2 kolom: 166 + 14 + 166.
- Baris aksi: y672, tinggi 44. Nav bar: y746, kapsul glass di y766. CTA flow: 346×48.
- Sheet: lebar 390, radius atas 24, scrim `#2B1F18` 38%.
- Radius: kartu 13, tile 10, chip 22, sheet 24, swatch 10.
- **Tap target minimum 44×44** di semua elemen interaktif (termasuk teks link).

### 5.4 Komponen yang harus ada (dipakai berulang)

`SectionLabel` · `Chip` · `VerdictBadge` (worth it / skip / unchecked / kept) · `StatusDot` · `PrimaryButton` · `SecondaryButton` · `GlassButton` · `NavBar` (5 tab + active state) · `ItemTile` · `WearStat` · `SheetFrame` (grabber + title + body) · `Toast` · `EmptyState` · `Skeleton` · `ErrorState` (belum ada di desain — lihat §18)

### 5.5 Aksesibilitas

- Kontras: `#8A7361` di atas putih ≈ 4.4:1 — **marginal** untuk teks < 18 px. Untuk body produksi pakai `#7C6859`/`#6C5747`.
- Semua ikon punya semantic label; status tidak boleh hanya dibedakan warna (badge selalu punya teks).
- Hormati text scale OS sampai 1.3×; layout tidak boleh overflow (test di §19).

---

## 6. Peta layar & navigasi

35 layar di Figma = 34 layar produk + 1 arsip. **Slide hero dan state (empty, filter, sheet, toast) bukan route terpisah.**

| # | Layar | Frame ID | Route / state | Epic |
|---|---|---|---|---|
| 01 | Home | `213:6` | `/home` | E8 |
| 01a | Home · Slide 2 | `223:7` | `/home` page 2 | E8 |
| 01b | Home · Slide 3 | `223:105` | `/home` page 3 | E8 |
| 02 | My Closet | `4:42` | `/closet` | E2 |
| 02a | Search no results | `200:136` | `/closet` + query state | E2 |
| 02b | Empty closet | `221:7` | `/closet` empty | E2 |
| 12 | Profile | `203:134` | `/profile` | E1/E7 |
| 03 | Add Item · Photo | `4:103` | `/add-item/photo` | E3 |
| 10 | Camera · Capture | `166:5` | `/add-item/camera` | E3 |
| 11 | Review photo · Crop | `166:41` | `/add-item/crop` | E3 |
| 04 | Add Item · Details | `4:123` | `/add-item/details` | E3 |
| 04a | Adjust colour | `218:6` | `/add-item/details` + sheet | E3 |
| 05 | Item detail · Overview | `134:5` | `/closet/item/:id` | E4 |
| 05a | Edit item · Details | `170:9` | `/closet/item/:id/edit` | E4 |
| 05b | Log wear · Today | `171:5` | `/closet/item/:id/wear` | E4 |
| 05c | Delete confirm | `187:5` | sheet state | E4 |
| 05d | Wear logged | `198:6` | toast + return | E4 |
| 06 | AI Stylist · Ask | `137:5` | `/stylist` | E5 |
| 06a | AI Stylist · Generating | `200:6` | `/stylist` loading | E5 |
| 07 | AI Stylist · Styled look | `143:5` | `/stylist/look/:id` | E5 |
| 07a | Styled look · Worn today | `198:96` | toast state | E5 |
| 08 | Wishlist · Your saves | `159:5` | `/wishlist` | E6 |
| 08a | Wishlist detail · Tote | `179:5` | `/wishlist/:id` | E6 |
| 08f | Detail · Skipped | `187:100` | `/wishlist/:id` (skip) | E6 |
| 08j | Detail · Kept by you | `193:42` | `/wishlist/:id` (kept) | E6 |
| 08g | Save an item · From link | `187:172` | `/wishlist/new` | E6 |
| 08h | Check result · Skip | `193:5` | `/wishlist/new/result` | E6 |
| 08b | Wishlist · Empty | `183:5` | `/wishlist` empty | E6 |
| 08c | Remove confirm | `183:71` | sheet state | E6 |
| 08d | Save bought · Moved | `184:5` | `/wishlist/:id/bought` | E6 |
| 08i | Add details after purchase | `194:5` | `/closet/item/:id/edit?from=purchase` | E6 |
| 08e | Skip filter | `184:32` | `/wishlist?filter=skip` | E6 |
| 09 | Insights · This month | `160:5` | `/insights` | E7 |
| 09a | Insights · Empty | `203:6` | `/insights` empty | E7 |
| — | Home v1 (arsip) | `4:2` | tidak dibangun | — |

### 6.1 Pohon navigasi

```
Splash → (token?) → AppShell
AppShell (5 tab, state preserved)
├── Home ──────────┬── hero slide 1/2/3 (PageView)
│                  ├── wishlist card → Wishlist
│                  ├── stylist card → Stylist
│                  └── recent tile → Item detail
├── Closet ────────┬── search / filter (chips)
│                  └── item → Item detail ── Edit / Log wear / Delete
├── AI Stylist ────┬── brief → Generating → Look → Wear today
├── Wishlist ──────┬── save → Detail ── Remove / I bought it → Bought → Add details
│                  └── new → Check result → Save anyway
└── Insights ──────┬── idle pieces → Restyle (stylist, prefiltered)
```

Back behaviour: setiap push punya tombol back eksplisit di header (sesuai desain), plus sistem back Android. Tab tidak menumpuk stack; deep link dari Home memakai `context.go` pada tab terkait.

---

## 7. Requirement per epic

Format: requirement bernomor `R-<epic>.<n>`, dengan acceptance criteria di akhir epic.

### E1 — Akun & Profil

**Layar:** 12 Profile. **Belum ada di desain:** sign in / sign up / reset password / notification settings (lihat §18).

| ID | Requirement |
|---|---|
| R-1.1 | Register & login email+password; token Sanctum (bearer), disimpan di secure storage. |
| R-1.2 | Profil menampilkan avatar, nama, email, "Member since Mar 2025", dan 3 statistik: `42 items`, `86 wears logged`, `3 saves`. |
| R-1.3 | Edit `Name & email` dan `Password` (form sederhana, validasi server). |
| R-1.4 | `Notifications` On/Off tersimpan di server (MVP: preferensi saja, tanpa push). |
| R-1.5 | `Currency` tampil `IDR` (read-only di MVP) dan `Size` (pilihan S/M/L, XL) tersimpan untuk rekomendasi stylist. |
| R-1.6 | `Sign out` menghapus token + cache lokal. `Delete account` meminta konfirmasi teks, lalu menghapus akun, item, foto, dan wishlist secara permanen. |
| R-1.7 | Tab bar tidak tampil di layar auth; setelah login langsung ke Home. |
| R-1.8 | **Google Sign In** (`google_sign_in`) → kirim `id_token` ke `POST /auth/social`; server verifikasi aud/iss, buat/tautkan akun by email. |
| R-1.9 | **Apple Sign In** (`sign_in_with_apple`, wajib di iOS sesuai aturan App Store) → kirim `identity_token` + `authorization_code`; tangani **email relay** (`@privaterelay.appleid.com`) dan nama yang hanya dikirim sekali. |
| R-1.10 | Akun sosial dan email bisa bertabrakan: bila email sudah terdaftar, tautkan dan minta user login ulang bila perlu; jangan pernah membuat akun duplikat. |
| R-1.11 | Bila user membatalkan sheet Google/Apple, kembali ke layar auth tanpa pesan error. |

**AC**
- Diberi user baru, ketika login berhasil, Home menampilkan sapaan dengan nama user dan statistik 0.
- Diberi sesi kedaluwarsa (401), ketika API mengembalikan 401, app menghapus token dan menampilkan sign in tanpa crash.
- Diberi `Delete account` dikonfirmasi, ketika selesai, seluruh foto terhapus dari storage dan login berikutnya gagal.
- Diberi user memilih Sign in with Apple dan menyembunyikan email, ketika berhasil, akun tetap dibuat dengan email relay dan profil tetap bisa diedit.
- Diberi email yang sudah terdaftar lewat password, ketika user login dengan Google memakai email sama, ketika selesai, tidak ada akun kedua dan riwayat item tetap utuh.

---

### E2 — Closet

**Layar:** 02, 02a, 02b.

| ID | Requirement |
|---|---|
| R-2.1 | Header editorial: "Your wardrobe" + subjudul; baris filter kategori (`All 42`, `Tops`, `Bottoms`, `Shoes`, `Bags`) dan jumlah item per filter. |
| R-2.2 | Grid 2 kolom (166×…) dengan `ItemTile`: foto, nama, harga, CPW, badge status (`Ready` / `Needs wash` / `In laundry`). |
| R-2.3 | Pencarian dengan debounce 300 ms; query minimal 1 karakter. `0 RESULTS` menampilkan 02a: saran ejaan/warna, `Clear search`, plus jalur `Take a photo` / `Save a link`. |
| R-2.4 | Lemari kosong (02b): ilustrasi hanger, "Your closet is empty", CTA `Add your first piece`, alternatif `Or save something you're considering →`, dan blok `WHAT HAPPENS NEXT` 3 langkah. |
| R-2.5 | Pull-to-refresh; skeleton saat load pertama; cache daftar terakhir untuk mode offline (read-only). |
| R-2.6 | Status kosong berbeda: 0 item = 02b; hasil filter/pencarian kosong = 02a. Jangan tertukar. |

**AC**
- Diberi lemari 42 item, ketika user memilih `Shoes`, grid hanya menampilkan item kategori Shoes dan label berubah menjadi jumlah hasil.
- Diberi query "blazer" tanpa hasil, ketika render selesai, tampil "Nothing matches “blazer”" + saran warna + 2 jalur tambah.
- Diberi lemari kosong, ketika dibuka, tampil 02b (bukan grid kosong) dan CTA membuka alur tambah item.

---

### E3 — Tambah item (foto)

**Layar:** 03 → 10 → 11 → 04 → (04a).

| ID | Requirement |
|---|---|
| R-3.1 | 03: dua jalur — `Add a photo` (kamera) dan pilih dari galeri; tips foto 01–03; catatan privasi "Your photos are kept in your personal wardrobe."; tombol `Continue` nonaktif sampai ada foto. |
| R-3.2 | 10: preview kamera live dengan framing guide, indikator `● LIVE`, tombol `Use photo`. Izin kamera ditolak → tampilkan panduan membuka Settings, bukan crash. |
| R-3.3 | 11: crop dengan rasio `Original` / `1:1` / `4:5`, `Retake`, `Choose another`, `Use this photo`. |
| R-3.4 | Setelah `Use this photo`: upload foto (compress ≤ 1440 px, JPEG 80, strip EXIF) → server menganalisis warna → 04 terisi otomatis. Progress terlihat, gagal → retry tanpa kehilangan foto. |
| R-3.5 | 04: `Item name` (wajib, maks 60), `Category` (Tops/Bottoms/Outerwear/Shoes/Bags), `Color · Auto-detected` (read-only + `Not right? ›`), `Brand` (opsional), `Purchase price` (opsional, format Rp), `Initial availability` (Ready / Needs washing / In laundry), `Change photo`, `Save item`. |
| R-3.6 | 04a: sheet koreksi warna — Hue/Saturation/Lightness ber-handle, preview swatch + hex + descriptor, `Use detected`, `Save colour`. Perubahan hanya disimpan saat `Save colour`. |
| R-3.7 | `Save item` → item tersimpan, closet bertambah, kembali ke Closet dengan item baru di posisi teratas dan toast. |
| R-3.8 | Validasi: nama wajib; harga ≥ 0 dan ≤ 1.000.000.000; jangan blokir simpan bila brand/price kosong. |

**AC**
- Diberi foto blouse, ketika analisis selesai, field warna terisi `Ivory` + swatch `#EFE6DA` dan descriptor "warm neutral".
- Diberi user menekan `Not right?` lalu memilih warna lain dan `Save colour`, ketika kembali ke 04, baris warna menampilkan pilihan baru (bukan hasil deteksi).
- Diberi upload gagal karena jaringan, ketika user menekan retry, foto yang sama dipakai ulang; user tidak perlu memotret ulang.
- Diberi `Save item` sukses, ketika closet dibuka, jumlah item bertambah 1 dan item muncul paling atas.

---

### E4 — Detail item

**Layar:** 05, 05a, 05b, 05c, 05d.

| ID | Requirement |
|---|---|
| R-4.1 | 05: foto besar, nama, `Everyday essential · Added 12 Mar 2026`, badge status, 3 angka utama: `Wears`, `Price`, `Cost per wear`; blok `ITEM DETAILS` (Category, Color, Brand, Availability). |
| R-4.2 | `Log wear` membuka 05b: tanggal (default hari ini, bisa diubah ≤ hari ini), catatan opsional, `Log this wear · Enabled`. |
| R-4.3 | Setelah simpan: wears +1, CPW dihitung ulang, status bisa berubah menjadi `Needs wash` bila melewati ambang kategori; tampil 05d "Wear logged" lalu kembali ke 05. |
| R-4.4 | `Edit item` membuka 05a dengan nilai terisi; `Save changes` menyimpan, termasuk availability. |
| R-4.5 | `DELETE` di bawah → sheet 05c; `Remove item` menghapus item + riwayat wear-nya dari daftar dan Insights; `Keep it` membatalkan. |
| R-4.6 | Idempoten: wear log mengirim `client_event_id` (UUID), server menolak duplikat (retry jaringan tidak menggandakan). |
| R-4.7 | Cost per wear ditampilkan `—` bila harga kosong; bila wears = 0 tampil harga penuh + label "starts at". |
| R-4.8 | (Gap desain) Aksi "tandai sudah dicuci" agar status bisa kembali `Ready`; diusulkan lewat kontrol availability yang sama. Wajib ada, kalau tidak `Needs wash` bersifat permanen. |

**AC**
- Diberi blouse 12 wears dan harga Rp 312.000, ketika satu wear dicatat, ketika kembali ke 05, tampil 13 wears dan CPW Rp 24.000.
- Diberi item kategori Tops (ambang 1), ketika wear dicatat, status berubah `Needs wash` dan badge di Closet ikut berubah.
- Diberi tombol `Log this wear` ditekan dua kali cepat (double tap), ketika respons pertama sukses, wear tetap tercatat 1.

---

### E5 — AI Stylist

**Layar:** 06, 06a, 07, 07a.

| ID | Requirement |
|---|---|
| R-5.1 | 06: konteks cuaca (`28°C · Humid`), sapaan personal, ringkasan `9 ready · 3 needs wash · 2 in laundry`, input bebas (`Ask for a look…`). |
| R-5.2 | `QUICK BRIEFS`: Morning class (8am · campus), Internship (Office · 9–5), Dinner out (Evening · 24°C), Formal event (Ceremony · 6pm). |
| R-5.3 | `STYLE MOOD · OPTIONAL`: Minimal, Classic, Street, Romantic. `Reuse` menampilkan look terakhir ("4 pieces · Worn 2 days ago") dan bisa langsung dipakai ulang. |
| R-5.4 | 06a: 4 langkah progres (Reading your closet 42 pieces → Checking the weather → Matching your brief → Composing 3 looks) + ringkasan brief. Minimal tampil 1.8 s agar terbaca. |
| R-5.5 | 07: `LOOK 01 OF 3`, `96% MATCH`, judul look, konteks, `WHY THIS WORKS` (3 alasan spesifik berbasis data item), `OTHER OPTIONS` 02/03/04 (swipe/ganti), `Not this one`, `Wear this today`. |
| R-5.6 | `Wear this today` mencatat wear untuk **semua** item dalam look (07a: "Look logged · 4 pieces +1 wear") dan menghormati aturan cuci per item. |
| R-5.7 | `Not this one` mengganti ke opsi berikutnya tanpa memanggil ulang API; bila opsi habis, tawarkan `Ask again`. |
| R-5.8 | Hanya item berstatus `Ready` yang boleh dipakai; bila ready < 3, tampilkan state khusus ("Cuci dulu 2 item") — belum ada di desain. |

**AC**
- Diberi 9 item ready, ketika user memilih `Morning class` + `Minimal`, ketika request selesai, 3 look muncul dengan skor berbeda dan alasan yang menyebut item nyata.
- Diberi look berisi 4 item, ketika `Wear this today` ditekan, keempat item mendapat +1 wear dan CPW dihitung ulang.
- Diberi brief `Formal event` dengan mood `Romantic`, ketika hasil muncul, tidak ada item berstatus `Needs wash`/`In laundry` yang dipakai.

---

### E6 — Wishlist checker

**Layar:** 08, 08a, 08f, 08j, 08g, 08h, 08b, 08c, 08d, 08i, 08e.

| ID | Requirement |
|---|---|
| R-6.1 | 08: header `3 saves · Rp 2.447.000 in mind`, filter `All 3` / `Worth it` / `Unchecked` / `Skip`, daftar save dengan badge verdict, alasan singkat (mis. "Pairs with 6 pieces", "Similar to your wide-leg"), `Save something` tile, catatan "Every save is checked against the 42 pieces you own." |
| R-6.2 | 08g: simpan dari **link** (URL divalidasi) atau **screenshot/foto**, nama wajib, harga opsional, `Check this save`. |
| R-6.3 | 08h: hasil cek menampilkan badge verdict, alasan utama, `THE EVIDENCE` (jumlah pairing, near-duplicate, proyeksi CPW), `Don't save` / `Save anyway`. `Save anyway` menyimpan dengan status kept. |
| R-6.4 | 08a: detail save — kategori + umur save, verdict, harga, `WHY IT WORKS` (pairing + closest match), `COST PER WEAR` proyeksi (mis. "Rp 6.000 per wear · 4 carries a week"), `Remove save`, `I bought it`. |
| R-6.5 | 08f: detail skip — `WHY IT'S A SKIP`, `INSTEAD OF BUYING` (3 pairing yang sudah dimiliki), `Remove save`, `Keep it anyway`. |
| R-6.6 | 08j: setelah `Keep it anyway` → `KEPT BY YOU`, penjelasan "won't be flagged as a skip again"; keputusan ini persisten. |
| R-6.7 | `I bought it` → 08d: ringkasan `42 → 43 items`, `3 → 2 saves`, `Cost per wear starts at Rp 1.249.000`, `Add details` / `Back to wishlist`. Item masuk closet dengan status Ready. |
| R-6.8 | 08i: form detail setelah pembelian (sama seperti 04 + `CHANGE` pada kategori) menyimpan atribut yang dipakai pencocokan. |
| R-6.9 | 08c: `Remove save` meminta konfirmasi; 08a/08f/08j hanya memblokir lewat sheet, bukan dialog sistem. |
| R-6.10 | 08b: wishlist kosong — CTA `Save your first piece` + `HOW CHECKS WORK` 3 poin. |
| R-6.11 | 08e: filter `Skip` menampilkan kartu alasan "WHY IT'S A SKIP" + bukti (closest match + jumlah pakai). |

**AC**
- Diberi save trousers Rp 649.000 yang mirip `Rose Wide-Leg`, ketika dicek, verdict `skip` dengan alasan near-duplicate dan proyeksi `Rp 54.000 per wear if worn 12× a year`.
- Diberi verdict skip, ketika user memilih `Keep it anyway`, status berubah `KEPT BY YOU` dan cek ulang tidak lagi memberi verdict skip.
- Diberi `I bought it`, ketika selesai, item muncul di Closet, jumlah saves berkurang 1, dan save hilang dari Wishlist.
- Diberi link tidak valid, ketika `Check this save` ditekan, muncul error inline pada field link tanpa membuat save.

---

### E7 — Insights

**Layar:** 09, 09a.

| ID | Requirement |
|---|---|
| R-7.1 | Header `Wear Insights` + bulan berjalan; `THIS MONTH` menampilkan `18 looks worn` dengan delta (`+6 vs Sept`). |
| R-7.2 | Grafik mingguan W1–W4 (bar horizontal/vertikal sesuai desain) dari wear log. |
| R-7.3 | Kartu at-a-glance: "You wore 28 of 42 pieces this month" + persentase 67% + ringkasan `86 wears logged · Rp 92k per wear, −12% vs last month`. |
| R-7.4 | `MOST WORN · LAST 30 DAYS`: 3 item teratas dengan jumlah wears dan bar persentase relatif. |
| R-7.5 | `TAKE ANOTHER LOOK`: item idle ≥ 60 hari, jumlah + nama item, CTA `Restyle them` → Stylist dengan prefilter item idle. |
| R-7.6 | 09a (belum ada data): `NO DATA YET`, copy "Nothing logged yet this month", CTA `Open my closet →`, blok `WHAT YOU'LL SEE` 3 poin. Tidak boleh menampilkan grafik kosong. |
| R-7.7 | Angka insight dihitung server dan di-cache per (user, bulan); app tidak menghitung sendiri agar konsisten dengan Closet. |

**AC**
- Diberi 86 wear log dalam sebulan, ketika Insights dibuka, total, grafik mingguan, utilization, top-3, dan idle konsisten dengan data Closet.
- Diberi user tanpa wear log bulan ini, ketika Insights dibuka, tampil 09a dan CTA membuka Closet.
- Diberi `Restyle them`, ketika Stylist terbuka, brief terisi item idle dan hasil hanya memakai item tersebut bila memungkinkan.

---

### E8 — Home

**Layar:** 01, 01a, 01b.

| ID | Requirement |
|---|---|
| R-8.1 | Sapaan + tanggal + avatar (→ Profile). |
| R-8.2 | Hero carousel 3 slide: kartu 322×146, peek 36 px di kanan, scrim `#2B1F18`, eyebrow + judul + pill aksi, 3 dot dengan state aktif. Drag **dan** tap memindahkan slide, loop 1→2→3→1 searah; dot mengikuti slide. |
| R-8.3 | Slide 1 = Today's edit (cuaca + saran stylist), slide 2 = From your wishlist (kombinasi save), slide 3 = AI Stylist (ringkasan lemari). Konten berasal dari server (`/home`), foto dari data nyata, bukan aset statis. |
| R-8.4 | Stat bar gelap `42 items · 9 ready · 3 needs wash` (angka harus konsisten dengan Closet — lihat §8.7). |
| R-8.5 | Kartu wishlist (`3 saves · Rp 2.447.000` preview) → Wishlist; kartu stylist (prompt hari ini) → Stylist; 3 tile recent (foto + nama + CPW) → detail item. |
| R-8.6 | Pull-to-refresh; cache tampilan terakhir saat offline dengan indikator "offline" kecil. |

**AC**
- Diberi 3 save, ketika Home dibuka, kartu wishlist menampilkan jumlah dan total harga yang sama dengan tab Wishlist.
- Diberi user mencatat wear di detail item, ketika kembali ke Home, tile recent menampilkan CPW terbaru.
- Diberi swipe/tap pada hero slide 3, ketika selesai, slide 1 tampil dan dot 1 aktif.

---

## 8. Aturan bisnis

### 8.1 Cost per wear

```
cpw = price / max(wears_count, 1)
```

- Harga disimpan sebagai **integer rupiah** (IDR tanpa sen): `price` bigint.
- `wears_count` = jumlah baris `wears` untuk item (bukan field manual).
- Tampilan: bulatkan ke ribuan terdekat (`round(x / 1000) * 1000`), format `Rp 26.000`.
- `wears_count = 0` → tampil `Rp 312.000` + label "starts at"; `price` null → tampil `—`.
- Perubahan wear langsung memengaruhi detail item, tile closet, dan Insights (satu sumber: server).

### 8.2 Status ketersediaan & ambang cuci

| Kategori | Ambang `wears_since_wash` |
|---|---|
| Tops | 1 |
| Bottoms | 3 |
| Shoes | 6 |
| Outerwear | 8 |
| Bags | tidak pernah `needs wash` |

Alur: `ready` → (log wear) → `wears_since_wash++` → bila ≥ ambang → `needs_wash` → (tandai dicuci) → `ready`, counter = 0.
`in_laundry` hanya diubah manual oleh user (bukan otomatis). Item `needs_wash`/`in_laundry` tidak dipakai AI Stylist.

### 8.3 Verdict wishlist

Dihitung server saat cek, disimpan di `wishlist_items.verdict` + `verdict_reason` (json).

1. **Near-duplicate** — skor kemiripan ≥ 0.78 terhadap item yang dimiliki: kategori/subtipe sama, keluarga warna dekat (ΔE Lab < 12), formalitas sama, pola sama. → verdict `skip` (dominan).
2. **Pairing** — jumlah item yang harmonis (warna komplementer/tonal + kategori pelengkap + formalitas cocok). ≥ 3 pairing = sinyal positif.
3. **Proyeksi cost per wear** — `price / projected_wears_per_year` dengan baseline per kategori (Tops 40, Bottoms 12, Shoes 60, Outerwear 8, Bags 190). Dibandingkan ke `avg_cpw` user (mis. Rp 92.000).
4. Keputusan: near-duplicate → `skip`. Bukan duplicate dan pairing ≥ 3 dan proyeksi ≤ `avg_cpw` → `worth_it`. Selain itu → `unchecked` (butuh keputusan user).
5. `Keep it anyway` → `kept_anyway = true`, verdict tidak berubah tapi tidak pernah ditandai skip lagi.
6. Semua alasan disimpan sebagai teks siap tampil (`reason_primary`, `evidence[]`), karena UI menampilkan angka & kalimat spesifik.

### 8.4 Skor look AI

`match_score = 0.30*cuaca + 0.25*formalitas brief + 0.20*harmoni warna + 0.15*kebaruan (hindari pemakaian 3 hari terakhir) + 0.10*kelengkapan kategori`, dibulatkan ke persen. MVP memakai engine deterministik (tanpa LLM) agar hasil bisa diuji; LLM opsional hanya untuk copy di fase 2.

### 8.5 Insight

- `looks_worn` = jumlah look berstatus `worn` pada bulan berjalan.
- `wears_logged` = jumlah baris `wears` (bisa > looks karena item dihitung per potong).
- `utilization` = `distinct items worn / total items`.
- `avg_cpw` = `sum(price item dimiliki) / sum(wears item)`; delta dibanding bulan lalu.
- `idle` = `last_worn_at` null atau < hari ini − 60, dan `added_at` > 60 hari lalu.
- Bulan mengikuti zona waktu user (`Asia/Jakarta` default).

### 8.6 Cuaca

Server mem-proxy **Open-Meteo** (tanpa API key) memakai kota user (default `Jakarta`), cache 30 menit. Kegagalan cuaca tidak boleh memblokir Stylist: fallback "28°C" + label "cuaca tidak tersedia".

### 8.7 Konsistensi angka (keputusan D1)

Desain awal menampilkan `42 items` dengan rincian `9 ready · 3 needs wash · 2 in laundry` = 14, tidak menjumlah ke 42. **Keputusan v0.2: Opsi A — semua angka selalu menjumlah.**

| Angka | Nilai |
|---|---|
| Total item | 42 |
| Ready | 28 |
| Needs wash | 9 |
| In laundry | 5 |
| Saves | 3 (total Rp 2.447.000) |
| Wears logged | 86 |

Aturan implementasi:

- `GET /closet/summary` dan `/home` mengembalikan 4 angka yang **selalu** `ready + needs_wash + in_laundry = total`.
- Copy Stylist tidak hardcode: "I'll style it from **28** ready pieces", "**28** ready · **9** needs wash · **5** in laundry".
- Seeder memakai angka di atas; setiap mutasi (tambah item, wear, cuci, hapus) memengaruhi keempat angka.
- **Follow-up desain:** copy di Figma (`01` stat bar, `06` sapaan) masih angka lama — perlu diperbarui agar prototipe dan app sama. Tidak memblokir kode.

---

## 9. Model data

```
users ─┬─< items ──< item_photos
       │     └──< wears
       ├─< wishlist_items ──> items (hasil pembelian)
       ├─< look_sets ──< looks ──< look_items >── items
       └─< insight_snapshots
categories ──< items
```

| Tabel | Kolom penting |
|---|---|
| `users` | id, name, email, password, avatar_path, city, timezone, currency, locale, sizes json, notifications_enabled, created_at |
| `categories` | id, slug (`tops`…`bags`), name, wash_threshold |
| `items` | id, user_id, name, category_id, brand, price (bigint, nullable), color_hex, color_name, color_family, descriptor, status enum(`ready`,`needs_wash`,`in_laundry`), wears_since_wash, last_worn_at, photo_path, photo_thumb_path, source enum(`photo`,`link`,`purchase`), added_at, wishlist_item_id, soft deletes |
| `item_photos` | id, item_id, path, crop_ratio, is_primary |
| `wears` | id, user_id, item_id nullable, look_id nullable, worn_on date, note, client_event_id (unique per user), timestamps |
| `look_sets` | id, user_id, brief, mood, note, weather_temp, weather_desc, status enum(`suggested`,`worn`,`rejected`), engine, generated_at |
| `looks` | id, look_set_id, position, title, context, match_score, reasons json |
| `look_items` | look_id, item_id, role enum(`top`,`bottom`,`shoes`,`bag`,`outerwear`) |
| `wishlist_items` | id, user_id, name, category_id, brand, price, url, photo_path, color_hex, color_name, verdict enum(`worth_it`,`unchecked`,`skip`), reason_primary, evidence json, pairing_count, projected_cpw, kept_anyway, checked_at, purchased_at, item_id, timestamps |
| `insight_snapshots` | id, user_id, month (`2026-03`), payload json, computed_at |
| `devices` | id, user_id, platform, fcm_token (fase 2) |

Indeks: `items(user_id, status)`, `items(user_id, category_id)`, `wears(user_id, worn_on)`, `wears(item_id, worn_on)`, `wishlist_items(user_id, verdict)`, `wears(user_id, client_event_id)` unik.

---

## 10. API

### 10.1 Konvensi

- Base: `/api/v1`, JSON, `Authorization: Bearer <token>` (Sanctum).
- Sukses: `{ "data": …, "meta": {…} }`; error: `{ "message": "…", "errors": { "field": ["…"] } }` dengan status 4xx/5xx.
- Uang: integer rupiah. Tanggal: ISO-8601 (`2026-03-12T09:00:00+07:00`). Bahasa copy: dari server (id).
- Pagination: `?page=&per_page=` maks 50. Idempoten untuk wear log & purchase (`Idempotency-Key` atau `client_event_id`).
- Rate limit: 60/menit per user, login 5/menit per IP+email.

### 10.2 Endpoint

| Method | Path | Fungsi | Layar |
|---|---|---|---|
| POST | `/auth/register` | daftar | (gap) |
| POST | `/auth/login` | token | (gap) |
| POST | `/auth/social` | tukar `id_token` Google / Apple → token | (gap) |
| POST | `/auth/forgot-password` | kirim tautan reset | (gap) |
| POST | `/auth/reset-password` | set sandi baru | (gap) |
| POST | `/auth/logout` | revoke token | 12 |
| GET | `/me` | profil + statistik | 12 |
| PATCH | `/me` | nama/email/prefs | 12 |
| PUT | `/me/password` | ganti sandi | 12 |
| DELETE | `/me` | hapus akun | 12 |
| GET | `/home` | sapaan, hero[3], stats, kartu, recent | 01/01a/01b |
| GET | `/closet/summary` | total, ready, needs_wash, in_laundry | 01, 06 |
| GET | `/categories` | daftar kategori + jumlah | 02, 04 |
| GET | `/items` | list + `search`, `category`, `status`, `sort` | 02, 02a |
| POST | `/items` | buat item | 04, 08i |
| GET | `/items/{id}` | detail + CPW | 05 |
| PATCH | `/items/{id}` | edit | 05a, 08i |
| DELETE | `/items/{id}` | hapus | 05c |
| PATCH | `/items/{id}/availability` | ubah status | 04, 05a |
| POST | `/items/{id}/wears` | log wear | 05b, 07 |
| GET | `/items/{id}/wears` | riwayat | 05b |
| DELETE | `/wears/{id}` | batalkan wear | 05b |
| POST | `/media/analyze` | upload foto + deteksi warna + saran nama/kategori | 03→04 |
| POST | `/stylist/looks` | buat look set (3 look) | 06a/07 |
| GET | `/stylist/looks/{id}` | detail look set | 07 |
| POST | `/stylist/looks/{id}/reject` | tolak look | 07 |
| POST | `/stylist/looks/{id}/wear` | pakai look hari ini | 07a |
| GET | `/stylist/context` | cuaca, hitungan, brief, look terakhir | 06 |
| GET | `/wishlist` | list + `filter` | 08, 08e |
| GET | `/wishlist/summary` | jumlah + total harga | 08, 08d, 01 |
| POST | `/wishlist/analyze` | cek URL/foto → verdict preview | 08g/08h |
| POST | `/wishlist` | simpan (termasuk save anyway) | 08h |
| GET | `/wishlist/{id}` | detail | 08a/08f/08j |
| PATCH | `/wishlist/{id}` | keep anyway | 08j |
| DELETE | `/wishlist/{id}` | hapus save | 08c |
| POST | `/wishlist/{id}/purchase` | pindah ke closet | 08d |
| GET | `/insights` | `?month=` ringkasan lengkap | 09/09a |
| GET | `/weather/today` | cuaca (proxy, cache) | 06 |

### 10.3 Contoh payload

`POST /media/analyze` (multipart `photo`)
```json
{ "data": { "media_id": "01J...", "url": "https://…/thumb.jpg",
  "color": { "hex": "#EFE6DA", "name": "Ivory", "descriptor": "warm neutral", "family": "neutral", "confidence": 0.91 },
  "suggestions": { "name": "", "category_slug": "tops" } } }
```

`GET /items/{id}`
```json
{ "data": { "id": 12, "name": "Ivory Silk Blouse", "category": { "slug": "tops", "name": "Tops" },
  "brand": null, "price": 312000, "color": { "hex": "#EFE6DA", "name": "Ivory" },
  "status": "ready", "wears_count": 12, "cost_per_wear": 26000,
  "added_at": "2026-03-12", "photo_url": "https://…/12.jpg", "last_worn_at": "2026-03-10",
  "is_idle": false } }
```

`GET /home`
```json
{ "data": {
  "greeting": { "name": "Ayu", "part_of_day": "morning", "weather": { "temp": 28, "label": "Humid" } },
  "stats": { "items": 42, "ready": 28, "needs_wash": 9, "in_laundry": 5 },
  "hero": [
    { "kind": "daily_edit", "eyebrow": "THE DAILY EDIT", "title": "Effortless chic", "photo_url": "…", "action": { "label": "Style now ›", "deeplink": "/stylist" } },
    { "kind": "wishlist", "eyebrow": "FROM YOUR WISHLIST", "title": "One tote, 3 ways", "photo_url": "…", "action": { "label": "See the looks ›", "deeplink": "/wishlist/9" } },
    { "kind": "stylist", "eyebrow": "AI STYLIST", "title": "Styling 42 pieces", "photo_url": "…", "action": { "label": "Ask for a look ›", "deeplink": "/stylist" } }
  ],
  "wishlist": { "count": 3, "total": 2447000, "preview": [ … ] },
  "stylist": { "prompt": "Humid today — keep it light.", "deeplink": "/stylist" },
  "recent": [ { "id": 12, "name": "Ivory Silk Blouse", "photo_url": "…", "cost_per_wear": 26000 } ] } }
```

`POST /wishlist/analyze`
```json
{ "data": { "verdict": "skip", "reason_primary": "You already own this cut.",
  "evidence": [
    { "label": "Pairs with 3 pieces you own", "value": 3 },
    { "label": "Near-duplicate of Rose Wide-Leg, worn 7×", "item_id": 8 },
    { "label": "Rp 54.000 per wear if worn 12× a year", "value": 54000 } ],
  "closest_match": { "item_id": 8, "name": "Rose Wide-Leg", "wears": 7 } } }
```

---

## 11. Arsitektur Flutter

### 11.1 Stack

Flutter 3.3x · Dart 3 · Riverpod (`flutter_riverpod` + codegen) · `go_router` · `dio` · `freezed` + `json_serializable` · `drift` (cache) · `flutter_secure_storage` · `google_sign_in` · `sign_in_with_apple` · `camera` · `image_picker` · `image_cropper` · `flutter_image_compress` · `cached_network_image` · `fl_chart` · `intl` · `flutter_localizations`.

### 11.2 Struktur repo & aplikasi

Satu repo besar, tiga proyek terpisah (keputusan D4):

```
fitin/
  frontend/            # flutter app
    lib/
      main.dart
      app/            app.dart, router.dart, theme/{colors,type,spacing,theme}.dart, l10n/
      core/
        api/          dio_client.dart, interceptors, api_exception.dart, endpoints.dart
        storage/      secure_store.dart, db/ (drift)
        widgets/      section_label, chip, verdict_badge, primary_button, glass_button,
                      nav_bar, item_tile, sheet_frame, toast, empty_state, skeleton, error_state
        utils/        money.dart, date.dart, debounce.dart, image_pick.dart
        analytics/    events.dart, tracker.dart
      features/
        auth/         data/ domain/ presentation/
        home/         …
        closet/       …
        add_item/     camera/, crop/, details/, color_sheet/
        item_detail/  overview/, edit/, wear/, delete_sheet/
        stylist/      ask/, generating/, look/
        wishlist/     list/, detail/, new_save/, result/, bought/, empty/
        insights/     monthly/, empty/
        profile/      …
    assets/fonts/     PlusJakartaSans-{Regular,Medium,SemiBold}.ttf
    assets/images/    foto seed hasil ekspor Figma
    test/             widget/ + unit/
    integration_test/ happy_path_test.dart
  backend/            # laravel app (docroot: backend/public)
    app/ … routes/ … database/ (migrasi & seeder Laravel)
  database/           # artefak data, bukan kode
    dumps/            fitin_YYYYMMDD.sql (backup MySQL)
    erd/              erd.svg / dbdiagram
    seed/             foto seed + fixtures JSON
  docs/               PRD.md, API.md, DECISIONS.md
```

Aturan: satu fitur = satu folder; DTO di `data/dto` (freezed), entity domain bersih, repository mengembalikan `Result<T>`; UI **tidak** memanggil `dio` langsung. Folder `database/` **tidak** menyimpan migrasi (migrasi tetap di `backend/database/migrations`) — isinya artefak bersama seperti dump, ERD, dan aset seed.

### 11.3 State & routing

- `AsyncNotifier` per layar; state turunan (`costPerWear` dihitung dari entity, bukan disimpan).
- Router dengan `ShellRoute` + `StatefulShellRoute` untuk 5 tab (state tab dipertahankan).
- Guard: `redirect` ke `/sign-in` bila token null; deep link divalidasi ke route yang dikenal.
- Mutasi (wear, save, purchase) memakai optimistic update + rollback bila gagal.

### 11.4 Offline

- Cache baca: `/closet`, `/items/{id}`, terakhir `/home`, `/insights` (TTL 1 jam).
- Antrean tulis: `wears` saja (client_event_id, retry exponential, flush saat online).
- Banner "Offline · perubahan akan disinkronkan" kecil di atas tab bar. Tanpa offline penuh di MVP.

### 11.5 Gambar

Kamera → compress (≤1440 px, 80%) → upload multipart; progres 0–100; foto asli disimpan sementara untuk retry; thumbnail dari server (`photo_thumb_path`) dipakai di grid.

### 11.6 Testing

- Unit: money/CPW formatting, verdict mapping, wear rules.
- Widget: tiap layar utama dengan state loading/empty/error/data (snapshot dari fixture JSON).
- Integration: happy path `photo → item → wear → insights` dan `link → check → save anyway`.
- Target cakupan: ≥ 60% baris pada `core/` dan `features/*/data`.

---

## 12. Arsitektur Laravel

### 12.1 Stack & paket

Laravel 12 · PHP 8.3+ · MySQL 8 (`utf8mb4`) · Sanctum · `laravel/socialite` + `socialiteproviders/apple` (Google & Apple) · `intervention/image` (resize/thumbnail/EXIF strip) · `spatie/laravel-query-builder` (filter/sort) · `spatie/laravel-data` (DTO) · queue database driver (Laragon-friendly) · Pest (test) · `dedoc/scramble` (OpenAPI).

> Versi dikunci saat M0 (`composer.lock`, `pubspec.lock`): pakai rilis stabil terbaru yang tersedia, minimal Laravel 12 dan Flutter 3.3x. Kalau Laragon sudah membawa PHP lebih baru, naikkan `composer.json` sesuai hasil `php artisan about`.

### 12.2 Modul

```
backend/
  app/Http/Controllers/Api/V1/{Auth,SocialAuth,Home,Closet,Item,Wear,Media,Stylist,Wishlist,Insight,Profile}Controller.php
  app/Services/
    CostPerWearService.php
    WashStatusService.php
    ColorNamer.php            # hex → nama + descriptor + family (nearest di Lab)
    PhotoAnalyzer.php         # orkestrasi upload → warna → saran
    WishlistChecker.php       # similarity, pairing, proyeksi CPW, verdict
    Stylist/{StylistEngine, RuleBasedStylist, WeatherProvider}.php
    InsightsService.php
  app/Models/{User,SocialIdentity,Item,ItemPhoto,Wear,LookSet,Look,LookItem,WishlistItem,Category,InsightSnapshot}.php
  app/Policies/{ItemPolicy,WishlistItemPolicy,LookSetPolicy}.php
  app/Jobs/{ProcessItemPhoto,ComputeWishlistVerdict,ComputeMonthlyInsights}.php
```

`social_identities`: id, user_id, provider (`google`/`apple`), provider_user_id, email, timestamps — unik per (provider, provider_user_id). Akun dengan email sama **ditautkan**, tidak diduplikasi (R-1.10).

### 12.3 Aturan implementasi

- Semua query item/wishlist **wajib** scope `user_id` (policy + global scope), tidak ada IDOR.
- Validasi lewat FormRequest; uang integer; enum status dipaksa di service, bukan dari request bebas.
- Foto disimpan **private** (`storage/app/private/photos/{userId}/…`), diakses lewat route bertanda tangan (`/api/v1/media/{id}`) — bukan public disk, sesuai janji privasi di UI.
- `ProcessItemPhoto`: strip EXIF (termasuk GPS), resize 1440 + thumbnail 400, hitung warna dominan.
- `WishlistChecker` menyimpan alasan sebagai teks siap tampil; copy hidup di satu tempat agar UI konsisten.
- Queue: `wears` dan purchase memicu `ComputeMonthlyInsights` (debounced per user).
- Cache: `/home`, `/closet/summary`, `/insights` (5 menit, invalidasi saat mutasi).

### 12.4 Seeder demo (wajib, agar app = desain)

`DemoSeeder` membuat user `ayu.prameswari@gmail.com`, 42 item (4 foto contoh dari Figma diekspor ke `storage/seed/`), status sesuai §8.7, 86 wear log tersebar 90 hari, 12 look, 3 save (tote worth it, trousers skip, blazer unchecked), idle 3 item. Tujuan: `flutter run` langsung menampilkan layar seperti Figma, tanpa input manual.

---

## 13. Setup lokal (Laragon + Flutter)

### 13.0 Lingkungan terverifikasi (18 Nov 2026)

| Komponen | Versi | Lokasi | Status |
|---|---|---|---|
| PHP | 8.3.33 | `C:\laragon\bin\php\php-8.3.33-Win32-vs16-x64` | terpasang, belum di PATH |
| Composer | `composer.phar` | `C:\laragon\bin\composer\composer.phar` | ada, belum ada shim `composer` di PATH |
| MySQL | 8.4.3 | `C:\laragon\bin\mysql\mysql-8.4.3-winx64` | terpasang, service belum berjalan |
| Laragon | — | `C:\laragon\laragon.exe` | terpasang |
| Flutter | 3.47.2 stable | `C:\flutter` | terpasang, di PATH |
| Git | 2.55.0 | `C:\Program Files\Git` | terpasang |
| ext `zip` | — | `php.ini` | **kurang** — harus diaktifkan agar Composer bisa ekstrak paket |

Langkah persiapan sekali jalan:

```powershell
# 1) aktifkan ext zip (buka php.ini, hapus ";" di ;extension=zip)
notepad C:\laragon\bin\php\php-8.3.33-Win32-vs16-x64\php.ini

# 2) jalankan Laragon -> Start All (Apache/Nginx + MySQL)

# 3) shim composer (opsional, agar bisa memanggil `composer`)
'@php "C:\laragon\bin\composer\composer.phar" %*' | Set-Content C:\laragon\bin\composer\composer.bat
```

### 13.1 Backend

```powershell
cd C:\Users\LENOVO\fitin\backend
composer create-project laravel/laravel .   # atau: composer create-project laravel/laravel C:\Users\LENOVO\fitin\backend
php artisan key:generate
# .env: DB_DATABASE=fitin, DB_USERNAME=root, DB_PASSWORD=, APP_URL=http://fitin.test
php artisan migrate --seed
php artisan storage:link
```

Laragon: **Menu → Apache/Nginx → Root** ke `C:\Users\LENOVO\fitin\backend\public` (bukan lagi `C:\laragon\www`), **Menu → Reload**, lalu **Right-click → Add virtual host → `fitin.test`** (aktifkan SSL bila menguji iOS/ATS). Repo tetap bisa di-link ke `C:\laragon\www` lewat symlink bila ingin perilaku Laragon standar.
Queue & scheduler saat development:

```powershell
php artisan queue:work
php artisan schedule:work
```

### 13.2 Base URL per target

| Target | Base URL |
|---|---|
| Android emulator | `http://10.0.2.2:8000/api/v1` (`php artisan serve --host=0.0.0.0`) |
| iOS simulator | `http://localhost:8000/api/v1` |
| Device fisik | `http://<IP-LAN>:8000/api/v1` atau `https://fitin.test/api/v1` |
| Web/desktop | `http://fitin.test/api/v1` |

Dipasang lewat `--dart-define=API_BASE_URL=…`, tidak di-hardcode.

### 13.3 Flutter

```powershell
cd C:\Users\LENOVO\fitin
flutter create --org id.fitin --project-name fitin_app frontend
cd frontend
flutter pub add flutter_riverpod go_router dio freezed_annotation json_annotation cached_network_image google_sign_in sign_in_with_apple camera image_picker image_cropper flutter_image_compress flutter_secure_storage drift sqlite3_flutter_libs intl fl_chart
flutter pub add --dev build_runner freezed json_serializable riverpod_generator custom_lint
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Aset: font Plus Jakarta Sans (Regular/Medium/SemiBold) + 4 foto seed diekspor dari Figma ke `frontend/assets/images/`.

### 13.4 Kredensial sosial (M0)

| Provider | Yang dibutuhkan | Catatan |
|---|---|---|
| Google | OAuth client ID (Android, iOS, Web) di Google Cloud Console | Android butuh SHA-1 debug + release; iOS butuh `REVERSED_CLIENT_ID` di `Info.plist` |
| Apple | Service ID + Key (`.p8`) di Apple Developer, `Sign in with Apple` capability | Wajib di iOS karena Google hadir; email relay harus diterima apa adanya |

Kredensial masuk `.env` backend dan **tidak** di-commit; Flutter hanya menerima `clientId`/`serverClientId` lewat `--dart-define`.

---

## 14. Non-functional

| Area | Target |
|---|---|
| Performa | cold start < 2 s; pindah tab < 100 ms; API p95 < 300 ms (data 42 item) |
| Offline | baca 5 layar utama; wear log antre & sinkron otomatis |
| Keamanan | HTTPS di produksi, token di secure storage, rate limit, validasi server, foto private, EXIF dibuang |
| Privasi | hapus akun = hapus foto & data; tidak ada tracking pihak ketiga; analytics internal saja |
| Aksesibilitas | tap target ≥ 44, kontras ≥ 4.5:1 untuk body, text scale 1.3× aman, ikon berlabel |
| i18n | semua teks lewat `l10n` (`id` default), format `Rp 312.000`, tanggal `12 Mar 2026` |
| Reliability | upload retry 3×, request idempoten, error state jelas (bukan layar putih) |
| Observability | log terstruktur per request id, `failed_jobs` dipantau |

---

## 15. Analytics (internal, tanpa PII)

`app_open` · `onboarding_complete` · `item_created{source,category}` · `photo_upload_failed{reason}` · `wear_logged{entry_point}` · `look_generated{engine,brief,mood,score}` · `look_rejected` · `look_worn{items}` · `save_created{source}` · `save_checked{verdict}` · `save_kept_anyway` · `purchase_completed` · `insight_viewed` · `restyle_started` · `search{query_len,results}`.

Tujuan: memvalidasi O1–O5 di §2. Retensi 90 hari.

---

## 16. Milestone & estimasi

Urutan mengikuti ketergantungan data: Closet dulu (sumber semua angka), Home terakhir (agregator).

| Milestone | Isi | Layar | Estimasi (1 dev full-stack) |
|---|---|---|---|
| M0 | Repo `fitin/{frontend,backend,database,docs}`, Laragon vhost, skeleton Laravel + Flutter, theme token (skala produksi), auth email+password+Google+Apple, OpenAPI, seeder demo | auth (gap) | 2 minggu |
| M1 | E2 + E4 core (list, detail, edit, wear, delete, status) | 02, 02a, 02b, 05, 05a–05d | 2 minggu |
| M2 | E3 add item (kamera, crop, upload, deteksi warna, 04a) | 03, 10, 11, 04, 04a | 2 minggu |
| M3 | E6 wishlist (checker, verdict, purchase) | 08, 08a–08j | 2,5 minggu |
| M4 | E5 stylist (engine deterministik, weather, look, wear) | 06, 06a, 07, 07a | 2 minggu |
| M5 | E7 insights (agregasi, cache, empty) | 09, 09a | 1,5 minggu |
| M6 | E8 home + profil + polish (offline, a11y, QA, build release) | 01, 01a, 01b, 12 | 2 minggu |

Total ≈ **14 minggu** solo; ~8–9 minggu bila FE & BE paralel. Estimasi kasar, bukan komitmen.

**Definition of done per milestone:** semua AC epic hijau · layar sesuai Figma pada 390 & 360 (deviasi tipe mengikuti §5.2 / D2) · loading/empty/error state ada · test lulus · analytics terpasang · tidak ada crash di release build.

---

## 17. Risiko

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Deteksi warna dari foto meleset (cahaya, latar) | user tidak percaya data | koreksi manual lewat 04a (sudah ada) + confidence + selalu bisa override |
| Verdict wishlist terasa asal | fitur pembeda gagal | alasan harus menyebut item nyata + angka; uji dengan 20 save nyata sebelum rilis |
| Skor look deterministik terasa kaku | stylist tidak dipakai | 3 opsi + alasan per item + `Reuse`; LLM di fase 2 |
| Angka desain tidak konsisten (42 vs 14) | bug tampilan / salah paham | **selesai**: D1/Opsi A, copy dinamis (§8.7) |
| Ukuran teks desain kecil | sulit dibaca, review app store | **selesai**: D2, skala produksi jadi spec |
| Apple Sign In ditolak saat review | rilis iOS tertunda | daftar Sign in with Apple sejak M0, uji di TestFlight sebelum M6 |
| Foto privat bocor lewat URL | risiko privasi | private disk + signed URL + policy |
| Laragon/Windows path & queue | dev environment beda dengan produksi | `.env.example`, Docker opsional untuk CI |

---

## 18. Gap desain & pertanyaan terbuka

**Keputusan produk (D1–D6) sudah final** — lihat §0.1. Tidak ada pertanyaan terbuka yang memblokir M0.

**Gap desain yang harus menyusul (tidak memblokir kode, tapi memblokir rilis):**

| # | Gap | Milestone | Usulan |
|---|---|---|---|
| 1 | **Auth**: sign in, sign up, lupa sandi, tombol Google/Apple — belum ada | M0 | buat 2 layar: auth (email + 2 tombol sosial) dan sign up; pola visual sama dengan 12 Profile |
| 2 | **Mark as washed** — tidak ada jalan dari `Needs wash` → `Ready` | M1 | kontrol availability yang sama dengan 04a dipakai di 05 (sheet kecil) |
| 3 | **Error & offline state** — komponen generik belum ada | semua | `ErrorState` + banner offline, gaya netral |
| 4 | **Settings** (`Notifications`, `Currency`, `Size`) | M6 | daftar baris seperti blok `PREFERENCES` di 12 |
| 5 | **Stylist ready < 3** — state "cuci dulu N item" | M4 | empty state dengan CTA ke Closet |
| 6 | **Onboarding/first-run** | M0 (opsional) | 3 slide singkat; bisa ditunda ke fase 2 |
| 7 | **Copy angka di Figma** masih `9 ready · 3 needs wash · 2 in laundry` | follow-up | perbarui ke 28/9/5 dan copy Stylist dinamis (§8.7) |

---

## 19. QA checklist (per layar)

- [ ] Sesuai Figma pada lebar 360 / 390 / 430 (deviasi tipe mengikuti skala produksi §5.2); tidak ada overflow.
- [ ] Teks Indonesia sesuai copy Figma (tanpa teks lorem / placeholder).
- [ ] State: loading (skeleton), empty (sesuai 02b/08b/09a), error (komponen baru), offline.
- [ ] Tap target ≥ 44; teks tidak terpotong pada text scale 1.3×.
- [ ] Angka konsisten lintas layar (items, ready, saves, CPW) setelah mutasi.
- [ ] Back & tab: state tab dipertahankan, tidak ada stack ganda.
- [ ] Foto: izin ditolak, upload gagal, retry, crop batal — semua tanpa crash.
- [ ] Prototype path di Figma bisa diselesaikan di app (happy path sama).
- [ ] Tidak ada PII di log; foto tidak dapat diakses tanpa token.
