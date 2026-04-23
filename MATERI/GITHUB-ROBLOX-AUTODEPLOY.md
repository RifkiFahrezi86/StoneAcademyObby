# Setup Auto-Deploy Roblox Untuk Stone Academy Obby

Dokumen ini disiapkan untuk repo GitHub milik `RifkiFahrezi86`.

## Yang sudah ditambahkan ke project

- `aftman.toml` untuk install `rojo` dan `rbxcloud` di GitHub Actions.
- `.github/workflows/roblox-ci-cd.yml` untuk build otomatis dan deploy otomatis ke Roblox.
- `tools/run-rbxcloud.ps1` untuk menjalankan `rbxcloud` di Windows dari VS Code.
- `tools/publish-roblox.ps1` untuk build lalu publish place secara manual dari VS Code.
- `.vscode/tasks.json` akan punya task publish lokal setelah update ini.

## Cara kerja pipeline

1. Pull request hanya menjalankan build `StoneAcademyObby.rbxlx`.
2. Push ke branch `main` akan build lalu publish otomatis ke Roblox.
3. `workflow_dispatch` bisa dipakai untuk publish manual dari tab Actions di GitHub.
4. Manual dispatch mendukung mode `published` atau `saved`.

## Secret GitHub yang wajib dibuat

Masuk ke GitHub repo kamu lalu buka:

`Settings > Secrets and variables > Actions`

Buat secret ini:

- `ROBLOX_API_KEY`
- `ROBLOX_UNIVERSE_ID`
- `ROBLOX_PLACE_ID`

## Cara ambil Universe ID dan Place ID

1. Buka Creator Dashboard Roblox.
2. Masuk ke experience game kamu.
3. Universe ID biasanya ada di URL/dashboard metadata experience.
4. Place ID adalah ID place utama yang ingin kamu publish.

## Cara buat Open Cloud API Key Roblox

1. Buka Creator Dashboard Roblox.
2. Masuk ke Open Cloud atau API Keys.
3. Buat API key baru.
4. Scope key ke experience milikmu saja, bukan semua resource.
5. Beri permission untuk publish/update place experience target.
6. Simpan key itu ke secret GitHub `ROBLOX_API_KEY`.

## Cara pakai dari VS Code

Sebelum publish lokal, isi environment variable PowerShell:

```powershell
$env:ROBLOX_API_KEY = "API_KEY_KAMU"
```

Lalu jalankan task VS Code:

- `Roblox: Publish Place (Open Cloud)`

Atau jalankan langsung:

```powershell
powershell -ExecutionPolicy Bypass -File tools/publish-roblox.ps1 -UniverseId "UNIVERSE_ID" -PlaceId "PLACE_ID" -VersionType published
```

## Cara kirim repo ke GitHub milik RifkiFahrezi86

Kalau folder ini belum jadi repo git, jalankan:

```powershell
git init -b main
git add .
git commit -m "Set up Roblox CI/CD"
git remote add origin https://github.com/RifkiFahrezi86/NAMA-REPO-KAMU.git
git push -u origin main
```

Ganti `NAMA-REPO-KAMU` dengan nama repo GitHub yang kamu buat.

## Rekomendasi alur kerja

1. Kerja feature di branch terpisah.
2. Buka pull request untuk memastikan build lolos.
3. Merge ke `main` hanya saat siap live.
4. Biarkan `main` menjadi branch auto-deploy.

## Catatan penting

- Auto-deploy ini mem-publish versi live saat ada push ke `main`.
- Jika kamu ingin test dulu tanpa mengubah versi live, jalankan manual dispatch dengan `saved`.
- Build sukses tidak selalu berarti runtime Roblox pasti aman, jadi tetap test di Studio untuk perubahan besar.