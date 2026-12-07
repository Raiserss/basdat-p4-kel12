# Sistem Manajemen Transaksi dan Operasional Katering RASABIHAN

Aplikasi web berbasis **PHP** dan **PostgreSQL** untuk mengelola operasional harian **Katering RASABIHAN**, mulai dari pencatatan data master pelanggan, transaksi pemesanan, jadwal pengiriman, hingga rincian item menu dan kalkulasi tagihan secara terpusat.

**Kelompok 12 – Paralel 4**
- Dinendra Defastya El Farid (M0403251053)
- Rafif Qaiser Shafiq (M0403251100)
- Asa Dwi Hananto (M0403251175)

---

## Teknologi yang Digunakan
- **Backend:** PHP (Native)
- **Database:** PostgreSQL (18 tabel relasional dengan `FOREIGN KEY` dan `ON DELETE RESTRICT`)
- **Frontend:** HTML & CSS
- **Web Server:** Apache (XAMPP)

---

## Struktur Direktori

```text
rasabihan_crud/
├── config/
│   └── db.php              # Konfigurasi koneksi ke database PostgreSQL
├── detail_pesanan/         # Modul CRUD rincian item menu pada setiap pesanan
├── layout/                 # Komponen tampilan header dan bilah navigasi
├── pelanggan/              # Modul CRUD data master pelanggan (Perorangan & Instansi)
├── pesanan/                # Modul CRUD transaksi pesanan dan jadwal acara
├── index.php               # Halaman Beranda (Dashboard Operasional)
└── rasabihan.sql           # Skrip DDL & DML basis data PostgreSQL (18 tabel)
```

---

## Fitur Utama

1. **Dashboard Operasional (`index.php`)**
   Menampilkan ringkasan metrik sistem secara langsung (total pelanggan terdaftar, total transaksi pesanan, total porsi terpesan, dan total nilai pemesanan) serta tombol pintasan ke setiap modul.
2. **Manajemen Data Pelanggan (`pelanggan/`)**
   - **Create & Read:** Menambah dan menampilkan daftar pelanggan kategori **Perorangan** (dilengkapi NIK) maupun **Instansi** (dilengkapi nama PIC dan NPWP) beserta jumlah riwayat pesanannya.
   - **Update & Delete:** Memperbarui informasi kontak atau alamat pelanggan serta menghapus data pelanggan yang belum memiliki transaksi aktif.
3. **Manajemen Transaksi Pesanan (`pesanan/`)**
   - **Create & Read:** Mencatat transaksi pesanan baru (pelanggan, admin penanggung jawab, jadwal pengiriman, tanggal acara, dan catatan kustomisasi) serta menampilkan daftar seluruh transaksi beserta total tagihan.
   - **Update & Delete:** Mengubah detail pesanan atau menghapus transaksi pesanan.
4. **Manajemen Detail Item Pesanan (`detail_pesanan/`)**
   - **Create & Read:** Menambahkan item menu beserta jumlah porsi ke dalam pesanan dan menghitung subtotal serta total keseluruhan tagihan secara otomatis.
   - **Update & Delete:** Mengubah jumlah porsi atau menghapus item menu dari suatu pesanan.
5. **Validasi Integritas Referensial (`ON DELETE RESTRICT`)**
   Menjaga konsistensi data dengan menolak penghapusan data pelanggan atau pesanan induk apabila masih terikat dengan data transaksi turunan di tabel lain.
