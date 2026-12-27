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
