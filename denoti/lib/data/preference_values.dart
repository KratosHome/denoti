const languageNames = {
  'uk': 'Українська',
  'en': 'English',
  'ar': 'العربية',
  'bn': 'বাংলা',
  'zh': '简体中文',
  'nl': 'Nederlands',
  'fr': 'Français',
  'de': 'Deutsch',
  'hi': 'हिन्दी',
  'id': 'Bahasa Indonesia',
  'it': 'Italiano',
  'ja': '日本語',
  'ko': '한국어',
  'pl': 'Polski',
  'pt': 'Português',
  'ru': 'Русский',
  'es': 'Español',
  'th': 'ไทย',
  'tr': 'Türkçe',
  'vi': 'Tiếng Việt',
};

const sharedThemeKeys = {
  'orbit',
  'porcelain',
  'shchedryk',
  'afterglow',
  'matcha',
};

String? canonicalThemeKey(String? key) => switch (key) {
  'moon' || 'aurora' => 'orbit',
  'coast' || 'sakura' => 'porcelain',
  'newYear' => 'shchedryk',
  'ember' => 'afterglow',
  'carpathians' => 'matcha',
  _ => sharedThemeKeys.contains(key) ? key : null,
};

typedef HolidayBirthday = ({int month, int day});

/// Use a leap year to allow February 29 without storing a birth year.
int birthdayMonthLength(int month) => DateTime.utc(2000, month + 1, 0).day;

bool isValidHolidayBirthday(HolidayBirthday value) =>
    value.month >= 1 &&
    value.month <= 12 &&
    value.day >= 1 &&
    value.day <= birthdayMonthLength(value.month);

/// Supported calendar codes in picker order, with subdivisions beside their country.
const sharedHolidayRegions = {
  'UA',
  'PL',
  'GB',
  'GB-ENG',
  'GB-WLS',
  'CA',
  'CA-QC',
  'US',
  'BE',
  'BG',
  'BR',
  'BD',
  'VN',
  'GR',
  'GE',
  'EG',
  'IN',
  'IN-WB',
  'ID',
  'ES',
  'IT',
  'CN',
  'CY',
  'MX',
  'MD',
  'NL',
  'DE',
  'AE',
  'KR',
  'PT',
  'RO',
  'SA',
  'RS',
  'TH',
  'TR',
  'FR',
  'JP',
};
