import os from "os";
import Link from "next/link";

export const dynamic = "force-dynamic";

export default function StatusPage() {
  const info = {
    service: "Next.js",
    port: 8003,
    node_version: process.version,
    platform: process.platform,
    arch: process.arch,
    hostname: os.hostname(),
    cpu_count: os.cpus().length,
    cpu_model: os.cpus()[0]?.model ?? "unknown",
    total_memory: (os.totalmem() / 1024 / 1024).toFixed(0) + " MB",
    free_memory: (os.freemem() / 1024 / 1024).toFixed(0) + " MB",
    uptime: os.uptime().toFixed(0) + " s",
    timestamp: new Date().toISOString(),
  };

  const envVars = Object.entries(process.env)
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([k, v]) => `${k}=${v}`)
    .join("\n");

  const rows = Object.entries(info).map(([k, v]) => ({
    label: k.replace(/_/g, " ").replace(/\b\w/g, (c) => c.toUpperCase()),
    value: String(v),
  }));

  return (
    <div style={{ fontFamily: "sans-serif", padding: "40px", background: "#f0f4f8", minHeight: "100vh" }}>
      <h1 style={{ color: "#0070f3" }}>▲ Next.js — System Status</h1>
      <table style={{
        borderCollapse: "collapse", width: "100%", maxWidth: 800,
        background: "white", borderRadius: 8, overflow: "hidden",
        boxShadow: "0 2px 8px rgba(0,0,0,0.1)"
      }}>
        <tbody>
          {rows.map(({ label, value }) => (
            <tr key={label}>
              <th style={{
                padding: "12px 16px", textAlign: "left", background: "#0070f3",
                color: "white", width: 220, borderBottom: "1px solid #e2e8f0"
              }}>{label}</th>
              <td style={{ padding: "12px 16px", borderBottom: "1px solid #e2e8f0" }}>{value}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <h2>Environment Variables</h2>
      <pre style={{
        background: "#1e1e1e", color: "#d4d4d4", padding: 16, borderRadius: 8,
        fontSize: 13, maxHeight: 300, overflowY: "auto",
        whiteSpace: "pre-wrap", wordBreak: "break-all", maxWidth: 800
      }}>{envVars}</pre>

      <p><Link href="/" style={{ color: "#0070f3" }}>← Back</Link></p>
    </div>
  );
}
