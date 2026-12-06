<?php
require_once '../config/db.php';

$id = $_GET['id'] ?? '';
if (!is_numeric($id)) {
    header("Location: index.php?status=gagal&pesan=" . urlencode("ID pelanggan tidak valid."));
    exit;
}

$q_pelanggan = pg_query_params($conn, "
    SELECT p.*,
           CASE
               WHEN pi.id_pelanggan IS NOT NULL THEN 'Instansi'
               ELSE 'Perorangan'
           END AS kategori,
           pp.nik,
           pi.nama_instansi,
           pi.npwp,
           pi.nama_kontak_person
    FROM pelanggan p
    LEFT JOIN pelanggan_perorangan pp ON p.id_pelanggan = pp.id_pelanggan
    LEFT JOIN pelanggan_instansi pi   ON p.id_pelanggan = pi.id_pelanggan
    WHERE p.id_pelanggan = $1
", [$id]);

$pelanggan = pg_fetch_assoc($q_pelanggan);

if (!$pelanggan) {
    header("Location: index.php?status=gagal&pesan=" . urlencode("Data pelanggan tidak ditemukan."));
    exit;
}

$error = '';
$kategori = $pelanggan['kategori'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $nama_pelanggan     = trim($_POST['nama_pelanggan'] ?? '');
    $no_telepon         = trim($_POST['no_telepon'] ?? '');
    $alamat             = trim($_POST['alamat'] ?? '');
    $nik                = trim($_POST['nik'] ?? '');
    $nama_instansi      = trim($_POST['nama_instansi'] ?? '');
    $npwp               = trim($_POST['npwp'] ?? '');
    $nama_kontak_person = trim($_POST['nama_kontak_person'] ?? '');

    if ($nama_pelanggan === '' || $no_telepon === '' || $alamat === '') {
        $error = "Nama pelanggan, nomor telepon, dan alamat wajib diisi.";
    } elseif ($kategori === 'Perorangan' && $nik === '') {
        $error = "NIK wajib diisi untuk pelanggan kategori Perorangan.";
    } elseif ($kategori === 'Instansi' && ($nama_instansi === '' || $nama_kontak_person === '')) {
        $error = "Nama instansi dan nama kontak person (PIC) wajib diisi untuk kategori Instansi.";
    } else {
        pg_query($conn, "BEGIN");

        $res_parent = @pg_query_params(
            $conn,
            "UPDATE pelanggan SET nama_pelanggan = $1, no_telepon = $2, alamat = $3 WHERE id_pelanggan = $4",
            [$nama_pelanggan, $no_telepon, $alamat, $id]
        );

        if ($res_parent) {
            if ($kategori === 'Perorangan') {
                $res_child = @pg_query_params(
                    $conn,
                    "UPDATE pelanggan_perorangan SET nik = $1 WHERE id_pelanggan = $2",
                    [$nik, $id]
                );
            } else {
                $npwp_val = ($npwp !== '') ? $npwp : null;
                $res_child = @pg_query_params(
                    $conn,
                    "UPDATE pelanggan_instansi SET nama_instansi = $1, npwp = $2, nama_kontak_person = $3 WHERE id_pelanggan = $4",
                    [$nama_instansi, $npwp_val, $nama_kontak_person, $id]
                );
            }

            if ($res_child) {
                pg_query($conn, "COMMIT");
                header("Location: index.php?status=sukses&pesan=" . urlencode("Data pelanggan #$id berhasil diperbarui."));
                exit;
            } else {
                $err_msg = pg_last_error($conn);
                pg_query($conn, "ROLLBACK");
                if (strpos($err_msg, 'unique') !== false || strpos($err_msg, 'duplicate') !== false) {
                    $error = "NIK atau NPWP yang dimasukkan sudah digunakan pelanggan lain.";
                } else {
                    $error = "Gagal memperbarui detail kategori pelanggan: " . $err_msg;
                }
            }
        } else {
            $err_msg = pg_last_error($conn);
            pg_query($conn, "ROLLBACK");
            $error = "Gagal memperbarui data pelanggan: " . $err_msg;
        }
    }
}

include '../layout/header.php';
?>

<h2>Edit Data Pelanggan #<?= $pelanggan['id_pelanggan'] ?> (<?= htmlspecialchars($kategori) ?>)</h2>

<?php if ($error): ?>
    <div class="alert-error"><?= htmlspecialchars($error) ?></div>
<?php endif; ?>

<form method="POST" action="">
    <div class="form-group">
        <label>Nama Pelanggan *</label>
        <input type="text" name="nama_pelanggan" value="<?= htmlspecialchars($pelanggan['nama_pelanggan']) ?>" required>
    </div>

    <div class="form-group">
        <label>Nomor Telepon / WhatsApp *</label>
        <input type="text" name="no_telepon" value="<?= htmlspecialchars($pelanggan['no_telepon']) ?>" required>
    </div>

    <div class="form-group">
        <label>Alamat Lengkap *</label>
        <textarea name="alamat" rows="3" required><?= htmlspecialchars($pelanggan['alamat']) ?></textarea>
    </div>

    <?php if ($kategori === 'Perorangan'): ?>
        <div class="form-group">
            <label>NIK (16 Digit) *</label>
            <input type="text" name="nik" maxlength="16" value="<?= htmlspecialchars($pelanggan['nik'] ?? '') ?>" required>
        </div>
    <?php else: ?>
        <div class="form-group">
            <label>Nama Instansi / Perusahaan *</label>
            <input type="text" name="nama_instansi" value="<?= htmlspecialchars($pelanggan['nama_instansi'] ?? '') ?>" required>
        </div>

        <div class="form-group">
            <label>Nama Kontak Person (PIC) *</label>
            <input type="text" name="nama_kontak_person" value="<?= htmlspecialchars($pelanggan['nama_kontak_person'] ?? '') ?>" required>
        </div>

        <div class="form-group">
            <label>NPWP Instansi (Opsional)</label>
            <input type="text" name="npwp" value="<?= htmlspecialchars($pelanggan['npwp'] ?? '') ?>">
        </div>
    <?php endif; ?>

    <button type="submit" class="btn btn-primary">Simpan Perubahan</button>
    <a href="index.php" class="btn btn-secondary">Batal</a>
</form>

<?php include '../layout/footer.php'; ?>