export default function Home() {
  return (
    <main style={{ fontFamily: "monospace", padding: 32 }}>
      <h1>React2Shell LAB</h1>
      <p>
        Target uji CVE-2025-55182. Next.js 15.5.6 / React 19.2.0 (belum di-patch).
        Hanya untuk pembelajaran di lingkungan terisolasi.
      </p>
      <p>Endpoint Server Action aktif: kirim request RSC ke <code>/</code>.</p>
    </main>
  );
}
