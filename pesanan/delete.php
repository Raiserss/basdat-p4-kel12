<?php
require_once '../config/db.php';

$id = $_GET['id'] ?? '';
if (empty($id) || !is_numeric($id)) {
    header("Location: index.php?status=gagal&pesan=" . urlencode("ID pesanan tidak valid."));
    exit;
}

$res = @pg_query_params($conn, "DELETE FROM pesanan WHERE id_pesanan = $1", [$id]);

if ($res) {
    header("Location: index.php?status=sukses&pesan=" . urlencode("Pesanan #$id berhasil dihapus."));
} else {
    $err = pg_last_error($conn);
    if (strpos($err, 'violates foreign key constraint') !== false) {
        $pesan = "Pesanan #$id tidak dapat dihapus karena masih memiliki data detail item atau riwayat pembayaran (aturan ON DELETE RESTRICT). Hapus item detailnya terlebih dahulu.";
    } else {
        $pesan = "Gagal menghapus pesanan: " . $err;
    }
    header("Location: index.php?status=gagal&pesan=" . urlencode($pesan));
}
exit;