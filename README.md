# HANSZ CHICKEN AUTO FARM

Developer: HANSZ - Version 1.0.0

Script otomatisasi Luau untuk game Roblox dengan sistem training ayam, golden egg, upgrade, dan battle. Modular, GUI dashboard, update via GitHub loader.

## Struktur

```
loader.lua                      entry point (GitHub loader + versioning)
modules/config.lua              REMOTES + GETTERS + tuning (INI YANG KAMU ISI)
modules/remotes.lua             remote bridge (FireServer + server ACK verify)
modules/state.lua               stat, counter, flags, log
modules/scanner.lua             jendela SCAN (tree, remotes, attributes)
modules/reader.lua            baca data game live (toko, leaderstats, attributes, remotes) ke panel
modules/ui.lua                  GUI dashboard
modules/features/training.lua   auto training loop
modules/features/goldenegg.lua  auto golden egg loop
modules/features/upgrade.lua    auto upgrade loop
modules/features/battle.lua     auto battle loop
modules/main.lua                bootstrap
tools/remote_logger.lua         deteksi RemoteEvent game target
```

## Instalasi

1. Buat repository GitHub, push folder ini sebagai-isinya (struktur `modules/` harus sama).
2. Edit `loader.lua`: isi `GITHUB`, `REPO`, `BRANCH`.
3. Di in-game exploit, jalankan:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/HANSZ-CHICKEN-AUTO-FARM/main/loader.lua"))()
```

Syarat exploit: `loadstring`, `game:HttpGet`, `Instance.new` (GUI), library `task`.

Local dev (tanpa GitHub): set `LOCAL = true` di `loader.lua` dan simpan semua file di folder exploit `hansz/` dengan struktur yang sama (memakai `readfile`, tersedia di Synapse).

Update version: push perubahan ke GitHub, jalankan ulang loader. Versi tampil di GUI dan log (`VERSION` di `modules/config.lua`).

## Konfigurasi mekanisme game

Script TIDAK mengarang remote. Isi `modules/config.lua` setelah deteksi:

1. Jalankan `tools/remote_logger.lua` di game target.
2. Interaksi manual: training, kumpulkan telur, upgrade, battle.
3. Salin path `[REMOTE]` dan argumen `[FIRE]` ke tabel `REMOTES`. Contoh:

```lua
REMOTES = {
	TrainChicken = "ReplicatedStorage.Remotes.TrainChicken",
	CollectEgg = "ReplicatedStorage.Remotes.CollectEgg",
	StartBattle = "ReplicatedStorage.Remotes.StartBattle",
}
```

4. Isi `GETTERS` (fungsi baca state game: Attributes, Model, leaderboard) sesuai struktur game. Format ekspektasi tertulis di komentar `config.lua`.

## Perilaku keamanan

- Remote hanya di-fire jika path-nya terisi dan instance-nya ketemu. Empty config = tidak ada remote yang dikirim.
- Klaim sukses (telur terkumpul, upgrade naik, battle menang) hanya tercatat setelah perubahan state server terdeteksi dalam `ACK_TIMEOUT`. Tidak terkonfirmasi = log "unconfirmed".
- Dedup klaim telur: id yang sama di bawah `EGG_DEDUP_SECONDS` di-skip.
- Tidak ada akses ke akun atau data pemain lain.

## Peringatan

Script client-side melanggar ToS Roblox; penggunaan berisiko ban (deteksi anti-cheat server). Semua keputusan di tanggung jawabmu. Jika game memvalidasi di server (rate limit, cooldown, checksum), fitur bisa mungkin tidak berfungsi walau remote benar.
