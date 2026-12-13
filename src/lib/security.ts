const CNIC_REGEX = /^\d{5}-\d{7}-\d{1}$/;
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export function validateEmail(email: string): string | null {
  const trimmed = email.trim().toLowerCase();
  if (!trimmed || !EMAIL_REGEX.test(trimmed)) {
    return 'Please enter a valid email address.';
  }
  if (trimmed.length > 254) {
    return 'Email address is too long.';
  }
  return null;
}

export function validatePassword(password: string): string | null {
  if (!password || password.length < 8) {
    return 'Password must be at least 8 characters long.';
  }
  if (password.length > 128) {
    return 'Password is too long.';
  }
  return null;
}

export function validateCnic(cnic: string): string | null {
  const trimmed = cnic.trim();
  if (!CNIC_REGEX.test(trimmed)) {
    return 'Please enter CNIC in 17301-1234567-1 format.';
  }
  return null;
}

export function maskCnic(cnic: string): string {
  const trimmed = cnic.trim();
  if (!CNIC_REGEX.test(trimmed)) return '';
  const parts = trimmed.split('-');
  return `${parts[0]}-*******-${parts[2]}`;
}

export async function hashCnicSha256(cnic: string): Promise<string> {
  const normalized = cnic.trim();
  const encoder = new TextEncoder();
  const data = encoder.encode(`rozgarconnect_cnic_v1:${normalized}`);
  const hashBuffer = await crypto.subtle.digest('SHA-256', data);
  const hashArray = Array.from(new Uint8Array(hashBuffer));
  return hashArray.map((b) => b.toString(16).padStart(2, '0')).join('');
}

export function sanitizeText(value: string, maxLength = 500): string {
  return value.replace(/[\u0000-\u001F\u007F]/g, '').trim().slice(0, maxLength);
}

export function computeInitials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return 'RC';
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0]}${parts[1][0]}`.toUpperCase();
}

export function formatFriendlySupabaseError(error: unknown, fallback = 'Something went wrong. Please try again.'): string {
  if (!error) return fallback;
  const raw =
    typeof error === 'string'
      ? error
      : error instanceof Error
        ? error.message
        : typeof (error as { message?: string }).message === 'string'
          ? (error as { message: string }).message
          : fallback;

  const lower = raw.toLowerCase();
  if (lower.includes('invalid login credentials')) {
    return 'Invalid email or password. Please check your credentials.';
  }
  if (lower.includes('user already registered')) {
    return 'An account with this email already exists. Please Sign In.';
  }
  if (lower.includes('email not confirmed')) {
    return 'Please confirm your email from your inbox before signing in.';
  }
  if (lower.includes('rate limit') || lower.includes('too many requests')) {
    return 'Too many attempts. Please wait a moment and try again.';
  }
  if (lower.includes('cnic_hash')) {
    return 'This CNIC is already verified on another account.';
  }
  if (
    lower.includes('schema cache') ||
    lower.includes('could not find the table') ||
    lower.includes('could not find the function') ||
    /relation .* does not exist/i.test(raw)
  ) {
    return 'Database tables are not set up yet. Run supabase/schema.sql in your Supabase Dashboard -> SQL Editor.';
  }
  return raw;
}

export const MAX_PASSWORD_ATTEMPTS = 15;
const ATTEMPT_LOCK_MS = 15 * 60 * 1000;
const ATTEMPTS_STORAGE_KEY = 'rc_password_attempts_v1';

export interface PasswordAttemptState {
  count: number;
  remaining: number;
  isLocked: boolean;
  lockedUntil: number | null;
}

function readAttemptsMap(): Record<string, { count: number; lockedUntil: number | null }> {
  try {
    const raw = window.localStorage.getItem(ATTEMPTS_STORAGE_KEY);
    if (!raw) return {};
    const parsed = JSON.parse(raw);
    return parsed && typeof parsed === 'object' ? parsed : {};
  } catch {
    return {};
  }
}

function writeAttemptsMap(map: Record<string, { count: number; lockedUntil: number | null }>) {
  try {
    window.localStorage.setItem(ATTEMPTS_STORAGE_KEY, JSON.stringify(map));
  } catch {
    // Ignore storage quota issues
  }
}

export function getPasswordAttemptState(email: string): PasswordAttemptState {
  const key = email.trim().toLowerCase();
  if (!key) {
    return { count: 0, remaining: MAX_PASSWORD_ATTEMPTS, isLocked: false, lockedUntil: null };
  }
  const map = readAttemptsMap();
  const entry = map[key];
  if (!entry) {
    return { count: 0, remaining: MAX_PASSWORD_ATTEMPTS, isLocked: false, lockedUntil: null };
  }
  if (entry.lockedUntil && entry.lockedUntil <= Date.now()) {
    delete map[key];
    writeAttemptsMap(map);
    return { count: 0, remaining: MAX_PASSWORD_ATTEMPTS, isLocked: false, lockedUntil: null };
  }
  const count = Math.max(0, Math.min(MAX_PASSWORD_ATTEMPTS, Number(entry.count) || 0));
  const isLocked = count >= MAX_PASSWORD_ATTEMPTS && Boolean(entry.lockedUntil && entry.lockedUntil > Date.now());
  return {
    count,
    remaining: Math.max(0, MAX_PASSWORD_ATTEMPTS - count),
    isLocked,
    lockedUntil: entry.lockedUntil || null,
  };
}

export function recordFailedPasswordAttempt(email: string): PasswordAttemptState {
  const key = email.trim().toLowerCase();
  if (!key) {
    return { count: 0, remaining: MAX_PASSWORD_ATTEMPTS, isLocked: false, lockedUntil: null };
  }
  const current = getPasswordAttemptState(key);
  const nextCount = Math.min(MAX_PASSWORD_ATTEMPTS, current.count + 1);
  const lockedUntil = nextCount >= MAX_PASSWORD_ATTEMPTS ? Date.now() + ATTEMPT_LOCK_MS : null;

  const map = readAttemptsMap();
  map[key] = { count: nextCount, lockedUntil };
  writeAttemptsMap(map);

  return {
    count: nextCount,
    remaining: Math.max(0, MAX_PASSWORD_ATTEMPTS - nextCount),
    isLocked: nextCount >= MAX_PASSWORD_ATTEMPTS,
    lockedUntil,
  };
}

export function resetPasswordAttempts(email: string): void {
  const key = email.trim().toLowerCase();
  if (!key) return;
  const map = readAttemptsMap();
  if (key in map) {
    delete map[key];
    writeAttemptsMap(map);
  }
}

