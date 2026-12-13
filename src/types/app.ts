export type AppLanguage = 'en' | 'ur' | 'ps';
export type UserRole = 'worker' | 'household';
export type DeviceFrame = 'iphone' | 'android';
export type AuthMode = 'register' | 'login';
export type ForgotStep = 'email' | 'sent' | 'reset';
export type JobStatus = 'open' | 'in_progress' | 'completed' | 'cancelled';
export type VerificationStatus = 'unverified' | 'pending' | 'verified' | 'rejected';

export interface ScreenDefinition {
  id: number;
  name: string;
  tag: string;
  role: 'public' | 'worker' | 'household';
}

export interface Profile {
  id: string;
  role: UserRole;
  full_name: string;
  initials: string;
  language: AppLanguage;
  profession: string;
  experience_years: number;
  voice_bio: string;
  city: string;
  area: string;
  phone?: string | null;
  rating: number;
  jobs_completed: number;
  is_available: boolean;
  is_verified: boolean;
  created_at?: string;
}

export interface UserPrivateDetails {
  id: string;
  email: string;
  cnic_masked: string | null;
  verification_status: VerificationStatus;
}

export interface JobRecord {
  id: string;
  household_id: string;
  worker_id: string | null;
  title: string;
  profession: string;
  work_category?: string | null;
  description: string;
  voice_description_url?: string | null;
  space_photo_url?: string | null;
  contact_phone?: string | null;
  daily_wage_pkr: number;
  location_address: string;
  area: string;
  distance_km: number;
  work_date: string;
  duration_label: string;
  status: JobStatus;
  created_at: string;
  household?: {
    id: string;
    full_name: string;
    initials: string;
    phone?: string | null;
    rating: number;
    jobs_completed: number;
    is_verified: boolean;
  } | null;
  worker?: {
    id: string;
    full_name: string;
    initials: string;
    phone?: string | null;
    profession: string;
    rating: number;
    jobs_completed: number;
    is_verified: boolean;
  } | null;
}

export interface MessageRecord {
  id: string;
  job_id: string | null;
  sender_id: string;
  receiver_id: string;
  original_text: string;
  translated_text: string | null;
  source_lang: AppLanguage;
  target_lang: AppLanguage;
  audio_url?: string | null;
  is_read: boolean;
  created_at: string;
}

export interface WorkerLocationRecord {
  worker_id: string;
  job_id: string | null;
  latitude: number;
  longitude: number;
  eta_minutes: number;
  distance_km: number;
  updated_at: string;
}

export interface NotificationRecord {
  id: string;
  user_id: string;
  title: string;
  body: string;
  is_read: boolean;
  created_at: string;
}
