# HotkeyUI Manager

Script Moonloader untuk **Grand Theft Auto: San Andreas** yang memungkinkan pemain untuk mengikat (bind) teks atau perintah chat ke hotkey dengan mudah melalui antarmuka grafis (GUI). Script ini dibuat oleh **kotkaaja** dan dirancang agar kompatibel dengan versi Moonloader modern.

---

## 📜 Fitur

* **Antarmuka Grafis (GUI):** Pengaturan mudah melalui jendela ImGui, tidak perlu mengedit file secara manual.
* **Dukungan Grup Tombol:** Mengelompokkan hotkey ke dalam kategori **Angka (1-0)**, **Numpad (0-9)**, dan **Huruf (A-Z)**.
* **Penyimpanan Otomatis:** Semua konfigurasi disimpan dalam file `HotkeyUI_Data.json` di folder yang sama dengan script.
* **Tombol Aktivasi Ganda:** Menu dapat dibuka dengan perintah chat atau tombol keyboard.
* **Fleksibel:** Biarkan kolom teks kosong untuk menonaktifkan hotkey tertentu.

---

## ⚙️ Instalasi

### Syarat
Pastikan instalasi GTA San Andreas Anda memiliki:
1.  **ASI Loader**
2.  **SAMPFUNCS** (jika bermain di SA-MP)
3.  **Moonloader v0.26.5** atau yang lebih baru
4.  Library `ImGui` dan `JSON` untuk Moonloader.

### Langkah-langkah
1.  Unduh file script `.lua` dari repositori ini.
2.  Letakkan file tersebut di dalam direktori `moonloader` pada folder instalasi GTA San Andreas Anda.
    * **Contoh Lokasi:** `C:\Program Files (x86)\GTA San Andreas\moonloader\`

---

## ⌨️ Penggunaan dan Perintah

Setelah script terpasang dengan benar, script akan aktif secara otomatis saat Anda masuk ke dalam game.

### Membuka Menu Pengaturan
Untuk membuka jendela konfigurasi hotkey, gunakan salah satu dari dua cara berikut:
* Ketik perintah `**/keyset**` di kolom chat.
* Tekan tombol **`F2`** pada keyboard.

### Menggunakan Hotkey
Untuk mengirim teks atau perintah yang sudah Anda atur:
* Tahan tombol **`ALT`** + tekan tombol yang diinginkan (contoh: `ALT + 1`, `ALT + N`, `ALT + NUMPAD5`).

### Menyimpan Pengaturan
* Setelah mengisi kolom teks di dalam menu, klik tombol **Simpan** untuk menyimpan perubahan.
* Pengaturan akan dimuat secara otomatis setiap kali script dijalankan.

---

## 👤 Kredit

* **Author:** kotkaaja
* **Github:** [https://github.com/kotkaaja/HotkeyUI](https://github.com/kotkaaja/HotkeyUI)
