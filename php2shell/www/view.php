<?php
/**
 * LAB ONLY - endpoint LFI (CWE-98) + penerima multipart RFC1867.
 *
 * Dua peran dalam satu file (tidak ada file/form upload terpisah):
 *  - POST multipart : PHP memproses PHP_SESSION_UPLOAD_PROGRESS pada saat
 *                     parse body, menulis payload ke file session. Script
 *                     ini hanya mengembalikan 200.
 *  - GET ?file=     : include path sembarang -> eksekusi payload PHP di
 *                     session file -> RCE (id, whoami, dll).
 */
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    header('Content-Type: text/plain; charset=utf-8');
    echo "ok";
    exit;
}
if (!isset($_GET['file']) || $_GET['file'] === '') {
    http_response_code(400);
    echo "missing file param";
    exit;
}
$file = $_GET['file'];
// TANPA whitelist/realpath check -> sengaja rentan (LAB ONLY)
if (!is_readable($file)) {
    http_response_code(404);
    echo "unreadable";
    exit;
}
// include (bukan readfile) agar kode PHP di session file dieksekusi
include $file;
