<?php
require_once 'config/db.php';
include 'layout/header.php';

$q_pelanggan = pg_query($conn, "SELECT COUNT(*) AS total FROM pelanggan");
$total_pelanggan = pg_fetch_assoc($q_pelanggan)['total'];

$q_pesanan = pg_query($conn, "SELECT COUNT(*) AS total FROM pesanan");
$total_pesanan = pg_fetch_assoc($q_pesanan)['total'];

$q_porsi = pg_query($conn, "SELECT COALESCE(SUM(jumlah_porsi), 0) AS total FROM detail_pesanan");
$total_porsi = pg_fetch_assoc($q_porsi)['total'];

$q_omzet = pg_query($conn, "SELECT COALESCE(SUM(subtotal), 0) AS total FROM detail_pesanan");
$total_omzet = pg_fetch_assoc($q_omzet)['total'];
?>

<h2>Dashboard Operasional Katering RASABIHAN</h2>
<p>Sistem pengelolaan data pelanggan dan transaksi pemesanan katering berbasis PostgreSQL.</p>

<table>
    <tr>
        <th>Total Pelanggan Terdaftar</th>
        <th>Total Transaksi Pesanan</th>
        <th>Total Porsi Terpesan</th>
        <th>Total Nilai Pemesanan</th>
    </tr>
    <tr>
        <td><?= $total_pelanggan ?> Pelanggan</td>
        <td><?= $total_pesanan ?> Pesanan</td>
        <td><?= number_format($total_porsi, 0, ',', '.') ?> Porsi</td>
        <td>Rp <?= number_format($total_omzet, 2, ',', '.') ?></td>
    </tr>
</table>

<div style="margin-top: 15px;">
    <a href="pelanggan/index.php" class="btn btn-primary" style="background-color: #27ae60;">Kelola Data Pelanggan</a>
    <a href="pesanan/index.php" class="btn btn-primary">Kelola Data Pesanan</a>
    <a href="detail_pesanan/index.php" class="btn btn-secondary">Kelola Detail Item Pesanan</a>
</div>

<?php include 'layout/footer.php'; ?>