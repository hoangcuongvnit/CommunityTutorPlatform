'use client';

import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';

import { submitTutorRequest } from '@/app/request/actions';
import {
  tutorRequestSchema,
  subjectStepSchema,
  locationStepSchema,
  type TutorRequestInput,
} from '@/lib/validations';

import StepIndicator from './StepIndicator';
import SubjectStep from './steps/SubjectStep';
import LocationStep from './steps/LocationStep';
import DetailsStep from './steps/DetailsStep';
import SuccessView from './SuccessView';

const STEPS = ['Môn học & Cấp lớp', 'Địa điểm & Học phí', 'Yêu cầu của bạn'];

export default function RequestForm() {
  const [step, setStep] = useState(0);
  const [submitting, setSubmitting] = useState(false);
  const [successId, setSuccessId] = useState<string | null>(null);
  const [serverError, setServerError] = useState<string | null>(null);

  const form = useForm<TutorRequestInput>({
    resolver: zodResolver(tutorRequestSchema),
    defaultValues: {
      subject: '',
      grade: '',
      district: '',
      ward: '',
      mode: 'both',
      budget: undefined,
      requirements: '',
    },
    mode: 'onTouched',
  });

  // ── Per-step validation before advancing ───────────────────
  const validateAndNext = async () => {
    let valid = false;

    if (step === 0) {
      valid = await form.trigger(
        Object.keys(subjectStepSchema.shape) as (keyof TutorRequestInput)[],
      );
    } else if (step === 1) {
      valid = await form.trigger(
        Object.keys(locationStepSchema.shape) as (keyof TutorRequestInput)[],
      );
    }

    if (valid) setStep((s) => s + 1);
  };

  // ── Final submission ────────────────────────────────────────
  const onSubmit = async (data: TutorRequestInput) => {
    setSubmitting(true);
    setServerError(null);
    try {
      const result = await submitTutorRequest(data);
      if (result.success) {
        setSuccessId(result.requestId);
      } else {
        setServerError(result.error);
      }
    } finally {
      setSubmitting(false);
    }
  };

  if (successId) return <SuccessView requestId={successId} />;

  return (
    <div className="bg-white rounded-2xl shadow-sm border border-gray-200 overflow-hidden">
      {/* Step Indicator */}
      <div className="px-6 pt-6 pb-4 border-b border-gray-100">
        <StepIndicator steps={STEPS} currentStep={step} />
      </div>

      {/* Form Body */}
      <form onSubmit={form.handleSubmit(onSubmit)}>
        <div className="px-6 py-6">
          <div key={step} className="animate-fade-in">
            {step === 0 && <SubjectStep form={form} />}
            {step === 1 && <LocationStep form={form} />}
            {step === 2 && <DetailsStep form={form} />}
          </div>

          {/* Server error */}
          {serverError && (
            <div className="mt-4 p-3 bg-red-50 border border-red-200 rounded-lg text-sm text-red-700">
              {serverError}
            </div>
          )}
        </div>

        {/* Footer Navigation */}
        <div className="px-6 pb-6 flex items-center justify-between gap-3">
          <button
            type="button"
            onClick={() => setStep((s) => s - 1)}
            disabled={step === 0}
            className="px-5 py-2.5 text-sm font-medium text-gray-600 border border-gray-300 rounded-lg hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors"
          >
            ← Quay lại
          </button>

          {step < STEPS.length - 1 ? (
            <button
              type="button"
              onClick={validateAndNext}
              className="px-6 py-2.5 text-sm font-semibold text-white bg-blue-600 rounded-lg hover:bg-blue-700 transition-colors"
            >
              Tiếp theo →
            </button>
          ) : (
            <button
              type="submit"
              disabled={submitting}
              className="px-6 py-2.5 text-sm font-semibold text-white bg-blue-600 rounded-lg hover:bg-blue-700 disabled:opacity-60 disabled:cursor-not-allowed transition-colors flex items-center gap-2"
            >
              {submitting ? (
                <>
                  <span className="inline-block w-4 h-4 border-2 border-white/40 border-t-white rounded-full animate-spin" />
                  Đang gửi...
                </>
              ) : (
                'Gửi yêu cầu 🚀'
              )}
            </button>
          )}
        </div>
      </form>
    </div>
  );
}
