<?php
require_once '../config/db.php';

$error = '';
$kategori = $_POST['kategori'] ?? 'Perorangan';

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

        $q_parent = "
            INSERT INTO pelanggan (nama_pelanggan, no_telepon, alamat)
            VALUES ($1, $2, $3)
            RETURNING id_pelanggan
        ";
        $res_parent = @pg_query_params($conn, $q_parent, [$nama_pelanggan, $no_telepon, $alamat]);

        if ($res_parent) {
            $new_id = pg_fetch_assoc($res_parent)['id_pelanggan'];

            if ($kategori === 'Perorangan') {
                $res_child = @pg_query_params(
                    $conn,
                    "INSERT INTO pelanggan_perorangan (id_pelanggan, nik) VALUES ($1, $2)",
                    [$new_id, $nik]
                );
            } else {
                $npwp_val = ($npwp !== '') ? $npwp : null;
                $res_child = @pg_query_params(
                    $conn,
                    "INSERT INTO pelanggan_instansi (id_pelanggan, nama_instansi, npwp, nama_kontak_person) VALUES ($1, $2, $3, $4)",
                    [$new_id, $nama_instansi, $npwp_val, $nama_kontak_person]
                );
            }

            if ($res_child) {
                pg_query($conn, "COMMIT");
                header("Location: index.php?status=sukses&pesan=" . urlencode("Pelanggan baru '$nama_pelanggan' berhasil ditambahkan."));
                exit;
            } else {
                $err_msg = pg_last_error($conn);
                pg_query($conn, "ROLLBACK");
                if (strpos($err_msg, 'unique') !== false || strpos($err_msg, 'duplicate') !== false) {
                    $error = "NIK atau NPWP yang dimasukkan sudah terdaftar pada pelanggan lain.";
                } else {
                    $error = "Gagal menyimpan detail kategori pelanggan: " . $err_msg;
                }
            }
        } else {
            $err_msg = pg_last_error($conn);
            pg_query($conn, "ROLLBACK");
            $error = "Gagal menambahkan data pelanggan: " . $err_msg;
        }
    }
}

include '../layout/header.php';
?>

<h2>Tambah Pelanggan Baru</h2>

<?php if ($error): ?>
    <div class="alert-error"><?= htmlspecialchars($error) ?></div>
<?php endif; ?>

<form method="POST" action="">
    <div class="form-group">
        <label>Kategori Pelanggan *</label>
        <select name="kategori" id="kategori" onchange="toggleKategori()" required>
            <option value="Perorangan" <?= ($kategori === 'Perorangan') ? 'selected' : '' ?>>Perorangan</option>
            <option value="Instansi" <?= ($kategori === 'Instansi') ? 'selected' : '' ?>>Instansi / Kantor</option>
        </select>
    </div>

    <div class="form-group">
        <label>Nama Pelanggan *</label>
        <input type="text" name="nama_pelanggan" value="<?= htmlspecialchars($_POST['nama_pelanggan'] ?? '') ?>" placeholder="Contoh: Rina Marlina atau PT Nusantara Jaya" required>
    </div>

    <div class="form-group">
        <label>Nomor Telepon / WhatsApp *</label>
        <input type="text" name="no_telepon" value="<?= htmlspecialchars($_POST['no_telepon'] ?? '') ?>" placeholder="Contoh: 081234567890" required>
    </div>

    <div class="form-group">
        <label>Alamat Lengkap *</label>
        <textarea name="alamat" rows="3" placeholder="Masukkan alamat lengkap pengiriman" required><?= htmlspecialchars($_POST['alamat'] ?? '') ?></textarea>
    </div>

    <div id="field-perorangan">
        <div class="form-group">
            <label>NIK (16 Digit) *</label>
            <input type="text" name="nik" maxlength="16" value="<?= htmlspecialchars($_POST['nik'] ?? '') ?>" placeholder="Masukkan NIK pelanggan">
        </div>
    </div>

    <div id="field-instansi" style="display: none;">
        <div class="form-group">
            <label>Nama Instansi / Perusahaan *</label>
            <input type="text" name="nama_instansi" value="<?= htmlspecialchars($_POST['nama_instansi'] ?? '') ?>" placeholder="Nama resmi instansi atau kantor">
        </div>

        <div class="form-group">
            <label>Nama Kontak Person (PIC) *</label>
            <input type="text" name="nama_kontak_person" value="<?= htmlspecialchars($_POST['nama_kontak_person'] ?? '') ?>" placeholder="Nama penanggung jawab pemesanan">
        </div>

        <div class="form-group">
            <label>NPWP Instansi (Opsional)</label>
            <input type="text" name="npwp" value="<?= htmlspecialchars($_POST['npwp'] ?? '') ?>" placeholder="Contoh: 01.234.567.8-901.000">
        </div>
    </div>

    <button type="submit" class="btn btn-primary">Simpan Pelanggan</button>
    <a href="index.php" class="btn btn-secondary">Batal</a>
</form>

<script>
function toggleKategori() {
    var kategori = document.getElementById('kategori').value;
    document.getElementById('field-perorangan').style.display = (kategori === 'Perorangan') ? 'block' : 'none';
    document.getElementById('field-instansi').style.display = (kategori === 'Instansi') ? 'block' : 'none';
}
toggleKategori();
</script>

<?php include '../layout/footer.php'; ?>