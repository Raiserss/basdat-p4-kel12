<?php
require_once '../config/db.php';

$id_pesanan       = $_GET['id_pesanan'] ?? '';
$id_menu          = $_GET['id_menu'] ?? '';
$redirect_pesanan = (isset($_GET['redirect_pesanan']) && is_numeric($_GET['redirect_pesanan'])) ? (int)$_GET['redirect_pesanan'] : '';

if (!is_numeric($id_pesanan) || !is_numeric($id_menu)) {
    header("Location: index.php?status=gagal&pesan=" . urlencode("Parameter item pesanan tidak valid."));
    exit;
}

$res = @pg_query_params(
    $conn,
    "DELETE FROM detail_pesanan WHERE id_pesanan = $1 AND id_menu = $2",
    [$id_pesanan, $id_menu]
);

$redirect_param = ($redirect_pesanan !== '') ? "&id_pesanan=$redirect_pesanan" : "";

if ($res) {
    header("Location: index.php?status=sukses&pesan=" . urlencode("Item menu berhasil dihapus dari Pesanan #$id_pesanan.") . $redirect_param);
} else {
    header("Location: index.php?status=gagal&pesan=" . urlencode("Gagal menghapus item: " . pg_last_error($conn)) . $redirect_param);
}
exit;