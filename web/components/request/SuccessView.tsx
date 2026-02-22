interface Props {
  requestId: string;
}

export default function SuccessView({ requestId }: Props) {
  return (
    <div className="bg-white rounded-2xl shadow-sm border border-gray-200 p-8 text-center animate-fade-in">
      {/* Icon */}
      <div className="inline-flex items-center justify-center w-20 h-20 bg-green-100 rounded-full mb-5">
        <svg
          xmlns="http://www.w3.org/2000/svg"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2.5"
          className="w-10 h-10 text-green-600"
        >
          <polyline points="20 6 9 17 4 12" />
        </svg>
      </div>

      <h2 className="text-2xl font-bold text-gray-900">Yêu cầu đã được gửi!</h2>
      <p className="mt-2 text-gray-500 text-sm">
        Hệ thống AI đang tìm kiếm và kết nối bạn với những gia sư phù hợp nhất.
      </p>

      {/* Request ID */}
      <div className="mt-6 p-3 bg-gray-50 rounded-xl border border-gray-200 inline-block">
        <p className="text-xs text-gray-400 mb-0.5">Mã yêu cầu của bạn</p>
        <code className="text-sm font-mono text-gray-700 break-all">
          {requestId}
        </code>
      </div>

      <div className="mt-6 space-y-3 text-sm text-left bg-blue-50 rounded-xl border border-blue-100 p-4">
        <p className="font-semibold text-blue-800">Các bước tiếp theo:</p>
        <div className="space-y-2 text-blue-700">
          <div className="flex items-start gap-2">
            <span className="font-bold shrink-0">1.</span>
            <span>Gia sư phù hợp sẽ nhận được lời mời kết nối (không có thông tin cá nhân của bạn).</span>
          </div>
          <div className="flex items-start gap-2">
            <span className="font-bold shrink-0">2.</span>
            <span>Bạn xem hồ sơ của những gia sư đã chấp nhận và chọn người phù hợp.</span>
          </div>
          <div className="flex items-start gap-2">
            <span className="font-bold shrink-0">3.</span>
            <span>Chỉ sau khi bạn xác nhận, thông tin liên lạc mới được trao đổi.</span>
          </div>
        </div>
      </div>

      <button
        type="button"
        onClick={() => window.location.reload()}
        className="mt-8 px-6 py-2.5 text-sm font-medium text-blue-600 border border-blue-300 rounded-lg hover:bg-blue-50 transition-colors"
      >
        Gửi yêu cầu mới
      </button>
    </div>
  );
}
