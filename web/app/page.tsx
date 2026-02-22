import type { Metadata } from 'next';
import Link from 'next/link';

export const metadata: Metadata = {
  title: 'TutorMatch — Kết nối gia sư cộng đồng',
};

export default function HomePage() {
  return (
    <main className="min-h-screen bg-gradient-to-br from-blue-50 via-white to-indigo-50">
      {/* Nav */}
      <header className="border-b border-white/60 bg-white/70 backdrop-blur-sm sticky top-0 z-10">
        <div className="container mx-auto px-4 max-w-5xl h-14 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 bg-blue-600 rounded-lg flex items-center justify-center">
              <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" className="w-4 h-4 text-white">
                <path d="M22 10v6M2 10l10-5 10 5-10 5z" />
                <path d="M6 12v5c3 3 9 3 12 0v-5" />
              </svg>
            </div>
            <span className="font-bold text-gray-900 text-lg">TutorMatch</span>
          </div>
          <Link
            href="/request"
            className="px-4 py-2 bg-blue-600 text-white text-sm font-semibold rounded-lg hover:bg-blue-700 transition-colors"
          >
            Tìm gia sư
          </Link>
        </div>
      </header>

      {/* Hero */}
      <section className="container mx-auto px-4 max-w-4xl pt-20 pb-16 text-center animate-fade-in-slow">
        <div className="inline-flex items-center gap-2 bg-blue-100 text-blue-700 text-xs font-semibold px-3 py-1.5 rounded-full mb-6">
          <span className="w-1.5 h-1.5 rounded-full bg-blue-500 animate-pulse" />
          Nền tảng gia sư cộng đồng
        </div>

        <h1 className="text-4xl sm:text-5xl font-extrabold text-gray-900 leading-tight mb-5">
          Tìm gia sư phù hợp{' '}
          <span className="text-blue-600">trong vài phút</span>
        </h1>
        <p className="text-lg text-gray-500 max-w-2xl mx-auto mb-8">
          Chỉ cần mô tả nhu cầu, hệ thống AI sẽ tự động kết nối bạn với 3 gia sư
          phù hợp nhất — <strong className="text-gray-700">riêng tư, miễn phí, không spam</strong>.
        </p>

        <div className="flex flex-col sm:flex-row items-center justify-center gap-3">
          <Link
            href="/request"
            className="w-full sm:w-auto px-8 py-3.5 bg-blue-600 text-white font-semibold rounded-xl hover:bg-blue-700 active:scale-95 transition-all shadow-lg shadow-blue-200"
          >
            Gửi yêu cầu ngay →
          </Link>
          <a
            href="#how-it-works"
            className="w-full sm:w-auto px-8 py-3.5 text-gray-600 font-medium rounded-xl border border-gray-200 hover:bg-gray-50 transition-colors"
          >
            Tìm hiểu thêm
          </a>
        </div>
      </section>

      {/* Stats */}
      <section className="container mx-auto px-4 max-w-3xl pb-16">
        <div className="grid grid-cols-3 gap-4">
          {[
            { value: '500+', label: 'Gia sư đã xác minh' },
            { value: '1,200+', label: 'Học sinh được kết nối' },
            { value: '4.9★', label: 'Đánh giá trung bình' },
          ].map(({ value, label }) => (
            <div key={label} className="bg-white rounded-2xl p-5 text-center border border-gray-100 shadow-sm">
              <p className="text-2xl font-bold text-blue-600">{value}</p>
              <p className="text-xs text-gray-500 mt-1">{label}</p>
            </div>
          ))}
        </div>
      </section>

      {/* How it works */}
      <section id="how-it-works" className="container mx-auto px-4 max-w-4xl pb-20">
        <h2 className="text-2xl font-bold text-center text-gray-900 mb-10">Cách hoạt động</h2>
        <div className="grid sm:grid-cols-3 gap-6">
          {[
            {
              step: '01',
              icon: (
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="w-6 h-6">
                  <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
                  <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
                </svg>
              ),
              title: 'Điền yêu cầu',
              desc: 'Mô tả môn học, lớp, địa điểm và ngân sách. Chỉ mất 2 phút.',
            },
            {
              step: '02',
              icon: (
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="w-6 h-6">
                  <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
                </svg>
              ),
              title: 'AI kết nối',
              desc: 'Hệ thống tự động tìm và mời 3 gia sư phù hợp nhất với yêu cầu của bạn.',
            },
            {
              step: '03',
              icon: (
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="w-6 h-6">
                  <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" />
                  <polyline points="22 4 12 14.01 9 11.01" />
                </svg>
              ),
              title: 'Chọn & học',
              desc: 'Xem hồ sơ gia sư đã chấp nhận lời mời, chọn người phù hợp và bắt đầu học.',
            },
          ].map(({ step, icon, title, desc }) => (
            <div key={step} className="bg-white rounded-2xl p-6 border border-gray-100 shadow-sm">
              <div className="flex items-center gap-3 mb-3">
                <span className="text-xs font-bold text-blue-400 bg-blue-50 rounded-full px-2 py-0.5">{step}</span>
                <div className="text-blue-600">{icon}</div>
              </div>
              <h3 className="font-semibold text-gray-900 mb-1">{title}</h3>
              <p className="text-sm text-gray-500">{desc}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Privacy Banner */}
      <section className="container mx-auto px-4 max-w-3xl pb-20">
        <div className="bg-gradient-to-r from-green-50 to-emerald-50 border border-green-200 rounded-2xl p-6 flex gap-4">
          <div className="shrink-0 w-10 h-10 bg-green-100 rounded-xl flex items-center justify-center text-green-600">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="w-5 h-5">
              <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
            </svg>
          </div>
          <div>
            <p className="font-semibold text-green-800 mb-1">Bảo mật tuyệt đối</p>
            <p className="text-sm text-green-700">
              Thông tin cá nhân của bạn <strong>không bao giờ được chia sẻ</strong> với gia sư
              cho đến khi bạn đồng ý. Hệ thống sử dụng định danh ẩn danh để bảo vệ quyền riêng tư.
            </p>
          </div>
        </div>
      </section>

      {/* CTA */}
      <section className="container mx-auto px-4 max-w-2xl pb-20 text-center">
        <div className="bg-blue-600 rounded-3xl p-10 text-white">
          <h2 className="text-2xl font-bold mb-2">Sẵn sàng tìm gia sư?</h2>
          <p className="text-blue-100 mb-6 text-sm">Miễn phí, nhanh chóng và riêng tư.</p>
          <Link
            href="/request"
            className="inline-block px-8 py-3.5 bg-white text-blue-700 font-semibold rounded-xl hover:bg-blue-50 active:scale-95 transition-all"
          >
            Bắt đầu ngay →
          </Link>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-gray-100 py-6 text-center text-xs text-gray-400">
        © {new Date().getFullYear()} TutorMatch. Kết nối gia sư cộng đồng.
      </footer>
    </main>
  );
}
