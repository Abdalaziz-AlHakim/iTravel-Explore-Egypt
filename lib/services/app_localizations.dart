import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _languageCode = 'en';

  String get languageCode => _languageCode;
  bool get isArabic => _languageCode == 'ar';

  LanguageProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _languageCode = prefs.getString('languageCode') ?? 'en';
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    _languageCode = _languageCode == 'en' ? 'ar' : 'en';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', _languageCode);
    notifyListeners();
  }

  Locale get currentLocale => Locale(_languageCode);
}

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Navigation
      'home': 'Home',
      'explore': 'Explore',
      'bookings': 'Bookings',
      'favorites': 'Favorites',
      'profile': 'Profile',

      // Home Screen
      'itravel': 'iTravel',
      'hello': 'Hello',
      'guest': 'Guest',
      'recommended_for_you': 'Recommended for You',
      'popular_places': 'Popular Places',
      'book_now': 'Book now',
      'discover_pharaohs': 'Discover the\nLand of Pharaohs',
      'discount_40': 'Get 40% off on your\nfirst tour!',
      'explore_luxor': 'Explore Ancient\nLuxor',
      'book_temple_tour': 'Book your temple\ntour today!',
      'sail_nile': 'Sail the Nile\nin Aswan',
      'limited_offer': 'Limited time offer\navailable!',

      // Explore Screen
      'explore_egypt': 'Explore Egypt',
      'search_places': 'Search places, hotels...',
      'categories': 'Categories',
      'all': 'All',
      'historical': 'Historical',
      'nature': 'Nature',
      'religious': 'Religious',
      'adventure': 'Adventure',
      'no_places_found': 'No places found',

      // Bookings Screen
      'my_bookings': 'My Bookings',
      'upcoming': 'Upcoming',
      'past': 'Past',
      'confirmed': 'Confirmed',
      'pending': 'Pending',
      'completed': 'Completed',

      // Favorites Screen
      'my_favorites': 'My Favorites',
      'no_favorites_yet': 'No favorites yet',

      // Profile Screen
      'settings': 'Settings',
      'account': 'Account',
      'personal_information': 'Personal Information',
      'payment_methods': 'Payment Methods',
      'booking_history': 'Booking History',
      'preferences': 'Preferences',
      'language': 'Language',
      'english': 'English',
      'arabic': 'Arabic',
      'notifications': 'Notifications',
      'on': 'On',
      'off': 'Off',
      'theme': 'Theme',
      'pharaoh_dark': 'Pharaoh Dark',
      'light_mode': 'Light Mode',
      'support': 'Support',
      'help_center': 'Help Center',
      'about_us': 'About Us',
      'log_out': 'Log Out',
      'cancel': 'Cancel',
      'logout_confirm': 'Are you sure you want to log out?',

      // Common
      'egypt': 'Egypt',
      'description': 'Description',
      'history': 'History',
      'location': 'Location',
      'ticket_prices': 'Ticket Prices',
      'contact_info': 'Contact Info',
    },
    'ar': {
      // Navigation
      'home': 'الرئيسية',
      'explore': 'استكشف',
      'bookings': 'الحجوزات',
      'favorites': 'المفضلة',
      'profile': 'الملف الشخصي',

      // Home Screen
      'itravel': 'آي ترافل',
      'hello': 'مرحباً',
      'guest': 'ضيف',
      'recommended_for_you': 'موصى به لك',
      'popular_places': 'الأماكن الشهيرة',
      'book_now': 'احجز الآن',
      'discover_pharaohs': 'اكتشف أرض\nالفراعنة',
      'discount_40': 'احصل على خصم 40%\nعلى جولتك الأولى!',
      'explore_luxor': 'استكشف الأقصر\nالقديمة',
      'book_temple_tour': 'احجز جولتك\nفي المعابد اليوم!',
      'sail_nile': 'أبحر في النيل\nفي أسوان',
      'limited_offer': 'عرض لفترة\nمحدودة!',

      // Explore Screen
      'explore_egypt': 'استكشف مصر',
      'search_places': 'ابحث عن أماكن، فنادق...',
      'categories': 'الفئات',
      'all': 'الكل',
      'historical': 'تاريخي',
      'nature': 'طبيعة',
      'religious': 'ديني',
      'adventure': 'مغامرة',
      'no_places_found': 'لم يتم العثور على أماكن',

      // Bookings Screen
      'my_bookings': 'حجوزاتي',
      'upcoming': 'القادمة',
      'past': 'السابقة',
      'confirmed': 'مؤكد',
      'pending': 'قيد الانتظار',
      'completed': 'مكتمل',

      // Favorites Screen
      'my_favorites': 'مفضلاتي',
      'no_favorites_yet': 'لا توجد مفضلات بعد',

      // Profile Screen
      'settings': 'الإعدادات',
      'account': 'الحساب',
      'personal_information': 'المعلومات الشخصية',
      'payment_methods': 'طرق الدفع',
      'booking_history': 'سجل الحجوزات',
      'preferences': 'التفضيلات',
      'language': 'اللغة',
      'english': 'English',
      'arabic': 'العربية',
      'notifications': 'الإشعارات',
      'on': 'مفعل',
      'off': 'معطل',
      'theme': 'المظهر',
      'pharaoh_dark': 'فرعوني داكن',
      'light_mode': 'الوضع الفاتح',
      'support': 'الدعم',
      'help_center': 'مركز المساعدة',
      'about_us': 'عنا',
      'log_out': 'تسجيل الخروج',
      'cancel': 'إلغاء',
      'logout_confirm': 'هل أنت متأكد أنك تريد تسجيل الخروج؟',

      // Common
      'egypt': 'مصر',
      'description': 'الوصف',
      'history': 'التاريخ',
      'location': 'الموقع',
      'ticket_prices': 'أسعار التذاكر',
      'contact_info': 'معلومات الاتصال',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // Convenience getters
  String get home => translate('home');
  String get explore => translate('explore');
  String get bookings => translate('bookings');
  String get favorites => translate('favorites');
  String get profile => translate('profile');
  String get itravel => translate('itravel');
  String get hello => translate('hello');
  String get recommendedForYou => translate('recommended_for_you');
  String get popularPlaces => translate('popular_places');
  String get bookNow => translate('book_now');
  String get exploreEgypt => translate('explore_egypt');
  String get searchPlaces => translate('search_places');
  String get categories => translate('categories');
  String get all => translate('all');
  String get historical => translate('historical');
  String get nature => translate('nature');
  String get religious => translate('religious');
  String get adventure => translate('adventure');
  String get myBookings => translate('my_bookings');
  String get upcoming => translate('upcoming');
  String get past => translate('past');
  String get myFavorites => translate('my_favorites');
  String get noFavoritesYet => translate('no_favorites_yet');
  String get settings => translate('settings');
  String get account => translate('account');
  String get personalInformation => translate('personal_information');
  String get paymentMethods => translate('payment_methods');
  String get bookingHistory => translate('booking_history');
  String get preferences => translate('preferences');
  String get language => translate('language');
  String get english => translate('english');
  String get arabic => translate('arabic');
  String get notifications => translate('notifications');
  String get theme => translate('theme');
  String get pharaohDark => translate('pharaoh_dark');
  String get lightMode => translate('light_mode');
  String get support => translate('support');
  String get helpCenter => translate('help_center');
  String get aboutUs => translate('about_us');
  String get logOut => translate('log_out');
  String get cancel => translate('cancel');
  String get logoutConfirm => translate('logout_confirm');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
