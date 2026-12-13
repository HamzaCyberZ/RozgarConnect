import type { AppLanguage, ScreenDefinition } from '../types/app';

export const SCREENS: ScreenDefinition[] = [
  { id: 1, name: '01 – Splash Screen', tag: 'Splash', role: 'public' },
  { id: 2, name: '02 – Get Started', tag: 'Welcome', role: 'public' },
  { id: 3, name: '03 – Email Login / Register', tag: 'Auth', role: 'public' },
  { id: 4, name: '04 – Forgot Password', tag: 'Recovery', role: 'public' },
  { id: 5, name: '05 – Language Selection', tag: 'Onboarding', role: 'public' },
  { id: 6, name: '06 – Voice Registration', tag: 'Onboarding', role: 'worker' },
  { id: 7, name: '07 – CNIC Verification', tag: 'Security', role: 'worker' },
  { id: 8, name: '08 – Select Profession', tag: 'Onboarding', role: 'worker' },
  { id: 9, name: '09 – Worker Home', tag: 'Home', role: 'worker' },
  { id: 10, name: '10 – Job Details', tag: 'Jobs', role: 'worker' },
  { id: 11, name: '11 – Live Worker Tracking Map', tag: 'Tracking', role: 'household' },
  { id: 12, name: '12 – Post a Job', tag: 'Household', role: 'household' },
  { id: 13, name: '13 – My Jobs', tag: 'Jobs', role: 'worker' },
  { id: 14, name: '14 – Messages', tag: 'Chat', role: 'worker' },
  { id: 15, name: '15 – Voice Translation Chat', tag: 'Chat', role: 'worker' },
  { id: 16, name: '16 – Worker Profile', tag: 'Profile', role: 'worker' },
  { id: 17, name: '17 – Household Home', tag: 'Home', role: 'household' },
];

export interface TranslationBundle {
  splashTitle: string;
  getStartedTitle: string;
  getStartedSub: string;
  getStartedBtn: string;
  registerTitle: string;
  registerSub: string;
  loginTitle: string;
  loginSub: string;
  forgotTitle: string;
  forgotSub: string;
  cnicTitle: string;
  cnicSub: string;
}

const DICT: Record<AppLanguage, TranslationBundle> = {
  en: {
    splashTitle: 'RozgarConnect',
    getStartedTitle: 'Trusted Daily-Wage Work in Peshawar',
    getStartedSub:
      'Connect directly with verified masons, plumbers, electricians, and households with zero middleman fees.',
    getStartedBtn: 'Get Started',
    registerTitle: 'Create New Account',
    registerSub: 'Register with your email address to get started.',
    loginTitle: 'Welcome Back',
    loginSub: 'Sign in with your registered email and password.',
    forgotTitle: 'Forgot Password?',
    forgotSub: 'Enter your registered email address and we will send you a password reset link.',
    cnicTitle: 'CNIC & Identity Verification',
    cnicSub: 'Verify your identity to build trust with households across Peshawar.',
  },
  ur: {
    splashTitle: 'روزگار کنیکٹ',
    getStartedTitle: 'پشاور میں بااعتماد روزانہ اجرت کا کام',
    getStartedSub:
      'بغیر کسی کمیشن کے تصدیق شدہ مستری، پلمبر، الیکٹریشن اور گھرانوں سے براہ راست رابطہ کریں۔',
    getStartedBtn: 'شروع کریں',
    registerTitle: 'نیا اکاؤنٹ بنائیں',
    registerSub: 'شروع کرنے کے لیے اپنے ای میل ایڈریس سے رجسٹر کریں۔',
    loginTitle: 'خوش آمدید',
    loginSub: 'اپنے رجسٹرڈ ای میل اور پاس ورڈ کے ساتھ سائن ان کریں۔',
    forgotTitle: 'پاس ورڈ بھول گئے؟',
    forgotSub: 'اپنا رجسٹرڈ ای میل ایڈریس درج کریں، ہم آپ کو پاس ورڈ ری سیٹ لنک بھیجیں گے۔',
    cnicTitle: 'شناختی کارڈ اور تصدیق',
    cnicSub: 'پشاور بھر کے گھرانوں کا اعتماد حاصل کرنے لیے اپنی شناخت کی تصدیق کریں۔',
  },
  ps: {
    splashTitle: 'روزګار کنیکټ',
    getStartedTitle: 'په پېښور کې باوري ورځنی کار',
    getStartedSub:
      'پرته له کوم کمېشن څخه له تصدیق شویو مستریانو، نل جوړونکو او کورنیو سره مستقیم اړیکه ونیسئ.',
    getStartedBtn: 'پیل کړئ',
    registerTitle: 'نوی حساب جوړ کړئ',
    registerSub: 'د پیل کولو لپاره خپل بریښنالیک (Email) سره راجستر شئ.',
    loginTitle: 'ښه راغلاست',
    loginSub: 'خپل راجستر شوي بریښنالیک او پټنوم سره ننوځئ.',
    forgotTitle: 'پټنوم مو هېر شوی؟',
    forgotSub: 'خپل راجستر شوی بریښنالیک ولیکئ ترڅو موږ تاسو ته د پټنوم بدلولو لینک واستوو.',
    cnicTitle: 'د شناختي کارډ تصدیق',
    cnicSub: 'د پشاور کورنیو سره د باور جوړولو لپاره خپل هویت تایید کړئ.',
  },
};

export function getTranslations(lang: AppLanguage): TranslationBundle {
  return DICT[lang] || DICT.en;
}

export function translatePhrase(
  text: string,
  sourceLang: AppLanguage,
  targetLang: AppLanguage,
): { label: string; text: string } {
  const trimmed = text.trim();
  const phraseMap: Array<{ match: RegExp; ur: string; ps: string; en: string }> = [
    {
      match: /8\s*بج|8\s*am|صبح|سبا/i,
      ur: 'سلام گل رحمان، کل صبح 8 بجے آ رہے ہیں؟',
      ps: 'سلام ګل رحمان، سبا په ۸ بجې راځئ؟',
      en: 'Salam Gul Rehman, are you coming tomorrow at 8:00 AM?',
    },
    {
      match: /وخت|time|رسېږم|پہنچ|آؤں گا/i,
      ur: 'جی خان صاحب، میں وقت پر پہنچ جاؤں گا۔',
      ps: 'هو خان صاحب، زه به په وخت رارسېږم.',
      en: 'Yes Khan Sahib, I will arrive on time.',
    },
    {
      match: /راج مستری|mason|مستري|مستری/i,
      ur: 'میں گل رحمان ہوں، 6 سال کا تجربہ ہے، پشاور میں راج مستری ہوں۔',
      ps: 'زه ګل رحمان یم، ۶ کاله تجربه لرم، په پیښور کې راج مستری یم.',
      en: 'I am Gul Rehman, 6 years experience, Mason in Peshawar.',
    },
  ];

  const found = phraseMap.find((entry) => entry.match.test(trimmed));
  const resolvedTarget: AppLanguage =
    targetLang === sourceLang ? (sourceLang === 'ps' ? 'ur' : 'en') : targetLang;

  const prefix = resolvedTarget === 'ur' ? 'اردو' : resolvedTarget === 'ps' ? 'پښتو' : 'English';
  if (found) {
    return { label: prefix, text: found[resolvedTarget] };
  }

  return {
    label: prefix,
    text: trimmed,
  };
}
