import { getSupabaseClientSync } from '../lib/supabase';
import {
  computeInitials,
  formatFriendlySupabaseError,
  getPasswordAttemptState,
  hashCnicSha256,
  maskCnic,
  MAX_PASSWORD_ATTEMPTS,
  recordFailedPasswordAttempt,
  resetPasswordAttempts,
  sanitizeText,
  validateCnic,
  validateEmail,
  validatePassword,
} from '../lib/security';
import { translatePhrase } from '../lib/translations';
import type {
  AppLanguage,
  JobRecord,
  MessageRecord,
  NotificationRecord,
  Profile,
  UserPrivateDetails,
  UserRole,
  WorkerLocationRecord,
} from '../types/app';

function requireClient() {
  const client = getSupabaseClientSync();
  if (!client) {
    throw new Error(
      'Supabase is not configured yet. Add SUPABASE_URL and SUPABASE_ANON_KEY in Secrets and apply supabase/schema.sql.',
    );
  }
  return client;
}

export function isSchemaMissingError(error: unknown): boolean {
  if (!error || typeof error !== 'object') return false;
  const code = String((error as { code?: string }).code || '');
  const msg = String((error as { message?: string }).message || '');
  return (
    code === 'PGRST205' ||
    code === 'PGRST202' ||
    code === '42P01' ||
    /schema cache|could not find the table|could not find the function|relation .* does not exist/i.test(
      msg,
    )
  );
}

export async function signUpWithEmail(params: {
  fullName: string;
  email: string;
  password: string;
  confirmPassword: string;
  role: UserRole;
  language: AppLanguage;
}) {
  const name = sanitizeText(params.fullName, 100);
  if (name.length < 2) {
    throw new Error('Please enter your full name (at least 2 characters).');
  }
  const emailErr = validateEmail(params.email);
  if (emailErr) throw new Error(emailErr);

  const passErr = validatePassword(params.password);
  if (passErr) throw new Error(passErr);

  if (params.password !== params.confirmPassword) {
    throw new Error('Passwords do not match.');
  }

  const supabase = requireClient();
  const { data, error } = await supabase.auth.signUp({
    email: params.email.trim().toLowerCase(),
    password: params.password,
    options: {
      data: {
        full_name: name,
        role: params.role,
        language: params.language,
      },
      emailRedirectTo: window.location.origin,
    },
  });

  if (error) {
    throw new Error(formatFriendlySupabaseError(error));
  }

  return data;
}

export async function signInWithEmail(params: { email: string; password: string }) {
  const emailErr = validateEmail(params.email);
  if (emailErr) throw new Error(emailErr);
  if (!params.password) throw new Error('Please enter your password.');

  const normalizedEmail = params.email.trim().toLowerCase();
  const attemptState = getPasswordAttemptState(normalizedEmail);
  if (attemptState.isLocked) {
    const minsLeft = attemptState.lockedUntil
      ? Math.max(1, Math.ceil((attemptState.lockedUntil - Date.now()) / 60000))
      : 15;
    throw new Error(
      `Too many wrong password attempts (${MAX_PASSWORD_ATTEMPTS}/${MAX_PASSWORD_ATTEMPTS}). Try again in ${minsLeft} min or tap "Forgot Password?" to reset.`,
    );
  }

  const supabase = requireClient();
  const { data, error } = await supabase.auth.signInWithPassword({
    email: normalizedEmail,
    password: params.password,
  });

  if (error) {
    const msgLower = (error.message || '').toLowerCase();
    const isCredentialError =
      msgLower.includes('invalid login credentials') ||
      msgLower.includes('invalid password') ||
      msgLower.includes('wrong password');

    if (isCredentialError) {
      const updated = recordFailedPasswordAttempt(normalizedEmail);
      if (updated.isLocked) {
        throw new Error(
          `Maximum ${MAX_PASSWORD_ATTEMPTS} password attempts reached. Please tap "Forgot Password?" to reset your password or wait 15 minutes.`,
        );
      }
      throw new Error(
        `Invalid email or password. ${updated.remaining} of ${MAX_PASSWORD_ATTEMPTS} attempts remaining.`,
      );
    }

    throw new Error(formatFriendlySupabaseError(error));
  }

  resetPasswordAttempts(normalizedEmail);
  return data;
}

export async function sendPasswordResetEmail(email: string) {
  const emailErr = validateEmail(email);
  if (emailErr) throw new Error(emailErr);

  const supabase = requireClient();
  const { error } = await supabase.auth.resetPasswordForEmail(email.trim().toLowerCase(), {
    redirectTo: window.location.origin,
  });

  if (error) {
    throw new Error(formatFriendlySupabaseError(error));
  }
}

export async function signOutUser() {
  const supabase = getSupabaseClientSync();
  if (!supabase) return;
  const { error } = await supabase.auth.signOut();
  if (error) {
    throw new Error(formatFriendlySupabaseError(error));
  }
}

function buildProfileFromAuthUser(user: {
  id: string;
  email?: string;
  created_at?: string;
  user_metadata?: Record<string, unknown>;
}): Profile {
  const meta = (user.user_metadata || {}) as Record<string, unknown>;
  const fullName =
    typeof meta.full_name === 'string' && meta.full_name.trim().length >= 2
      ? sanitizeText(meta.full_name, 100)
      : (user.email || 'Rozgar User').split('@')[0];
  const role: UserRole = meta.role === 'household' ? 'household' : 'worker';
  const language: AppLanguage =
    meta.language === 'ur' || meta.language === 'ps' ? meta.language : 'en';
  const profession =
    typeof meta.profession === 'string' && meta.profession.trim()
      ? sanitizeText(meta.profession, 60)
      : role === 'household'
        ? 'Household Employer'
        : 'Mason (راج مستری)';
  const experienceYears =
    typeof meta.experience_years === 'number' && Number.isFinite(meta.experience_years)
      ? Math.min(60, Math.max(0, Math.round(meta.experience_years)))
      : 0;
  const voiceBio =
    typeof meta.voice_bio === 'string' ? sanitizeText(meta.voice_bio, 500) : '';
  const city =
    typeof meta.city === 'string' && meta.city.trim()
      ? sanitizeText(meta.city, 80)
      : 'Peshawar';
  const area =
    typeof meta.area === 'string' && meta.area.trim()
      ? sanitizeText(meta.area, 120)
      : 'Hayatabad';
  const phone =
    typeof meta.phone === 'string' ? sanitizeText(meta.phone, 30) : '';
  const isAvailable = typeof meta.is_available === 'boolean' ? meta.is_available : true;

  return {
    id: user.id,
    role,
    full_name: fullName,
    initials: computeInitials(fullName),
    language,
    profession,
    experience_years: experienceYears,
    voice_bio: voiceBio,
    city,
    area,
    phone,
    rating: 5.0,
    jobs_completed: 0,
    is_available: isAvailable,
    is_verified: Boolean(meta.is_verified),
    created_at: user.created_at,
  };
}

export async function fetchCurrentProfile(userId: string): Promise<Profile | null> {
  const supabase = getSupabaseClientSync();
  if (!supabase) return null;

  const {
    data: { user },
  } = await supabase.auth.getUser();

  const { data, error } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', userId)
    .maybeSingle();

  if (error) {
    if (isSchemaMissingError(error)) {
      return user && user.id === userId ? buildProfileFromAuthUser(user) : null;
    }
    throw new Error(formatFriendlySupabaseError(error));
  }

  if (data) return data as Profile;

  if (!user || user.id !== userId) return null;

  const fallbackProfile = buildProfileFromAuthUser(user);
  const { data: created, error: insertErr } = await supabase
    .from('profiles')
    .upsert({
      id: userId,
      role: fallbackProfile.role,
      full_name: fallbackProfile.full_name,
      initials: fallbackProfile.initials,
      language: fallbackProfile.language,
      profession: fallbackProfile.profession,
      experience_years: fallbackProfile.experience_years,
      voice_bio: fallbackProfile.voice_bio,
      city: fallbackProfile.city,
      area: fallbackProfile.area,
      is_available: fallbackProfile.is_available,
    })
    .select('*')
    .maybeSingle();

  if (insertErr) {
    return fallbackProfile;
  }
  return (created as Profile | null) || fallbackProfile;
}

export async function fetchPrivateDetails(userId: string): Promise<UserPrivateDetails | null> {
  const supabase = getSupabaseClientSync();
  if (!supabase) return null;

  const { data, error } = await supabase
    .from('user_private_details')
    .select('id, email, cnic_masked, verification_status')
    .eq('id', userId)
    .maybeSingle();

  if (error) {
    if (isSchemaMissingError(error)) {
      console.warn('Supabase table public.user_private_details is not initialized yet.');
      return null;
    }
    throw new Error(formatFriendlySupabaseError(error));
  }
  return data as UserPrivateDetails | null;
}

export async function updateOwnProfile(
  userId: string,
  patch: Partial<
    Pick<
      Profile,
      | 'full_name'
      | 'language'
      | 'profession'
      | 'experience_years'
      | 'voice_bio'
      | 'city'
      | 'area'
      | 'phone'
      | 'is_available'
    >
  >,
): Promise<Profile> {
  const supabase = requireClient();
  const cleanPatch: Record<string, unknown> = {};

  if (typeof patch.full_name === 'string') {
    const cleanName = sanitizeText(patch.full_name, 100);
    if (cleanName.length < 2) {
      throw new Error('Full name must be at least 2 characters long.');
    }
    cleanPatch.full_name = cleanName;
    cleanPatch.initials = computeInitials(cleanName);
  }
  if (patch.language) cleanPatch.language = patch.language;
  if (typeof patch.profession === 'string') cleanPatch.profession = sanitizeText(patch.profession, 60);
  if (typeof patch.experience_years === 'number') {
    cleanPatch.experience_years = Math.min(60, Math.max(0, Math.round(patch.experience_years)));
  }
  if (typeof patch.voice_bio === 'string') cleanPatch.voice_bio = sanitizeText(patch.voice_bio, 500);
  if (typeof patch.city === 'string') {
    const cleanCity = sanitizeText(patch.city, 80);
    if (cleanCity) cleanPatch.city = cleanCity;
  }
  if (typeof patch.area === 'string') {
    const cleanArea = sanitizeText(patch.area, 120);
    if (cleanArea) cleanPatch.area = cleanArea;
  }
  if (typeof patch.phone === 'string') {
    cleanPatch.phone = sanitizeText(patch.phone, 30);
  }
  if (typeof patch.is_available === 'boolean') cleanPatch.is_available = patch.is_available;

  // Always persist profile changes in Supabase Auth metadata first so edits work reliably
  const {
    data: { user: updatedAuthUser },
    error: authMetaErr,
  } = await supabase.auth.updateUser({
    data: cleanPatch,
  });

  if (authMetaErr) {
    throw new Error(formatFriendlySupabaseError(authMetaErr));
  }

  const baseProfile = updatedAuthUser
    ? buildProfileFromAuthUser(updatedAuthUser)
    : ({
        id: userId,
        role: 'worker',
        full_name: (cleanPatch.full_name as string) || 'Rozgar User',
        initials: (cleanPatch.initials as string) || 'RU',
        language: (cleanPatch.language as AppLanguage) || 'en',
        profession: (cleanPatch.profession as string) || 'Mason (راج مستری)',
        experience_years: (cleanPatch.experience_years as number) || 0,
        voice_bio: (cleanPatch.voice_bio as string) || '',
        city: (cleanPatch.city as string) || 'Peshawar',
        area: (cleanPatch.area as string) || 'Hayatabad',
        rating: 5.0,
        jobs_completed: 0,
        is_available: typeof cleanPatch.is_available === 'boolean' ? cleanPatch.is_available : true,
        is_verified: false,
      } as Profile);

  // Sync to public.profiles when the Postgres table is available
  const { data, error } = await supabase
    .from('profiles')
    .upsert(
      {
        id: userId,
        role: baseProfile.role,
        full_name: baseProfile.full_name,
        initials: baseProfile.initials,
        language: baseProfile.language,
        profession: baseProfile.profession,
        experience_years: baseProfile.experience_years,
        voice_bio: baseProfile.voice_bio,
        city: baseProfile.city,
        area: baseProfile.area,
        is_available: baseProfile.is_available,
        ...cleanPatch,
      },
      { onConflict: 'id' },
    )
    .select('*')
    .maybeSingle();

  if (error) {
    if (isSchemaMissingError(error)) {
      return baseProfile;
    }
    // If protect trigger or RLS complains on upsert, try plain update with only cleanPatch
    const { data: fallbackUpdated, error: updateErr } = await supabase
      .from('profiles')
      .update(cleanPatch)
      .eq('id', userId)
      .select('*')
      .maybeSingle();

    if (!updateErr && fallbackUpdated) {
      return fallbackUpdated as Profile;
    }
    return baseProfile;
  }

  return (data as Profile | null) || baseProfile;
}

export async function submitCnicVerification(params: {
  userId: string;
  cnic: string;
  frontFile?: File | null;
  backFile?: File | null;
}): Promise<UserPrivateDetails> {
  const cnicErr = validateCnic(params.cnic);
  if (cnicErr) throw new Error(cnicErr);

  const supabase = requireClient();
  const masked = maskCnic(params.cnic);
  const cnicHash = await hashCnicSha256(params.cnic);

  let frontPath: string | null = null;
  let backPath: string | null = null;

  if (params.frontFile) {
    if (params.frontFile.size > 5 * 1024 * 1024) {
      throw new Error('CNIC front image must be under 5 MB.');
    }
    const ext = params.frontFile.name.split('.').pop() || 'jpg';
    const target = `${params.userId}/cnic-front-${Date.now()}.${ext}`;
    const { error: uploadErr } = await supabase.storage.from('cnic-documents').upload(target, params.frontFile, { upsert: true });
    if (uploadErr) throw new Error(formatFriendlySupabaseError(uploadErr));
    frontPath = target;
  }

  if (params.backFile) {
    if (params.backFile.size > 5 * 1024 * 1024) {
      throw new Error('CNIC back image must be under 5 MB.');
    }
    const ext = params.backFile.name.split('.').pop() || 'jpg';
    const target = `${params.userId}/cnic-back-${Date.now()}.${ext}`;
    const { error: uploadErr } = await supabase.storage.from('cnic-documents').upload(target, params.backFile, { upsert: true });
    if (uploadErr) throw new Error(formatFriendlySupabaseError(uploadErr));
    backPath = target;
  }

  const { data, error } = await supabase.rpc('submit_cnic_verification', {
    p_cnic_masked: masked,
    p_cnic_hash: cnicHash,
    p_front_path: frontPath,
    p_back_path: backPath,
  });

  if (error) {
    throw new Error(formatFriendlySupabaseError(error));
  }
  return data as UserPrivateDetails;
}

const JOB_SELECT_WITH_PHONE = `
  *,
  household:profiles!jobs_household_id_fkey(id, full_name, initials, phone, rating, jobs_completed, is_verified),
  worker:profiles!jobs_worker_id_fkey(id, full_name, initials, phone, profession, rating, jobs_completed, is_verified)
`;

const JOB_SELECT_LEGACY = `
  *,
  household:profiles!jobs_household_id_fkey(id, full_name, initials, rating, jobs_completed, is_verified),
  worker:profiles!jobs_worker_id_fkey(id, full_name, initials, profession, rating, jobs_completed, is_verified)
`;

function isMissingColumnError(error: unknown): boolean {
  if (!error || typeof error !== 'object') return false;
  const code = String((error as { code?: string }).code || '');
  const msg = String((error as { message?: string }).message || '');
  return (
    code === 'PGRST204' ||
    code === '42703' ||
    /could not find the .* column|column .* does not exist/i.test(msg)
  );
}

async function compressImageFile(file: File): Promise<{ blob: Blob; dataUrl: string }> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onerror = () => reject(new Error('Could not read image file.'));
    reader.onload = () => {
      const img = new Image();
      img.onerror = () => reject(new Error('Unsupported image format.'));
      img.onload = () => {
        const maxDim = 960;
        const scale = Math.min(1, maxDim / Math.max(img.width, img.height, 1));
        const width = Math.max(1, Math.round(img.width * scale));
        const height = Math.max(1, Math.round(img.height * scale));
        const canvas = document.createElement('canvas');
        canvas.width = width;
        canvas.height = height;
        const ctx = canvas.getContext('2d');
        if (!ctx) {
          reject(new Error('Canvas unavailable.'));
          return;
        }
        ctx.drawImage(img, 0, 0, width, height);
        const dataUrl = canvas.toDataURL('image/jpeg', 0.76);
        canvas.toBlob(
          (blob) => {
            if (!blob) {
              reject(new Error('Image compression failed.'));
              return;
            }
            resolve({ blob, dataUrl });
          },
          'image/jpeg',
          0.76,
        );
      };
      img.src = String(reader.result || '');
    };
    reader.readAsDataURL(file);
  });
}

export async function fetchJobs(): Promise<JobRecord[]> {
  const supabase = getSupabaseClientSync();
  if (!supabase) return [];

  const { data, error } = await supabase
    .from('jobs')
    .select(JOB_SELECT_WITH_PHONE)
    .order('created_at', { ascending: false })
    .limit(50);

  if (error) {
    if (isMissingColumnError(error)) {
      const legacy = await supabase
        .from('jobs')
        .select(JOB_SELECT_LEGACY)
        .order('created_at', { ascending: false })
        .limit(50);
      if (!legacy.error) return (legacy.data || []) as JobRecord[];
    }
    if (isSchemaMissingError(error)) {
      console.warn('Supabase table public.jobs is not initialized yet.');
      return [];
    }
    throw new Error(formatFriendlySupabaseError(error));
  }
  return (data || []) as JobRecord[];
}

export async function fetchNearbyWorkers(): Promise<Profile[]> {
  const supabase = getSupabaseClientSync();
  if (!supabase) return [];

  const { data, error } = await supabase
    .from('profiles')
    .select('*')
    .eq('role', 'worker')
    .eq('is_available', true)
    .order('rating', { ascending: false })
    .limit(20);

  if (error) {
    if (isSchemaMissingError(error)) {
      console.warn('Supabase table public.profiles is not initialized yet.');
      return [];
    }
    throw new Error(formatFriendlySupabaseError(error));
  }
  return (data || []) as Profile[];
}

export async function postNewJob(params: {
  householdId: string;
  profession: string;
  workCategory?: string;
  dailyWagePkr: number;
  locationAddress: string;
  description: string;
  title?: string;
  workDate?: string;
  durationLabel?: string;
  contactPhone?: string;
  spacePhotoFile?: File | null;
}): Promise<JobRecord> {
  const wage = Number(params.dailyWagePkr);
  if (!Number.isFinite(wage) || wage < 500 || wage > 50000) {
    throw new Error('Daily wage offer must be between PKR 500 and PKR 50,000.');
  }

  const location = sanitizeText(params.locationAddress, 240);
  if (location.length < 3) {
    throw new Error('Please enter a valid location or address.');
  }

  const profession = sanitizeText(params.profession, 60);
  const workCategory = sanitizeText(params.workCategory || 'Home Work', 60) || 'Home Work';
  const cleanTitle =
    sanitizeText(params.title || '', 140) ||
    `${workCategory}: ${profession.split('(')[0].trim()} Required`;
  const cleanWorkDate = sanitizeText(params.workDate || 'Today, 8:00 AM', 80) || 'Today, 8:00 AM';
  const cleanDuration =
    sanitizeText(params.durationLabel || 'Full Day (8 Hours)', 80) || 'Full Day (8 Hours)';
  const cleanPhone = sanitizeText(params.contactPhone || '', 30);
  const cleanDesc =
    sanitizeText(params.description, 2000) ||
    `Looking for an experienced ${profession} for ${workCategory} at ${location}. Daily wage PKR ${wage.toLocaleString()}.`;

  const supabase = requireClient();

  let spacePhotoUrl: string | null = null;
  if (params.spacePhotoFile) {
    if (params.spacePhotoFile.size > 10 * 1024 * 1024) {
      throw new Error('Space picture must be under 10 MB.');
    }
    const { blob, dataUrl } = await compressImageFile(params.spacePhotoFile);
    const target = `${params.householdId}/space-${Date.now()}.jpg`;
    const { error: uploadErr } = await supabase.storage
      .from('job-photos')
      .upload(target, blob, { contentType: 'image/jpeg', upsert: true });

    if (!uploadErr) {
      const { data: pub } = supabase.storage.from('job-photos').getPublicUrl(target);
      spacePhotoUrl = pub?.publicUrl || dataUrl;
    } else if (dataUrl.length <= 280000) {
      spacePhotoUrl = dataUrl;
    }
  }

  const corePayload = {
    household_id: params.householdId,
    title: cleanTitle,
    profession,
    description: cleanDesc,
    daily_wage_pkr: Math.round(wage),
    location_address: location,
    area: location,
    distance_km: 1.2,
    work_date: cleanWorkDate,
    duration_label: cleanDuration,
    status: 'open' as const,
  };

  const fullInsert = await supabase
    .from('jobs')
    .insert({
      ...corePayload,
      work_category: workCategory,
      space_photo_url: spacePhotoUrl,
      contact_phone: cleanPhone,
    })
    .select(JOB_SELECT_WITH_PHONE)
    .single();

  if (!fullInsert.error && fullInsert.data) {
    return fullInsert.data as JobRecord;
  }

  if (isMissingColumnError(fullInsert.error)) {
    const descWithExtras = [
      cleanDesc,
      `Space Type: ${workCategory}`,
      cleanPhone ? `Contact Phone: ${cleanPhone}` : '',
    ]
      .filter(Boolean)
      .join('\n');

    const legacyInsert = await supabase
      .from('jobs')
      .insert({
        ...corePayload,
        description: descWithExtras.slice(0, 2000),
      })
      .select(JOB_SELECT_LEGACY)
      .single();

    if (!legacyInsert.error && legacyInsert.data) {
      return {
        ...(legacyInsert.data as JobRecord),
        work_category: workCategory,
        space_photo_url: spacePhotoUrl,
        contact_phone: cleanPhone,
      };
    }
    throw new Error(formatFriendlySupabaseError(legacyInsert.error));
  }

  throw new Error(formatFriendlySupabaseError(fullInsert.error));
}

export async function acceptJobOffer(jobId: string): Promise<JobRecord> {
  const supabase = requireClient();
  const { data, error } = await supabase.rpc('accept_job', { p_job_id: jobId });
  if (error) {
    throw new Error(formatFriendlySupabaseError(error));
  }
  return data as JobRecord;
}

export async function completeJobOffer(jobId: string, rating = 5): Promise<JobRecord> {
  const supabase = requireClient();
  const { data, error } = await supabase.rpc('complete_job', {
    p_job_id: jobId,
    p_rating: rating,
  });
  if (error) {
    throw new Error(formatFriendlySupabaseError(error));
  }
  return data as JobRecord;
}

export async function updateUserPassword(newPassword: string) {
  const passErr = validatePassword(newPassword);
  if (passErr) throw new Error(passErr);

  const supabase = requireClient();
  const { error } = await supabase.auth.updateUser({ password: newPassword });
  if (error) {
    throw new Error(formatFriendlySupabaseError(error));
  }
}

export async function changePasswordWithCurrentVerification(params: {
  email: string;
  currentPassword: string;
  newPassword: string;
  confirmPassword: string;
}) {
  if (!params.currentPassword) {
    throw new Error('Please enter your current password.');
  }
  const passErr = validatePassword(params.newPassword);
  if (passErr) throw new Error(passErr);
  if (params.newPassword !== params.confirmPassword) {
    throw new Error('New passwords do not match.');
  }

  // Re-verify current password under the 15-attempt protection limit
  await signInWithEmail({ email: params.email, password: params.currentPassword });
  await updateUserPassword(params.newPassword);
}

export async function fetchMessagesForUser(userId: string): Promise<MessageRecord[]> {
  const supabase = getSupabaseClientSync();
  if (!supabase) return [];

  const { data, error } = await supabase
    .from('messages')
    .select('*')
    .or(`sender_id.eq.${userId},receiver_id.eq.${userId}`)
    .order('created_at', { ascending: true })
    .limit(200);

  if (error) {
    if (isSchemaMissingError(error)) {
      console.warn('Supabase table public.messages is not initialized yet.');
      return [];
    }
    throw new Error(formatFriendlySupabaseError(error));
  }
  return (data || []) as MessageRecord[];
}

export async function markMessagesAsRead(userId: string, partnerId: string): Promise<void> {
  const supabase = getSupabaseClientSync();
  if (!supabase) return;
  await supabase
    .from('messages')
    .update({ is_read: true })
    .eq('receiver_id', userId)
    .eq('sender_id', partnerId)
    .eq('is_read', false);
}

export async function markAllNotificationsRead(userId: string): Promise<void> {
  const supabase = getSupabaseClientSync();
  if (!supabase) return;
  await supabase
    .from('notifications')
    .update({ is_read: true })
    .eq('user_id', userId)
    .eq('is_read', false);
}

export async function sendChatMessage(params: {
  senderId: string;
  receiverId: string;
  jobId?: string | null;
  text: string;
  sourceLang: AppLanguage;
  targetLang: AppLanguage;
}): Promise<MessageRecord> {
  const cleanText = sanitizeText(params.text, 2000);
  if (!cleanText) {
    throw new Error('Cannot send an empty message.');
  }

  const supabase = requireClient();
  const translated = translatePhrase(cleanText, params.sourceLang, params.targetLang);
  const translatedLabel = `${translated.label}: ${translated.text}`;

  const { data, error } = await supabase
    .from('messages')
    .insert({
      sender_id: params.senderId,
      receiver_id: params.receiverId,
      job_id: params.jobId || null,
      original_text: cleanText,
      translated_text: translatedLabel,
      source_lang: params.sourceLang,
      target_lang: params.targetLang,
    })
    .select('*')
    .single();

  if (error) {
    throw new Error(formatFriendlySupabaseError(error));
  }
  return data as MessageRecord;
}

export async function upsertWorkerLocation(params: {
  workerId: string;
  jobId?: string | null;
  latitude: number;
  longitude: number;
  etaMinutes?: number;
  distanceKm?: number;
}): Promise<WorkerLocationRecord> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('worker_locations')
    .upsert({
      worker_id: params.workerId,
      job_id: params.jobId || null,
      latitude: params.latitude,
      longitude: params.longitude,
      eta_minutes: params.etaMinutes ?? 8,
      distance_km: params.distanceKm ?? 1.4,
      updated_at: new Date().toISOString(),
    })
    .select('*')
    .single();

  if (error) {
    throw new Error(formatFriendlySupabaseError(error));
  }
  return data as WorkerLocationRecord;
}

export async function fetchWorkerLocation(workerId: string): Promise<WorkerLocationRecord | null> {
  const supabase = getSupabaseClientSync();
  if (!supabase) return null;

  const { data, error } = await supabase
    .from('worker_locations')
    .select('*')
    .eq('worker_id', workerId)
    .maybeSingle();

  if (error) {
    if (isSchemaMissingError(error)) {
      console.warn('Supabase table public.worker_locations is not initialized yet.');
      return null;
    }
    throw new Error(formatFriendlySupabaseError(error));
  }
  return data as WorkerLocationRecord | null;
}

export async function fetchNotifications(userId: string): Promise<NotificationRecord[]> {
  const supabase = getSupabaseClientSync();
  if (!supabase) return [];

  const { data, error } = await supabase
    .from('notifications')
    .select('*')
    .eq('user_id', userId)
    .order('created_at', { ascending: false })
    .limit(20);

  if (error) {
    if (isSchemaMissingError(error)) {
      console.warn('Supabase table public.notifications is not initialized yet.');
      return [];
    }
    throw new Error(formatFriendlySupabaseError(error));
  }
  return (data || []) as NotificationRecord[];
}
