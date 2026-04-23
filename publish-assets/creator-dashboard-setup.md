# Creator Dashboard Setup Map

Dokumen ini merangkum item monetisasi yang perlu dibuat di Roblox Creator Dashboard dan key yang harus diisi di config project.

## Item yang perlu dibuat

| Config key | Tipe | Nama yang disarankan di Creator Dashboard | Isi ID di file | Efek in-game |
| --- | --- | --- | --- | --- |
| `DoubleCoins` | Game Pass | `Stone Academy - Double Coins` | `MetaConfig.Monetization.gamepasses[1].id` | Menggandakan coin dari collectible dan reward finish. |
| `VIP` | Game Pass | `Stone Academy - VIP Lounge` | `MetaConfig.Monetization.gamepasses[2].id` | Membuka akses pad VIP lounge dan langsung unlock trail `RoyalNova`. |
| `CoinPackSmall` | Developer Product | `Stone Academy - 120 Coins` | `MetaConfig.Monetization.devProducts[1].id` | Memberi `120` coin sekali beli. |
| `CoinPackLarge` | Developer Product | `Stone Academy - 350 Coins` | `MetaConfig.Monetization.devProducts[2].id` | Memberi `350` coin sekali beli. |
| `SkipStage` | Developer Product | `Stone Academy - Skip Stage` | `MetaConfig.Monetization.devProducts[3].id` | Maju `1` checkpoint saat dibeli. |

## Lokasi config di repo

- Monetisasi: `src/ReplicatedStorage/Shared/MetaConfig.lua`
- Receipt handling: `src/ServerScriptService/StoneAcademySystems.server.lua`
- Tombol pembelian UI: `src/StarterPlayer/StarterPlayerScripts/StoneAcademyMetaUi.client.lua`

## OrderedDataStore yang dipakai

| Fungsi | Nama store |
| --- | --- |
| Global best time | `StoneAcademyGlobalBestTimesV1` |
| Global wins | `StoneAcademyGlobalWinsV1` |
| Profile save | `StoneAcademyProfilesV2` |

## Langkah pengisian ID

1. Buat semua item di Creator Dashboard sesuai nama atau nama lain yang Anda mau.
2. Salin ID masing-masing game pass / developer product.
3. Buka `src/ReplicatedStorage/Shared/MetaConfig.lua`.
4. Ganti semua placeholder `id = 0` dengan ID asli.
5. Publish place lalu uji pembelian di experience yang sudah dipublish.

## Catatan daily reward

Daily reward tidak membutuhkan item Creator Dashboard tambahan. Sistem ini berbasis profile save dan tabel reward `MetaConfig.DailyRewards`.