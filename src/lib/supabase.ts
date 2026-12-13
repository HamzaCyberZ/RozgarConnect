import { createClient, type SupabaseClient } from '@supabase/supabase-js';

let supabaseInstance: SupabaseClient | null = null;
let initPromise: Promise<SupabaseClient | null> | null = null;
let configuredFlag = false;

function normalizeSupabaseUrl(raw: string | undefined): string {
  if (!raw) return '';
  const cleaned = raw.trim().replace(/^["']|["']$/g, '');
  if (!cleaned || /MY_SUPABASE_URL|your-project/i.test(cleaned)) {
    return '';
  }

  const candidate = /^[a-z0-9]{15,30}$/i.test(cleaned)
    ? `https://${cleaned}.supabase.co`
    : cleaned;

  try {
    const parsed = new URL(candidate);
    if (
      (parsed.protocol === 'https:' || parsed.protocol === 'http:') &&
      parsed.hostname.includes('.')
    ) {
      return parsed.origin;
    }
  } catch {
    return '';
  }
  return '';
}

function normalizeAnonKey(raw: string | undefined): string {
  if (!raw) return '';
  const cleaned = raw.trim().replace(/^["']|["']$/g, '');
  if (!cleaned || /MY_SUPABASE_ANON_KEY|your-anon-key/i.test(cleaned)) {
    return '';
  }
  return cleaned;
}

export function isSupabaseConfigured(): boolean {
  return configuredFlag;
}

export function getSupabaseClientSync(): SupabaseClient | null {
  return supabaseInstance;
}

export async function initSupabaseClient(): Promise<SupabaseClient | null> {
  if (supabaseInstance) return supabaseInstance;
  if (initPromise) return initPromise;

  initPromise = (async () => {
    let url = normalizeSupabaseUrl(import.meta.env.VITE_SUPABASE_URL);
    let anonKey = normalizeAnonKey(import.meta.env.VITE_SUPABASE_ANON_KEY);

    if (!url || !anonKey) {
      try {
        const resp = await fetch('/api/public-config');
        if (resp.ok) {
          const data = (await resp.json()) as {
            supabaseConfigured?: boolean;
            supabaseUrl?: string;
            supabaseAnonKey?: string;
          };
          if (data.supabaseConfigured) {
            url = normalizeSupabaseUrl(data.supabaseUrl);
            anonKey = normalizeAnonKey(data.supabaseAnonKey);
          }
        }
      } catch {
        // Public config fetch failed; keep unconfigured state gracefully
      }
    }

    if (url && anonKey) {
      try {
        supabaseInstance = createClient(url, anonKey, {
          auth: {
            persistSession: true,
            autoRefreshToken: true,
            detectSessionInUrl: true,
          },
          realtime: {
            params: {
              eventsPerSecond: 10,
            },
          },
        });
        configuredFlag = true;
        return supabaseInstance;
      } catch (err) {
        console.warn('Supabase client initialization skipped due to invalid config:', err);
        supabaseInstance = null;
      }
    }

    configuredFlag = false;
    return null;
  })();

  return initPromise;
}
