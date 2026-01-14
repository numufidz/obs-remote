# Panduan Publikasi OBS-web (Support HTTP)

Dokumen ini berisi langkah-langkah untuk mempublikasikan proyek ini agar bisa diakses dari mana saja menggunakan protokol **HTTP**.

## Mengapa harus HTTP?
OBS-websocket menggunakan protokol yang tidak terenkripsi (`ws://`). Jika website remote diakses via **HTTPS**, browser akan memblokir koneksi ke OBS karena masalah keamanan (*Mixed Content*). Oleh karena itu, kita menggunakan **Surge.sh** yang masih mendukung **HTTP**.

## 1. Persiapan (Build)
Setiap kali ada perubahan kode di folder `src`, Pak harus menjalankan perintah build untuk memperbarui folder `public`:

```powershell
npm run build
```

## 2. Publikasi ke Internet (Surge.sh)
Gunakan perintah berikut untuk mengunggah folder `public` ke domain tertentu:

```powershell
# Format: npx surge public [nama-domain].surge.sh
npx surge public obs-remote.surge.sh
```

> [!IMPORTANT]
> Alamat website Bapak saat ini adalah: **http://obs-remote.surge.sh**

## 3. Cara Menggunakan di Perangkat Remote (HP/Tablet)
1. Buka browser di HP Bapak.
2. Ketik alamat: **http://obs-remote.surge.sh** (Pastikan menggunakan `http://`, bukan `https://`).
3. Buka menu **Settings** (ikon gerigi) di pojok kanan bawah.
4. Masukkan **Alamat IP PC** Bapak yang menjalankan OBS (misal: `192.168.1.10`).
5. Masukkan **Password** websocket (jika ada) yang diatur di OBS.
6. Klik **Connect**.

## 4. Tips Tambahan
- **Ganti Nama Domain**: Jika ingin nama lain, cukup ganti `obs-remote` dengan nama yang diinginkan saat menjalankan perintah di poin nomor 2.
- **Login Surge**: Jika ditanya login, gunakan email `mufidzzz10@gmail.com`.

---
*Dibuat untuk memudahkan operasional OBS Remote Pak Mufid.*
