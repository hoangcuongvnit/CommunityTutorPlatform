import type { Metadata } from 'next';
import { Be_Vietnam_Pro } from 'next/font/google';
import './globals.css';

const beVietnam = Be_Vietnam_Pro({
  subsets: ['vietnamese', 'latin'],
  weight: ['400', '500', '600', '700', '800'],
  variable: '--font-be-vietnam-pro',
  display: 'swap',
});

export const metadata: Metadata = {
  title: 'TutorMatch — Kết nối gia sư cộng đồng',
  description: 'Tìm gia sư phù hợp nhất với bạn. Nhanh chóng, riêng tư và hoàn toàn miễn phí.',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="vi" className={beVietnam.variable}>
      <body className="antialiased font-sans bg-slate-50">{children}</body>
    </html>
  );
}
