<?php
require_once '../config/db.php';

$id = $_GET['id'] ?? '';
if (!is_numeric($id)) {
    header("Location: index.php?status=gagal&pesan=" . urlencode("ID pelanggan tidak valid."));
    exit;
}

pg_query($conn, "BEGIN");

@pg_query_params($conn, "DELETE FROM pelanggan_perorangan WHERE id_pelanggan = $1", [$id]);
@pg_query_params($conn, "DELETE FROM pelanggan_instansi WHERE id_pelanggan = $1", [$id]);
$res = @pg_query_params($conn, "DELETE FROM pelanggan WHERE id_pelanggan = $1", [$id]);

if ($res) {
    pg_query($conn, "COMMIT");
    header("Location: index.php?status=sukses&pesan=" . urlencode("Pelanggan #$id berhasil dihapus."));
} else {
    $err = pg_last_error($conn);
    pg_query($conn, "ROLLBACK");
    if (strpos($err, 'violates foreign key constraint') !== false) {
        $msg = "Pelanggan #$id tidak dapat dihapus karena masih memiliki riwayat transaksi pesanan (aturan integritas referensial ON DELETE RESTRICT).";
    } else {
        $msg = "Gagal menghapus pelanggan: " . $err;
    }
    header("Location: index.php?status=gagal&pesan=" . urlencode($msg));
}
exit;