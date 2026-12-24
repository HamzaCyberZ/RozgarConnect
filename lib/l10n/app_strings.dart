/// Translated strings (English / Urdu / Pashto) - same texts as the prototype.
class AppStrings {
  const AppStrings({
    required this.splashTitle,
    required this.getStartedTitle,
    required this.getStartedSub,
    required this.getStartedBtn,
    required this.registerTitle,
    required this.registerSub,
    required this.loginTitle,
    required this.loginSub,
    required this.forgotTitle,
    required this.forgotSub,
    required this.cnicTitle,
    required this.cnicSub,
  });

  final String splashTitle;
  final String getStartedTitle;
  final String getStartedSub;
  final String getStartedBtn;
  final String registerTitle;
  final String registerSub;
  final String loginTitle;
  final String loginSub;
  final String forgotTitle;
  final String forgotSub;
  final String cnicTitle;
  final String cnicSub;

  static AppStrings of(String lang) {
    switch (lang) {
      case 'ur':
        return _ur;
      case 'ps':
        return _ps;
      default:
        return _en;
    }
  }

  static const AppStrings _en = AppStrings(
    splashTitle: 'RozgarConnect',
    getStartedTitle: 'Trusted Daily-Wage Work in Peshawar',
    getStartedSub: 'Connect directly with verified masons, plumbers, electricians, and households with zero middleman fees.',
    getStartedBtn: 'Get Started',
    registerTitle: 'Create New Account',
    registerSub: 'Register with your email address to get started.',
    loginTitle: 'Welcome Back',
    loginSub: 'Sign in with your registered email and password.',
    forgotTitle: 'Forgot Password?',
    forgotSub: 'Enter your registered email address and we will send you a password reset link.',
    cnicTitle: 'CNIC & Identity Verification',
    cnicSub:
        'Verify your identity to build trust with households across Peshawar.',
  );

  static const AppStrings _ur = AppStrings(
    splashTitle: 'روزگار کنیکٹ',
    getStartedTitle: 'پشاور میں بااعتماد روزانہ اجرت کا کام',
    getStartedSub: 'بغیر کسی کمیشن کے تصدیق شدہ مستری، پلمبر، الیکٹریشن اور گھرانوں سے براہ راست رابطہ کریں۔',
    getStartedBtn: 'شروع کریں',
    registerTitle: 'نیا اکاؤنٹ بنائیں',
    registerSub: 'شروع کرنے کے لیے اپنے ای میل ایڈریس سے رجسٹر کریں۔',
    loginTitle: 'خوش آمدید',
    loginSub: 'اپنے رجسٹرڈ ای میل اور پاس ورڈ کے ساتھ سائن ان کریں۔',
    forgotTitle: 'پاس ورڈ بھول گئے؟',
    forgotSub: 'اپنا رجسٹرڈ ای میل ایڈریس درج کریں، ہم آپ کو پاس ورڈ ری سیٹ لنک بھیجیں گے۔',
    cnicTitle: 'شناختی کارڈ اور تصدیق',
    cnicSub: 'پشاور بھر کے گھرانوں کا اعتماد حاصل کرنے لیے اپنی شناخت کی تصدیق کریں۔',
  );

  static const AppStrings _ps = AppStrings(
    splashTitle: 'روزګار کنیکټ',
    getStartedTitle: 'په پېښور کې باوري ورځنی کار',
    getStartedSub: 'پرته له کوم کمېشن څخه له تصدیق شویو مستریانو، نل جوړونکو او کورنیو سره مستقیم اړیکه ونیسئ.',
    getStartedBtn: 'پیل کړئ',
    registerTitle: 'نوی حساب جوړ کړئ',
    registerSub: 'د پیل کولو لپاره خپل بریښنالیک (Email) سره راجستر شئ.',
    loginTitle: 'ښه راغلاست',
    loginSub: 'خپل راجستر شوي بریښنالیک او پټنوم سره ننوځئ.',
    forgotTitle: 'پټنوم مو هېر شوی؟',
    forgotSub: 'خپل راجستر شوی بریښنالیک ولیکئ ترڅو موږ تاسو ته د پټنوم بدلولو لینک واستوو.',
    cnicTitle: 'د شناختي کارډ تصدیق',
    cnicSub: 'د پشاور کورنیو سره د باور جوړولو لپاره خپل هویت تایید کړئ.',
  );
}
