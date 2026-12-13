# KostKu - Aplikasi Manajemen Kost dan Kontrakan

Isi paket:
- `docs/schema.sql`  skema PostgreSQL (13 tabel, enum, index, trigger, seed)
- `docs/erd.mmd`     ERD format Mermaid (buka di mermaid.live)
- `app/`             boilerplate Flutter (Riverpod + go_router + Dio)

## Menjalankan app (mode demo, tanpa backend)
```bash
cd app
flutter create . --project-name kostku --org id.kostku   # membuat folder android/ios
flutter pub get
flutter run                                              # USE_MOCK=true secara default
```
Login demo: email berawalan `owner` / `staff` / `tenant`, password minimal 6 karakter.

## Menyambung ke backend
```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api --dart-define=USE_MOCK=false
```

## Database
```bash
createdb kostku && psql -d kostku -f docs/schema.sql
```
