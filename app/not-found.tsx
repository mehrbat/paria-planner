import Link from "next/link";

export default function NotFound() {
  return (
    <div className="page">
      <section className="not-found">
        <h1>صفحه پیدا نشد</h1>
        <Link href="/">بازگشت به داشبورد</Link>
      </section>
    </div>
  );
}
