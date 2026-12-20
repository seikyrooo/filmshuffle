# FilmShuffle

Pemilih film acak buat yang bingung mau nonton apa. Tentukan jenis, genre, tahun, atau negaranya, lalu tekan Acak film. Dibuat dengan Flutter untuk web, data filmnya dari TMDB.

## Menjalankan

Perlu API key TMDB, gratis di [pengaturan akunnya](https://www.themoviedb.org/settings/api).

```
cp .env.example .env
```

Isi `TMDB_API_KEY` di file itu, lalu:

```
docker compose up -d
```

Buka http://localhost:8091.

## Akun

Opsional. Tanpa Firebase, favorit tersimpan di browser saja. Supaya orang bisa masuk dan membuka favoritnya di perangkat lain:

1. Buat project di [Firebase](https://console.firebase.google.com), nyalakan Authentication (Email/Password) dan Firestore, lalu tambahkan aplikasi web.
2. Salin `apiKey`, `projectId`, dan `appId` aplikasi itu ke `.env`, lalu ulangi `docker compose up -d`.
3. Pasang aturan aksesnya, supaya favorit cuma bisa dibuka pemiliknya: `firebase deploy --only firestore:rules --project <projectId>`.

Untuk mencobanya tanpa project sungguhan, jalankan `firebase emulators:start --project demo-filmshuffle` dan isi `.env` dengan:

```
FIREBASE_API_KEY=demo
FIREBASE_PROJECT_ID=demo-filmshuffle
FIREBASE_APP_ID=1:1:web:1
FIREBASE_EMULATOR=localhost
```

Tautan verifikasi emailnya muncul di terminal emulator.

## Mengembangkan

Perlu Flutter 3.50. Biarkan container di atas tetap jalan, dia yang meneruskan permintaan ke TMDB.

```
flutter run -d chrome
```

## Catatan

- API key TMDB hanya ada di nginx. Aplikasinya meminta ke `/tmdb/`, dan yang diteruskan cuma permintaan yang memang dipakai.
- Film diambil dari semua halaman hasil TMDB, bukan cuma yang populer. Yang nilainya di bawah 6 atau penilainya kurang dari 200 dilewati, kecuali pilihannya jadi terlalu sedikit.
- Info layanan streaming hanya untuk Indonesia.

## Tes

```
docker build --target test .
```

## Sumber

Data dan gambar film dari [TMDB](https://www.themoviedb.org), info streaming dari [JustWatch](https://www.justwatch.com). Produk ini memakai API TMDB tetapi tidak didukung atau disertifikasi oleh TMDB. Font Barlow memakai SIL OFL.
