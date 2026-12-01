# FitIn

Digital closet + cost per wear + AI stylist + wishlist checker. Flutter app, Laravel API, MySQL.

## Struktur

```
fitin/
  frontend/   Flutter app (Android + iOS)
  backend/    Laravel 12 API (docroot: backend/public)
  database/   artefak data: dump SQL, ERD, aset seed
  docs/       PRD, API, keputusan
```

## Mulai cepat (lihat `docs/PRD.md` §13 untuk detail)

Backend:

```powershell
cd backend
composer install
copy .env.example .env
php artisan key:generate
php artisan migrate --seed   # hanya kategori; user baru mulai dengan lemari kosong
php artisan serve --host=0.0.0.0 --port=8000
php artisan queue:work        # terminal terpisah
```

Frontend:

```powershell
cd frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Base URL berbeda per target (emulator / device / web) — lihat PRD §13.2.

## Dokumen

- `docs/PRD.md` — requirement, aturan bisnis, model data, API, arsitektur, milestone
- `docs/DECISIONS.md` — keputusan v0.2 (D1–D6) dan perubahan scope
- `docs/API.md` — OpenAPI (dibuat saat M0)

## Konvensi

- UI mengikuti Figma `xEPYF4nLPfKRCBiJUg7O2W`; perilaku & data mengikuti PRD.
- Perangkat/user baru selalu mulai dari lemari dan wishlist kosong. Data demo
  hanya dipakai eksplisit lewat `php artisan db:seed --class=DemoSeeder` (lokal/test).
- Uang disimpan sebagai integer rupiah, tanpa sen.
- Foto item **privat**: private disk + signed URL, tidak pernah public.
- Semua query item/wishlist wajib scope `user_id`.
