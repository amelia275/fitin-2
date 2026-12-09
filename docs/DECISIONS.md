# DECISIONS — FitIn

Catatan keputusan yang mengikat implementasi. Format: tanggal, keputusan, alasan, dampak.

## Splash screen & welcome slide (30 Nov 2026)

| Item | Keputusan |
|---|---|
| Alur | **Splash 3 detik** → slide ke **welcome 3 slide** (pengguna baru) → `Sign in`. Setelah welcome selesai, aplikasi berikutnya: splash → langsung `Sign in`/Home. Splash bergeser keluar ke kiri sementara layar tujuan masuk dari kanan (620 ms, `Curves.easeInOutCubic`); keduanya bergerak dengan kecepatan sama sehingga tidak ada celah. |
| Implementasi | `lib/app/splash_screen.dart` (visual, animasi masuk 1,3 dtk + progress 3 dtk), `lib/app/splash_gate.dart` (timer & slide), `lib/app/welcome_gate.dart` (isi route `/welcome`: pilih onboarding atau langsung ke layar masuk). |
| Kapan aktif | Hanya `main.dart` yang memakai `FitInApp(showSplash: true)`; route awal menjadi `/welcome`. Widget test/preview memakai default `false`, jadi 81 test lama tidak menunggu animasi. |
| Welcome | Tiga slide lama dipakai ulang (`OnboardingScreen`): closet, beli lebih sedikit, dan stylist. Tombol **Get started/Skip** menandai onboarding selesai lalu ke `/auth` (mode API) atau `/home` (mode lokal). |
| Sekali saja | `OnboardingStore` (`shared_preferences` key `auth.onboardingDone`) menyimpan status welcome **per perangkat**. Ini sumber utama keputusan, jadi pengguna yang masih punya token lama pun melihat welcome sekali setelah pembaruan. |
| Pengguna lama | Setelah penanda `true`, `WelcomeGate` membaca sesi dan langsung memilih `/auth` atau `/home` di belakang splash. Jadi tidak ada kedipan onboarding pada pembukaan berikutnya. |
| Visual | Gradasi `warmStart → warmEnd`, badge hanger, wordmark `fitin`, tagline `splashTagline` (EN/ID), progress bar tipis. Semua memakai token `AppColors`/`AppType`. |
| Android native | `launch_background.xml`, `NormalTheme`, dan `values-v31` memakai `@color/splash_background` (`#FBF3E9`) supaya tidak ada kedipan putih sebelum frame Flutter pertama. |
| Interaksi | Layar di belakang splash di-`IgnorePointer` + `ExcludeSemantics` selama splash, jadi ketukan/screen reader tidak bocor ke form login. |
| Uji | `test/splash_test.dart`: splash masih ada di detik ke-2, lalu slide ke welcome; pengguna lama langsung ke form masuk tanpa welcome; tanpa `showSplash` tidak ada splash. Flutter **84/84 lulus**, `dart analyze` bersih. Preview: `docs/preview/splash.png`. |

## Perbaikan gagal load Home (30 Nov 2026)

| Item | Keputusan |
|---|---|
| Gejala | Setelah masuk, Home menampilkan “Couldn't load your home”. CDP Chrome menunjukkan `flutter.auth.token` **tidak ada**, sehingga request `/home` dikirim tanpa header `Authorization` dan ditolak 401. Endpoint backend sendiri sudah 200. |
| Akar 1 | `ApiActions.login/register` mengambil token dari `_data(payload)`, padahal backend mengirim token di **root** respons (`{data: {...}, token: ...}`). Hasilnya `setToken(null)` → token tidak pernah tersimpan. Dicari dari payload root (dengan fallback ke `data`) lewat `_tokenFrom`. |
| Akar 2 | `ApiAuthRepository.load()` mengecek `_client.hasToken` sebelum `loadToken()` dipanggil. Field `_token` masih kosong saat aplikasi start, jadi token di `shared_preferences` tidak pernah dipakai. Sekarang `loadToken()` dipanggil lebih dulu. |
| Uji regresi | `test/api_client_test.dart` (3 test): token root respons tersimpan saat login/register, token lama dibaca ulang saat start dan dipakai di request berikutnya. Flutter **88/88 lulus**, `dart analyze` bersih. |
| Verifikasi Chrome | Sign in via UI → token `17\|...` tersimpan, `GET /home` mengirim Bearer dan balas 200, Home merender data nyata (42 item / 28 / 9 / 5). Refresh → `/auth/me` + `/home` tetap mengirim Bearer, pengguna tidak dilempar ke form masuk. |

## Sapaan nama & welcome visual (1 Des 2026)

| Item | Keputusan |
|---|---|
| Nama | Field **Name** di create account dan sheet edit profile dipakai sebagai sapaan Home. Bug: alur masuk menimpa nama profil dengan bagian sebelum `@` dari email; sekarang `AuthScreen` mengambil nama dari sesi hasil `/auth/login`. Ditambah hint di kedua form supaya fungsinya jelas. Tidak ada field/username baru dan tidak ada migrasi. |
| Welcome | Onboarding 3 slide di-upgrade jadi **full-bleed**: foto penuh layar, overlay gradasi gelap di bawah, wordmark + Skip pill di atas, judul besar dan progress bar di bawah. Foto baru (`welcome_closet.png`, `welcome_flatlay.png`, `welcome_lifestyle.png`) sudah dikirim user dan dipasang; `errorBuilder` ke hero image lama tetap dipertahankan sebagai jaring pengaman. Copy, urutan slide, dan `ValueKey` lama tidak diubah. |
| Splash | Wordmark `fitin` tanpa globe/icon: huruf masuk bergantian dengan jeda 85 ms, blur 7px → tajam + geser 18px, lalu tagline dan progress bar. Durasi masuk 1,6 dtk, tahan 3 dtk. Preview: `docs/preview/splash.png`. |
| Uji | `test/splash_test.dart`, `auth_test.dart`, dan `preview_test.dart` tetap hijau; Flutter **92/92 lulus**, `dart analyze` bersih. Preview: `docs/preview/onboarding-01.png`, `onboarding-02.png`, `onboarding-03.png`. |

## AI Stylist pakai LLM, try-on menyusul (9 Des 2026)

| Item | Keputusan |
|---|---|
| Arah | Sesuai pilihan user: LLM dulu, virtual try-on menyusul. Engine rule-based dipertahankan sebagai fallback, bukan dihapus. |
| Backend | `StylistLlmService` memanggil Gemini `generateContent` dengan prompt JSON terstruktur. Kandidat dibatasi hanya item `ready` milik user; model tidak boleh mengarang id. Respons divalidasi (maks 4 look, minimal 2 potong, role unik) lalu dipetakan ke struktur `StylistEngine` supaya controller, penyimpanan, dan Flutter tidak berubah. |
| Konfigurasi | `config/stylist.php` + env `STYLIST_LLM_ENABLED`, `STYLIST_LLM_PROVIDER`, `GEMINI_API_KEY`, `GEMINI_MODEL`. Default `false` → tetap rule-based. Kredensial belum diisi user, jadi aplikasi lokal masih memakai aturan. |
| Fallback | Enable tapi key kosong, request gagal/timeout, atau JSON invalid → kembali ke rule-based. `look_sets.engine` mencatat `llm_gemini` atau `rule_based`. Tidak ada biaya api saat mode default. |
| Model | `gemini-2.0-flash` sudah dihapus Google (404) dan `gemini-flash-latest` bisa timeout karena mode thinking. Default dipakai `gemini-3.5-flash-lite` (respons ±1,5 dtk), timeout dinaikkan ke 60 dtk, dan `maxOutputTokens` 2048. |
| Verifikasi live | Setelah user mengisi kunci di `.env`, `POST /stylist/compose` menghasilkan 4 look dengan judul/alasan dari LLM (mis. “Minimal Campus Chic”, 95%) dan `look_sets.engine = llm_gemini`. Sebelum perbaikan model, dua percobaan jatuh ke `rule_based` (404 lalu timeout). |
| Test | `StylistLlmTest`: respons Gemini valid menghasilkan look dari id item user + engine `llm_gemini`; respons invalid jatuh ke `rule_based`. `TestCase` memaksa LLM mati supaya test lama deterministik walau `.env` lokal aktif. Backend **59/59 lulus** (276 assertions), Pint bersih. Flutter tetap 94/94. |
| Try-on | Belum diimplementasi. Butuh upload selfie, provider berbayar/GPU, consent privasi, dan penyimpanan privat + signed URL. Akan dikerjakan setelah LLM aktif dengan kredensial nyata. |

## Cek AI Stylist & upload foto (8 Des 2026)

| Item | Keputusan |
|---|---|
| Simulasi | Akun baru dibuat, 4 item ditambahkan lewat `POST /closet`, lalu PNG dari `assets/images/` di-upload ke `POST /closet/{id}/photos` → 201 dan `photo_url` bertanda tangan muncul di `GET /closet`. `POST /stylist/compose` menghasilkan 4 look berisi 3–4 potong + 3 alasan; `POST /stylist/looks/{id}/wear` balas 200, mencatat 3 potong, dan Insights naik jadi 4 wears. |
| Celah ketemu | `ApiActions.addItem` dulu hanya mengirim JSON item. Foto hasil kamera tersimpan lokal tapi tidak pernah di-upload, jadi `photo_url` di backend tetap null. Sekarang `addItem` mengirim multipart ke `/closet/{id}/photos` memakai id dari respons bila `asset` bukan `assets/`. |
| Uji lanjutan di browser | Akun `stylist.demo@example.com` / `password123` dibuat dengan 4 item + foto dari `assets/images/`. Di UI, Stylist menampilkan “4 ready pieces”, tombol “Ask for a look” memanggil `/stylist/compose`, lalu layar look menampilkan `LOOK 01 OF 4`, skor 96%, alasan, dan foto item. |
| Bug alasan | Backend mengirim kalimat siap tampil, tapi mapper memasukkannya ke template ARB sehingga teks dobel (“Breathable cotton for a humid Breathable cotton for a humid 28°C”). `StylistReason` kini punya `readyText`; bila ada, UI memakainya apa adanya. Test regresi di `test/stylist_test.dart`. |
| Uji | Test regresi di `test/api_client_test.dart` dan `test/stylist_test.dart`; Flutter **94/94 lulus**, `dart analyze` bersih. Akun simulasi pertama sudah dihapus; akun demo Stylist sengaja dipertahankan untuk dicoba. |

## Mulai dari nol, tanpa data demo (1 Des 2026)

Keputusan user: angka contoh 42/28/9/5 terlalu terasa seperti demo. Aplikasi harus terasa seperti perangkat baru yang belum pernah dipakai. Ini menggantikan perilaku seed otomatis pada keputusan Part 3/5a dan tabel DemoSeeder di B2 — bukan menghapus data lama pengguna.

| Item | Keputusan |
|---|---|
| Frontend | `ClosetNotifier.build()` dan `WishlistNotifier.build()` mengembalikan list kosong bila penyimpanan belum ada. Tidak ada `seedCloset()` / `seedWishlist()` yang ditulis otomatis. Fungsi seed tetap ada sebagai fixture test/pratinjau. |
| Backend | `DatabaseSeeder` hanya memanggil `CategorySeeder` (data referensi). `DemoSeeder` tidak dipanggil otomatis, tetap bisa dijalankan eksplisit untuk demo/test. |
| Empty state | Closet 02b, Home `_HomeEmpty`, Wishlist 08b, Insights 09a, dan state baru Stylist "Your closet is empty" + CTA tambah item. Copy wishlist khusus saat `pieceCount == 0` (`wishlistEmptyBodyFresh`, `wishlistNoteFresh`, EN/ID). |
| Home kosong tidak sepi | Home kosong tetap memakai hero carousel 3 slide (copy perkenalan, bukan data palsu) dan checklist "Getting Started" 3 langkah. Progres dihitung dari state nyata: item > 0, wear log > 0, wishlist > 0. Tombol utama langsung ke `/closet/add`. Preview: `docs/preview/home-empty.png`. |
| Akun lama | Data yang sudah tersimpan tidak dihapus atau ditimpa. Hanya perangkat/akun baru yang kosong. |
| Test | Seed dipakai eksplisit lewat `MemoryClosetRepository(seedCloset())` dll. Test baru: perangkat baru tidak menulis data contoh, Stylist empty, wishlist fresh copy, dan backend `EmptyAccountTest` (seed + akun baru kosong). |
| Login setelah error | `AuthNotifier` sekarang invalidate `homeContentProvider`, `closetProvider`, `wishlistProvider`, `wearLogProvider`, dan `profileProvider` setelah masuk/keluar/callback OAuth. Tanpa ini, error 401 yang terjadi sebelum token tersedia tetap tampil setelah login sampai user menekan Try again. |
| Stabilitas test | `InsightsApiTest` dan `ProfileTest` mengunci waktu ke 28 Nov 2026 karena seeder memakai tanggal relatif; sebelumnya gagal setelah tanggal sistem berganti bulan. |
| Verifikasi | Flutter **92/92 lulus**, `dart analyze` bersih; backend **57/57 lulus** (267 assertions), Pint bersih. Preview baru: `home-empty.png`, `stylist-empty-closet.png`, `closet-02b-empty.png`, `wishlist-08b-empty.png`. |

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

## Part 5a — Wishlist daftar & detail (21 Nov 2026)

| Area | Keputusan | Alasan / deviasi |
|---|---|---|
| Sumber wishlist | `wishlistProvider` (`AsyncNotifier`) + penyimpanan lokal `wishlist.saves` v1; seed 3 save ditulis **sekali** | sama seperti closet: keep/hapus/beli harus bertahan setelah app ditutup |
| Seed | Tote Rp 1.249.000 (worth it), Rose Pleated Trousers Rp 649.000 (skip), Cream Linen Blazer Rp 549.000 (unchecked) = Rp 2.447.000 | angka D1; komposisi 1 worth it · 1 skip · 1 unchecked |
| Home | `WishlistSummary` dihitung dari `wishlistProvider`, bukan mock | Home & 08 selalu sama; hapus/beli langsung mengubah kartu Home |
| Verdict | enum `WishlistVerdict` + flag `keptAnyway`; pill `KEPT BY YOU` menimpa `SKIP` | PRD §8.3: verdict tidak berubah, tapi save tidak ditandai skip lagi |
| Filter Skip | Kartu `WHY IT'S A SKIP` muncul di bawah grid; save yang sudah kept memakai label `WHY WE FLAGGED IT` | R-6.11; kept tetap muncul karena verdict masih skip |
| Proyeksi CPW | Disimpan di save (`projectedCostPerWear`, `carriesPerWeek`) dari server; seed memakai Rp 6.000 / 4 carries | PRD §8.3 poin 6: server mengirim angka siap tampil, jadi pembulatan klien tidak berbeda dengan Figma |
| Detail unchecked | Tidak ada frame di Figma; dipakai kartu `WHY IT'S UNCHECKED` dengan copy netral | kartu unchecked tetap bisa dibuka tanpa membuat layar baru |
| `I bought it` | Aksi sementara: item masuk closet dengan status Ready + save dihapus + snackbar | Part 5c akan menggantinya dengan 08d/08i (ringkasan 42→43 + form detail) |
| `Save something` | Menampilkan snackbar "Saving from a link comes next." | alur 08g/08h dikerjakan di Part 5b |
| Foto pairing | Memakai 3 aset closet yang tersedia; thumb closest match memakai foto save | Figma memakai foto berbeda, asetnya belum diekspor |
| Route | `/wishlist` (filter lewat `?filter=`) dan `/wishlist/:id` di luar shell | detail memakai seluruh tinggi layar seperti 08a/08f/08j |

## Part 5b — Simpan dari link/foto & hasil cek (21 Nov 2026)

| Area | Keputusan | Alasan / deviasi |
|---|---|---|
| Route | Satu route `/wishlist/new` dengan dua langkah internal (08g form → 08h hasil) | sama seperti `/closet/add`: isian tidak hilang saat user menekan kembali |
| Validasi | Link wajib http(s) & host mengandung titik; link **atau** foto wajib; nama wajib; harga opsional | AC R-6.2: link tidak valid → error inline, tidak membuat save |
| Checker | `WishlistChecker` berupa provider lokal; kategori & warna ditebak dari nama; duplikat dari kategori+warna+token; pairing dari item kategori lain; CPW = `price / projected_wears_per_year` (baseline PRD §8.3) | placeholder untuk D6/server; antarmuka bisa diganti tanpa mengubah UI |
| Muat closet | Checker menunggu `closetProvider.future` sebelum membandingkan | 08g bisa dibuka langsung tanpa mengunjungi tab Closet; tanpa ini jumlah pairing salah (0) |
| Verdict | skip bila duplikat; worth it bila pairing ≥ 3 & harga ada; selainnya unchecked | PRD §8.3 butir 4 |
| `Save anyway` | Menyimpan verdict hasil cek; bila skip → `keptAnyway = true` | R-6.3: status kept, verdict tidak diubah |
| Foto | `PhotoPicker` (kamera/galeri) dipakai ulang; tanpa foto dipakai aset fallback per kategori | 08h tetap punya gambar walau save berasal dari link saja |
| Copy hasil | Headline + body + 3 baris THE EVIDENCE disusun di UI dari data hasil cek (l10n EN/ID) | server nanti mengirim teks siap tampil, tapi klien perlu fallback deterministik untuk demo |
| Angka bukti | `worn 8×` mengikuti data closet nyata (Figma menulis 7×) | keputusan Part 3: angka mengikuti kondisi aplikasi, bukan mock |

## Part 5c — Pembelian: 08d ringkasan & 08i detail (21 Nov 2026)

| Area | Keputusan | Alasan / deviasi |
|---|---|---|
| `I bought it` | Sekarang commit pembelian (item masuk closet Ready, save dihapus) lalu membuka 08d | R-6.7 & AC: setelah selesai item muncul di Closet dan save berkurang 1 |
| Ringkasan | `PurchaseReceipt` dikirim lewat `extra` route, berisi angka sebelum/sesudah serta harga | save sudah dihapus saat 08d tampil, jadi tidak bisa dipakai sebagai sumber angka |
| `Cost per wear starts at` | Memakai harga beli penuh, bukan proyeksi CPW | PRD R-6.7 menulis `starts at Rp 1.249.000` |
| Route | `/wishlist/bought` (08d) dan `/wishlist/bought/details` (08i) di luar shell | keduanya memakai seluruh layar seperti Figma |
| 08i | Form memakai ulang komponen 04 (`ItemFormField`, `AvailabilityChip`, `showAdjustColourSheet`, `PhotoPicker`) | 08i adalah variasi 04 dengan header & breadcrumb wishlist |
| Category `CHANGE` | Toggle untuk menampilkan semua chip kategori | Figma hanya menampilkan chip terpilih + tautan `CHANGE` |
| Simpan detail | `closetProvider.notifier.replace(item)` lalu ke Closet dengan snackbar `Changes saved` | atribut yang diperbarui langsung dipakai pencocokan & Insights |
| Angka | 42 → 43 dan 3 → 2 berasal dari state nyata saat tombol ditekan | Part 3: angka mengikuti aplikasi, bukan konstanta |

## Part 6 — Insights 09 & 09a (21 Nov 2026)

| Area | Keputusan | Alasan / deviasi |
|---|---|---|
| Sumber angka | `InsightsCalculator` murni Dart: closet + wear log → ringkasan; `insightsProvider` menyatukannya | PRD R-7.7 meminta agregasi server; klien menghitung dari data lokal yang sama (bisa diganti repository HTTP) |
| `looks_worn` | Satu look = satu hari berbeda dengan minimal satu log pemakaian | belum ada model `Look` berstatus `worn` di klien; ini jembatan deterministik |
| `last_worn_at` | Diambil dari wear log terbaru, bukan field statis `lastWorn` di item | setelah user memakai item, status idle harus langsung berubah |
| CPW & tren | `sum(harga item yang dipakai) / jumlah pemakaian`, dibanding bulan sebelumnya berdasarkan log | PRD §8.5; angka pratinjau mengikuti data (39/42, Rp 474k, −7%) bukan konstanta Figma (28/42, Rp 92k, −12%) |
| Tren mingguan | 4 bucket 7 hari terakhir, dihitung dari jumlah hari unik | Figma hanya menampilkan 4 batang W1–W4 tanpa definisi periode |
| Idle | Item berusia > 60 hari tanpa pemakaian dalam 60 hari terakhir | PRD §8.5; daftar diurutkan nama, 3 pertama tampil di ringkasan |
| Seed wear log | `insights_seed.dart` dipakai hanya di test/pratinjau | aplikasi nyata mulai dari 09a sampai user mencatat pemakaian (R-7.6) |
| CTA | `Restyle them` → `/stylist?from=idle`; `Open my closet` → `/closet` | menyiapkan prefilter Stylist (R-7.5) saat part Stylist dikerjakan |
| Waktu | `insightsNowProvider` bisa dioverride supaya test & pratinjau deterministik | menghindari angka berubah setiap hari |

## Part 7 — AI Stylist 06 / 06a / 07 / 07a (21 Nov 2026)

| Area | Keputusan | Alasan / deviasi |
|---|---|---|
| Sumber | `StylistEngine` deterministik di klien, skor mengikuti bobot PRD §8.4 | belum ada LLM/endpoint; antarmuka provider bisa diganti server |
| Cuaca | `stylistWeatherProvider` = `28°C humid` (mock) | PRD §8.6 meminta proxy Open-Meteo di server |
| Jumlah look | 4 look (`LOOK 01 OF 4` + opsi 02/03/04) | copy Figma menulis `OF 3`, tetapi frame 07 menampilkan 3 kartu alternatif (= 4 look total) |
| Komposisi | 4 potong per look: atasan, bawahan, sepatu, tas (fallback outerwear) | mengikuti flat-lay 2×2 di 07 |
| Progres | 4 langkah dengan jeda minimal 1.8 s (R-5.4); timer dihentikan setelah selesai | 06a harus terbaca, tetapi tidak boleh menggantung `pumpAndSettle` di test |
| `Not this one` | Mengganti look dari daftar yang sudah dihitung; habis → `Ask again` | R-5.7: tidak memanggil ulang engine |
| `Wear this today` | `markWorn` untuk 4 item + 4 baris `WearLog` dengan saling sebagai companion; toast 07a | R-5.6; aturan cuci tetap dipakai `closetProvider` |
| `Reuse` | `StylistSessionStore` menyimpan brief & look terakhir di memori | tombol `Reuse` di 06 harus langsung memakai look terakhir |
| Ready < 3 | State khusus `Wash N pieces first` + CTA Closet | R-5.8; belum ada frame Figma untuk state ini |
| Route | `/stylist/session` (06a → 07 → 07a) di luar shell dengan brief lewat `extra` | seluruh alur memakai layar penuh |

## Part 8 — Profile 12 (21 Nov 2026)

| Area | Keputusan | Alasan / deviasi |
|---|---|---|
| Route | `/profile` di luar shell; tombol HOME mengembalikan ke Home | Figma 12 memakai seluruh layar dengan breadcrumb HOME |
| Sumber profil | `ProfileNotifier` + `profile.user` v1 di shared_preferences; Memory variant di test | nama/email/preferensi harus bertahan setelah app ditutup |
| Statistik | 42 items dari `closetProvider`, 86 wears dari `insightsProvider`, 3 saves dari `wishlistProvider` | tidak ada angka hardcode; konsisten dengan Parts 3/6/5a |
| Home | Sapaan memakai nama depan dari profil; avatar → `/profile` | edit nama di 12 langsung terlihat di Home |
| Edit & password | Sheet sederhana (tidak ada frame Figma); password hanya divalidasi, tidak disimpan plaintext | R-1.3; implementasi server menyusul bersama auth |
| Preferensi | Notifications & Size tersimpan lokal; Currency `IDR` read-only | R-1.4/R-1.5; Size dipakai stylist setelah backend hadir |
| Sign out | Konfirmasi + kembali ke Home; belum menghapus token karena auth belum ada | R-1.6 baru bisa penuh setelah Part auth |
| Delete account | Konfirmasi ketik `DELETE`, lalu `ProfileCleanup.clearAll()` menghapus semua prefs & folder `closet_photos/` | R-1.6; `ProfileCleanup` bisa dioverride di test |

## Part 9 — Auth & onboarding (21 Nov 2026)

| Area | Keputusan | Alasan / deviasi |
|---|---|---|
| Sesi | `AuthSession` lokal di `auth.session`; demo default **signed in + onboarding selesai** | 35 layar harus bisa langsung dibuka; sign out akan mengubah flag & router mengalihkan ke `/auth` |
| Router | `redirect` memakai `WidgetRef` dari `FitInApp` (ConsumerStatefulWidget) | tanpa ini sesi logout tidak langsung mengunci halaman |
| Alur | Satu route `/auth` dengan 4 langkah internal (masuk, daftar, lupa sandi, terkirim) | state isian tidak hilang saat berpindah langkah |
| Sosial | Tombol Google/Apple menyimpan sesi lokal; Apple menawarkan email relay `@privaterelay.appleid.com` | placeholder untuk `google_sign_in` / `sign_in_with_apple` (R-1.8/R-1.9) |
| Onboarding | 3 slide di `/onboarding`, CTA `Get started` menandai selesai | tidak ada frame Figma; dibuat dengan token & aset yang ada |
| Profil | Nama/email hasil auth disalin ke `profileProvider` setelah `future` selesai | mencegah update ditimpa `build()` yang masih berjalan |

## Part 10 — Cuci, notifikasi & offline (21 Nov 2026)

| Area | Keputusan | Alasan / deviasi |
|---|---|---|
| Mark as washed | Route `/closet/item/:id/wash`; tombol muncul di 05 hanya bila status bukan Ready | R-4.8; belum ada frame Figma, memakai pola sheet 05c/08c |
| Notifikasi | `/settings/notifications` dengan 3 switch + flag pratinjau offline, disimpan lokal | R-1.4; belum ada frame & push server |
| Profile | Label `Notifications` sekarang membuka halaman pengaturan, toggle tetap tersedia | akses cepat + pengaturan lengkap |
| Offline | `OfflineBanner` di `AppShell` memakai `isOfflineProvider` (default online) | R-2.5; flag bisa dinyalakan dari pengaturan untuk pratinjau |

## Perbaikan setelah uji Chrome (22 Nov 2026)

| Masalah | Perbaikan |
|---|---|
| Flat-lay 07 baris kedua terpotong | `GridView.count` memakai `childAspectRatio: 169/106` + spacing 8, mengikuti ukuran sel Figma 169×106 |
| `Wear this today` error di web | `WearLog.newId()` memakai `0xFFFFFFFF`; `1 << 32` menjadi 0 pada kompilasi JavaScript sehingga `Random.nextInt` melempar `RangeError` |
| Gap besar antara quick brief & style mood di 06 | Grid brief diganti dua `Row` dengan kartu tinggi tetap 72 px |
| Dropdown `This month` pasif | Period sheet `This month`/`Last month` + `insightsPeriodOffsetProvider`; ringkasan dihitung ulang untuk bulan terpilih |
| Teks `HOME` di 12 membingungkan | Kembali ke Home memakai tombol panah bulat (`chevron_left`) seperti breadcrumb layar lain |

## Backend B1 — Skeleton & auth (22 Nov 2026)

| Item | Keputusan |
|---|---|
| Versi | Laravel 13.11 / framework 13.43, PHP 8.3.33, MySQL 8.4.3 (PRD menulis minimal 12 — versi baru dipakai karena tersedia) |
| Laravel Boost | Dipasang sesuai `AGENTS.md`; konvensi PHP/Pint/PHPUnit diikuti |
| Environment | `extension=zip` diaktifkan, MySQL di-start langsung, database `fitin` dibuat, `.env` memakai MySQL |
| API | Prefix `api/v1`; `POST auth/register`, `auth/login`, `GET auth/me`, `POST auth/logout` (Sanctum bearer) |
| Validasi | `RegisterRequest`, `LoginRequest`, `UserResource`; `User` memakai `HasApiTokens` |
| CORS | Origin Flutter web `localhost:8080`, `127.0.0.1:8080`, dan `fitin.test` |
| Verifikasi | 6/6 test PHPUnit lulus; Pint bersih; smoke test register → me → login sukses di `http://127.0.0.1:8000` |

## Backend B2 — Profil & DemoSeeder (22 Nov 2026)

| Item | Keputusan |
|---|---|
| Schema | 10 migration baru: categories, items, item_photos, wears, look_sets, looks, look_items, wishlist_items, insight_snapshots, kolom profil di users |
| Enum | `ItemStatus`, `ItemSource`, `WishlistVerdict`, `LookSetStatus` (key TitleCase sesuai AGENTS.md) |
| Model | 9 model + factory untuk Category/Item/Wear/WishlistItem; user punya relasi items/wears/wishlistItems |
| DemoSeeder | User Ayu + 42 item (28/9/5, 5 kategori), 86 wear/18 hari, 12 look (3 set × 4), 3 save, 1 insight snapshot; bisa dijalankan ulang |
| Endpoint | `GET`/`PATCH /api/v1/profile` (Sanctum), statistik 42/86/3 dihitung dari DB |
| Verifikasi | 14/14 test PHPUnit lulus (61 assertions), Pint bersih, seeder MySQL sukses, smoke test profil via API sukses |

## Backend B3 — Closet, Wishlist & media privat (22 Nov 2026)

| Item | Keputusan |
|---|---|
| Closet | `GET /closet`, `/summary`, `POST`, `GET/PATCH/DELETE /{item}`, `POST /{item}/wear`, `/wash`, `/photos` |
| Wishlist | `GET`, `POST`, `POST /check`, `GET/PATCH/DELETE /{item}`, `POST /{item}/buy` |
| Checker | `WishlistChecker` rule-based: kategori dari nama, near-duplicate, pairing, baseline CPW per kategori; teks evidence siap tampil |
| Media | Disk `local` = `storage/app/private`; URL bertanda tangan 15 menit lewat `URL::temporarySignedRoute`, middleware `signed`; path di luar `photos/` ditolak |
| Service | `WashStatusService`, `CostPerWearService`, `ColorNamer`, `MediaUrlService`, `WishlistChecker` |
| Policy | `ItemPolicy` & `WishlistItemPolicy` menolak akses lintas user (IDOR dicegah di controller) |
| Deviasi | Upload foto belum strip EXIF/resize (butuh `intervention/image`, belum dipasang); scope user masih eksplisit di query, bukan global scope |
| Verifikasi | 30/30 test PHPUnit lulus (110 assertions), Pint bersih, 23 route aktif, smoke test summary/check sukses |

## Backend B4 — Home, Insights, Stylist, job & OpenAPI (22 Nov 2026)

| Item | Keputusan |
|---|---|
| Endpoint | `GET /home`, `GET /insights?month=`, `GET /stylist/weather`, `POST /stylist/compose` |
| Service | `InsightsService`, `StylistEngine`, `WeatherProvider` (mock 28°C humid, PRD §8.6 butuh proxy Open-Meteo) |
| Job | `ComputeMonthlyInsights` (dipicu wear & buy), `ProcessItemPhoto` (upload), `ComputeWishlistVerdict` (siap dipakai checker async) |
| Queue | Driver `database`; snapshot insight disimpan di `insight_snapshots` |
| Seed | 3 item terakhir sengaja tidak dipakai agar `idle_items` = 3 sesuai desain |
| OpenAPI | `dedoc/scramble` disetujui tetapi gagal dipasang (packagist timeout); fallback spesifikasi manual di `docs/openapi.yaml` |
| Verifikasi | 36/36 test PHPUnit lulus (141 assertions), Pint bersih, 27 route, smoke test home/insights/stylist sukses |

## Integrasi Flutter → API (22 Nov 2026)

| Item | Keputusan |
|---|---|
| Mode | `API_BASE_URL` lewat `--dart-define`; kosong = mode lokal (semua test tetap hijau), ada = mode API |
| Client | `http 1.6.0` + `ApiClient`, token bearer disimpan di `auth.token` via SharedPreferences |
| Repository | Closet, Wishlist, WearLog, Profile, Auth punya implementasi API dan dipilih otomatis saat mode remote |
| Mutasi | `ApiActions` memanggil endpoint nyata (add/edit/delete/wear/wash, wishlist add/remove/keep/buy, login/register, update profile) |
| Foto | `ItemPhoto` kini mendukung URL http(s) → signed URL foto privat bisa ditampilkan |
| Bootstrap | Mode API selalu mulai di `/auth`; setelah login masuk Home. Token tersimpan untuk sesi berikutnya |
| Backend | Endpoint menerima `category` slug selain `category_id`, `per_page` sampai 100, dan `GET /closet/wears` |
| Verifikasi | Flutter `dart analyze` bersih + 81/81 test lulus (mode lokal); backend 36/36 lulus; aplikasi Chrome dijalankan dengan `--dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1` |
| Deviasi | Hero slide & engine Stylist masih memakai konten/engine lokal; cuaca masih mock |

## Sambungan lanjutan: Home hero & Stylist engine (22 Nov 2026)

| Item | Keputusan |
|---|---|
| Home | `ApiHomeRepository` memetakan `GET /home`; hero copy (eyebrow/title/cta) kini opsional di `HeroSlide`, fallback tetap ARB lokal |
| Gambar hero | Carousel memakai `ItemPhoto` supaya aset lokal dan URL signed dari server sama-sama didukung |
| Stylist | Mode API memanggil `POST /stylist/compose`; look di-mapping ke `StylistLook` (role → kategori, reasons → `StylistReasonKind`) |
| Fallback | Engine lokal tetap dipakai di mode lokal; tidak ada perubahan test |
| Verifikasi | Flutter `dart analyze` bersih, 81/81 test lulus; Chrome dijalankan ulang dengan dart-define API |

## Backend B5 — Auth sosial, image processing, cuaca & OpenAPI (25 Nov 2026)

| Item | Keputusan |
|---|---|
| Dependency | Disetujui & dipasang: `laravel/socialite 5.33`, `socialiteproviders/apple 6.1`, `intervention/image 4.4`, `dedoc/scramble 0.13` |
| Auth sosial | Tabel `social_identities`, enum `SocialProvider`, `SocialAuthService`, endpoint `GET /auth/social/{provider}/redirect|callback`; email yang sama ditautkan, tidak membuat akun duplikat; Apple relay didukung |
| Image | `ProcessItemPhoto` pakai Intervention Image v4 (GD): `scaleDown(1440)`, `cover(400)`, re-encode JPEG (EXIF/GPS hilang), warna dominan dari resize 1×1 |
| Cuaca | `WeatherProvider` bisa memakai Open-Meteo via `Http::get` + cache 30 menit; gagal jaringan fallback 28°C humid sehingga Stylist tidak blokir |
| OpenAPI | Scramble aktif di `/docs/api` dan `/docs/api.json`; `api_path=api/v1`; 23 path terdokumentasi otomatis |
| Verifikasi | 44/44 test PHPUnit lulus (169 assertions), Pint bersih, smoke `/docs/api.json` sukses (OpenAPI 3.1.2), API server aktif di :8000 |

## Wiring OAuth sosial ke Flutter (26 Nov 2026)

| Item | Keputusan |
|---|---|
| Flutter | `url_launcher 6.3.3`; tombol Google/Apple di mode API memanggil `/auth/social/{provider}/redirect` lalu membuka URL provider di browser |
| Callback | Backend redirect ke `FRONTEND_SOCIAL_CALLBACK` (`http://localhost:8080/auth/social/callback`) dengan `?token=...&provider=...` |
| Sesi | Route `/auth/social/callback` menyimpan token via `ApiClient.setToken`, lalu `AuthNotifier.completeSocialLogin` memuat ulang sesi dan masuk Home |
| Mode lokal | Tombol sosial tetap memakai perilaku demo lama; test tidak berubah |
| Verifikasi | Flutter `dart analyze` bersih + 81/81 test lulus; backend 44/44 lulus; MySQL & API :8000 aktif; Chrome :8080 dijalankan mode API |

## Cache & invalidasi (26 Nov 2026)

| Item | Keputusan |
|---|---|
| Service | `AppCacheService` dengan TTL 5 menit, key per user: `home:{id}`, `closet:summary:{id}`, `insights:{id}:{bulan}` |
| Endpoint | `/home`, `/closet/summary`, `/insights` dibungkus `Cache::remember` |
| Invalidasi | Setiap mutasi item/wishlist/profile memanggil `forgetUser(userId)` (home + summary + insight bulan ±1) |
| Verifikasi | Test `CacheInvalidationTest` membuktikan cache terisi lalu hilang setelah tambah item; backend 45/45 lulus, Pint bersih |

## Persistensi look Stylist (26 Nov 2026)

| Item | Keputusan |
|---|---|
| Backend | `POST /stylist/compose` menyimpan `look_sets`, `looks`, `look_items` dalam satu transaksi; response menyertakan `look_set_id` dan `looks[].id` |
| Wear look | Endpoint baru `POST /stylist/looks/{look}/wear` mencatat wear untuk semua item sekaligus dengan `look_id`, memakai `WashStatusService`, mengubah set jadi `worn`, invalidate cache, dan dispatch insight job |
| Flutter | `StylistLook.remoteId` dipetakan dari response; mode API memakai endpoint wear-look, mode lokal tetap mencatat per item |
| Verifikasi | Flutter `dart analyze` bersih + 81/81 test lulus; backend 46/46 lulus (189 assertions), Pint bersih; MySQL & API :8000 aktif |
| Catatan | Sesi Chrome mode API sebelumnya berhenti karena browser process dihentikan; belum dijalankan ulang setelah perubahan ini |

## FCM / Push notification (26 Nov 2026)

| Item | Keputusan |
|---|---|
| Backend | Tabel `devices`, enum `DevicePlatform`, `DeviceController` (`GET/POST /devices`, `DELETE /devices/{id}`, `POST /devices/test`) |
| FcmService | Kirim FCM v1 langsung via HTTP + OAuth JWT (`firebase/php-jwt` yang sudah ada), tanpa dependency baru; token di-cache 50 menit; gagal konfigurasi = no-op |
| Pemicu | Saat item menjadi `needs_wash` (wear biasa maupun wear look) → `SendWashReminder` dikirim ke perangkat user bila notifikasi aktif |
| Flutter | `firebase_core` + `firebase_messaging`; `PushNotificationService` mendaftarkan token setelah login; web butuh dart-define Firebase, native butuh file konfigurasi Firebase |
| Konfigurasi | `FCM_PROJECT_ID`, `FCM_SERVICE_ACCOUNT_JSON` (atau `FCM_SERVICE_ACCOUNT_PATH`) di backend; `FIREBASE_API_KEY/APP_ID/MESSAGING_SENDER_ID/PROJECT_ID/AUTH_DOMAIN` untuk web |
| Verifikasi | Backend 49/49 test lulus (199 assertions), Flutter 81/81 lulus, analyze/Pint bersih, migrasi devices sukses |

## Offline nyata di Flutter (26 Nov 2026)

| Item | Keputusan |
|---|---|
| Deteksi | `connectivity_plus 7.3.2` + `connectivityProvider`/`isOnlineProvider`; `OfflineBanner` tampil saat offline atau flag pratinjau aktif |
| Cache | `OfflineCache` (SharedPreferences) menyimpan list closet/wishlist/wear dan map profil saat request API berhasil; repository API fallback ke cache saat `ApiException` |
| Mutasi | Tetap online-only; saat offline aksi gagal dicegah oleh client dan tidak menulis cache palsu |
| Test | Mock channel connectivity di `test/connectivity_mock.dart` supaya `flutter test` tidak MissingPluginException |
| Verifikasi | Flutter `dart analyze` bersih + 81/81 lulus; backend 49/49 lulus; health endpoint `/api/v1/health` ditambahkan |

## Upload foto wishlist + preview link e-commerce (27 Nov 2026)

| Item | Keputusan |
|---|---|
| Bisa? | Bisa untuk situs yang memakai metadata Open Graph / JSON-LD; situs yang render via JS atau blokir bot tetap bisa diisi manual |
| Backend | `POST /wishlist/link-preview` (parse `og:title`, `og:image`, harga) + `POST /wishlist/{id}/photo` + `POST /wishlist/{id}/photo-from-url` |
| Keamanan | `LinkPreviewService` memblokir URL private/loopback (SSRF), timeout 8 detik, hanya unduh `Content-Type: image/*` |
| Privasi | Foto dari link diunduh **server** lalu disimpan di disk privat dan dibuka lewat signed URL —Flutter tidak perlu CORS |
| Flutter | Tombol `Fetch details from link` mengisi nama/harga otomatis; saat menyimpan, foto link diunggah ke server |
| Verifikasi | Backend 53/53 lulus (210 assertions), Flutter 81/81 lulus, analyze/Pint bersih |

## Integration test end-to-end (27 Nov 2026)

| Item | Keputusan |
|---|---|
| Backend | `EndToEndTest` menjalankan satu alur penuh lewat endpoint nyata: daftar → profil kosong → tambah item → wear → wash → cek wishlist → simpan → beli → insight → update profil → home |
| Flutter | `integration_test/app_test.dart` ditambahkan (login → Home → Wishlist → Profile dari API sungguhan) |
| Limitasi lingkungan | `flutter test integration_test -d chrome` belum didukung; Windows butuh Visual Studio toolchain, Android belum ada emulator — jadi file E2E Flutter belum bisa dijalankan di mesin ini |
| Cara jalankan E2E Flutter | `flutter test integration_test/app_test.dart -d <android-emulator> --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1` |
| Verifikasi | Backend 54/54 lulus (236 assertions); Flutter unit 81/81 lulus, analyze bersih |

## Google OAuth aktif (27 Nov 2026)

| Item | Keputusan |
|---|---|
| Kredensial | User mengisi `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REDIRECT_URL` di `backend/.env`. Redirect = `http://localhost:8000/api/v1/auth/social/google/callback`, sesuai OAuth client tipe **Web application**. |
| Bug 1 | `SocialAuthController` meng-import `Illuminate\Support\Facades\Socialite` (tidak ada). Diganti ke `Laravel\Socialite\Facades\Socialite` — facade resmi `laravel/socialite 5.33`. |
| Bug 2 | Route `/auth/social/{provider}/redirect|callback` tidak punya session, sehingga Socialite gagal dengan `Session store not set on request`. Kedua route diberi middleware `web` (StartSession) agar `state` tersimpan. |
| Bug 3 | Socialite 5.33 mengembalikan `RedirectResponse` dari `redirect()`, bukan objek dengan `getUrl()`. Controller memakai `getTargetUrl()`. |
| Test | Test baru `test_redirect_google_menghasilkan_url_persetujuan` mengecek URL diawali `https://accounts.google.com/`. Backend **55/55 lulus** (241 assertions), Pint bersih. |
| Verifikasi live | `GET /api/v1/auth/social/google/redirect` → HTTP 200, host `accounts.google.com`, `client_id` terbaca, `redirect_uri` persis, parameter `state` ada. |
| Catatan mobile | `FRONTEND_SOCIAL_CALLBACK` masih `http://localhost:8080/...`; ini benar untuk Flutter web, tapi di APK `localhost` = HP itu sendiri. Perlu deep link sebelum rilis Android (belum dikerjakan). |

## Apple dihapus, Google saja (27 Nov 2026)

Keputusan user: tidak akan membuat akun Apple Developer berbayar, jadi **Sign in with Apple dihapus total**. Ini menggantikan bagian Apple pada D3 dan R-1.9 di PRD (dokumen lama dibiarkan sebagai arsip, bukan spesifikasi aktif).

| Item | Keputusan |
|---|---|
| Alasan | Sign in with Apple wajib hanya untuk iOS App Store; target saat ini Android/APK. Akun Apple Developer gratis tidak bisa membuat App ID/Services ID/Key, dan tidak bisa upload TestFlight. |
| Flutter | Enum `AuthProviderKind` tinggal `email, google`; tombol dan sheet relay Apple dihapus; key ARB `authApple`, `authAppleRelayTitle`, `authAppleRelayBody`, `authHideEmail`, `authContinue` dihapus lalu `flutter gen-l10n` dijalankan. |
| Backend | `SocialProvider` tinggal `Google`; `SocialAuthService` tidak lagi membuat email relay; blok `apple` di `config/services.php` dan `APPLE_*` di `.env` dihapus. Endpoint `/auth/social/apple/...` sekarang ditolak 422. |
| Dependency | `socialiteproviders/apple` sengaja **tetap terpasang** (tidak ada perubahan dependency); tidak dipakai, tidak dihapus tanpa persetujuan terpisah. |
| Google | Kredensial ditempatkan di `backend/.env`: `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REDIRECT_URL`. Tipe OAuth client = **Web application**, redirect = `APP_URL/api/v1/auth/social/google/callback`. |
| Verifikasi | Flutter 81/81 lulus, `dart analyze` bersih; backend 54/54 lulus (239 assertions), Pint bersih; `auth_test` sekarang menegaskan tombol Apple tidak tampil. |

## Visual polish (27 Nov 2026)

Arah: **gabungan polish ringan + aksen lebih berani**, tanpa mengubah copy Figma, angka dinamis, atau test.

| Item | Keputusan |
|---|---|
| Token baru | `AppColors` ditambah secara **additive**: `warmStart/warmEnd`, `freshStart/freshEnd`, `readyDeep/readySoft`, `washDeep/washSoft`, `laundryDeep/laundrySoft`, `worthItInk/worthItSoft`, `skipInk/skipSoft`, `cardShadow/cardShadowStrong`. Token Figma lama tidak diubah. |
| Komponen bersama | `core/widgets/app_card.dart`: kartu dengan radius 13, border 1px, shadow lembut, opsi gradient, opsi `onTap`. Gradasi siap pakai: `warmCardGradient`, `freshCardGradient`. |
| Home | Kartu ringkasan wishlist memakai gradasi hangat + shadow; thumbnail photo diberi shadow. |
| Closet | Status card: gradasi segar, pill status color-coded (hijau/oranye/ungu), dot warna, progress bar bertumpuk. Progress bar hanya merender segmen dengan nilai > 0. |
| Insights | Kartu periode & idle memakai gradasi; bar mingguan jadi gradient + shadow; kartu most-worn memakai `AppCard`. |
| Wishlist | Tile save & add tile diberi shadow; add tile memakai gradasi segar. Reason card: `Why it works` hijau, `Why it's a skip` merah muda + headline merah, `Instead of buying` hijau, `Cost per wear` hangat. |
| Profile | Avatar diberi ring + shadow; stat card gradasi hangat; list card memakai `AppCard` (shadow). |
| Stylist | Brief: last-look card & empty card memakai gradasi; mood tile terpilih ditekankan (border 1.5 + shadow). Session: progress card & `Why this works` gradasi, badge match dan ikon alasan memakai aksen hijau. |
| Verifikasi | `dart format lib` bersih, `dart analyze` **no issues**, Flutter **81/81 lulus**, preview di `docs/preview` diregenerasi. Tidak ada golden test yang berubah. |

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
10. 08: tambahkan detail untuk save `unchecked` (belum ada frame); implementasi memakai kartu `WHY IT'S UNCHECKED`.
11. 08: sediakan aset foto pairing & closest match terpisah dari foto save.
