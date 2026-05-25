<!DOCTYPE html>
<html>
<head><title>PHP App</title></head>
<body style="font-family:sans-serif;text-align:center;padding:60px">
    <h1>PHP App</h1>
    <p>PHP version: <strong><?= htmlspecialchars(phpversion()) ?></strong></p>
    <p>Running on port <strong>8002</strong></p>
    <p>
      <a href="/status.php">View System Status</a> |
      <a href="/items.php">Items (via PostgREST)</a>
    </p>
</body>
</html>
