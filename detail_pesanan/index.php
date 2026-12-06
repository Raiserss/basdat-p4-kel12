<?php
require_once '../config/db.php';
include '../layout/header.php';

$filter_pesanan = (isset($_GET['id_pesanan']) && is_numeric($_GET['id_pesanan'])) ? (int)$_GET['id_pesanan'] : null;

if ($filter_pesanan) {
    $query = "
        SELECT d.id_pesanan,
               d.id_menu,
               pl.nama_pelanggan,
               p.tgl_acara,
               m.nama_menu,
               m.kategori,
               d.jumlah_porsi,
               d.harga_satuan_historis,
               d.subtotal
        FROM detail_pesanan d
        JOIN pesanan p    ON d.id_pesanan = p.id_pesanan
        JOIN pelanggan pl ON p.id_pelanggan = pl.id_pelanggan
        JOIN menu m       ON d.id_menu = m.id_menu
        WHERE d.id_pesanan = $1
        ORDER BY m.nama_menu
    ";
    $result = pg_query_params($conn, $query, [$filter_pesanan]);
} else {
    $query = "
        SELECT d.id_pesanan,
               d.id_menu,
               pl.nama_pelanggan,
               p.tgl_acara,
               m.nama_menu,
               m.kategori,
               d.jumlah_porsi,
               d.harga_satuan_historis,
               d.subtotal
        FROM detail_pesanan d
        JOIN pesanan p    ON d.id_pesanan = p.id_pesanan
        JOIN pelanggan pl ON p.id_pelanggan = pl.id_pelanggan
        JOIN menu m       ON d.id_menu = m.id_menu
        ORDER BY d.id_pesanan DESC, m.nama_menu
    ";
    $result = pg_query($conn, $query);
}
?>

<h2>
    <?= $filter_pesanan ? "Detail Item untuk Pesanan #$filter_pesanan" : "Daftar Seluruh Detail Item Pesanan" ?>
</h2>

<?php if (isset($_GET['status']) && $_GET['status'] === 'sukses'): ?>
    <div class="alert-success"><?= htmlspecialchars($_GET['pesan']) ?></div>
<?php elseif (isset($_GET['status']) && $_GET['status'] === 'gagal'): ?>
    <div class="alert-error"><?= htmlspecialchars($_GET['pesan']) ?></div>
<?php endif; ?>

<div style="margin-bottom: 12px;">
    <a href="create.php<?= $filter_pesanan ? '?id_pesanan=' . $filter_pesanan : '' ?>" class="btn btn-primary">+ Tambah Item Menu</a>
    <?php if ($filter_pesanan): ?>
        <a href="index.php" class="btn btn-secondary">Tampilkan Semua Item</a>
        <a href="../pesanan/index.php" class="btn btn-secondary">Kembali ke Daftar Pesanan</a>
    <?php endif; ?>
</div>

<table>
    <tr>
        <th>ID Pesanan</th>
        <th>Pelanggan</th>
        <th>Nama Menu</th>
        <th>Kategori</th>
        <th>Jumlah Porsi</th>
        <th>Harga Satuan Historis</th>
        <th>Subtotal</th>
        <th>Aksi</th>
    </tr>
    <?php
    $total_porsi = 0;
    $total_subtotal = 0;
    while ($row = pg_fetch_assoc($result)):
        $total_porsi += (int)$row['jumlah_porsi'];
        $total_subtotal += (float)$row['subtotal'];
        $redirect_param = $filter_pesanan ? "&redirect_pesanan=$filter_pesanan" : "";
    ?>
    <tr>
        <td>#<?= $row['id_pesanan'] ?></td>
        <td><?= htmlspecialchars($row['nama_pelanggan']) ?></td>
        <td><?= htmlspecialchars($row['nama_menu']) ?></td>
        <td><?= htmlspecialchars($row['kategori']) ?></td>
        <td><?= number_format($row['jumlah_porsi'], 0, ',', '.') ?> porsi</td>
        <td>Rp <?= number_format($row['harga_satuan_historis'], 0, ',', '.') ?></td>
        <td>Rp <?= number_format($row['subtotal'], 0, ',', '.') ?></td>
        <td style="white-space: nowrap;">
            <a href="edit.php?id_pesanan=<?= $row['id_pesanan'] ?>&id_menu=<?= $row['id_menu'] ?><?= $redirect_param ?>" class="btn btn-warning">Edit</a>
            <a href="delete.php?id_pesanan=<?= $row['id_pesanan'] ?>&id_menu=<?= $row['id_menu'] ?><?= $redirect_param ?>" class="btn btn-danger"
               onclick="return confirm('Yakin ingin menghapus menu <?= htmlspecialchars($row['nama_menu'], ENT_QUOTES) ?> dari Pesanan #<?= $row['id_pesanan'] ?>?');">Hapus</a>
        </td>
    </tr>
    <?php endwhile; ?>
    <tr>
        <th colspan="4" style="text-align: right;">Total Keseluruhan</th>
        <th><?= number_format($total_porsi, 0, ',', '.') ?> porsi</th>
        <th>-</th>
        <th colspan="2">Rp <?= number_format($total_subtotal, 0, ',', '.') ?></th>
    </tr>
</table>

<?php include '../layout/footer.php'; ?>