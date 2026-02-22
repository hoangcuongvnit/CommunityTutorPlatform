import { z } from 'zod';

// ── Step 1: Subject ──────────────────────────────────────────
export const subjectStepSchema = z.object({
  subject: z
    .string()
    .min(1, 'Vui lòng chọn môn học.')
    .max(100, 'Tên môn học quá dài.'),
  grade: z
    .string()
    .min(1, 'Vui lòng chọn cấp lớp.')
    .max(50, 'Cấp lớp quá dài.'),
});

// ── Step 2: Location & Budget ────────────────────────────────
export const locationStepSchema = z.object({
  district: z
    .string()
    .min(1, 'Vui lòng nhập quận/huyện của bạn.')
    .max(100, 'Tên quận/huyện quá dài.'),
  ward: z.string().max(100, 'Tên phường/xã quá dài.').optional(),
  mode: z.enum(['online', 'offline', 'both'], {
    required_error: 'Vui lòng chọn hình thức học.',
  }),
  budget: z
    .number({ invalid_type_error: 'Học phí phải là số.' })
    .min(0, 'Học phí không thể âm.')
    .max(10_000_000, 'Học phí vượt quá mức tối đa.')
    .optional(),
});

// ── Step 3: Details ──────────────────────────────────────────
export const detailsStepSchema = z.object({
  requirements: z
    .string()
    .min(20, 'Vui lòng mô tả ít nhất 20 ký tự.')
    .max(1000, 'Mô tả quá dài (tối đa 1000 ký tự).'),
});

// ── Full form (all steps combined) ───────────────────────────
export const tutorRequestSchema = subjectStepSchema
  .merge(locationStepSchema)
  .merge(detailsStepSchema);

export type TutorRequestInput = z.infer<typeof tutorRequestSchema>;
export type SubjectStepInput = z.infer<typeof subjectStepSchema>;
export type LocationStepInput = z.infer<typeof locationStepSchema>;
export type DetailsStepInput = z.infer<typeof detailsStepSchema>;

// ── Static data ──────────────────────────────────────────────
export const SUBJECTS = [
  'Toán',
  'Vật Lý',
  'Hóa Học',
  'Sinh Học',
  'Ngữ Văn',
  'Tiếng Anh',
  'Lịch Sử',
  'Địa Lý',
  'Tin Học',
  'Tiếng Nhật',
  'Tiếng Trung',
  'Khác',
] as const;

export const GRADES = [
  'Lớp 1', 'Lớp 2', 'Lớp 3', 'Lớp 4', 'Lớp 5',
  'Lớp 6', 'Lớp 7', 'Lớp 8', 'Lớp 9',
  'Lớp 10', 'Lớp 11', 'Lớp 12',
  'Đại học',
  'Người đi làm',
  'Khác',
] as const;

export const TUTORING_MODES = [
  { value: 'online', label: 'Trực tuyến' },
  { value: 'offline', label: 'Trực tiếp' },
  { value: 'both', label: 'Linh hoạt' },
] as const;
