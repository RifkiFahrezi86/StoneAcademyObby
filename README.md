# Stone Academy Obby

Workspace ini sekarang memakai alur source-first untuk Roblox. File `.rbxl` yang lama tetap dibiarkan, lalu gameplay obby dibangun dari source Lua agar bisa diedit nyaman di VS Code dan disinkronkan ke Roblox Studio.

## Yang sudah dibuat

- Project Rojo di `default.project.json`
- Obby bertema batu dengan 6 stage
- Checkpoint, HUD progres, death counter, moving platform, lava hazard, dan chunk bridge yang runtuh
- Desain yang lebih polished dengan ambience Lighting, checkpoint beacon, floating rock set pieces, dan toast checkpoint/finish
- Main menu, start countdown, finish screen premium, coin collectible, trail boutique, dan speedrun leaderboard server-side
- Global leaderboard lewat OrderedDataStore untuk best time dan win count, daily reward streak, prompt gamepass/dev product, dan lobby showcase monetization + VIP lounge
- Custom loading splash lewat `ReplicatedFirst` dan paket asset publish di folder `publish-assets/`
- Materi dasar Roblox dijadikan papan pembelajaran di area awal game
- Task VS Code untuk `rojo serve` dan `rojo build`

## Struktur penting

- `src/ReplicatedFirst/StoneAcademyBoot.client.lua`: loading splash kustom saat game boot
- `src/ServerScriptService/StoneAcademy.server.lua`: membangun seluruh map dan sistem checkpoint
- `src/ServerScriptService/StoneAcademySystems.server.lua`: economy, trail shop, countdown, profile save, daily reward, coin collectible, global leaderboard, dan reward finish
- `src/ReplicatedStorage/Shared/CourseConfig.lua`: tema, nama stage, dan konfigurasi tekstur opsional
- `src/ReplicatedStorage/Shared/MetaConfig.lua`: catalog trail, posisi coin, countdown, reward meta-game, dan tabel reward harian
- `src/StarterPlayer/StarterPlayerScripts/StoneAcademyHud.client.lua`: HUD progres pemain
- `src/StarterPlayer/StarterPlayerScripts/StoneAcademyMetaUi.client.lua`: menu utama, shop, finish screen, status panel, claim daily, dan leaderboard UI

## Cara menghubungkan VS Code ke Roblox Studio

1. Install extension VS Code yang direkomendasikan di `.vscode/extensions.json`.
2. Install Rojo CLI di Windows sampai perintah `rojo --version` bisa jalan di terminal.
3. Install plugin Rojo di Roblox Studio.
4. Buka folder workspace ini di VS Code.
5. Jalankan task `Rojo: Serve` dari VS Code, atau jalankan `rojo serve default.project.json` di terminal.
6. Buka Roblox Studio, buka place yang ingin dipakai, lalu connect plugin Rojo ke server lokal.
7. Jalankan Play Test di Studio. Script server akan otomatis membangun `StoneAcademyCourse` di Workspace.

## Cara langsung memainkan hasilnya

1. Buka file `StoneAcademyObby.rbxlx` langsung di Roblox Studio.
2. Tekan Play.
3. Script server akan membangun seluruh course saat game dimulai.

## Auto-deploy GitHub dan publish dari VS Code

- Workflow GitHub Actions ada di [.github/workflows/roblox-ci-cd.yml](.github/workflows/roblox-ci-cd.yml).
- Toolchain CI memakai [aftman.toml](aftman.toml) untuk install `rojo` dan `rbxcloud`.
- Publish lokal dari VS Code memakai [tools/publish-roblox.ps1](tools/publish-roblox.ps1).
- Panduan setup lengkap ada di [MATERI/GITHUB-ROBLOX-AUTODEPLOY.md](MATERI/GITHUB-ROBLOX-AUTODEPLOY.md).

Ringkasnya:

1. Simpan `ROBLOX_API_KEY`, `ROBLOX_UNIVERSE_ID`, dan `ROBLOX_PLACE_ID` di GitHub Actions Secrets.
2. Push ke branch `main` untuk auto-publish live ke Roblox.
3. Jalankan task `Roblox: Publish Place (Open Cloud)` jika ingin publish manual dari VS Code.

## Fitur publish-ready yang baru

1. Main menu dengan tombol `Play Run` dan `Trail Boutique`.
2. Countdown server-side sebelum run dimulai.
3. Coin collectible di lintasan dan reward finish saat clear.
4. Trail shop dengan pembelian dan equip trail.
5. Finish screen berisi waktu run, best time, dan reward.
6. Speedrun leaderboard untuk pemain aktif di server.
7. Global leaderboard lewat OrderedDataStore untuk top time lintas server.
8. Global wins leaderboard kedua untuk jumlah clear lintas server.
9. Daily reward streak yang tersimpan di profile pemain.
10. Placeholder wiring untuk gamepass `Double Coins`, gamepass `VIP Lounge`, dev product coin pack, dan dev product `Skip Stage`.
11. Splash loading screen kustom saat boot game.

## Catatan save data

- Coin, best time, win count, owned trail, equipped trail, last daily claim day, dan streak harian disiapkan untuk disimpan lewat DataStore Roblox.
- Di Roblox Studio, pastikan akses API Studio diaktifkan jika ingin menguji penyimpanan secara penuh.

## Mengisi ID monetisasi Roblox

1. Buka [src/ReplicatedStorage/Shared/MetaConfig.lua](src/ReplicatedStorage/Shared/MetaConfig.lua).
2. Isi `MetaConfig.Monetization.gamepasses[].id` dengan ID gamepass Roblox yang benar.
3. Isi `MetaConfig.Monetization.devProducts[].id` dengan ID developer product yang benar.
4. Publish place dan aktifkan `API Services` di Game Settings saat menguji DataStore dan monetisasi di Studio.

## Leaderboard global

- Best time global disimpan ke OrderedDataStore `StoneAcademyGlobalBestTimesV1`.
- Win count global disimpan ke OrderedDataStore `StoneAcademyGlobalWinsV1`.
- Panel kiri dalam game sekarang menampilkan ranking best time global dan ranking wins global.

## Daily reward

- Reward harian memakai tabel `MetaConfig.DailyRewards` di [src/ReplicatedStorage/Shared/MetaConfig.lua](src/ReplicatedStorage/Shared/MetaConfig.lua).
- Claim reward dilakukan dari panel kiri bawah dalam game.
- Status claim di-refresh otomatis setiap menit agar pemain yang tetap online saat hari berganti tidak perlu rejoin.

## Asset publish dan Creator Dashboard

- Source SVG ada di folder `publish-assets/`.
- Gunakan [publish-assets/export-guide.md](publish-assets/export-guide.md) untuk ukuran export icon dan loading art.
- Gunakan [publish-assets/creator-dashboard-setup.md](publish-assets/creator-dashboard-setup.md) untuk daftar gamepass/dev product yang harus dibuat dan key mapping yang harus diisi di `MetaConfig`.

## Menggunakan gambar material yang sudah ada

Folder `Material/` berisi referensi tekstur batu lokal. Roblox tidak bisa langsung memakai JPG lokal sebagai texture di place tanpa upload asset.

Jika ingin memakainya di game:

1. Upload `Material/ROUGH STONE.jpg` dan `Material/STONE 1.jpg` sebagai Decal atau Texture di Roblox Creator Dashboard.
2. Ambil asset ID masing-masing.
3. Isi `TextureIds.RoughStone` dan `TextureIds.Stone1` di `src/ReplicatedStorage/Shared/CourseConfig.lua`.
4. Jalankan ulang `Rojo: Serve` atau Play Test.

## Catatan

- Karena source project ini dibangun lewat Rojo, perubahan paling aman dilakukan di folder `src/`, bukan langsung di file `.rbxl` biner.
- Jika ingin menjadikan hasil akhirnya sebagai file place XML, jalankan task `Rojo: Build Place`.