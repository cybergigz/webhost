<?php
$info = [
    "service"      => "PHP Apache",
    "port"         => 8002,
    "php_version"  => phpversion(),
    "os"           => PHP_OS_FAMILY . " " . php_uname("r"),
    "hostname"     => gethostname(),
    "server_soft"  => $_SERVER["SERVER_SOFTWARE"] ?? "unknown",
    "timestamp"    => gmdate("Y-m-d\TH:i:s\Z"),
    "memory_limit" => ini_get("memory_limit"),
    "extensions"   => implode(", ", get_loaded_extensions()),
];
?>
<!DOCTYPE html>
<html>
<head>
  <title>PHP Status</title>
  <style>
    body { font-family: sans-serif; padding: 40px; background: #f0f4f8; }
    h1 { color: #8892bf; }
    table { border-collapse: collapse; width: 100%; max-width: 800px; background: white;
            border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
    th, td { padding: 12px 16px; text-align: left; border-bottom: 1px solid #e2e8f0; }
    th { background: #8892bf; color: white; width: 200px; }
    tr:last-child td { border-bottom: none; }
    .ext-block { background: #1e1e1e; color: #d4d4d4; padding: 16px; border-radius: 8px;
                 font-size: 13px; max-height: 200px; overflow-y: auto;
                 white-space: pre-wrap; word-break: break-all; margin-top: 24px; max-width: 800px; }
    a { color: #8892bf; }
  </style>
</head>
<body>
  <h1>🐘 PHP Apache — System Status</h1>
  <table>
    <?php foreach ($info as $key => $val): ?>
      <?php if ($key !== "extensions"): ?>
        <tr>
          <th><?= htmlspecialchars(ucwords(str_replace("_", " ", $key))) ?></th>
          <td><?= htmlspecialchars($val) ?></td>
        </tr>
      <?php endif; ?>
    <?php endforeach; ?>
  </table>

  <h2>Loaded Extensions</h2>
  <div class="ext-block"><?= htmlspecialchars($info["extensions"]) ?></div>

  <h2>Environment Variables</h2>
  <div class="ext-block"><?php
    foreach ($_SERVER as $k => $v) {
        if (is_string($v)) echo htmlspecialchars("$k=$v") . "\n";
    }
  ?></div>

  <p><a href="/">← Back</a></p>
</body>
</html>
