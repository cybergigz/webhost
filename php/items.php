<?php
$api_url = getenv("API_URL") ?: "http://postgrest:3000";

$rows = [];
$error = null;
$status = "error";

$ch = curl_init("$api_url/items");
curl_setopt_array($ch, [
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_TIMEOUT => 5,
    CURLOPT_HTTPHEADER => ["Accept: application/json"],
]);
$response = curl_exec($ch);
$http_code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$curl_err = curl_error($ch);
curl_close($ch);

if ($response !== false && $http_code === 200) {
    $rows = json_decode($response, true) ?: [];
    $status = "ok";
} else {
    $error = $curl_err ?: "HTTP $http_code";
}
?>
<!DOCTYPE html>
<html>
<head>
  <title>PHP — Items</title>
  <style>
    body { font-family: sans-serif; padding: 40px; background: #f0f4f8; }
    h1 { color: #8892bf; }
    table { border-collapse: collapse; width: 100%; max-width: 900px; background: white;
            border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
    th, td { padding: 10px 14px; text-align: left; border-bottom: 1px solid #e2e8f0; }
    th { background: #8892bf; color: white; }
    tr:last-child td { border-bottom: none; }
    a { color: #8892bf; }
    .err { color: red; }
  </style>
</head>
<body>
  <h1>🐘 PHP — Items (status: <?= htmlspecialchars($status) ?>)</h1>
  <p>Source: <code><?= htmlspecialchars("$api_url/items") ?></code></p>
  <?php if ($error): ?>
    <p class="err"><strong>Error:</strong> <?= htmlspecialchars($error) ?></p>
  <?php endif; ?>
  <table>
    <thead><tr><th>ID</th><th>Name</th><th>Description</th><th>Price</th><th>Created</th></tr></thead>
    <tbody>
      <?php if (empty($rows)): ?>
        <tr><td colspan="5">No data</td></tr>
      <?php else: foreach ($rows as $r): ?>
        <tr>
          <td><?= htmlspecialchars($r["id"] ?? "") ?></td>
          <td><?= htmlspecialchars($r["name"] ?? "") ?></td>
          <td><?= htmlspecialchars($r["description"] ?? "") ?></td>
          <td><?= htmlspecialchars($r["price"] ?? "") ?></td>
          <td><?= htmlspecialchars($r["created_at"] ?? "") ?></td>
        </tr>
      <?php endforeach; endif; ?>
    </tbody>
  </table>
  <p><a href="/">← Back</a></p>
</body>
</html>
