# database/

Artefak data yang dipakai bersama frontend/backend. **Bukan** tempat migrasi — migrasi Laravel tetap di `backend/database/migrations`.

```
database/
  dumps/    dump MySQL (backup / pindah mesin)      fitin_YYYYMMDD.sql
  erd/      diagram relasi (svg/png) + dbdiagram   erd.svg
  seed/     aset seeder: foto contoh + fixtures    photos/, fixtures.json
```

## Backup & restore

```powershell
# backup
& "C:\laragon\bin\mysql\mysql-8.x\bin\mysqldump.exe" -u root fitin > database\dumps\fitin_20261118.sql

# restore
& "C:\laragon\bin\mysql\mysql-8.x\bin\mysql.exe" -u root fitin < database\dumps\fitin_20261118.sql
```

## Seed

- `seed/photos/` berisi 4 foto contoh (blouse, trousers, sneakers, tote) yang diekspor dari Figma.
- `seed/fixtures.json` berisi 42 item, 86 wear log, 3 save, 12 look — dipakai `DemoSeeder` supaya app langsung tampil seperti desain.
- Angka status mengikuti keputusan D1: 28 ready / 9 needs wash / 5 in laundry.

Jangan simpan data pribadi nyata di folder ini.
