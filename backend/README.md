# backend/

API Laravel FitIn. Folder ini masih kosong — dibuat pada M0:

```powershell
cd C:\Users\LENOVO\fitin\backend
composer create-project laravel/laravel .
```

Docroot Laragon diarahkan ke `C:\Users\LENOVO\fitin\backend\public`, domain `fitin.test`.

Struktur modul mengikuti PRD §12.2. Foto item disimpan di `storage/app/private/photos/{userId}/` dan diakses lewat signed URL — bukan public disk.
