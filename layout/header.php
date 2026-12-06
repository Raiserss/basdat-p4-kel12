<?php
$base_url = '/rasabihan_crud';
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Katering RASABIHAN - Sistem Pemesanan</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            background-color: #f7f7f7;
            color: #222;
        }
        .navbar {
            background-color: #2c3e50;
            padding: 14px 32px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .navbar .brand {
            color: #fff;
            font-weight: bold;
            font-size: 18px;
            text-decoration: none;
        }
        .navbar .nav-links a {
            color: #ecf0f1;
            text-decoration: none;
            margin-left: 20px;
            font-size: 14px;
        }
        .navbar .nav-links a:hover {
            text-decoration: underline;
        }
        .container {
            max-width: 1100px;
            margin: 28px auto;
            background: #fff;
            padding: 24px 28px;
            border: 1px solid #ddd;
            border-radius: 6px;
        }
        h1, h2 {
            margin-top: 0;
            color: #2c3e50;
        }
        table {
            border-collapse: collapse;
            width: 100%;
            margin-top: 14px;
            font-size: 14px;
        }
        th, td {
            border: 1px solid #bbb;
            padding: 9px 10px;
            text-align: left;
        }
        th {
            background-color: #eee;
        }
        .btn {
            display: inline-block;
            padding: 7px 13px;
            font-size: 13px;
            text-decoration: none;
            border-radius: 4px;
            border: none;
            cursor: pointer;
        }
        .btn-primary { background-color: #2980b9; color: #fff; }
        .btn-warning { background-color: #f39c12; color: #fff; }
        .btn-danger  { background-color: #c0392b; color: #fff; }
        .btn-secondary { background-color: #7f8c8d; color: #fff; }
        .form-group {
            margin-bottom: 14px;
        }
        .form-group label {
            display: block;
            font-weight: bold;
            margin-bottom: 5px;
            font-size: 14px;
        }
        .form-group input, .form-group select, .form-group textarea {
            width: 100%;
            max-width: 480px;
            padding: 8px;
            border: 1px solid #bbb;
            border-radius: 4px;
            font-size: 14px;
            box-sizing: border-box;
        }
        .alert-success {
            padding: 10px 14px;
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
            border-radius: 4px;
            margin-bottom: 16px;
        }
        .alert-error {
            padding: 10px 14px;
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
            border-radius: 4px;
            margin-bottom: 16px;
        }
    </style>
</head>
<body>
<div class="navbar">
    <a href="<?= $base_url ?>/index.php" class="brand">Katering RASABIHAN</a>
    <div class="nav-links">
        <a href="/rasabihan_crud/index.php">Beranda</a>
        <a href="/rasabihan_crud/pelanggan/index.php">Data Pelanggan</a>
        <a href="/rasabihan_crud/pesanan/index.php">Data Pesanan</a>
        <a href="/rasabihan_crud/detail_pesanan/index.php">Detail Item Pesanan</a>
    </div>
</div>
<div class="container">