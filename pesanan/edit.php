<?php
require_once '../config/db.php';

$id = $_GET['id'] ?? '';
if (empty($id) || !is_numeric($id)) {
    header("Location: index.php?status=gagal&pesan=" . urlencode("ID pesanan tidak valid."));
    exit;
}

$res_data = pg_query_params($conn, "SELECT * FROM pesanan WHERE id_pesanan = $1", [$id]);
$pesanan  = pg_fetch_assoc($res_data);

if (!$pesanan) {
    header("Location: index.php?status=gagal&pesan=" . urlencode("Data pesanan tidak ditemukan."));
    exit;
}

$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $id_pelanggan        = $_POST['id_pelanggan'] ?? '';
    $id_pengelola        = $_POST['id_pengelola'] ?? '';
    $id_pengiriman       = !empty($_POST['id_pengiriman']) ? $_POST['id_pengiriman'] : null;
    $tgl_acara           = $_POST['tgl_acara'] ?? '';
    $catatan_kustomisasi = trim($_POST['catatan_kustomisasi'] ?? '');
    $catatan_val         = ($catatan_kustomisasi !== '') ? $catatan_kustomisasi : null;

    if (empty($id_pelanggan) || empty($id_pengelola) || empty($tgl_acara)) {
        $error = "Pelanggan, Admin penanggung jawab, dan Tanggal Acara wajib diisi.";
    } else {
        $query = "
            UPDATE pesanan
            SET id_pelanggan = $1,
                id_pengelola = $2,
                id_pengiriman = $3,
                tgl_acara = $4,
                catatan_kustomisasi = $5
            WHERE id_pesanan = $6
        ";
        $res = @pg_query_params($conn, $query, [
            $id_pelanggan,
            $id_pengelola,
            $id_pengiriman,
            $tgl_acara,
            $catatan_val,
            $id
        ]);

        if ($res) {
            header("Location: index.php?status=sukses&pesan=" . urlencode("Pesanan #$id berhasil diperbarui."));
            exit;
        } else {
            $error = "Gagal memperbarui pesanan: " . pg_last_error($conn);
        }
    }
}

$pelanggan_list  = pg_query($conn, "SELECT id_pelanggan, nama_pelanggan FROM pelanggan ORDER BY nama_pelanggan");
$pengelola_list  = pg_query($conn, "SELECT id_pengelola, nama_pengelola, peran FROM pengelola WHERE peran IN ('Admin', 'Koordinator') ORDER BY nama_pengelola");
$pengiriman_list = pg_query($conn, "SELECT id_pengiriman, label_wadah, tgl_pengiriman, status_pengiriman FROM pengiriman ORDER BY tgl_pengiriman DESC");

include '../layout/header.php';
?>

<h2>Edit Pesanan #<?= $pesanan['id_pesanan'] ?></h2>

<?php if ($error): ?>
    <div class="alert-error"><?= htmlspecialchars($error) ?></div>
<?php endif; ?>

<form method="POST" action="">
    <div class="form-group">
        <label>Pelanggan *</label>
        <select name="id_pelanggan" required>
            <?php while ($pl = pg_fetch_assoc($pelanggan_list)): ?>
                <option value="<?= $pl['id_pelanggan'] ?>" <?= ($pl['id_pelanggan'] == $pesanan['id_pelanggan']) ? 'selected' : '' ?>>
                    <?= htmlspecialchars($pl['nama_pelanggan']) ?>
                </option>
            <?php endwhile; ?>
        </select>
    </div>

    <div class="form-group">
        <label>Pengelola / Admin Pencatat *</label>
        <select name="id_pengelola" required>
            <?php while ($pg = pg_fetch_assoc($pengelola_list)): ?>
                <option value="<?= $pg['id_pengelola'] ?>" <?= ($pg['id_pengelola'] == $pesanan['id_pengelola']) ? 'selected' : '' ?>>
                    <?= htmlspecialchars($pg['nama_pengelola']) ?> (<?= $pg['peran'] ?>)
                </option>
            <?php endwhile; ?>
        </select>
    </div>

    <div class="form-group">
        <label>Jadwal Pengiriman (Opsional)</label>
        <select name="id_pengiriman">
            <option value="">-- Belum Dijadwalkan --</option>
            <?php while ($g = pg_fetch_assoc($pengiriman_list)): ?>
                <option value="<?= $g['id_pengiriman'] ?>" <?= ($g['id_pengiriman'] == $pesanan['id_pengiriman']) ? 'selected' : '' ?>>
                    <?= htmlspecialchars($g['label_wadah']) ?> - <?= $g['tgl_pengiriman'] ?> (<?= $g['status_pengiriman'] ?>)
                </option>
            <?php endwhile; ?>
        </select>
    </div>

    <div class="form-group">
        <label>Tanggal Acara *</label>
        <input type="date" name="tgl_acara" value="<?= htmlspecialchars($pesanan['tgl_acara']) ?>"
               min="<?= date('Y-m-d', strtotime($pesanan['tgl_pemesanan'])) ?>" required>
    </div>

    <div class="form-group">
        <label>Catatan Kustomisasi</label>
        <textarea name="catatan_kustomisasi" rows="3"><?= htmlspecialchars($pesanan['catatan_kustomisasi'] ?? '') ?></textarea>
    </div>

    <button type="submit" class="btn btn-primary">Simpan Perubahan</button>
    <a href="index.php" class="btn btn-secondary">Batal</a>
</form>

<?php include '../layout/footer.php'; ?>