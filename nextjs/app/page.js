import Link from "next/link";

export default function Home() {
  return (
    <main style={{ fontFamily: "sans-serif", textAlign: "center", padding: "60px" }}>
      <h1>Next.js App</h1>
      <p>Running on port <strong>8003</strong></p>
      <p>
        <Link href="/status">View System Status</Link> |{" "}
        <Link href="/items">Items (via PostgREST)</Link>
      </p>
    </main>
  );
}
