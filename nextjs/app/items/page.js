import Link from "next/link";

export const dynamic = "force-dynamic";

const API_URL = process.env.API_URL || "http://postgrest:3000";

async function fetchItems() {
  try {
    const res = await fetch(`${API_URL}/items`, {
      headers: { Accept: "application/json" },
      cache: "no-store",
      signal: AbortSignal.timeout(5000),
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return { rows: await res.json(), error: null };
  } catch (e) {
    return { rows: [], error: e.message };
  }
}

export default async function ItemsPage() {
  const { rows, error } = await fetchItems();
  const status = error ? "error" : "ok";

  return (
    <div style={{ fontFamily: "sans-serif", padding: 40, background: "#f0f4f8", minHeight: "100vh" }}>
      <h1 style={{ color: "#0070f3" }}>▲ Next.js — Items (status: {status})</h1>
      <p>Source: <code>{API_URL}/items</code></p>
      {error && <p style={{ color: "red" }}><strong>Error:</strong> {error}</p>}
      <table style={{
        borderCollapse: "collapse", width: "100%", maxWidth: 900,
        background: "white", borderRadius: 8, overflow: "hidden",
        boxShadow: "0 2px 8px rgba(0,0,0,0.1)"
      }}>
        <thead>
          <tr>
            {["ID", "Name", "Description", "Price", "Created"].map((h) => (
              <th key={h} style={{
                padding: "10px 14px", textAlign: "left", background: "#0070f3",
                color: "white", borderBottom: "1px solid #e2e8f0"
              }}>{h}</th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.length === 0 ? (
            <tr><td colSpan={5} style={{ padding: "10px 14px" }}>No data</td></tr>
          ) : rows.map((r) => (
            <tr key={r.id}>
              <td style={cellStyle}>{r.id}</td>
              <td style={cellStyle}>{r.name}</td>
              <td style={cellStyle}>{r.description}</td>
              <td style={cellStyle}>{r.price}</td>
              <td style={cellStyle}>{r.created_at}</td>
            </tr>
          ))}
        </tbody>
      </table>
      <p><Link href="/" style={{ color: "#0070f3" }}>← Back</Link></p>
    </div>
  );
}

const cellStyle = { padding: "10px 14px", borderBottom: "1px solid #e2e8f0" };
