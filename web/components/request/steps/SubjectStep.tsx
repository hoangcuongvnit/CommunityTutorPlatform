import { UseFormReturn } from 'react-hook-form';
import { TutorRequestInput, SUBJECTS, GRADES } from '@/lib/validations';

interface Props {
  form: UseFormReturn<TutorRequestInput>;
}

export default function SubjectStep({ form }: Props) {
  const {
    register,
    formState: { errors },
  } = form;

  return (
    <div className="space-y-5">
      <div>
        <h2 className="text-lg font-semibold text-gray-900">
          Bạn cần học môn gì?
        </h2>
        <p className="text-sm text-gray-500 mt-1">
          Chọn môn học chính và cấp lớp bạn muốn học.
        </p>
      </div>

      {/* Subject */}
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1.5">
          Môn học <span className="text-red-500">*</span>
        </label>
        <select
          {...register('subject')}
          className={`w-full px-3 py-2.5 border rounded-lg text-sm bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 transition
            ${errors.subject ? 'border-red-400 bg-red-50' : 'border-gray-300'}`}
        >
          <option value="">Chọn môn học…</option>
          {SUBJECTS.map((s) => (
            <option key={s} value={s}>
              {s}
            </option>
          ))}
        </select>
        {errors.subject && (
          <p className="mt-1 text-xs text-red-600">{errors.subject.message}</p>
        )}
      </div>

      {/* Grade */}
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1.5">
          Cấp lớp <span className="text-red-500">*</span>
        </label>
        <select
          {...register('grade')}
          className={`w-full px-3 py-2.5 border rounded-lg text-sm bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 transition
            ${errors.grade ? 'border-red-400 bg-red-50' : 'border-gray-300'}`}
        >
          <option value="">Chọn cấp lớp…</option>
          {GRADES.map((g) => (
            <option key={g} value={g}>
              {g}
            </option>
          ))}
        </select>
        {errors.grade && (
          <p className="mt-1 text-xs text-red-600">{errors.grade.message}</p>
        )}
      </div>
    </div>
  );
}
