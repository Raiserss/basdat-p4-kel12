<?php
require_once '../config/db.php';

$id_pesanan       = $_GET['id_pesanan'] ?? '';
$id_menu          = $_GET['id_menu'] ?? '';
$redirect_pesanan = (isset($_GET['redirect_pesanan']) && is_numeric($_GET['redirect_pesanan'])) ? (int)$_GET['redirect_pesanan'] : '';

if (!is_numeric($id_pesanan) || !is_numeric($id_menu)) {
    header("Location: index.php?status=gagal&pesan=" . urlencode("Parameter item pesanan tidak valid."));
    exit;
}

$q_detail = pg_query_params($conn, "
    SELECT d.*, pl.nama_pelanggan, m.nama_menu, m.kategori
    FROM detail_pesanan d
    JOIN pesanan p    ON d.id_pesanan = p.id_pesanan
    JOIN pelanggan pl ON p.id_pelanggan = pl.id_pelanggan
    JOIN menu m       ON d.id_menu = m.id_menu
    WHERE d.id_pesanan = $1 AND d.id_menu = $2
", [$id_pesanan, $id_menu]);

$detail = pg_fetch_assoc($q_detail);

if (!$detail) {
    header("Location: index.php?status=gagal&pesan=" . urlencode("Data detail item tidak ditemukan."));
    exit;
}

$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $jumlah_porsi          = $_POST['jumlah_porsi'] ?? '';
    $harga_satuan_historis = $_POST['harga_satuan_historis'] ?? '';

    if (!is_numeric($jumlah_porsi) || (int)$jumlah_porsi <= 0) {
        $error = "Jumlah porsi harus lebih dari 0.";
    } elseif (!is_numeric($harga_satuan_historis) || (float)$harga_satuan_historis < 0) {
        $error = "Harga satuan historis tidak boleh bernilai negatif.";
    } else {
        $subtotal = (int)$jumlah_porsi * (float)$harga_satuan_historis;

        $query = "
            UPDATE detail_pesanan
            SET jumlah_porsi = $1,
                harga_satuan_historis = $2,
                subtotal = $3
            WHERE id_pesanan = $4 AND id_menu = $5
        ";
        $res = @pg_query_params($conn, $query, [
            (int)$jumlah_porsi,
            (float)$harga_satuan_historis,
            $subtotal,
            $id_pesanan,
            $id_menu
        ]);

        if ($res) {
            $redirect_url = "index.php?status=sukses&pesan=" . urlencode("Item menu pada Pesanan #$id_pesanan berhasil diperbarui.");
            if ($redirect_pesanan !== '') {
                $redirect_url .= "&id_pesanan=$redirect_pesanan";
            }
            header("Location: $redirect_url");
            exit;
        } else {
            $error = "Gagal memperbarui item pesanan: " . pg_last_error($conn);
        }
    }
}

include '../layout/header.php';
?>

<h2>Edit Detail Item — Pesanan #<?= $detail['id_pesanan'] ?></h2>
<p>
    <strong>Pelanggan:</strong> <?= htmlspecialchars($detail['nama_pelanggan']) ?><br>
    <strong>Menu:</strong> <?= htmlspecialchars($detail['nama_menu']) ?> (<?= htmlspecialchars($detail['kategori']) ?>)
</p>

<?php if ($error): ?>
    <div class="alert-error"><?= htmlspecialchars($error) ?></div>
<?php endif; ?>

<form method="POST" action="">
    <div class="form-group">
        <label>Jumlah Porsi *</label>
        <input type="number" name="jumlah_porsi" value="<?= (int)$detail['jumlah_porsi'] ?>" min="1" required>
    </div>

    <div class="form-group">
        <label>Harga Satuan Historis (Rp) *</label>
        <input type="number" name="harga_satuan_historis" step="0.01" min="0" value="<?= htmlspecialchars($detail['harga_satuan_historis']) ?>" required>
    </div>

    <button type="submit" class="btn btn-primary">Simpan Perubahan</button>
    <a href="index.php<?= $redirect_pesanan !== '' ? '?id_pesanan=' . $redirect_pesanan : '' ?>" class="btn btn-secondary">Batal</a>
</form>

<?php include '../layout/footer.php'; ?>