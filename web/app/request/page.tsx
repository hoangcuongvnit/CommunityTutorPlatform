import type { Metadata } from 'next';
import Link from 'next/link';
import RequestForm from '@/components/request/RequestForm';

export const metadata: Metadata = {
  title: 'Tìm Gia Sư — TutorMatch',
  description: 'Gửi yêu cầu học của bạn. Hệ thống AI sẽ tìm 3 gia sư phù hợp nhất cho bạn.',
};

export default function RequestPage() {
  return (
    <main className="min-h-screen bg-gradient-to-br from-blue-50 via-white to-indigo-50">
      {/* Nav */}
      <header className="border-b border-white/60 bg-white/70 backdrop-blur-sm sticky top-0 z-10">
        <div className="container mx-auto px-4 max-w-5xl h-14 flex items-center justify-between">
          <Link href="/" className="flex items-center gap-2">
            <div className="w-8 h-8 bg-blue-600 rounded-lg flex items-center justify-center">
              <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" className="w-4 h-4 text-white">
                <path d="M22 10v6M2 10l10-5 10 5-10 5z" />
                <path d="M6 12v5c3 3 9 3 12 0v-5" />
              </svg>
            </div>
            <span className="font-bold text-gray-900 text-lg">TutorMatch</span>
          </Link>
          <span className="text-sm text-gray-500">Gửi yêu cầu</span>
        </div>
      </header>

      <div className="container mx-auto px-4 py-10 max-w-xl">
        {/* Header */}
        <div className="text-center mb-8 animate-fade-in">
          <div className="inline-flex items-center justify-center w-14 h-14 bg-blue-600 rounded-2xl mb-4 shadow-lg shadow-blue-200">
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              className="w-7 h-7 text-white"
            >
              <path d="M22 10v6M2 10l10-5 10 5-10 5z" />
              <path d="M6 12v5c3 3 9 3 12 0v-5" />
            </svg>
          </div>
          <h1 className="text-3xl font-extrabold text-gray-900">Tìm Gia Sư Phù Hợp</h1>
          <p className="mt-2 text-gray-500 max-w-sm mx-auto text-sm">
            Mô tả yêu cầu của bạn. AI sẽ kín đáo kết nối bạn với 
            <strong className="text-gray-700">3 gia sư phù hợp nhất</strong> — không cần dưyệt danh sách, không spam.
          </p>
        </div>

        {/* Privacy Badge */}
        <div className="flex items-center gap-2 bg-green-50 border border-green-200 rounded-xl px-4 py-3 mb-6 text-sm text-green-700 animate-fade-in">
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="w-4 h-4 shrink-0">
            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
          </svg>
          <span>
            <strong>100% Bảo mật.</strong>{' '}
            Thông tin của bạn không bao giờ được tiết lộ cho đến khi bạn chọn gia sư.
          </span>
        </div>

        {/* Multi-step Form */}
        <RequestForm />
      </div>
    </main>
  );
}
