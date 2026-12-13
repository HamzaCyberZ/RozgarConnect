import React, { useEffect, useRef, useState } from 'react';
import { useApp } from '../context/AppContext';
import { getPasswordAttemptState, MAX_PASSWORD_ATTEMPTS } from '../lib/security';
import { getTranslations } from '../lib/translations';

interface SpeechRecognitionAlternative {
  transcript: string;
}
interface SpeechRecognitionResult {
  [index: number]: SpeechRecognitionAlternative;
}
interface SpeechRecognitionEventLike {
  results: { [index: number]: SpeechRecognitionResult; length: number };
}
interface SpeechRecognitionLike {
  lang: string;
  interimResults: boolean;
  maxAlternatives: number;
  onresult: ((ev: SpeechRecognitionEventLike) => void) | null;
  onerror: (() => void) | null;
  onend: (() => void) | null;
  start: () => void;
  stop: () => void;
}

export const SplashScreen: React.FC = () => {
  const { currentLang, goToScreen, profile, session, supabaseReady } = useApp();
  const t = getTranslations(currentLang);

  useEffect(() => {
    if (!supabaseReady) return;
    const timer = window.setTimeout(() => {
      if (session?.user && profile) {
        const onboarded = window.localStorage.getItem(`rc_onboarded_${profile.id}`) === '1';
        if (profile.role === 'worker' && !onboarded && !profile.is_verified && !profile.voice_bio) {
          goToScreen(4, true);
        } else {
          goToScreen(profile.role === 'household' ? 16 : 8, true);
        }
      } else {
        goToScreen(1, true);
      }
    }, 1800);
    return () => window.clearTimeout(timer);
  }, [goToScreen, profile, session?.user, supabaseReady]);

  return (
    <div
      onClick={() => {
        if (!supabaseReady) return;
        if (session?.user && profile) {
          goToScreen(profile.role === 'household' ? 16 : 8, true);
        } else {
          goToScreen(1, true);
        }
      }}
      className="flex-1 bg-gradient-to-b from-deepGreen via-emerald-900 to-slate-950 flex flex-col items-center justify-center p-8 text-center relative overflow-hidden cursor-pointer"
    >
      <div className="absolute w-72 h-72 bg-emerald-500/20 rounded-full blur-3xl animate-pulse"></div>

      <div className="relative z-10 flex flex-col items-center animate-fade-in-up">
        <div className="relative flex items-center justify-center mb-6">
          <div
            className="absolute w-32 h-32 rounded-[36px] border border-emerald-400/30 animate-ping"
            style={{ animationDuration: '2.5s' }}
          ></div>
          <div className="w-24 h-24 bg-gradient-to-tr from-emerald-500 via-emerald-400 to-teal-300 text-deepGreen rounded-[28px] flex items-center justify-center shadow-2xl shadow-emerald-950/80 animate-splash-float">
            <i className="fa-solid fa-hands-holding-child text-4xl"></i>
          </div>
        </div>

        <h1 className="text-3xl font-extrabold tracking-tight text-white mb-1.5">{t.splashTitle}</h1>
        <p className="text-sm text-emerald-300/90 font-urdu tracking-wide">
          روزگار کنیکٹ • روزګار کنیکټ
        </p>

        <div className="w-36 h-1 bg-white/15 rounded-full overflow-hidden mt-8">
          <div className="h-full bg-emerald-400 rounded-full animate-splash-progress"></div>
        </div>
      </div>
    </div>
  );
};

export const GetStartedScreen: React.FC = () => {
  const { currentLang, setCurrentLang, setAuthMode, goToScreen } = useApp();
  const t = getTranslations(currentLang);

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between overflow-hidden">
      <div className="bg-gradient-to-br from-emerald-700 via-emerald-600 to-teal-600 pt-10 pb-8 px-6 rounded-b-[36px] text-white shadow-lg relative overflow-hidden">
        <div className="absolute -right-8 -top-8 w-36 h-36 bg-white/10 rounded-full blur-xl"></div>
        <div className="flex items-center justify-between mb-6 relative z-10">
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded-xl bg-white/20 backdrop-blur flex items-center justify-center">
              <i className="fa-solid fa-hands-holding-child text-sm"></i>
            </div>
            <span className="font-bold text-sm tracking-wide">RozgarConnect</span>
          </div>
          <div className="flex items-center gap-1 bg-white/15 backdrop-blur px-1.5 py-1 rounded-xl">
            {(['en', 'ur', 'ps'] as const).map((lang) => (
              <button
                key={lang}
                type="button"
                onClick={() => setCurrentLang(lang)}
                className={`px-2 py-0.5 rounded-lg text-[10px] font-bold transition ${
                  currentLang === lang ? 'bg-white text-emerald-800 shadow-sm' : 'text-white/85 hover:text-white'
                }`}
              >
                {lang === 'en' ? 'EN' : lang === 'ur' ? 'اردو' : 'پښتو'}
              </button>
            ))}
          </div>
        </div>

        <div className="bg-white/10 backdrop-blur-md border border-white/20 rounded-2xl p-4 relative z-10">
          <div className="flex items-center justify-between mb-3">
            <div className="flex items-center gap-2.5">
              <div className="w-10 h-10 rounded-xl bg-amber-400 text-slate-900 flex items-center justify-center font-bold shadow">
                <i className="fa-solid fa-helmet-safety"></i>
              </div>
              <div>
                <div className="text-xs font-bold">Verified Skilled Workers</div>
                <div className="text-[10px] text-emerald-100">CNIC &amp; Community Checked</div>
              </div>
            </div>
            <span className="px-2 py-0.5 bg-emerald-400/30 text-white rounded-md text-[10px] font-bold">
              Peshawar, PK
            </span>
          </div>
          <div className="grid grid-cols-3 gap-2 pt-2 border-t border-white/15 text-center">
            <div>
              <div className="text-xs font-bold">Voice First</div>
              <div className="text-[9px] text-emerald-100">Urdu &amp; Pashto</div>
            </div>
            <div className="border-x border-white/15">
              <div className="text-xs font-bold">Live Map</div>
              <div className="text-[9px] text-emerald-100">Real-Time ETA</div>
            </div>
            <div>
              <div className="text-xs font-bold">Fair Wages</div>
              <div className="text-[9px] text-emerald-100">Direct PKR Pay</div>
            </div>
          </div>
        </div>
      </div>

      <div className="p-6 flex-1 flex flex-col justify-between gap-4">
        <div className="flex-1 flex items-center justify-center">
          <img
            src="/assets/aistudio/images_7dec6094.jpg"
            alt="RozgarConnect Workers"
            className="w-full h-full max-h-[240px] object-cover rounded-2xl shadow-md border border-slate-200"
          />
        </div>

        <div className="space-y-3">
          <button
            type="button"
            onClick={() => {
              setAuthMode('register');
              goToScreen(2);
            }}
            className="w-full bg-emeraldPrimary text-white font-bold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition active:scale-95 text-sm flex items-center justify-center gap-2"
          >
            <span>{t.getStartedBtn}</span>
            <i className="fa-solid fa-arrow-right"></i>
          </button>

          <p className="text-center text-[11px] text-secondaryText">
            Already have an account?{' '}
            <button
              type="button"
              onClick={() => {
                setAuthMode('login');
                goToScreen(2);
              }}
              className="text-emerald-700 font-bold hover:underline"
            >
              Sign In
            </button>
          </p>
        </div>
      </div>
    </div>
  );
};

export const EmailAuthScreen: React.FC = () => {
  const {
    currentLang,
    authMode,
    selectedRole,
    showPassword,
    authBusy,
    authError,
    setAuthMode,
    setSelectedRole,
    setShowPassword,
    setForgotStep,
    setResetEmailValue,
    clearAuthError,
    goToScreen,
    handleAuthRegister,
    handleAuthLogin,
  } = useApp();

  const t = getTranslations(currentLang);
  const isRegister = authMode === 'register';

  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');

  const attemptState = !isRegister && email.trim() ? getPasswordAttemptState(email) : null;

  const onSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (isRegister) {
      await handleAuthRegister({ fullName, email, password, confirmPassword });
    } else {
      await handleAuthLogin({ email, password });
    }
  };

  return (
    <form
      onSubmit={onSubmit}
      className="flex-1 bg-lightBg flex flex-col justify-between p-6 overflow-y-auto app-scrollbar"
    >
      <div>
        <div className="flex items-center justify-between mb-4 pt-2">
          <button
            type="button"
            onClick={() => goToScreen(1, true)}
            className="w-9 h-9 rounded-xl bg-white border border-slate-200 text-primaryText flex items-center justify-center shadow-sm"
          >
            <i className="fa-solid fa-arrow-left text-xs"></i>
          </button>
          <span className="text-xs bg-emerald-100 text-emerald-800 px-3 py-1 rounded-full font-semibold">
            {isRegister ? 'New User Registration' : 'Member Sign In'}
          </span>
        </div>

        <div className="bg-white p-1 rounded-xl border border-slate-200 flex items-center mb-4 shadow-sm">
          <button
            type="button"
            onClick={() => {
              clearAuthError();
              setAuthMode('register');
            }}
            className={`flex-1 py-2 rounded-lg text-xs font-bold transition ${
              isRegister ? 'bg-emerald-600 text-white shadow' : 'text-secondaryText hover:text-primaryText'
            }`}
          >
            New User (Register)
          </button>
          <button
            type="button"
            onClick={() => {
              clearAuthError();
              setAuthMode('login');
            }}
            className={`flex-1 py-2 rounded-lg text-xs font-bold transition ${
              !isRegister ? 'bg-emerald-600 text-white shadow' : 'text-secondaryText hover:text-primaryText'
            }`}
          >
            Already Account (Sign In)
          </button>
        </div>

        <h2 className="text-xl font-bold text-primaryText mb-1">
          {isRegister ? t.registerTitle : t.loginTitle}
        </h2>
        <p className="text-xs text-secondaryText mb-4">
          {isRegister ? t.registerSub : t.loginSub}
        </p>

        {authError && (
          <div className="mb-3 p-3 rounded-xl bg-red-50 border border-red-200 text-red-700 text-[11px] font-medium flex items-start gap-2">
            <i className="fa-solid fa-circle-exclamation mt-0.5"></i>
            <span>{authError}</span>
          </div>
        )}

        {!isRegister && attemptState && attemptState.count > 0 && (
          <div
            className={`mb-3 p-3 rounded-xl border text-[11px] font-medium flex items-center justify-between gap-2 ${
              attemptState.isLocked
                ? 'bg-red-50 border-red-200 text-red-700'
                : 'bg-amber-50 border-amber-200 text-amber-800'
            }`}
          >
            <span>
              <i className="fa-solid fa-shield-halved mr-1.5"></i>
              {attemptState.isLocked
                ? `Limit reached (${MAX_PASSWORD_ATTEMPTS}/${MAX_PASSWORD_ATTEMPTS} attempts)`
                : `Attempts: ${attemptState.count}/${MAX_PASSWORD_ATTEMPTS} (${attemptState.remaining} left)`}
            </span>
            <button
              type="button"
              onClick={() => {
                if (email.trim()) setResetEmailValue(email.trim());
                setForgotStep('email');
                goToScreen(3);
              }}
              className="font-bold underline shrink-0"
            >
              Reset Password
            </button>
          </div>
        )}

        {isRegister && (
          <>
            <label className="block text-[10px] font-bold text-primaryText uppercase tracking-wider mb-1.5">
              Account Type:
            </label>
            <div className="grid grid-cols-2 gap-2.5 mb-4">
              <button
                type="button"
                onClick={() => setSelectedRole('household')}
                className={`p-2.5 rounded-2xl border-2 text-left transition flex items-center gap-2.5 ${
                  selectedRole === 'household'
                    ? 'bg-softMint border-emerald-600 shadow-sm'
                    : 'bg-white border-slate-200 hover:border-emerald-400'
                }`}
              >
                <div
                  className={`w-8 h-8 rounded-xl flex items-center justify-center shrink-0 ${
                    selectedRole === 'household'
                      ? 'bg-emerald-600 text-white'
                      : 'bg-slate-100 text-secondaryText'
                  }`}
                >
                  <i className="fa-solid fa-house-user text-xs"></i>
                </div>
                <div>
                  <div className="text-xs font-bold text-primaryText">User / Home</div>
                  <div className="text-[9px] text-secondaryText">Hire Workers</div>
                </div>
              </button>

              <button
                type="button"
                onClick={() => setSelectedRole('worker')}
                className={`p-2.5 rounded-2xl border-2 text-left transition flex items-center gap-2.5 ${
                  selectedRole === 'worker'
                    ? 'bg-softMint border-emerald-600 shadow-sm'
                    : 'bg-white border-slate-200 hover:border-emerald-400'
                }`}
              >
                <div
                  className={`w-8 h-8 rounded-xl flex items-center justify-center shrink-0 ${
                    selectedRole === 'worker'
                      ? 'bg-emerald-600 text-white'
                      : 'bg-slate-100 text-secondaryText'
                  }`}
                >
                  <i className="fa-solid fa-helmet-safety text-xs"></i>
                </div>
                <div>
                  <div className="text-xs font-bold text-primaryText">Worker</div>
                  <div className="text-[9px] text-secondaryText">Find Daily Jobs</div>
                </div>
              </button>
            </div>
          </>
        )}

        <div className="space-y-3 animate-fade-in-up">
          {isRegister && (
            <div>
              <label className="block text-xs font-bold text-primaryText mb-1">Full Name</label>
              <div className="relative">
                <i className="fa-solid fa-user absolute left-3.5 top-3.5 text-slate-400 text-xs"></i>
                <input
                  type="text"
                  required
                  value={fullName}
                  onChange={(e) => setFullName(e.target.value)}
                  placeholder="Enter your full name"
                  className="w-full pl-9 pr-4 py-3 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none shadow-sm"
                />
              </div>
            </div>
          )}

          <div>
            <label className="block text-xs font-bold text-primaryText mb-1">Email Address</label>
            <div className="relative">
              <i className="fa-solid fa-envelope absolute left-3.5 top-3.5 text-slate-400 text-xs"></i>
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="name@example.com"
                autoComplete="email"
                className="w-full pl-9 pr-4 py-3 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none shadow-sm"
              />
            </div>
          </div>

          <div>
            <div className="flex items-center justify-between mb-1">
              <label className="block text-xs font-bold text-primaryText">Password</label>
              {!isRegister && (
                <button
                  type="button"
                  onClick={() => {
                    if (email.trim()) setResetEmailValue(email.trim());
                    setForgotStep('email');
                    goToScreen(3);
                  }}
                  className="text-[10px] text-emerald-700 font-bold hover:underline"
                >
                  Forgot Password?
                </button>
              )}
            </div>
            <div className="relative">
              <i className="fa-solid fa-lock absolute left-3.5 top-3.5 text-slate-400 text-xs"></i>
              <input
                type={showPassword ? 'text' : 'password'}
                required
                minLength={8}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Min 8 characters"
                autoComplete={isRegister ? 'new-password' : 'current-password'}
                className="w-full pl-9 pr-10 py-3 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none shadow-sm"
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="absolute right-3.5 top-3 text-slate-400 hover:text-primaryText text-xs"
              >
                <i className={`fa-solid ${showPassword ? 'fa-eye-slash' : 'fa-eye'}`}></i>
              </button>
            </div>
          </div>

          {isRegister && (
            <div>
              <label className="block text-xs font-bold text-primaryText mb-1">
                Confirm Password
              </label>
              <div className="relative">
                <i className="fa-solid fa-shield-halved absolute left-3.5 top-3.5 text-slate-400 text-xs"></i>
                <input
                  type={showPassword ? 'text' : 'password'}
                  required
                  minLength={8}
                  value={confirmPassword}
                  onChange={(e) => setConfirmPassword(e.target.value)}
                  placeholder="Re-enter password"
                  autoComplete="new-password"
                  className="w-full pl-9 pr-4 py-3 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none shadow-sm"
                />
              </div>
            </div>
          )}
        </div>
      </div>

      <div className="pt-4 space-y-2.5">
        <button
          type="submit"
          disabled={authBusy || Boolean(!isRegister && attemptState?.isLocked)}
          className="w-full bg-emeraldPrimary text-white font-bold py-3.5 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition active:scale-95 text-sm flex items-center justify-center gap-2 disabled:opacity-60"
        >
          <span>
            {authBusy
              ? 'Please wait...'
              : isRegister
                ? selectedRole === 'household'
                  ? 'Create User / Home Account'
                  : 'Create Worker Account'
                : 'Sign In with Email'}
          </span>
          <i className={`fa-solid ${authBusy ? 'fa-spinner fa-spin' : 'fa-arrow-right'}`}></i>
        </button>

        <p className="text-center text-[11px] text-secondaryText">
          {isRegister ? (
            <>
              Already have an account?{' '}
              <button
                type="button"
                onClick={() => {
                  clearAuthError();
                  setAuthMode('login');
                }}
                className="text-emerald-700 font-bold hover:underline"
              >
                Sign In
              </button>
            </>
          ) : (
            <>
              New user?{' '}
              <button
                type="button"
                onClick={() => {
                  clearAuthError();
                  setAuthMode('register');
                }}
                className="text-emerald-700 font-bold hover:underline"
              >
                Create an Account
              </button>
            </>
          )}
        </p>
      </div>
    </form>
  );
};

export const ForgotPasswordScreen: React.FC = () => {
  const {
    currentLang,
    forgotStep,
    resetEmailValue,
    authBusy,
    authError,
    setAuthMode,
    setForgotStep,
    setResetEmailValue,
    goToScreen,
    handleForgotPassword,
    handleUpdateRecoveryPassword,
  } = useApp();

  const t = getTranslations(currentLang);
  const [newPassword, setNewPassword] = useState('');
  const [confirmNewPassword, setConfirmNewPassword] = useState('');

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between p-6 overflow-y-auto app-scrollbar">
      <div>
        <div className="flex items-center justify-between mb-6 pt-2">
          <button
            type="button"
            onClick={() => {
              setAuthMode('login');
              setForgotStep('email');
              goToScreen(2, true);
            }}
            className="w-9 h-9 rounded-xl bg-white border border-slate-200 text-primaryText flex items-center justify-center shadow-sm"
          >
            <i className="fa-solid fa-arrow-left text-xs"></i>
          </button>
          <span className="text-xs bg-emerald-100 text-emerald-800 px-3 py-1 rounded-full font-semibold">
            Account Recovery
          </span>
        </div>

        {authError && (
          <div className="mb-3 p-3 rounded-xl bg-red-50 border border-red-200 text-red-700 text-[11px] font-medium flex items-start gap-2">
            <i className="fa-solid fa-circle-exclamation mt-0.5"></i>
            <span>{authError}</span>
          </div>
        )}

        {forgotStep === 'reset' ? (
          <div className="animate-fade-in-up">
            <div className="w-14 h-14 rounded-2xl bg-softMint border border-emerald-200 text-emerald-700 flex items-center justify-center mb-4 shadow-sm">
              <i className="fa-solid fa-shield-halved text-xl"></i>
            </div>
            <h2 className="text-2xl font-bold text-primaryText mb-1.5">Set New Password</h2>
            <p className="text-xs text-secondaryText leading-relaxed mb-6">
              Enter your new password below to complete account recovery.
            </p>
            <div className="space-y-3">
              <div>
                <label className="block text-xs font-bold text-primaryText mb-1">New Password</label>
                <input
                  type="password"
                  minLength={8}
                  value={newPassword}
                  onChange={(e) => setNewPassword(e.target.value)}
                  placeholder="Min 8 characters"
                  className="w-full px-4 py-3.5 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none shadow-sm"
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-primaryText mb-1">
                  Confirm New Password
                </label>
                <input
                  type="password"
                  minLength={8}
                  value={confirmNewPassword}
                  onChange={(e) => setConfirmNewPassword(e.target.value)}
                  placeholder="Re-enter new password"
                  className="w-full px-4 py-3.5 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none shadow-sm"
                />
              </div>
            </div>
          </div>
        ) : forgotStep === 'email' ? (
          <div className="animate-fade-in-up">
            <div className="w-14 h-14 rounded-2xl bg-softMint border border-emerald-200 text-emerald-700 flex items-center justify-center mb-4 shadow-sm">
              <i className="fa-solid fa-key text-xl"></i>
            </div>

            <h2 className="text-2xl font-bold text-primaryText mb-1.5">{t.forgotTitle}</h2>
            <p className="text-xs text-secondaryText leading-relaxed mb-6">{t.forgotSub}</p>

            <div className="space-y-4">
              <div>
                <label className="block text-xs font-bold text-primaryText mb-1.5">
                  Registered Email Address
                </label>
                <div className="relative">
                  <i className="fa-solid fa-envelope absolute left-3.5 top-3.5 text-slate-400 text-xs"></i>
                  <input
                    type="email"
                    value={resetEmailValue}
                    onChange={(e) => setResetEmailValue(e.target.value)}
                    placeholder="name@example.com"
                    className="w-full pl-9 pr-4 py-3.5 bg-white border border-slate-200 rounded-xl text-xs font-semibold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none shadow-sm"
                  />
                </div>
              </div>

              <div className="p-3.5 bg-white rounded-2xl border border-slate-200 flex items-start gap-2.5 shadow-sm">
                <i className="fa-solid fa-circle-info text-emerald-600 text-xs mt-0.5"></i>
                <p className="text-[11px] text-secondaryText leading-relaxed">
                  Check your inbox and spam folder for the secure password reset link sent to your
                  registered email.
                </p>
              </div>
            </div>
          </div>
        ) : (
          <div className="animate-fade-in-up text-center pt-4">
            <div className="w-16 h-16 rounded-full bg-emerald-100 text-emerald-700 flex items-center justify-center mx-auto mb-4 shadow-inner">
              <i className="fa-solid fa-envelope-circle-check text-2xl"></i>
            </div>

            <h2 className="text-xl font-bold text-primaryText mb-1.5">Reset Link Sent!</h2>
            <p className="text-xs text-secondaryText leading-relaxed mb-5">
              We sent a password recovery link to:
              <br />
              <span className="font-bold text-primaryText">{resetEmailValue}</span>
            </p>

            <div className="bg-white p-4 rounded-2xl border border-slate-200 text-left space-y-2.5 shadow-sm mb-4">
              <div className="flex items-center gap-2 text-xs font-bold text-primaryText">
                <span className="w-5 h-5 rounded-full bg-emerald-600 text-white text-[10px] flex items-center justify-center">
                  1
                </span>
                <span>Open the email in your inbox</span>
              </div>
              <div className="flex items-center gap-2 text-xs font-bold text-primaryText">
                <span className="w-5 h-5 rounded-full bg-emerald-600 text-white text-[10px] flex items-center justify-center">
                  2
                </span>
                <span>Tap &quot;Reset My Password&quot;</span>
              </div>
              <div className="flex items-center gap-2 text-xs font-bold text-primaryText">
                <span className="w-5 h-5 rounded-full bg-emerald-600 text-white text-[10px] flex items-center justify-center">
                  3
                </span>
                <span>Create a new password &amp; sign in</span>
              </div>
            </div>

            <button
              type="button"
              disabled={authBusy}
              onClick={() => void handleForgotPassword(resetEmailValue)}
              className="text-xs text-emerald-700 font-bold hover:underline"
            >
              Didn&apos;t receive it? Resend Email
            </button>
          </div>
        )}
      </div>

      <div className="pt-4 space-y-2.5">
        {forgotStep === 'reset' ? (
          <button
            type="button"
            disabled={authBusy}
            onClick={() => void handleUpdateRecoveryPassword(newPassword, confirmNewPassword)}
            className="w-full bg-emeraldPrimary text-white font-bold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition active:scale-95 text-sm flex items-center justify-center gap-2 disabled:opacity-60"
          >
            <span>{authBusy ? 'Updating...' : 'Update Password'}</span>
            <i className={`fa-solid ${authBusy ? 'fa-spinner fa-spin' : 'fa-check'}`}></i>
          </button>
        ) : forgotStep === 'email' ? (
          <button
            type="button"
            disabled={authBusy}
            onClick={() => void handleForgotPassword(resetEmailValue)}
            className="w-full bg-emeraldPrimary text-white font-bold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition active:scale-95 text-sm flex items-center justify-center gap-2 disabled:opacity-60"
          >
            <span>{authBusy ? 'Sending...' : 'Send Reset Link'}</span>
            <i className={`fa-solid ${authBusy ? 'fa-spinner fa-spin' : 'fa-paper-plane'}`}></i>
          </button>
        ) : (
          <button
            type="button"
            onClick={() => {
              setAuthMode('login');
              setForgotStep('email');
              goToScreen(2, true);
            }}
            className="w-full bg-emeraldPrimary text-white font-bold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition active:scale-95 text-sm flex items-center justify-center gap-2"
          >
            <span>Back to Sign In</span>
            <i className="fa-solid fa-arrow-right"></i>
          </button>
        )}

        <p className="text-center text-[11px] text-secondaryText">
          Remembered your password?{' '}
          <button
            type="button"
            onClick={() => {
              setAuthMode('login');
              setForgotStep('email');
              goToScreen(2, true);
            }}
            className="text-emerald-700 font-bold hover:underline"
          >
            Sign In
          </button>
        </p>
      </div>
    </div>
  );
};

export const LanguageSelectionScreen: React.FC = () => {
  const { currentLang, profile, selectedRole, setCurrentLang, prevScreen, goToScreen } = useApp();

  const options: Array<{ code: 'ur' | 'ps' | 'en'; title: string; sub: string; urduFont?: boolean }> = [
    { code: 'ur', title: 'اردو', sub: 'Urdu (Pakistan)', urduFont: true },
    { code: 'ps', title: 'پښتو', sub: 'Pashto (KPK)', urduFont: true },
    { code: 'en', title: 'English', sub: 'English' },
  ];

  const effectiveRole = profile?.role || selectedRole;

  const handleContinue = () => {
    if (effectiveRole === 'household') {
      goToScreen(16, true);
    } else if (profile?.is_verified && profile?.profession) {
      goToScreen(8, true);
    } else {
      goToScreen(5);
    }
  };

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between p-6">
      <div>
        <div className="flex items-center justify-between mb-6 pt-2">
          <button
            type="button"
            onClick={prevScreen}
            className="w-9 h-9 rounded-xl bg-white border border-slate-200 text-primaryText flex items-center justify-center shadow-sm"
          >
            <i className="fa-solid fa-arrow-left text-xs"></i>
          </button>
          <span className="text-xs bg-emerald-100 text-emerald-800 px-3 py-1 rounded-full font-semibold">
            Step 1 of 4
          </span>
        </div>
        <h2 className="text-2xl font-bold text-primaryText mb-1">Select Language</h2>
        <p className="text-xs text-secondaryText mb-6">زبان منتخب کریں / پښتو ژبه وټاکئ</p>

        <div className="space-y-3">
          {options.map((opt) => {
            const active = currentLang === opt.code;
            return (
              <div
                key={opt.code}
                onClick={() => {
                  setCurrentLang(opt.code);
                  handleContinue();
                }}
                className={`p-4 bg-white ${
                  active ? 'border-2 border-emerald-600 shadow-md' : 'border border-slate-200 shadow-sm'
                } rounded-2xl flex items-center justify-between cursor-pointer hover:border-emerald-500 transition`}
              >
                <div className="flex items-center gap-3">
                  <div
                    className={`w-10 h-10 rounded-xl flex items-center justify-center ${
                      active ? 'bg-softMint text-emerald-700' : 'bg-slate-100 text-secondaryText'
                    }`}
                  >
                    <i className="fa-solid fa-volume-high"></i>
                  </div>
                  <div>
                    <h4
                      className={`font-bold text-sm text-primaryText ${
                        opt.urduFont ? 'font-urdu' : ''
                      }`}
                    >
                      {opt.title}
                    </h4>
                    <p className="text-[10px] text-secondaryText">{opt.sub}</p>
                  </div>
                </div>
                <div
                  className={`w-6 h-6 rounded-full ${
                    active
                      ? 'bg-emerald-600 text-white flex items-center justify-center text-xs'
                      : 'border-2 border-slate-300'
                  }`}
                >
                  {active && <i className="fa-solid fa-check"></i>}
                </div>
              </div>
            );
          })}
        </div>
      </div>

      <div>
        <button
          type="button"
          onClick={handleContinue}
          className="w-full bg-emeraldPrimary text-white font-semibold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition active:scale-95 text-sm"
        >
          Continue <i className="fa-solid fa-arrow-right ml-2"></i>
        </button>
      </div>
    </div>
  );
};

export const VoiceRegistrationScreen: React.FC = () => {
  const {
    currentLang,
    voiceBioDraft,
    profile,
    selectedRole,
    authBusy,
    setVoiceBioDraft,
    goToScreen,
    prevScreen,
    showToast,
    handleSaveVoiceBio,
  } = useApp();
  const [listening, setListening] = useState(false);
  const [expYears, setExpYears] = useState(String(profile?.experience_years || 3));
  const effectiveRole = profile?.role || selectedRole;

  useEffect(() => {
    if (effectiveRole === 'household') {
      goToScreen(16, true);
    }
  }, [effectiveRole, goToScreen]);

  const startVoiceCapture = () => {
    const win = window as unknown as {
      SpeechRecognition?: new () => SpeechRecognitionLike;
      webkitSpeechRecognition?: new () => SpeechRecognitionLike;
    };
    const SpeechRec = win.SpeechRecognition || win.webkitSpeechRecognition;

    if (!SpeechRec) {
      showToast('Voice-to-text is unavailable in this browser; please type your intro below.');
      return;
    }

    try {
      const rec = new SpeechRec();
      rec.lang = currentLang === 'ur' ? 'ur-PK' : currentLang === 'ps' ? 'ps-AF' : 'en-US';
      rec.interimResults = false;
      rec.maxAlternatives = 1;
      setListening(true);
      showToast('Listening... speak now');
      rec.onresult = (ev) => {
        const transcript = ev.results?.[0]?.[0]?.transcript;
        if (transcript) {
          setVoiceBioDraft(transcript);
          showToast('Voice bio captured!');
        }
      };
      rec.onerror = () => {
        setListening(false);
        showToast('Microphone unavailable — please type your introduction below.');
      };
      rec.onend = () => setListening(false);
      rec.start();
    } catch {
      setListening(false);
      showToast('Please type your introduction below.');
    }
  };

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between p-6 overflow-y-auto app-scrollbar">
      <div>
        <div className="flex items-center justify-between mb-4 pt-2">
          <button
            type="button"
            onClick={prevScreen}
            className="w-9 h-9 rounded-xl bg-white border border-slate-200 text-primaryText flex items-center justify-center shadow-sm"
          >
            <i className="fa-solid fa-arrow-left text-xs"></i>
          </button>
          <span className="text-xs bg-emerald-100 text-emerald-800 px-3 py-1 rounded-full font-semibold">
            Step 2 of 4
          </span>
        </div>
        <h2 className="text-2xl font-bold text-primaryText mb-1">Voice Registration</h2>
        <p className="text-xs text-secondaryText mb-5">
          Tap mic and state your name, trade, and years of experience.
        </p>

        <div className="flex flex-col items-center justify-center my-6">
          <div className="relative flex items-center justify-center">
            <div className="absolute w-32 h-32 rounded-full bg-emerald-100 animate-ping opacity-75"></div>
            <div
              onClick={startVoiceCapture}
              className="w-24 h-24 rounded-full bg-gradient-to-tr from-emerald-600 to-teal-500 text-white flex items-center justify-center shadow-2xl relative z-10 cursor-pointer"
            >
              <i className="fa-solid fa-microphone text-3xl"></i>
            </div>
          </div>
          {listening && (
            <div className="flex items-center gap-1.5 h-10 mt-5">
              <div className="w-1.5 bg-emerald-600 rounded-full wave-bar-1"></div>
              <div className="w-1.5 bg-emerald-600 rounded-full wave-bar-2"></div>
              <div className="w-1.5 bg-emerald-600 rounded-full wave-bar-3"></div>
              <div className="w-1.5 bg-emerald-600 rounded-full wave-bar-4"></div>
              <div className="w-1.5 bg-emerald-600 rounded-full wave-bar-2"></div>
            </div>
          )}
          <span className="text-xs font-semibold text-emerald-700 mt-4">
            {listening ? 'Listening... Speak now' : 'Tap mic to record (Urdu / Pashto / English)'}
          </span>
        </div>

        <div className="space-y-3">
          <div className="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm">
            <div className="text-[10px] text-secondaryText font-bold uppercase mb-1">
              Voice Bio / Introduction
            </div>
            <textarea
              rows={3}
              value={voiceBioDraft}
              onChange={(e) => setVoiceBioDraft(e.target.value)}
              placeholder="Describe your work skills and Peshawar area..."
              className="w-full text-xs font-medium text-primaryText bg-transparent focus:outline-none resize-none"
            />
          </div>

          <div className="bg-white p-3.5 rounded-2xl border border-slate-200 shadow-sm flex items-center justify-between">
            <label className="text-xs font-bold text-primaryText">Years of Experience</label>
            <input
              type="number"
              min={0}
              max={60}
              value={expYears}
              onChange={(e) => setExpYears(e.target.value)}
              className="w-20 px-3 py-1.5 bg-lightBg border border-slate-200 rounded-xl text-xs font-bold text-center text-primaryText"
            />
          </div>
        </div>
      </div>

      <div className="pt-4">
        <button
          type="button"
          disabled={authBusy}
          onClick={() => void handleSaveVoiceBio(voiceBioDraft, Number(expYears) || 0)}
          className="w-full bg-emeraldPrimary text-white font-semibold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition active:scale-95 text-sm disabled:opacity-60"
        >
          {authBusy ? 'Saving...' : 'Confirm & Continue'}{' '}
          <i className={`fa-solid ${authBusy ? 'fa-spinner fa-spin' : 'fa-arrow-right'} ml-2`}></i>
        </button>
      </div>
    </div>
  );
};

export const CnicVerificationScreen: React.FC = () => {
  const {
    currentLang,
    profile,
    cnicDraft,
    authBusy,
    prevScreen,
    goToScreen,
    showToast,
    handleSubmitCnic,
  } = useApp();
  const t = getTranslations(currentLang);

  const [cnic, setCnic] = useState(cnicDraft);
  const [frontFile, setFrontFile] = useState<File | null>(null);
  const [backFile, setBackFile] = useState<File | null>(null);
  const frontRef = useRef<HTMLInputElement>(null);
  const backRef = useRef<HTMLInputElement>(null);

  const handleSkipCnic = () => {
    showToast('Skipped — you can upload CNIC anytime from your Profile.');
    if (profile?.role === 'household') {
      goToScreen(15, true);
    } else {
      goToScreen(7);
    }
  };

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between p-6 overflow-y-auto app-scrollbar">
      <div>
        <div className="flex items-center justify-between mb-4 pt-2">
          <button
            type="button"
            onClick={prevScreen}
            className="w-9 h-9 rounded-xl bg-white border border-slate-200 text-primaryText flex items-center justify-center shadow-sm"
          >
            <i className="fa-solid fa-arrow-left text-xs"></i>
          </button>
          <span className="text-xs bg-emerald-100 text-emerald-800 px-3 py-1 rounded-full font-semibold">
            Optional • Step 3 of 4
          </span>
        </div>
        <h2 className="text-2xl font-bold text-primaryText mb-1">{t.cnicTitle}</h2>
        <p className="text-xs text-secondaryText mb-2">{t.cnicSub}</p>
        <p className="text-[11px] text-emerald-700 font-semibold mb-5">
          Not required right now — you can skip and upload CNIC later from Profile.
        </p>

        <div className="space-y-4">
          <div>
            <label className="block text-xs font-bold text-primaryText mb-1.5">
              Enter CNIC / Tazkira Number (Optional)
            </label>
            <input
              type="text"
              value={cnic}
              onChange={(e) => setCnic(e.target.value)}
              placeholder="17301-1234567-1"
              className="w-full px-4 py-3 bg-white border border-slate-200 rounded-xl text-xs font-bold text-primaryText focus:ring-2 focus:ring-emerald-600 focus:outline-none tracking-widest font-mono"
            />
          </div>

          <input
            ref={frontRef}
            type="file"
            accept="image/*"
            className="hidden"
            onChange={(e) => {
              const f = e.target.files?.[0] || null;
              setFrontFile(f);
              if (f) showToast(`Front attached: ${f.name}`);
            }}
          />
          <div
            onClick={() => frontRef.current?.click()}
            className="border-2 border-dashed border-slate-300 hover:border-emerald-600 bg-white p-5 rounded-2xl text-center cursor-pointer transition shadow-sm group"
          >
            <div className="w-12 h-12 rounded-2xl bg-emerald-50 text-emerald-700 flex items-center justify-center mx-auto mb-2 group-hover:scale-105 transition">
              <i className="fa-solid fa-id-card text-xl"></i>
            </div>
            <h4 className="font-bold text-xs text-primaryText mb-1">Upload CNIC Front Side</h4>
            <p className="text-[10px] text-secondaryText">
              {frontFile ? frontFile.name : 'Tap here to take photo or upload image'}
            </p>
            <span className="inline-block mt-3 px-3 py-1 bg-softMint text-emerald-800 rounded-lg text-[10px] font-semibold">
              <i className="fa-solid fa-shield-halved mr-1"></i>{' '}
              {frontFile ? 'Front Ready' : 'Encrypted Private Upload'}
            </span>
          </div>

          <input
            ref={backRef}
            type="file"
            accept="image/*"
            className="hidden"
            onChange={(e) => {
              const f = e.target.files?.[0] || null;
              setBackFile(f);
              if (f) showToast(`Back attached: ${f.name}`);
            }}
          />
          <div
            onClick={() => backRef.current?.click()}
            className="border-2 border-dashed border-slate-300 hover:border-emerald-600 bg-white p-5 rounded-2xl text-center cursor-pointer transition shadow-sm group"
          >
            <div className="w-12 h-12 rounded-2xl bg-emerald-50 text-emerald-700 flex items-center justify-center mx-auto mb-2 group-hover:scale-105 transition">
              <i className="fa-solid fa-address-card text-xl"></i>
            </div>
            <h4 className="font-bold text-xs text-primaryText mb-1">Upload CNIC Back Side</h4>
            <p className="text-[10px] text-secondaryText">
              {backFile ? backFile.name : 'Tap here to photograph back side'}
            </p>
          </div>
        </div>
      </div>

      <div className="pt-4 space-y-2.5">
        <button
          type="button"
          disabled={authBusy}
          onClick={() => void handleSubmitCnic(cnic, frontFile, backFile)}
          className="w-full bg-emeraldPrimary text-white font-semibold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition active:scale-95 flex items-center justify-center gap-2 text-sm disabled:opacity-60"
        >
          <span>{authBusy ? 'Verifying...' : 'Verify & Continue'}</span>{' '}
          <i className={`fa-solid ${authBusy ? 'fa-spinner fa-spin' : 'fa-arrow-right'}`}></i>
        </button>

        <button
          type="button"
          disabled={authBusy}
          onClick={handleSkipCnic}
          className="w-full bg-white border border-slate-200 text-secondaryText font-semibold py-3 rounded-2xl hover:border-emerald-500 hover:text-primaryText transition text-xs flex items-center justify-center gap-2"
        >
          <span>Skip for Now (Upload Later)</span>
          <i className="fa-solid fa-forward text-[11px]"></i>
        </button>
      </div>
    </div>
  );
};

export const SelectProfessionScreen: React.FC = () => {
  const {
    selectedProfession,
    setSelectedProfession,
    profile,
    selectedRole,
    authBusy,
    goToScreen,
    prevScreen,
    handleSaveProfession,
  } = useApp();

  const effectiveRole = profile?.role || selectedRole;

  useEffect(() => {
    if (effectiveRole === 'household') {
      goToScreen(16, true);
    }
  }, [effectiveRole, goToScreen]);

  const professions = [
    { name: 'Mason (راج مستری)', icon: 'fa-helmet-safety' },
    { name: 'Farm / Field Worker', icon: 'fa-seedling' },
    { name: 'Plumber', icon: 'fa-faucet-drip' },
    { name: 'Carpenter', icon: 'fa-hammer' },
    { name: 'Painter', icon: 'fa-paint-roller' },
    { name: 'Electrician', icon: 'fa-bolt' },
    { name: 'General Helper', icon: 'fa-people-carry-box' },
  ];

  return (
    <div className="flex-1 bg-lightBg flex flex-col justify-between p-6 overflow-y-auto app-scrollbar">
      <div>
        <div className="flex items-center justify-between mb-4 pt-2">
          <button
            type="button"
            onClick={prevScreen}
            className="w-9 h-9 rounded-xl bg-white border border-slate-200 text-primaryText flex items-center justify-center shadow-sm"
          >
            <i className="fa-solid fa-arrow-left text-xs"></i>
          </button>
          <span className="text-xs bg-emerald-100 text-emerald-800 px-3 py-1 rounded-full font-semibold">
            Step 4 of 4
          </span>
        </div>
        <h2 className="text-2xl font-bold text-primaryText mb-1">Select Profession</h2>
        <p className="text-xs text-secondaryText mb-6">پیشه منتخب کریں / خپله مسلک وټاکئ</p>

        <div className="grid grid-cols-2 gap-3">
          {professions.map((prof) => {
            const active = selectedProfession === prof.name;
            return (
              <div
                key={prof.name}
                onClick={() => setSelectedProfession(prof.name)}
                className={`p-4 rounded-2xl flex flex-col items-center text-center cursor-pointer transition shadow-sm ${
                  active
                    ? 'bg-softMint border-2 border-emerald-600'
                    : 'bg-white border border-slate-200 hover:border-emerald-500'
                }`}
              >
                <div
                  className={`w-12 h-12 rounded-xl flex items-center justify-center mb-2 ${
                    active ? 'bg-emerald-600 text-white shadow' : 'bg-slate-100 text-emerald-700'
                  }`}
                >
                  <i className={`fa-solid ${prof.icon} text-lg`}></i>
                </div>
                <h4 className="font-bold text-xs text-primaryText">{prof.name}</h4>
                {active && <span className="text-[9px] text-emerald-800 mt-1 font-semibold">Selected</span>}
              </div>
            );
          })}
        </div>
      </div>

      <div className="pt-4">
        <button
          type="button"
          disabled={authBusy}
          onClick={() => void handleSaveProfession(selectedProfession)}
          className="w-full bg-emeraldPrimary text-white font-semibold py-4 rounded-2xl shadow-xl shadow-emerald-900/20 hover:bg-deepGreen transition active:scale-95 text-sm disabled:opacity-60"
        >
          {authBusy ? 'Saving...' : 'Complete Registration'}{' '}
          <i className={`fa-solid ${authBusy ? 'fa-spinner fa-spin' : 'fa-check'} ml-2`}></i>
        </button>
      </div>
    </div>
  );
};
