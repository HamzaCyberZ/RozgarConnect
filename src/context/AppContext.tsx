import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
} from 'react';
import type { Session, User } from '@supabase/supabase-js';
import { initSupabaseClient, isSupabaseConfigured } from '../lib/supabase';
import { resetPasswordAttempts } from '../lib/security';
import {
  acceptJobOffer,
  changePasswordWithCurrentVerification,
  completeJobOffer,
  fetchCurrentProfile,
  fetchJobs,
  fetchMessagesForUser,
  fetchNearbyWorkers,
  fetchNotifications,
  fetchPrivateDetails,
  fetchWorkerLocation,
  markAllNotificationsRead,
  markMessagesAsRead,
  postNewJob,
  sendChatMessage,
  sendPasswordResetEmail,
  signInWithEmail,
  signOutUser,
  signUpWithEmail,
  submitCnicVerification,
  updateOwnProfile,
  updateUserPassword,
  upsertWorkerLocation,
} from '../services/rozgarService';
import type {
  AppLanguage,
  AuthMode,
  ForgotStep,
  JobRecord,
  MessageRecord,
  NotificationRecord,
  Profile,
  UserPrivateDetails,
  UserRole,
  WorkerLocationRecord,
} from '../types/app';

interface ChatPartner {
  id: string;
  name: string;
  initials: string;
  jobId?: string | null;
}

interface AppContextValue {
  currentScreenIndex: number;
  currentLang: AppLanguage;
  selectedRole: UserRole;
  authMode: AuthMode;
  showPassword: boolean;
  forgotStep: ForgotStep;
  resetEmailValue: string;
  toastMessage: string | null;
  authBusy: boolean;
  dataLoading: boolean;
  authError: string | null;
  supabaseReady: boolean;
  supabaseConfigured: boolean;
  session: Session | null;
  user: User | null;
  profile: Profile | null;
  privateDetails: UserPrivateDetails | null;
  jobs: JobRecord[];
  selectedJob: JobRecord | null;
  nearbyWorkers: Profile[];
  messages: MessageRecord[];
  activeChatPartner: ChatPartner | null;
  trackedWorker: Profile | null;
  trackedWorkerLocation: WorkerLocationRecord | null;
  isSharingLocation: boolean;
  onlineUserIds: string[];
  notifications: NotificationRecord[];
  unreadMessagesCount: number;
  unreadNotificationsCount: number;
  voiceBioDraft: string;
  cnicDraft: string;
  selectedProfession: string;
  setCurrentLang: (lang: AppLanguage) => void;
  setSelectedRole: (role: UserRole) => void;
  setAuthMode: (mode: AuthMode) => void;
  setShowPassword: (show: boolean) => void;
  setForgotStep: (step: ForgotStep) => void;
  setResetEmailValue: (email: string) => void;
  setSelectedJobId: (id: string) => void;
  setVoiceBioDraft: (val: string) => void;
  setCnicDraft: (val: string) => void;
  setSelectedProfession: (prof: string) => void;
  clearAuthError: () => void;
  showToast: (msg: string) => void;
  goToScreen: (idx: number, replace?: boolean) => void;
  nextScreen: () => void;
  prevScreen: () => void;
  openChatWith: (partner: ChatPartner) => Promise<void>;
  openLiveTrackingForWorker: (worker: Profile | null, jobId?: string | null) => Promise<void>;
  markNotificationsRead: () => Promise<void>;
  refreshLiveData: () => Promise<void>;
  handleAuthRegister: (params: {
    fullName: string;
    email: string;
    password: string;
    confirmPassword: string;
  }) => Promise<void>;
  handleAuthLogin: (params: { email: string; password: string }) => Promise<void>;
  handleForgotPassword: (email: string) => Promise<void>;
  handleUpdateRecoveryPassword: (newPassword: string, confirmPassword: string) => Promise<void>;
  handleSaveVoiceBio: (bio: string, expYears?: number) => Promise<void>;
  handleSubmitCnic: (cnic: string, frontFile: File | null, backFile: File | null) => Promise<void>;
  handleSaveProfession: (profession: string) => Promise<void>;
  handleToggleAvailability: () => Promise<void>;
  handlePostJob: (params: {
    title?: string;
    profession: string;
    workCategory?: string;
    dailyWagePkr: number;
    locationAddress: string;
    description: string;
    workDate?: string;
    durationLabel?: string;
    contactPhone?: string;
    spacePhotoFile?: File | null;
  }) => Promise<void>;
  handleAcceptJob: (jobId: string) => Promise<void>;
  handleCompleteJob: (jobId: string, rating?: number) => Promise<void>;
  handleSendMessage: (text: string) => Promise<void>;
  toggleLiveLocationSharing: () => void;
  handleUpdateProfileInfo: (params: {
    fullName: string;
    bio?: string;
    expYears?: number;
    area?: string;
    city?: string;
    phone?: string;
    profession?: string;
  }) => Promise<boolean>;
  handleChangePassword: (params: {
    currentPassword: string;
    newPassword: string;
    confirmPassword: string;
  }) => Promise<boolean>;
  handleSignOut: () => Promise<void>;
}

const AppContext = createContext<AppContextValue | null>(null);

export const AppProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [currentScreenIndex, setCurrentScreenIndex] = useState(0);
  const [historyStack, setHistoryStack] = useState<number[]>([0]);
  const [currentLang, setCurrentLangState] = useState<AppLanguage>('en');
  const [selectedRole, setSelectedRole] = useState<UserRole>('household');
  const [authMode, setAuthMode] = useState<AuthMode>('register');
  const [showPassword, setShowPassword] = useState(false);
  const [forgotStep, setForgotStep] = useState<ForgotStep>('email');
  const [resetEmailValue, setResetEmailValue] = useState('');

  const [toastMessage, setToastMessage] = useState<string | null>(null);
  const [authBusy, setAuthBusy] = useState(false);
  const [dataLoading, setDataLoading] = useState(false);
  const [authError, setAuthError] = useState<string | null>(null);

  const [supabaseReady, setSupabaseReady] = useState(false);
  const [supabaseConfigured, setSupabaseConfigured] = useState(false);
  const [session, setSession] = useState<Session | null>(null);
  const [profile, setProfile] = useState<Profile | null>(null);
  const [privateDetails, setPrivateDetails] = useState<UserPrivateDetails | null>(null);

  const [jobs, setJobs] = useState<JobRecord[]>([]);
  const [selectedJobId, setSelectedJobId] = useState<string>('');
  const [nearbyWorkers, setNearbyWorkers] = useState<Profile[]>([]);
  const [messages, setMessages] = useState<MessageRecord[]>([]);
  const [activeChatPartner, setActiveChatPartner] = useState<ChatPartner | null>(null);
  const [trackedWorker, setTrackedWorker] = useState<Profile | null>(null);
  const [trackedWorkerLocation, setTrackedWorkerLocation] = useState<WorkerLocationRecord | null>(
    null,
  );
  const [isSharingLocation, setIsSharingLocation] = useState(false);
  const [onlineUserIds, setOnlineUserIds] = useState<string[]>([]);
  const [notifications, setNotifications] = useState<NotificationRecord[]>([]);

  const [voiceBioDraft, setVoiceBioDraft] = useState('');
  const [cnicDraft, setCnicDraft] = useState('');
  const [selectedProfession, setSelectedProfession] = useState('Mason (راج مستری)');

  const toastTimerRef = useRef<number | null>(null);
  const geoWatchIdRef = useRef<number | null>(null);

  const showToast = useCallback((msg: string) => {
    setToastMessage(msg);
    if (toastTimerRef.current) {
      window.clearTimeout(toastTimerRef.current);
    }
    toastTimerRef.current = window.setTimeout(() => {
      setToastMessage(null);
    }, 2800);
  }, []);

  const clearAuthError = useCallback(() => setAuthError(null), []);

  const goToScreen = useCallback((idx: number, replace = false) => {
    if (idx < 0 || idx >= 17) return;
    setAuthError(null);
    setCurrentScreenIndex(idx);
    setHistoryStack((prev) => {
      if (replace) return [idx];
      if (prev[prev.length - 1] === idx) return prev;
      return [...prev.slice(-15), idx];
    });
  }, []);

  const nextScreen = useCallback(() => {
    goToScreen(Math.min(16, currentScreenIndex + 1));
  }, [currentScreenIndex, goToScreen]);

  const prevScreen = useCallback(() => {
    setHistoryStack((prev) => {
      if (prev.length <= 1) {
        const homeIdx = profile?.role === 'household' ? 16 : session?.user ? 8 : 1;
        setCurrentScreenIndex(homeIdx);
        return [homeIdx];
      }
      const next = prev.slice(0, -1);
      setCurrentScreenIndex(next[next.length - 1]);
      return next;
    });
  }, [profile?.role, session?.user]);

  const hydrateUserData = useCallback(async (userId: string) => {
    setDataLoading(true);
    try {
      const [profRes, privRes, jobsRes, workersRes, msgsRes, notifsRes] = await Promise.allSettled([
        fetchCurrentProfile(userId),
        fetchPrivateDetails(userId),
        fetchJobs(),
        fetchNearbyWorkers(),
        fetchMessagesForUser(userId),
        fetchNotifications(userId),
      ]);

      const prof = profRes.status === 'fulfilled' ? profRes.value : null;
      const priv = privRes.status === 'fulfilled' ? privRes.value : null;
      const jobRows = jobsRes.status === 'fulfilled' ? jobsRes.value : [];
      const workerRows = workersRes.status === 'fulfilled' ? workersRes.value : [];
      const msgRows = msgsRes.status === 'fulfilled' ? msgsRes.value : [];
      const notifRows = notifsRes.status === 'fulfilled' ? notifsRes.value : [];

      if (prof) {
        setProfile(prof);
        setSelectedRole(prof.role);
        setCurrentLangState(prof.language || 'en');
        if (prof.voice_bio) setVoiceBioDraft(prof.voice_bio);
        if (prof.profession) setSelectedProfession(prof.profession);
      }
      if (priv) {
        setPrivateDetails(priv);
        if (priv.cnic_masked) setCnicDraft(priv.cnic_masked);
      }

      setJobs(jobRows);
      setSelectedJobId((prev) =>
        prev && jobRows.some((j) => j.id === prev) ? prev : jobRows[0]?.id || '',
      );
      setNearbyWorkers(workerRows);
      setMessages(msgRows);
      setNotifications(notifRows);

      const activeAssignedJob = jobRows.find(
        (j) =>
          j.status === 'in_progress' &&
          (j.household_id === userId || j.worker_id === userId) &&
          j.worker_id,
      );
      if (activeAssignedJob?.worker_id) {
        const loc = await fetchWorkerLocation(activeAssignedJob.worker_id).catch(() => null);
        if (loc) setTrackedWorkerLocation(loc);
        const matchedWorker = workerRows.find((w) => w.id === activeAssignedJob.worker_id);
        if (matchedWorker) setTrackedWorker(matchedWorker);
      }
    } catch (err) {
      console.error('Data hydration error:', err);
    } finally {
      setDataLoading(false);
    }
  }, []);

  const refreshLiveData = useCallback(async () => {
    if (!session?.user) return;
    await hydrateUserData(session.user.id);
  }, [hydrateUserData, session?.user]);

  useEffect(() => {
    let active = true;
    let authSub: { unsubscribe: () => void } | null = null;

    (async () => {
      const client = await initSupabaseClient();
      if (!active) return;

      setSupabaseConfigured(isSupabaseConfigured());
      setSupabaseReady(true);

      if (!client) return;

      const {
        data: { session: existingSession },
      } = await client.auth.getSession();

      if (!active) return;
      setSession(existingSession);
      if (existingSession?.user) {
        await hydrateUserData(existingSession.user.id);
      }

      const { data: listener } = client.auth.onAuthStateChange(async (event, nextSession) => {
        if (!active) return;
        setSession(nextSession);

        if (event === 'PASSWORD_RECOVERY') {
          setForgotStep('reset');
          goToScreen(3, true);
          showToast('Create your new password below.');
          return;
        }

        if (nextSession?.user) {
          await hydrateUserData(nextSession.user.id);
        } else {
          setProfile(null);
          setPrivateDetails(null);
          setJobs([]);
          setMessages([]);
          setNearbyWorkers([]);
          setNotifications([]);
          setTrackedWorker(null);
          setTrackedWorkerLocation(null);
          setActiveChatPartner(null);
        }
      });

      authSub = listener.subscription;
    })();

    return () => {
      active = false;
      authSub?.unsubscribe();
    };
  }, [goToScreen, hydrateUserData, showToast]);

  // Real-time Postgres + Presence subscriptions
  useEffect(() => {
    let active = true;
    let cleanupChannel: (() => void) | null = null;

    (async () => {
      const client = await initSupabaseClient();
      if (!client || !session?.user || !active) return;

      const uid = session.user.id;
      const channel = client
        .channel('rozgarconnect-realtime-hub', {
          config: {
            presence: {
              key: uid,
            },
          },
        })
        .on('presence', { event: 'sync' }, () => {
          const state = channel.presenceState();
          setOnlineUserIds(Object.keys(state));
        })
        .on('postgres_changes', { event: '*', schema: 'public', table: 'jobs' }, async () => {
          try {
            const latest = await fetchJobs();
            if (active) setJobs(latest);
          } catch {
            // Keep existing list on transient error
          }
        })
        .on('postgres_changes', { event: '*', schema: 'public', table: 'profiles' }, async () => {
          try {
            const [workers, myProf] = await Promise.all([
              fetchNearbyWorkers(),
              fetchCurrentProfile(uid),
            ]);
            if (!active) return;
            setNearbyWorkers(workers);
            if (myProf) setProfile(myProf);
          } catch {
            // Ignore transient refresh error
          }
        })
        .on('postgres_changes', { event: 'INSERT', schema: 'public', table: 'messages' }, (payload) => {
          const row = payload.new as MessageRecord;
          if (row.sender_id === uid || row.receiver_id === uid) {
            setMessages((prev) => (prev.some((m) => m.id === row.id) ? prev : [...prev, row]));
            if (row.receiver_id === uid) {
              showToast('New message received');
            }
          }
        })
        .on('postgres_changes', { event: 'UPDATE', schema: 'public', table: 'messages' }, (payload) => {
          const row = payload.new as MessageRecord;
          setMessages((prev) => prev.map((m) => (m.id === row.id ? row : m)));
        })
        .on(
          'postgres_changes',
          { event: '*', schema: 'public', table: 'worker_locations' },
          (payload) => {
            const loc = payload.new as WorkerLocationRecord;
            if (loc?.worker_id) {
              setTrackedWorkerLocation(loc);
            }
          },
        )
        .on(
          'postgres_changes',
          { event: 'INSERT', schema: 'public', table: 'notifications', filter: `user_id=eq.${uid}` },
          (payload) => {
            const notif = payload.new as NotificationRecord;
            setNotifications((prev) =>
              prev.some((n) => n.id === notif.id) ? prev : [notif, ...prev],
            );
            showToast(notif.title);
          },
        )
        .subscribe(async (status) => {
          if (status === 'SUBSCRIBED') {
            await channel.track({ user_id: uid, online_at: new Date().toISOString() });
          }
        });

      cleanupChannel = () => {
        client.removeChannel(channel);
      };
    })();

    return () => {
      active = false;
      cleanupChannel?.();
    };
  }, [session?.user, showToast]);

  // Clean up geolocation watcher on unmount
  useEffect(() => {
    return () => {
      if (geoWatchIdRef.current !== null && 'geolocation' in navigator) {
        navigator.geolocation.clearWatch(geoWatchIdRef.current);
      }
    };
  }, []);

  const setCurrentLang = useCallback(
    (lang: AppLanguage) => {
      setCurrentLangState(lang);
      if (session?.user) {
        updateOwnProfile(session.user.id, { language: lang })
          .then((updated) => setProfile(updated))
          .catch(() => {});
      }
    },
    [session?.user],
  );

  const openChatWith = useCallback(
    async (partner: ChatPartner) => {
      setActiveChatPartner(partner);
      goToScreen(14);
      if (session?.user && partner.id) {
        await markMessagesAsRead(session.user.id, partner.id);
        setMessages((prev) =>
          prev.map((m) =>
            m.sender_id === partner.id && m.receiver_id === session.user!.id
              ? { ...m, is_read: true }
              : m,
          ),
        );
      }
    },
    [goToScreen, session?.user],
  );

  const openLiveTrackingForWorker = useCallback(
    async (worker: Profile | null, jobId?: string | null) => {
      setTrackedWorker(worker);
      if (worker?.id) {
        try {
          const loc = await fetchWorkerLocation(worker.id);
          setTrackedWorkerLocation(loc);
        } catch {
          // Ignore if no location shared yet
        }
      } else if (jobId) {
        const job = jobs.find((j) => j.id === jobId);
        if (job?.worker_id) {
          try {
            const loc = await fetchWorkerLocation(job.worker_id);
            setTrackedWorkerLocation(loc);
          } catch {
            // Ignore
          }
        }
      }
      goToScreen(10);
    },
    [goToScreen, jobs],
  );

  const markNotificationsRead = useCallback(async () => {
    if (!session?.user) return;
    await markAllNotificationsRead(session.user.id);
    setNotifications((prev) => prev.map((n) => ({ ...n, is_read: true })));
  }, [session?.user]);

  const handleAuthRegister = useCallback(
    async (params: { fullName: string; email: string; password: string; confirmPassword: string }) => {
      setAuthBusy(true);
      setAuthError(null);
      try {
        const res = await signUpWithEmail({
          ...params,
          role: selectedRole,
          language: currentLang,
        });

        if (res.user && !res.session) {
          showToast('Account created! Verify your email inbox to sign in.');
          setAuthMode('login');
          return;
        }

        if (res.user) {
          await hydrateUserData(res.user.id);
        }

        if (selectedRole === 'household') {
          showToast('Welcome to RozgarConnect!');
          goToScreen(16, true);
        } else {
          showToast('Account created! Complete your worker verification.');
          goToScreen(4, true);
        }
      } catch (err) {
        const msg = err instanceof Error ? err.message : 'Registration failed.';
        setAuthError(msg);
      } finally {
        setAuthBusy(false);
      }
    },
    [currentLang, goToScreen, hydrateUserData, selectedRole, showToast],
  );

  const handleAuthLogin = useCallback(
    async (params: { email: string; password: string }) => {
      setAuthBusy(true);
      setAuthError(null);
      try {
        const res = await signInWithEmail(params);
        let resolvedRole: UserRole = 'worker';
        let needsOnboarding = false;
        if (res.user) {
          const prof = await fetchCurrentProfile(res.user.id);
          if (prof) {
            setProfile(prof);
            resolvedRole = prof.role;
            const onboarded = window.localStorage.getItem(`rc_onboarded_${prof.id}`) === '1';
            needsOnboarding =
              prof.role === 'worker' && !onboarded && !prof.is_verified && !prof.voice_bio;
          }
          await hydrateUserData(res.user.id);
        }
        showToast('Signed in successfully.');
        if (needsOnboarding) {
          goToScreen(4, true);
        } else {
          goToScreen(resolvedRole === 'household' ? 16 : 8, true);
        }
      } catch (err) {
        const msg = err instanceof Error ? err.message : 'Sign in failed.';
        setAuthError(msg);
      } finally {
        setAuthBusy(false);
      }
    },
    [goToScreen, hydrateUserData, showToast],
  );

  const handleForgotPassword = useCallback(
    async (email: string) => {
      setAuthBusy(true);
      setAuthError(null);
      try {
        setResetEmailValue(email.trim());
        await sendPasswordResetEmail(email);
        setForgotStep('sent');
        showToast('Password reset link sent!');
      } catch (err) {
        const msg = err instanceof Error ? err.message : 'Failed to send reset link.';
        setAuthError(msg);
      } finally {
        setAuthBusy(false);
      }
    },
    [showToast],
  );

  const handleUpdateRecoveryPassword = useCallback(
    async (newPassword: string, confirmPassword: string) => {
      if (newPassword !== confirmPassword) {
        setAuthError('Passwords do not match.');
        return;
      }
      setAuthBusy(true);
      setAuthError(null);
      try {
        await updateUserPassword(newPassword);
        const recoveryEmail = session?.user?.email || resetEmailValue;
        if (recoveryEmail) resetPasswordAttempts(recoveryEmail);
        showToast('Password updated! Please sign in.');
        setForgotStep('email');
        setAuthMode('login');
        goToScreen(2, true);
      } catch (err) {
        setAuthError(err instanceof Error ? err.message : 'Failed to update password.');
      } finally {
        setAuthBusy(false);
      }
    },
    [goToScreen, resetEmailValue, session?.user?.email, showToast],
  );

  const handleSaveVoiceBio = useCallback(
    async (bio: string, expYears?: number) => {
      setVoiceBioDraft(bio);
      if (session?.user) {
        setAuthBusy(true);
        try {
          const updated = await updateOwnProfile(session.user.id, {
            voice_bio: bio,
            experience_years: expYears ?? profile?.experience_years ?? 1,
          });
          setProfile(updated);
        } catch (err) {
          showToast(err instanceof Error ? err.message : 'Could not save voice bio.');
          setAuthBusy(false);
          return;
        } finally {
          setAuthBusy(false);
        }
      }
      goToScreen(6);
    },
    [goToScreen, profile?.experience_years, session?.user, showToast],
  );

  const handleSubmitCnic = useCallback(
    async (cnic: string, frontFile: File | null, backFile: File | null) => {
      setCnicDraft(cnic);
      if (!session?.user) {
        showToast('Please sign in first.');
        goToScreen(2, true);
        return;
      }
      setAuthBusy(true);
      try {
        const priv = await submitCnicVerification({
          userId: session.user.id,
          cnic,
          frontFile,
          backFile,
        });
        setPrivateDetails(priv);
        const refreshed = await fetchCurrentProfile(session.user.id);
        if (refreshed) setProfile(refreshed);
        showToast('CNIC verified securely!');
        const alreadyOnboarded = window.localStorage.getItem(`rc_onboarded_${session.user.id}`) === '1';
        if (profile?.role === 'household' || alreadyOnboarded) {
          goToScreen(15, true);
        } else {
          goToScreen(7);
        }
      } catch (err) {
        showToast(err instanceof Error ? err.message : 'CNIC verification failed.');
      } finally {
        setAuthBusy(false);
      }
    },
    [goToScreen, profile?.role, session?.user, showToast],
  );

  const handleSaveProfession = useCallback(
    async (profession: string) => {
      setSelectedProfession(profession);
      if (session?.user) {
        setAuthBusy(true);
        try {
          const updated = await updateOwnProfile(session.user.id, { profession });
          setProfile(updated);
          window.localStorage.setItem(`rc_onboarded_${session.user.id}`, '1');
          showToast('Profile ready! Welcome to RozgarConnect.');
        } catch (err) {
          showToast(err instanceof Error ? err.message : 'Failed to save profession.');
          setAuthBusy(false);
          return;
        } finally {
          setAuthBusy(false);
        }
      }
      goToScreen(8, true);
    },
    [goToScreen, session?.user, showToast],
  );

  const handleToggleAvailability = useCallback(async () => {
    if (!session?.user || !profile) return;
    try {
      const updated = await updateOwnProfile(session.user.id, {
        is_available: !profile.is_available,
      });
      setProfile(updated);
      showToast(updated.is_available ? 'Status: Available for work' : 'Status: Busy');
    } catch (err) {
      showToast(err instanceof Error ? err.message : 'Failed to update status.');
    }
  }, [profile, session?.user, showToast]);

  const handlePostJob = useCallback(
    async (params: {
      title?: string;
      profession: string;
      workCategory?: string;
      dailyWagePkr: number;
      locationAddress: string;
      description: string;
      workDate?: string;
      durationLabel?: string;
      contactPhone?: string;
      spacePhotoFile?: File | null;
    }) => {
      if (!session?.user) {
        showToast('Please sign in as a Household to post a job.');
        goToScreen(2, true);
        return;
      }

      setAuthBusy(true);
      try {
        const created = await postNewJob({
          householdId: session.user.id,
          ...params,
        });
        setJobs((prev) => (prev.some((j) => j.id === created.id) ? prev : [created, ...prev]));
        setSelectedJobId(created.id);
        showToast('Job published live to nearby workers!');
        goToScreen(12);
      } catch (err) {
        showToast(err instanceof Error ? err.message : 'Failed to post job.');
      } finally {
        setAuthBusy(false);
      }
    },
    [goToScreen, session?.user, showToast],
  );

  const handleAcceptJob = useCallback(
    async (jobId: string) => {
      if (!session?.user) {
        showToast('Sign in as a Worker to accept jobs.');
        goToScreen(2, true);
        return;
      }

      setAuthBusy(true);
      try {
        const updated = await acceptJobOffer(jobId);
        await refreshLiveData();
        showToast('Job accepted! Share your live arrival status.');
        if (profile) {
          setTrackedWorker(profile);
        }
        if (updated?.id) setSelectedJobId(updated.id);
        goToScreen(10);
      } catch (err) {
        showToast(err instanceof Error ? err.message : 'Could not accept job.');
      } finally {
        setAuthBusy(false);
      }
    },
    [goToScreen, profile, refreshLiveData, session?.user, showToast],
  );

  const handleCompleteJob = useCallback(
    async (jobId: string, rating = 5) => {
      if (!session?.user) return;
      setAuthBusy(true);
      try {
        await completeJobOffer(jobId, rating);
        await refreshLiveData();
        showToast(`Job completed and worker rated ${rating}★!`);
      } catch (err) {
        showToast(err instanceof Error ? err.message : 'Could not complete job.');
      } finally {
        setAuthBusy(false);
      }
    },
    [refreshLiveData, session?.user, showToast],
  );

  const handleSendMessage = useCallback(
    async (text: string) => {
      if (!text.trim() || !session?.user || !activeChatPartner?.id) return;
      try {
        const sent = await sendChatMessage({
          senderId: session.user.id,
          receiverId: activeChatPartner.id,
          jobId: activeChatPartner.jobId || null,
          text,
          sourceLang: currentLang,
          targetLang: currentLang === 'ps' ? 'ur' : 'en',
        });
        setMessages((prev) => (prev.some((m) => m.id === sent.id) ? prev : [...prev, sent]));
      } catch (err) {
        showToast(err instanceof Error ? err.message : 'Failed to send message.');
      }
    },
    [activeChatPartner, currentLang, session?.user, showToast],
  );

  const toggleLiveLocationSharing = useCallback(() => {
    if (!session?.user) {
      showToast('Sign in to share live GPS.');
      return;
    }

    if (isSharingLocation) {
      if (geoWatchIdRef.current !== null && 'geolocation' in navigator) {
        navigator.geolocation.clearWatch(geoWatchIdRef.current);
        geoWatchIdRef.current = null;
      }
      setIsSharingLocation(false);
      showToast('Live GPS sharing paused.');
      return;
    }

    const pushCoords = async (lat: number, lng: number) => {
      try {
        const loc = await upsertWorkerLocation({
          workerId: session.user!.id,
          jobId: selectedJobId || null,
          latitude: lat,
          longitude: lng,
          etaMinutes: 8,
          distanceKm: 1.4,
        });
        setTrackedWorkerLocation(loc);
      } catch (err) {
        showToast(err instanceof Error ? err.message : 'Location update failed.');
      }
    };

    if ('geolocation' in navigator) {
      setIsSharingLocation(true);
      showToast('Live GPS sharing started.');
      geoWatchIdRef.current = navigator.geolocation.watchPosition(
        (pos) => {
          void pushCoords(pos.coords.latitude, pos.coords.longitude);
        },
        () => {
          void pushCoords(33.9985, 71.4496);
        },
        { enableHighAccuracy: true, maximumAge: 5000 },
      );
    } else {
      setIsSharingLocation(true);
      void pushCoords(33.9985, 71.4496);
      showToast('Live location updated.');
    }
  }, [isSharingLocation, selectedJobId, session?.user, showToast]);

  const handleUpdateProfileInfo = useCallback(
    async (params: {
      fullName: string;
      bio?: string;
      expYears?: number;
      area?: string;
      city?: string;
      phone?: string;
      profession?: string;
    }): Promise<boolean> => {
      if (!session?.user) return false;
      setAuthBusy(true);
      try {
        const updated = await updateOwnProfile(session.user.id, {
          full_name: params.fullName,
          voice_bio: params.bio,
          experience_years: params.expYears,
          area: params.area,
          city: params.city,
          phone: params.phone,
          profession: params.profession,
        });
        setProfile(updated);
        setVoiceBioDraft(updated.voice_bio);
        if (updated.profession) setSelectedProfession(updated.profession);
        showToast('Profile updated successfully!');
        return true;
      } catch (err) {
        showToast(err instanceof Error ? err.message : 'Failed to update profile.');
        return false;
      } finally {
        setAuthBusy(false);
      }
    },
    [session?.user, showToast],
  );

  const handleChangePassword = useCallback(
    async (params: {
      currentPassword: string;
      newPassword: string;
      confirmPassword: string;
    }): Promise<boolean> => {
      const userEmail = session?.user?.email;
      if (!userEmail) {
        showToast('Please sign in first.');
        return false;
      }
      setAuthBusy(true);
      try {
        await changePasswordWithCurrentVerification({
          email: userEmail,
          currentPassword: params.currentPassword,
          newPassword: params.newPassword,
          confirmPassword: params.confirmPassword,
        });
        showToast('Password changed securely!');
        return true;
      } catch (err) {
        showToast(err instanceof Error ? err.message : 'Failed to change password.');
        return false;
      } finally {
        setAuthBusy(false);
      }
    },
    [session?.user?.email, showToast],
  );

  const handleSignOut = useCallback(async () => {
    if (geoWatchIdRef.current !== null && 'geolocation' in navigator) {
      navigator.geolocation.clearWatch(geoWatchIdRef.current);
      geoWatchIdRef.current = null;
    }
    setIsSharingLocation(false);
    try {
      await signOutUser();
    } catch {
      // Clear local state regardless
    }
    setAuthMode('login');
    setForgotStep('email');
    goToScreen(1, true);
    showToast('Signed out securely.');
  }, [goToScreen, showToast]);

  const selectedJob = useMemo(
    () => jobs.find((j) => j.id === selectedJobId) || jobs[0] || null,
    [jobs, selectedJobId],
  );

  const unreadMessagesCount = useMemo(() => {
    if (!session?.user) return 0;
    return messages.filter((m) => m.receiver_id === session.user!.id && !m.is_read).length;
  }, [messages, session?.user]);

  const unreadNotificationsCount = useMemo(
    () => notifications.filter((n) => !n.is_read).length,
    [notifications],
  );

  return (
    <AppContext.Provider
      value={{
        currentScreenIndex,
        currentLang,
        selectedRole,
        authMode,
        showPassword,
        forgotStep,
        resetEmailValue,
        toastMessage,
        authBusy,
        dataLoading,
        authError,
        supabaseReady,
        supabaseConfigured,
        session,
        user: session?.user ?? null,
        profile,
        privateDetails,
        jobs,
        selectedJob,
        nearbyWorkers,
        messages,
        activeChatPartner,
        trackedWorker,
        trackedWorkerLocation,
        isSharingLocation,
        onlineUserIds,
        notifications,
        unreadMessagesCount,
        unreadNotificationsCount,
        voiceBioDraft,
        cnicDraft,
        selectedProfession,
        setCurrentLang,
        setSelectedRole,
        setAuthMode,
        setShowPassword,
        setForgotStep,
        setResetEmailValue,
        setSelectedJobId,
        setVoiceBioDraft,
        setCnicDraft,
        setSelectedProfession,
        clearAuthError,
        showToast,
        goToScreen,
        nextScreen,
        prevScreen,
        openChatWith,
        openLiveTrackingForWorker,
        markNotificationsRead,
        refreshLiveData,
        handleAuthRegister,
        handleAuthLogin,
        handleForgotPassword,
        handleUpdateRecoveryPassword,
        handleSaveVoiceBio,
        handleSubmitCnic,
        handleSaveProfession,
        handleToggleAvailability,
        handlePostJob,
        handleAcceptJob,
        handleCompleteJob,
        handleSendMessage,
        toggleLiveLocationSharing,
        handleUpdateProfileInfo,
        handleChangePassword,
        handleSignOut,
      }}
    >
      {children}
    </AppContext.Provider>
  );
};

export function useApp(): AppContextValue {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useApp must be used within AppProvider');
  return ctx;
}
