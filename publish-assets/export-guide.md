# Publish Asset Export Guide

Folder ini menyimpan source asset branding yang siap diexport ke PNG sebelum diupload ke Roblox.

## File utama

- `game-icon.svg`: icon utama untuk experience.
- `loading-screen.svg`: artwork lebar yang bisa dipakai sebagai thumbnail, store art, atau basis splash image.

## Ukuran export yang direkomendasikan

1. Icon game: export `game-icon.svg` ke PNG `512x512`.
2. Thumbnail wide: export `loading-screen.svg` ke PNG `1920x1080`.
3. Thumbnail cadangan: export `loading-screen.svg` juga ke `1280x720` jika ingin varian lebih ringan.

## Penempatan di Roblox

1. Creator Dashboard > Experiences > pilih game Anda.
2. Buka `Icon` lalu upload PNG hasil export dari `game-icon.svg`.
3. Buka `Thumbnails` lalu upload PNG hasil export dari `loading-screen.svg`.
4. Jika ingin splash in-game memakai gambar upload juga, upload art yang sama sebagai image asset lalu ganti UI loading screen custom nanti dengan `ImageLabel`.

## Catatan desain

- Palet warna mengikuti tema batu dan emas dari game.
- Logo menekankan kata `OBBY` agar mudah terbaca pada ukuran kecil.
- Art lebar dibuat cukup aman untuk crop kiri-kanan sehingga tetap terbaca di berbagai rasio thumbnail.