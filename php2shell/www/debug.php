<?php
/**
 * LAB ONLY - recon endpoint untuk tool php2shell.
 * Format output diparse regex di _exploit_recon().
 */
$sp = session_save_path() ?: sys_get_temp_dir();
$w  = (is_dir($sp) && is_writable($sp)) ? 'YES' : 'NO';
header('Content-Type: text/plain; charset=utf-8');
echo 'PHP: ' . PHP_VERSION . "\n";
echo 'upload_progress.enabled: ' . (string)ini_get('session.upload_progress.enabled') . "\n";
echo 'upload_progress.cleanup: ' . (string)ini_get('session.upload_progress.cleanup') . "\n";
echo 'save_path: ' . $sp . "\n";
echo 'Session dir writable: ' . $w . "\n";
