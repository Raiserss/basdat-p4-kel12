<?php
require_once '../config/db.php';
include '../layout/header.php';

$query = "
    SELECT p.id_pesanan,
           pl.nama_pelanggan,
           pg.nama_pengelola,
           p.tgl_pemesanan,
           p.tgl_acara,
           p.catatan_kustomisasi,
           COALESCE(g.label_wadah || ' (' || g.status_pengiriman || ')', 'Belum dijadwalkan') AS info_pengiriman,
           COALESCE((SELECT SUM(d.subtotal) FROM detail_pesanan d WHERE d.id_pesanan = p.id_pesanan), 0) AS total_tagihan
    FROM pesanan p
    JOIN pelanggan pl ON p.id_pelanggan = pl.id_pelanggan
    JOIN pengelola pg ON p.id_pengelola = pg.id_pengelola
    LEFT JOIN pengiriman g ON p.id_pengiriman = g.id_pengiriman
    ORDER BY p.id_pesanan DESC
";
$result = pg_query($conn, $query);
?>

<h2>Daftar Transaksi Pesanan</h2>

<?php if (isset($_GET['status']) && $_GET['status'] === 'sukses'): ?>
    <div class="alert-success"><?= htmlspecialchars($_GET['pesan']) ?></div>
<?php elseif (isset($_GET['status']) && $_GET['status'] === 'gagal'): ?>
    <div class="alert-error"><?= htmlspecialchars($_GET['pesan']) ?></div>
<?php endif; ?>

<a href="create.php" class="btn btn-primary">+ Tambah Pesanan Baru</a>

<table>
    <tr>
        <th>ID</th>
        <th>Pelanggan</th>
        <th>Admin Penanggung Jawab</th>
        <th>Tgl Pemesanan</th>
        <th>Tgl Acara</th>
        <th>Pengiriman</th>
        <th>Total Tagihan</th>
        <th>Catatan</th>
        <th>Aksi</th>
    </tr>
    <?php
    $total_semua_tagihan = 0;
    while ($row = pg_fetch_assoc($result)):
        $total_semua_tagihan += (float)$row['total_tagihan'];
    ?>
    <tr>
        <td><?= $row['id_pesanan'] ?></td>
        <td><?= htmlspecialchars($row['nama_pelanggan']) ?></td>
        <td><?= htmlspecialchars($row['nama_pengelola']) ?></td>
        <td><?= date('d-m-Y H:i', strtotime($row['tgl_pemesanan'])) ?></td>
        <td><?= date('d-m-Y', strtotime($row['tgl_acara'])) ?></td>
        <td><?= htmlspecialchars($row['info_pengiriman']) ?></td>
        <td>Rp <?= number_format($row['total_tagihan'], 0, ',', '.') ?></td>
        <td><?= htmlspecialchars($row['catatan_kustomisasi'] ?? '-') ?></td>
        <td style="white-space: nowrap;">
            <a href="../detail_pesanan/index.php?id_pesanan=<?= $row['id_pesanan'] ?>" class="btn btn-secondary">Item</a>
            <a href="edit.php?id=<?= $row['id_pesanan'] ?>" class="btn btn-warning">Edit</a>
            <a href="delete.php?id=<?= $row['id_pesanan'] ?>" class="btn btn-danger"
               onclick="return confirm('Yakin ingin menghapus Pesanan ID #<?= $row['id_pesanan'] ?>?');">Hapus</a>
        </td>
    </tr>
    <?php endwhile; ?>
    <!-- TAMBAHAN 3: Baris total di paling bawah tabel -->
    <tr>
        <th colspan="6" style="text-align: right;">Total Keseluruhan Tagihan</th>
        <th colspan="3">Rp <?= number_format($total_semua_tagihan, 0, ',', '.') ?></th>
    </tr>
</table>

<?php include '../layout/footer.php'; ?>