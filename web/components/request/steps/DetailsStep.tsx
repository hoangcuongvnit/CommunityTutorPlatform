import { UseFormReturn } from 'react-hook-form';
import { TutorRequestInput } from '@/lib/validations';

interface Props {
  form: UseFormReturn<TutorRequestInput>;
}

export default function DetailsStep({ form }: Props) {
  const {
    register,
    watch,
    formState: { errors },
  } = form;

  const requirements = watch('requirements') ?? '';
  const MAX_CHARS = 1000;

  return (
    <div className="space-y-5">
      <div>
        <h2 className="text-lg font-semibold text-gray-900">
          Mô tả yêu cầu học của bạn
        </h2>
        <p className="text-sm text-gray-500 mt-1">
          Càng chi tiết, AI càng kết nối bạn với gia sư phù hợp hơn.
        </p>
      </div>

      {/* Requirements textarea */}
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1.5">
          Yêu cầu của bạn <span className="text-red-500">*</span>
        </label>
        <textarea
          {...register('requirements')}
          rows={6}
          maxLength={MAX_CHARS}
          placeholder={`Ví dụ:
• "Con em đang học lớp 10, yếu môn Hóa Học, đặc biệt là phần dùng dịch Hóa."
• "Cần gia sư kiên nhẫn, giải thích từ đầu, không học tật kiến thức."
• "Nhừ học cuối tuần, mỗi buổi 90 phút."`}
          className={`w-full px-3 py-2.5 border rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-blue-500 transition resize-none
            ${errors.requirements ? 'border-red-400 bg-red-50' : 'border-gray-300'}`}
        />
        <div className="flex justify-between items-center mt-1">
          {errors.requirements ? (
            <p className="text-xs text-red-600">{errors.requirements.message}</p>
          ) : (
            <span />
          )}
          <span
            className={`text-xs ${
              requirements.length > MAX_CHARS * 0.9
                ? 'text-orange-500'
                : 'text-gray-400'
            }`}
          >
            {requirements.length}/{MAX_CHARS}
          </span>
        </div>
      </div>

      {/* What happens next */}
      <div className="p-4 bg-blue-50 rounded-xl border border-blue-100 text-sm text-blue-700 space-y-1.5">
        <p className="font-semibold">✅ Chuyện gì sẽ xảy ra tiếp theo?</p>
        <ol className="list-decimal list-inside space-y-1 text-blue-600">
          <li>Hệ thống kín đáo tìm 3 gia sư phù hợp nhất cho bạn.</li>
          <li>Gia sư nhận lời mời (không có thông tin cá nhân của bạn).</li>
          <li>Bạn xem hồ sơ và chọn gia sư yêu thích.</li>
          <li>Chỉ khi đó thông tin liên lạc mới được trao đổi.</li>
        </ol>
      </div>
    </div>
  );
}
