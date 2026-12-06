<?php
require_once '../config/db.php';
include '../layout/header.php';

$query = "
    SELECT p.id_pelanggan,
           p.nama_pelanggan,
           p.no_telepon,
           p.alamat,
           CASE
               WHEN pi.id_pelanggan IS NOT NULL THEN 'Instansi'
               WHEN pp.id_pelanggan IS NOT NULL THEN 'Perorangan'
               ELSE 'Umum'
           END AS kategori,
           pp.nik,
           pi.nama_instansi,
           pi.npwp,
           pi.nama_kontak_person,
           (SELECT COUNT(*) FROM pesanan ps WHERE ps.id_pelanggan = p.id_pelanggan) AS total_pesanan
    FROM pelanggan p
    LEFT JOIN pelanggan_perorangan pp ON p.id_pelanggan = pp.id_pelanggan
    LEFT JOIN pelanggan_instansi pi   ON p.id_pelanggan = pi.id_pelanggan
    ORDER BY p.id_pelanggan DESC
";
$result = pg_query($conn, $query);
?>

<h2>Daftar Master Pelanggan</h2>

<?php if (isset($_GET['status']) && $_GET['status'] === 'sukses'): ?>
    <div class="alert-success"><?= htmlspecialchars($_GET['pesan']) ?></div>
<?php elseif (isset($_GET['status']) && $_GET['status'] === 'gagal'): ?>
    <div class="alert-error"><?= htmlspecialchars($_GET['pesan']) ?></div>
<?php endif; ?>

<a href="create.php" class="btn btn-primary">+ Tambah Pelanggan Baru</a>

<table>
    <tr>
        <th>ID</th>
        <th>Nama Pelanggan</th>
        <th>Kategori</th>
        <th>No. Telepon</th>
        <th>Alamat</th>
        <th>Detail Identitas (NIK / Instansi)</th>
        <th>Riwayat Pesanan</th>
        <th>Aksi</th>
    </tr>
    <?php
    $total_pelanggan = 0;
    while ($row = pg_fetch_assoc($result)):
        $total_pelanggan++;
        if ($row['kategori'] === 'Instansi') {
            $detail_id = htmlspecialchars($row['nama_instansi']);
            if (!empty($row['nama_kontak_person'])) {
                $detail_id .= "<br><small>PIC: " . htmlspecialchars($row['nama_kontak_person']) . "</small>";
            }
            if (!empty($row['npwp'])) {
                $detail_id .= "<br><small>NPWP: " . htmlspecialchars($row['npwp']) . "</small>";
            }
        } elseif ($row['kategori'] === 'Perorangan') {
            $detail_id = !empty($row['nik']) ? "NIK: " . htmlspecialchars($row['nik']) : "-";
        } else {
            $detail_id = "-";
        }
    ?>
    <tr>
        <td><?= $row['id_pelanggan'] ?></td>
        <td><?= htmlspecialchars($row['nama_pelanggan']) ?></td>
        <td><?= htmlspecialchars($row['kategori']) ?></td>
        <td><?= htmlspecialchars($row['no_telepon']) ?></td>
        <td><?= htmlspecialchars($row['alamat']) ?></td>
        <td><?= $detail_id ?></td>
        <td><?= $row['total_pesanan'] ?> Pesanan</td>
        <td style="white-space: nowrap;">
            <a href="edit.php?id=<?= $row['id_pelanggan'] ?>" class="btn btn-warning">Edit</a>
            <a href="delete.php?id=<?= $row['id_pelanggan'] ?>" class="btn btn-danger"
               onclick="return confirm('Yakin ingin menghapus pelanggan <?= htmlspecialchars($row['nama_pelanggan'], ENT_QUOTES) ?>?');">Hapus</a>
        </td>
    </tr>
    <?php endwhile; ?>
    <tr>
        <th colspan="6" style="text-align: right;">Total Pelanggan Terdaftar</th>
        <th colspan="2"><?= $total_pelanggan ?> Pelanggan</th>
    </tr>
</table>

<?php include '../layout/footer.php'; ?>