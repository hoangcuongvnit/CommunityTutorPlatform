import { UseFormReturn } from 'react-hook-form';
import { TutorRequestInput, TUTORING_MODES } from '@/lib/validations';

interface Props {
  form: UseFormReturn<TutorRequestInput>;
}

export default function LocationStep({ form }: Props) {
  const {
    register,
    watch,
    setValue,
    formState: { errors },
  } = form;

  const selectedMode = watch('mode');

  return (
    <div className="space-y-5">
      <div>
        <h2 className="text-lg font-semibold text-gray-900">
          Bạn ở đâu?
        </h2>
        <p className="text-sm text-gray-500 mt-1">
          Chúng tôi dùng thông tin này để tìm gia sư gần bạn. Chỉ cần quận/huyện là bắt buộc.
        </p>
      </div>

      {/* District */}
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1.5">
          Quận/Huyện <span className="text-red-500">*</span>
        </label>
        <input
          {...register('district')}
          type="text"
          placeholder="VD: Quận Bình Thạnh, TP.HCM"
          className={`w-full px-3 py-2.5 border rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-blue-500 transition
            ${errors.district ? 'border-red-400 bg-red-50' : 'border-gray-300'}`}
        />
        {errors.district && (
          <p className="mt-1 text-xs text-red-600">{errors.district.message}</p>
        )}
      </div>

      {/* Ward (optional) */}
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1.5">
          Phường/Xã{' '}
          <span className="text-gray-400 font-normal">(không bắt buộc)</span>
        </label>
        <input
          {...register('ward')}
          type="text"
          placeholder="VD: Phường 12"
          className="w-full px-3 py-2.5 border border-gray-300 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-blue-500 transition"
        />
      </div>

      {/* Tutoring Mode */}
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-2">
          Hình thức học <span className="text-red-500">*</span>
        </label>
        <div className="grid grid-cols-3 gap-3">
          {TUTORING_MODES.map(({ value, label }) => (
            <button
              key={value}
              type="button"
              onClick={() => setValue('mode', value, { shouldValidate: true })}
              className={`py-2.5 px-3 text-sm font-medium rounded-lg border transition-all
                ${selectedMode === value
                  ? 'bg-blue-600 text-white border-blue-600 shadow-md shadow-blue-200'
                  : 'bg-white text-gray-600 border-gray-300 hover:border-blue-400'
                }`}
            >
              {label}
            </button>
          ))}
        </div>
        {errors.mode && (
          <p className="mt-1 text-xs text-red-600">{errors.mode.message}</p>
        )}
      </div>

      {/* Budget */}
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1.5">
          Học phí mong muốn (VND/giờ){' '}
          <span className="text-gray-400 font-normal">(không bắt buộc)</span>
        </label>
        <div className="relative">
          <input
            {...register('budget', { valueAsNumber: true })}
            type="number"
            min={0}
            step={10000}
            placeholder="VD: 200.000"
            className="w-full pl-3 pr-16 py-2.5 border border-gray-300 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-blue-500 transition"
          />
          <span className="absolute right-3 top-1/2 -translate-y-1/2 text-xs text-gray-400">
            VND/giờ
          </span>
        </div>
        {errors.budget && (
          <p className="mt-1 text-xs text-red-600">{errors.budget.message}</p>
        )}
      </div>
    </div>
  );
}
