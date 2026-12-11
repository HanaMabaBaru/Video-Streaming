# Anime Vault

Aplikasi offline untuk menyimpan video episode anime.

## Fitur
- Playlist bertingkat (folder di dalam folder, tanpa batas kedalaman).
- Ganti sampul setiap playlist.
- Pilih video dari galeri, beri nama dulu, lalu upload ke aplikasi.
- Opsi hapus video dari galeri setelah diupload (video tetap ada di aplikasi).
- Atur urutan video dan playlist dengan cara tahan lalu geser.
- Pemutar video dengan daftar episode di bawahnya.

## Cara menjalankan
1. Install Flutter, lalu jalankan `flutter pub get` di folder ini.
2. Karena folder `android/` dan `ios/` tidak disertakan di zip, buat dulu dengan:
   `flutter create --platforms=android,ios --project-name anime_vault .`
   Perintah ini tidak menimpa file di `lib/` dan `pubspec.yaml`.
3. Tambahkan izin berikut di `android/app/src/main/AndroidManifest.xml`, di dalam `<manifest>`:
   ```xml
   <uses-permission android:name="android.permission.READ_MEDIA_VIDEO"/>
   <uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>
   <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32"/>
   ```
4. Untuk iOS, tambahkan di `ios/Runner/Info.plist`:
   `NSPhotoLibraryUsageDescription` dan `NSPhotoLibraryAddUsageDescription` dengan teks penjelasan.
5. Buat ikon launcher: `dart run flutter_launcher_icons`
6. Jalankan: `flutter run`

## Catatan
- Video disalin ke penyimpanan privat aplikasi, jadi tetap ada walaupun dihapus dari galeri.
- Di Android 11 ke atas, penghapusan dari galeri selalu meminta konfirmasi dari sistem. Aplikasi tidak bisa melewatinya.
- Data disimpan di `library.json` dalam folder `anime_vault` pada penyimpanan aplikasi.
