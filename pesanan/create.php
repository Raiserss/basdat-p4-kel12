<?php
require_once '../config/db.php';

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
    } elseif ($tgl_acara < date('Y-m-d')) {
        $error = "Tanggal acara tidak boleh lebih awal dari tanggal hari ini.";
    } else {
        $query = "
            INSERT INTO pesanan (id_pelanggan, id_pengelola, id_pengiriman, tgl_acara, catatan_kustomisasi)
            VALUES ($1, $2, $3, $4, $5)
            RETURNING id_pesanan
        ";
        $res = @pg_query_params($conn, $query, [
            $id_pelanggan,
            $id_pengelola,
            $id_pengiriman,
            $tgl_acara,
            $catatan_val
        ]);

        if ($res) {
            $new_id = pg_fetch_assoc($res)['id_pesanan'];
            // Catat status awal pesanan ke tabel temporal riwayat_status_pesanan
            pg_query_params(
                $conn,
                "INSERT INTO riwayat_status_pesanan (id_pesanan, status_pesanan, catatan_perubahan) VALUES ($1, 'Pending', 'Pesanan dibuat melalui aplikasi web')",
                [$new_id]
            );

            header("Location: index.php?status=sukses&pesan=" . urlencode("Pesanan #$new_id berhasil ditambahkan."));
            exit;
        } else {
            $error = "Gagal menyimpan pesanan: " . pg_last_error($conn);
        }
    }
}

$pelanggan_list  = pg_query($conn, "SELECT id_pelanggan, nama_pelanggan FROM pelanggan ORDER BY nama_pelanggan");
$pengelola_list  = pg_query($conn, "SELECT id_pengelola, nama_pengelola, peran FROM pengelola WHERE peran IN ('Admin', 'Koordinator') ORDER BY nama_pengelola");
$pengiriman_list = pg_query($conn, "SELECT id_pengiriman, label_wadah, tgl_pengiriman, status_pengiriman FROM pengiriman ORDER BY tgl_pengiriman DESC");

include '../layout/header.php';
?>

<h2>Tambah Pesanan Baru</h2>

<?php if ($error): ?>
    <div class="alert-error"><?= htmlspecialchars($error) ?></div>
<?php endif; ?>

<form method="POST" action="">
    <div class="form-group">
        <label>Pelanggan *</label>
        <select name="id_pelanggan" required>
            <option value="">-- Pilih Pelanggan --</option>
            <?php while ($pl = pg_fetch_assoc($pelanggan_list)): ?>
                <option value="<?= $pl['id_pelanggan'] ?>"><?= htmlspecialchars($pl['nama_pelanggan']) ?></option>
            <?php endwhile; ?>
        </select>
    </div>

    <div class="form-group">
        <label>Pengelola / Admin Pencatat *</label>
        <select name="id_pengelola" required>
            <option value="">-- Pilih Pengelola --</option>
            <?php while ($pg = pg_fetch_assoc($pengelola_list)): ?>
                <option value="<?= $pg['id_pengelola'] ?>">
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
                <option value="<?= $g['id_pengiriman'] ?>">
                    <?= htmlspecialchars($g['label_wadah']) ?> - <?= $g['tgl_pengiriman'] ?> (<?= $g['status_pengiriman'] ?>)
                </option>
            <?php endwhile; ?>
        </select>
    </div>

    <div class="form-group">
        <label>Tanggal Acara *</label>
        <input type="date" name="tgl_acara" min="<?= date('Y-m-d') ?>" required>
    </div>

    <div class="form-group">
        <label>Catatan Kustomisasi</label>
        <textarea name="catatan_kustomisasi" rows="3" placeholder="Contoh: Tanpa kacang, level pedas sedang..."></textarea>
    </div>

    <button type="submit" class="btn btn-primary">Simpan Pesanan</button>
    <a href="index.php" class="btn btn-secondary">Batal</a>
</form>

<?php include '../layout/footer.php'; ?>