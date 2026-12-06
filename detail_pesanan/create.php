<?php
require_once '../config/db.php';

$selected_pesanan = (isset($_GET['id_pesanan']) && is_numeric($_GET['id_pesanan'])) ? (int)$_GET['id_pesanan'] : '';
$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $id_pesanan   = $_POST['id_pesanan'] ?? '';
    $id_menu      = $_POST['id_menu'] ?? '';
    $jumlah_porsi = $_POST['jumlah_porsi'] ?? '';

    if (empty($id_pesanan) || empty($id_menu) || !is_numeric($jumlah_porsi) || (int)$jumlah_porsi <= 0) {
        $error = "Pesanan, menu, dan jumlah porsi (minimal 1) wajib diisi dengan benar.";
    } else {
        // Ambil harga berlaku saat ini dari tabel riwayat_harga_menu
        $q_harga = pg_query_params(
            $conn,
            "SELECT harga_berlaku FROM riwayat_harga_menu WHERE id_menu = $1 AND tgl_selesai IS NULL LIMIT 1",
            [$id_menu]
        );
        $harga_row = pg_fetch_assoc($q_harga);

        if (!$harga_row) {
            $error = "Harga aktif untuk menu yang dipilih belum diatur pada riwayat harga.";
        } else {
            $harga_satuan = (float)$harga_row['harga_berlaku'];
            $subtotal     = $harga_satuan * (int)$jumlah_porsi;

            $query = "
                INSERT INTO detail_pesanan (id_pesanan, id_menu, jumlah_porsi, harga_satuan_historis, subtotal)
                VALUES ($1, $2, $3, $4, $5)
            ";
            $res = @pg_query_params($conn, $query, [
                $id_pesanan,
                $id_menu,
                (int)$jumlah_porsi,
                $harga_satuan,
                $subtotal
            ]);

            if ($res) {
                $redirect_url = "index.php?status=sukses&pesan=" . urlencode("Item menu berhasil ditambahkan ke Pesanan #$id_pesanan.");
                if ($selected_pesanan !== '') {
                    $redirect_url .= "&id_pesanan=$selected_pesanan";
                }
                header("Location: $redirect_url");
                exit;
            } else {
                $err = pg_last_error($conn);
                if (strpos($err, 'duplicate key') !== false || strpos($err, 'pk_detail_pesanan') !== false) {
                    $error = "Menu tersebut sudah terdaftar di dalam Pesanan #$id_pesanan. Gunakan tombol Edit untuk mengubah jumlah porsinya.";
                } else {
                    $error = "Gagal menambahkan item pesanan: " . $err;
                }
            }
        }
    }
}

$pesanan_list = pg_query($conn, "
    SELECT p.id_pesanan, pl.nama_pelanggan, p.tgl_acara
    FROM pesanan p
    JOIN pelanggan pl ON p.id_pelanggan = pl.id_pelanggan
    ORDER BY p.id_pesanan DESC
");

$menu_list = pg_query($conn, "
    SELECT m.id_menu, m.nama_menu, m.kategori, h.harga_berlaku
    FROM menu m
    JOIN riwayat_harga_menu h ON m.id_menu = h.id_menu AND h.tgl_selesai IS NULL
    ORDER BY m.kategori, m.nama_menu
");

include '../layout/header.php';
?>

<h2>Tambah Item Menu ke Pesanan</h2>

<?php if ($error): ?>
    <div class="alert-error"><?= htmlspecialchars($error) ?></div>
<?php endif; ?>

<form method="POST" action="">
    <div class="form-group">
        <label>Pilih Pesanan *</label>
        <select name="id_pesanan" required>
            <option value="">-- Pilih Pesanan --</option>
            <?php while ($p = pg_fetch_assoc($pesanan_list)): ?>
                <option value="<?= $p['id_pesanan'] ?>" <?= ($p['id_pesanan'] == $selected_pesanan) ? 'selected' : '' ?>>
                    Pesanan #<?= $p['id_pesanan'] ?> - <?= htmlspecialchars($p['nama_pelanggan']) ?> (Acara: <?= $p['tgl_acara'] ?>)
                </option>
            <?php endwhile; ?>
        </select>
    </div>

    <div class="form-group">
        <label>Pilih Menu (Harga Berlaku Saat Ini) *</label>
        <select name="id_menu" required>
            <option value="">-- Pilih Menu --</option>
            <?php while ($m = pg_fetch_assoc($menu_list)): ?>
                <option value="<?= $m['id_menu'] ?>">
                    [<?= htmlspecialchars($m['kategori']) ?>] <?= htmlspecialchars($m['nama_menu']) ?> - Rp <?= number_format($m['harga_berlaku'], 0, ',', '.') ?>
                </option>
            <?php endwhile; ?>
        </select>
    </div>

    <div class="form-group">
        <label>Jumlah Porsi *</label>
        <input type="number" name="jumlah_porsi" min="1" placeholder="Masukkan jumlah porsi" required>
    </div>

    <button type="submit" class="btn btn-primary">Simpan Item</button>
    <a href="index.php<?= $selected_pesanan !== '' ? '?id_pesanan=' . $selected_pesanan : '' ?>" class="btn btn-secondary">Batal</a>
</form>

<?php include '../layout/footer.php'; ?>