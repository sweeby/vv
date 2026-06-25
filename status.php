<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Cache-Control: no-store');

$ip = isset($_GET['ip']) ? $_GET['ip'] : '185.229.35.13';
$port = isset($_GET['port']) ? intval($_GET['port']) : 30120;

$url = "http://{$ip}:{$port}/dynamic.json";
$ctx = stream_context_create(['http' => ['timeout' => 6, 'header' => "User-Agent: AmsterdamRP-Status/1.0\r\n"]]);
$raw = @file_get_contents($url, false, $ctx);

if ($raw === false) {
    echo json_encode(['online' => false, 'clients' => 0, 'max' => 128]);
    exit;
}

$data = json_decode($raw, true);
echo json_encode([
    'online' => true,
    'clients' => intval($data['clients'] ?? 0),
    'max' => intval($data['sv_maxclients'] ?? 128),
    'hostname' => $data['hostname'] ?? '',
]);
