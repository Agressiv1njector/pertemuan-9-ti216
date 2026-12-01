<?php
/**
 * LAB ONLY - modul cve109619: baca sentinel hasil __wakeup()/__destruct().
 */
$marker = preg_replace('/[^a-zA-Z0-9]/', '', $_GET['marker'] ?? '');
$dir    = sys_get_temp_dir();
$wlog   = $dir . '/p2s_' . $marker . '_wakeup.log';
$dlog   = $dir . '/p2s_' . $marker . '_destruct.log';
$wakeup = is_readable($wlog) ? file_get_contents($wlog) : '';
$destr  = is_readable($dlog) ? file_get_contents($dlog) : '';

header('Content-Type: application/json');
echo json_encode([
    'wakeup_fired'   => $wakeup !== '',
    'destruct_fired' => $destr !== '',
    'wakeup_log'     => $wakeup,
    'destruct_log'   => $destr,
]);
