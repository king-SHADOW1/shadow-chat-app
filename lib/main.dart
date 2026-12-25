import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShadowChatApp());
}

class ShadowCountryCode {
  final String name;
  final String dialCode;
  final String flag;

  const ShadowCountryCode({
    required this.name,
    required this.dialCode,
    required this.flag,
  });
}

const List<ShadowCountryCode> kShadowCountries = [
  ShadowCountryCode(name: 'مصر', dialCode: '+20', flag: '🇪🇬'),
  ShadowCountryCode(name: 'السعودية', dialCode: '+966', flag: '🇸🇦'),
  ShadowCountryCode(name: 'الإمارات', dialCode: '+971', flag: '🇦🇪'),
  ShadowCountryCode(name: 'الكويت', dialCode: '+965', flag: '🇰🇼'),
  ShadowCountryCode(name: 'قطر', dialCode: '+974', flag: '🇶🇦'),
  ShadowCountryCode(name: 'البحرين', dialCode: '+973', flag: '🇧🇭'),
  ShadowCountryCode(name: 'عُمان', dialCode: '+968', flag: '🇴🇲'),
  ShadowCountryCode(name: 'الأردن', dialCode: '+962', flag: '🇯🇴'),
  ShadowCountryCode(name: 'فلسطين', dialCode: '+970', flag: '🇵🇸'),
  ShadowCountryCode(name: 'لبنان', dialCode: '+961', flag: '🇱🇧'),
  ShadowCountryCode(name: 'سوريا', dialCode: '+963', flag: '🇸🇾'),
  ShadowCountryCode(name: 'العراق', dialCode: '+964', flag: '🇮🇶'),
  ShadowCountryCode(name: 'اليمن', dialCode: '+967', flag: '🇾🇪'),
  ShadowCountryCode(name: 'المغرب', dialCode: '+212', flag: '🇲🇦'),
  ShadowCountryCode(name: 'الجزائر', dialCode: '+213', flag: '🇩🇿'),
  ShadowCountryCode(name: 'تونس', dialCode: '+216', flag: '🇹🇳'),
  ShadowCountryCode(name: 'ليبيا', dialCode: '+218', flag: '🇱🇾'),
  ShadowCountryCode(name: 'السودان', dialCode: '+249', flag: '🇸🇩'),
  ShadowCountryCode(name: 'موريتانيا', dialCode: '+222', flag: '🇲🇷'),
  ShadowCountryCode(name: 'الصومال', dialCode: '+252', flag: '🇸🇴'),
  ShadowCountryCode(name: 'جيبوتي', dialCode: '+253', flag: '🇩🇯'),
  ShadowCountryCode(name: 'جزر القمر', dialCode: '+269', flag: '🇰🇲'),
  ShadowCountryCode(name: 'أفغانستان', dialCode: '+93', flag: '🇦🇫'),
  ShadowCountryCode(name: 'ألبانيا', dialCode: '+355', flag: '🇦🇱'),
  ShadowCountryCode(name: 'أندورا', dialCode: '+376', flag: '🇦🇩'),
  ShadowCountryCode(name: 'أنغولا', dialCode: '+244', flag: '🇦🇴'),
  ShadowCountryCode(name: 'أنتيغوا وباربودا', dialCode: '+1-268', flag: '🇦🇬'),
  ShadowCountryCode(name: 'الأرجنتين', dialCode: '+54', flag: '🇦🇷'),
  ShadowCountryCode(name: 'أرمينيا', dialCode: '+374', flag: '🇦🇲'),
  ShadowCountryCode(name: 'أستراليا', dialCode: '+61', flag: '🇦🇺'),
  ShadowCountryCode(name: 'النمسا', dialCode: '+43', flag: '🇦🇹'),
  ShadowCountryCode(name: 'أذربيجان', dialCode: '+994', flag: '🇦🇿'),
  ShadowCountryCode(name: 'الباهاما', dialCode: '+1-242', flag: '🇧🇸'),
  ShadowCountryCode(name: 'بنغلاديش', dialCode: '+880', flag: '🇧🇩'),
  ShadowCountryCode(name: 'باربادوس', dialCode: '+1-246', flag: '🇧🇧'),
  ShadowCountryCode(name: 'بيلاروسيا', dialCode: '+375', flag: '🇧🇾'),
  ShadowCountryCode(name: 'بلجيكا', dialCode: '+32', flag: '🇧🇪'),
  ShadowCountryCode(name: 'بليز', dialCode: '+501', flag: '🇧🇿'),
  ShadowCountryCode(name: 'بنين', dialCode: '+229', flag: '🇧🇯'),
  ShadowCountryCode(name: 'بوتان', dialCode: '+975', flag: '🇧🇹'),
  ShadowCountryCode(name: 'بوليفيا', dialCode: '+591', flag: '🇧🇴'),
  ShadowCountryCode(name: 'البوسنة والهرسك', dialCode: '+387', flag: '🇧🇦'),
  ShadowCountryCode(name: 'بوتسوانا', dialCode: '+267', flag: '🇧🇼'),
  ShadowCountryCode(name: 'البرازيل', dialCode: '+55', flag: '🇧🇷'),
  ShadowCountryCode(name: 'بروناي', dialCode: '+673', flag: '🇧🇳'),
  ShadowCountryCode(name: 'بلغاريا', dialCode: '+359', flag: '🇧🇬'),
  ShadowCountryCode(name: 'بوركينا فاسو', dialCode: '+226', flag: '🇧🇫'),
  ShadowCountryCode(name: 'بوروندي', dialCode: '+257', flag: '🇧🇮'),
  ShadowCountryCode(name: 'كمبوديا', dialCode: '+855', flag: '🇰🇭'),
  ShadowCountryCode(name: 'الكاميرون', dialCode: '+237', flag: '🇨🇲'),
  ShadowCountryCode(name: 'كندا', dialCode: '+1', flag: '🇨🇦'),
  ShadowCountryCode(name: 'الرأس الأخضر', dialCode: '+238', flag: '🇨🇻'),
  ShadowCountryCode(name: 'جمهورية أفريقيا الوسطى', dialCode: '+236', flag: '🇨🇫'),
  ShadowCountryCode(name: 'تشاد', dialCode: '+235', flag: '🇹🇩'),
  ShadowCountryCode(name: 'تشيلي', dialCode: '+56', flag: '🇨🇱'),
  ShadowCountryCode(name: 'الصين', dialCode: '+86', flag: '🇨🇳'),
  ShadowCountryCode(name: 'كولومبيا', dialCode: '+57', flag: '🇨🇴'),
  ShadowCountryCode(name: 'الكونغو - برازافيل', dialCode: '+242', flag: '🇨🇬'),
  ShadowCountryCode(name: 'الكونغو - كينشاسا', dialCode: '+243', flag: '🇨🇩'),
  ShadowCountryCode(name: 'كوستاريكا', dialCode: '+506', flag: '🇨🇷'),
  ShadowCountryCode(name: 'ساحل العاج', dialCode: '+225', flag: '🇨🇮'),
  ShadowCountryCode(name: 'كرواتيا', dialCode: '+385', flag: '🇭🇷'),
  ShadowCountryCode(name: 'كوبا', dialCode: '+53', flag: '🇨🇺'),
  ShadowCountryCode(name: 'قبرص', dialCode: '+357', flag: '🇨🇾'),
  ShadowCountryCode(name: 'التشيك', dialCode: '+420', flag: '🇨🇿'),
  ShadowCountryCode(name: 'الدنمارك', dialCode: '+45', flag: '🇩🇰'),
  ShadowCountryCode(name: 'دومينيكا', dialCode: '+1-767', flag: '🇩🇲'),
  ShadowCountryCode(name: 'جمهورية الدومينيكان', dialCode: '+1-809', flag: '🇩🇴'),
  ShadowCountryCode(name: 'الإكوادور', dialCode: '+593', flag: '🇪🇨'),
  ShadowCountryCode(name: 'السلفادور', dialCode: '+503', flag: '🇸🇻'),
  ShadowCountryCode(name: 'غينيا الاستوائية', dialCode: '+240', flag: '🇬🇶'),
  ShadowCountryCode(name: 'إريتريا', dialCode: '+291', flag: '🇪🇷'),
  ShadowCountryCode(name: 'إستونيا', dialCode: '+372', flag: '🇪🇪'),
  ShadowCountryCode(name: 'إسواتيني', dialCode: '+268', flag: '🇸🇿'),
  ShadowCountryCode(name: 'إثيوبيا', dialCode: '+251', flag: '🇪🇹'),
  ShadowCountryCode(name: 'فيجي', dialCode: '+679', flag: '🇫🇯'),
  ShadowCountryCode(name: 'فنلندا', dialCode: '+358', flag: '🇫🇮'),
  ShadowCountryCode(name: 'فرنسا', dialCode: '+33', flag: '🇫🇷'),
  ShadowCountryCode(name: 'الغابون', dialCode: '+241', flag: '🇬🇦'),
  ShadowCountryCode(name: 'غامبيا', dialCode: '+220', flag: '🇬🇲'),
  ShadowCountryCode(name: 'جورجيا', dialCode: '+995', flag: '🇬🇪'),
  ShadowCountryCode(name: 'ألمانيا', dialCode: '+49', flag: '🇩🇪'),
  ShadowCountryCode(name: 'غانا', dialCode: '+233', flag: '🇬🇭'),
  ShadowCountryCode(name: 'اليونان', dialCode: '+30', flag: '🇬🇷'),
  ShadowCountryCode(name: 'غرينادا', dialCode: '+1-473', flag: '🇬🇩'),
  ShadowCountryCode(name: 'غواتيمالا', dialCode: '+502', flag: '🇬🇹'),
  ShadowCountryCode(name: 'غينيا', dialCode: '+224', flag: '🇬🇳'),
  ShadowCountryCode(name: 'غينيا بيساو', dialCode: '+245', flag: '🇬🇼'),
  ShadowCountryCode(name: 'غيانا', dialCode: '+592', flag: '🇬🇾'),
  ShadowCountryCode(name: 'هايتي', dialCode: '+509', flag: '🇭🇹'),
  ShadowCountryCode(name: 'هندوراس', dialCode: '+504', flag: '🇭🇳'),
  ShadowCountryCode(name: 'المجر', dialCode: '+36', flag: '🇭🇺'),
  ShadowCountryCode(name: 'آيسلندا', dialCode: '+354', flag: '🇮🇸'),
  ShadowCountryCode(name: 'الهند', dialCode: '+91', flag: '🇮🇳'),
  ShadowCountryCode(name: 'إندونيسيا', dialCode: '+62', flag: '🇮🇩'),
  ShadowCountryCode(name: 'إيران', dialCode: '+98', flag: '🇮🇷'),
  ShadowCountryCode(name: 'أيرلندا', dialCode: '+353', flag: '🇮🇪'),
  ShadowCountryCode(name: 'إيطاليا', dialCode: '+39', flag: '🇮🇹'),
  ShadowCountryCode(name: 'جامايكا', dialCode: '+1-876', flag: '🇯🇲'),
  ShadowCountryCode(name: 'اليابان', dialCode: '+81', flag: '🇯🇵'),
  ShadowCountryCode(name: 'كازاخستان', dialCode: '+7', flag: '🇰🇿'),
  ShadowCountryCode(name: 'كينيا', dialCode: '+254', flag: '🇰🇪'),
  ShadowCountryCode(name: 'كيريباتي', dialCode: '+686', flag: '🇰🇮'),
  ShadowCountryCode(name: 'كوريا الشمالية', dialCode: '+850', flag: '🇰🇵'),
  ShadowCountryCode(name: 'كوريا الجنوبية', dialCode: '+82', flag: '🇰🇷'),
  ShadowCountryCode(name: 'كوسوفو', dialCode: '+383', flag: '🇽🇰'),
  ShadowCountryCode(name: 'قيرغيزستان', dialCode: '+996', flag: '🇰🇬'),
  ShadowCountryCode(name: 'لاوس', dialCode: '+856', flag: '🇱🇦'),
  ShadowCountryCode(name: 'لاتفيا', dialCode: '+371', flag: '🇱🇻'),
  ShadowCountryCode(name: 'ليسوتو', dialCode: '+266', flag: '🇱🇸'),
  ShadowCountryCode(name: 'ليبيريا', dialCode: '+231', flag: '🇱🇷'),
  ShadowCountryCode(name: 'ليختنشتاين', dialCode: '+423', flag: '🇱🇮'),
  ShadowCountryCode(name: 'ليتوانيا', dialCode: '+370', flag: '🇱🇹'),
  ShadowCountryCode(name: 'لوكسمبورغ', dialCode: '+352', flag: '🇱🇺'),
  ShadowCountryCode(name: 'مدغشقر', dialCode: '+261', flag: '🇲🇬'),
  ShadowCountryCode(name: 'ملاوي', dialCode: '+265', flag: '🇲🇼'),
  ShadowCountryCode(name: 'ماليزيا', dialCode: '+60', flag: '🇲🇾'),
  ShadowCountryCode(name: 'المالديف', dialCode: '+960', flag: '🇲🇻'),
  ShadowCountryCode(name: 'مالي', dialCode: '+223', flag: '🇲🇱'),
  ShadowCountryCode(name: 'مالطا', dialCode: '+356', flag: '🇲🇹'),
  ShadowCountryCode(name: 'جزر مارشال', dialCode: '+692', flag: '🇲🇭'),
  ShadowCountryCode(name: 'موريشيوس', dialCode: '+230', flag: '🇲🇺'),
  ShadowCountryCode(name: 'المكسيك', dialCode: '+52', flag: '🇲🇽'),
  ShadowCountryCode(name: 'ميكرونيزيا', dialCode: '+691', flag: '🇫🇲'),
  ShadowCountryCode(name: 'مولدوفا', dialCode: '+373', flag: '🇲🇩'),
  ShadowCountryCode(name: 'موناكو', dialCode: '+377', flag: '🇲🇨'),
  ShadowCountryCode(name: 'منغوليا', dialCode: '+976', flag: '🇲🇳'),
  ShadowCountryCode(name: 'الجبل الأسود', dialCode: '+382', flag: '🇲🇪'),
  ShadowCountryCode(name: 'موزمبيق', dialCode: '+258', flag: '🇲🇿'),
  ShadowCountryCode(name: 'ميانمار', dialCode: '+95', flag: '🇲🇲'),
  ShadowCountryCode(name: 'ناميبيا', dialCode: '+264', flag: '🇳🇦'),
  ShadowCountryCode(name: 'ناورو', dialCode: '+674', flag: '🇳🇷'),
  ShadowCountryCode(name: 'نيبال', dialCode: '+977', flag: '🇳🇵'),
  ShadowCountryCode(name: 'هولندا', dialCode: '+31', flag: '🇳🇱'),
  ShadowCountryCode(name: 'نيوزيلندا', dialCode: '+64', flag: '🇳🇿'),
  ShadowCountryCode(name: 'نيكاراغوا', dialCode: '+505', flag: '🇳🇮'),
  ShadowCountryCode(name: 'النيجر', dialCode: '+227', flag: '🇳🇪'),
  ShadowCountryCode(name: 'نيجيريا', dialCode: '+234', flag: '🇳🇬'),
  ShadowCountryCode(name: 'مقدونيا الشمالية', dialCode: '+389', flag: '🇲🇰'),
  ShadowCountryCode(name: 'النرويج', dialCode: '+47', flag: '🇳🇴'),
  ShadowCountryCode(name: 'باكستان', dialCode: '+92', flag: '🇵🇰'),
  ShadowCountryCode(name: 'بالاو', dialCode: '+680', flag: '🇵🇼'),
  ShadowCountryCode(name: 'بنما', dialCode: '+507', flag: '🇵🇦'),
  ShadowCountryCode(name: 'بابوا غينيا الجديدة', dialCode: '+675', flag: '🇵🇬'),
  ShadowCountryCode(name: 'باراغواي', dialCode: '+595', flag: '🇵🇾'),
  ShadowCountryCode(name: 'البيرو', dialCode: '+51', flag: '🇵🇪'),
  ShadowCountryCode(name: 'الفلبين', dialCode: '+63', flag: '🇵🇭'),
  ShadowCountryCode(name: 'بولندا', dialCode: '+48', flag: '🇵🇱'),
  ShadowCountryCode(name: 'البرتغال', dialCode: '+351', flag: '🇵🇹'),
  ShadowCountryCode(name: 'بورتوريكو', dialCode: '+1-787', flag: '🇵🇷'),
  ShadowCountryCode(name: 'رومانيا', dialCode: '+40', flag: '🇷🇴'),
  ShadowCountryCode(name: 'روسيا', dialCode: '+7', flag: '🇷🇺'),
  ShadowCountryCode(name: 'رواندا', dialCode: '+250', flag: '🇷🇼'),
  ShadowCountryCode(name: 'سانت كيتس ونيفيس', dialCode: '+1-869', flag: '🇰🇳'),
  ShadowCountryCode(name: 'سانت لوسيا', dialCode: '+1-758', flag: '🇱🇨'),
  ShadowCountryCode(name: 'سانت فنسنت والغرينادين', dialCode: '+1-784', flag: '🇻🇨'),
  ShadowCountryCode(name: 'ساموا', dialCode: '+685', flag: '🇼🇸'),
  ShadowCountryCode(name: 'سان مارينو', dialCode: '+378', flag: '🇸🇲'),
  ShadowCountryCode(name: 'ساو تومي وبرينسيبي', dialCode: '+239', flag: '🇸🇹'),
  ShadowCountryCode(name: 'السنغال', dialCode: '+221', flag: '🇸🇳'),
  ShadowCountryCode(name: 'صربيا', dialCode: '+381', flag: '🇷🇸'),
  ShadowCountryCode(name: 'سيشل', dialCode: '+248', flag: '🇸🇨'),
  ShadowCountryCode(name: 'سيراليون', dialCode: '+232', flag: '🇸🇱'),
  ShadowCountryCode(name: 'سنغافورة', dialCode: '+65', flag: '🇸🇬'),
  ShadowCountryCode(name: 'سلوفاكيا', dialCode: '+421', flag: '🇸🇰'),
  ShadowCountryCode(name: 'سلوفينيا', dialCode: '+386', flag: '🇸🇮'),
  ShadowCountryCode(name: 'جزر سليمان', dialCode: '+677', flag: '🇸🇧'),
  ShadowCountryCode(name: 'جنوب أفريقيا', dialCode: '+27', flag: '🇿🇦'),
  ShadowCountryCode(name: 'جنوب السودان', dialCode: '+211', flag: '🇸🇸'),
  ShadowCountryCode(name: 'إسبانيا', dialCode: '+34', flag: '🇪🇸'),
  ShadowCountryCode(name: 'سريلانكا', dialCode: '+94', flag: '🇱🇰'),
  ShadowCountryCode(name: 'سورينام', dialCode: '+597', flag: '🇸🇷'),
  ShadowCountryCode(name: 'السويد', dialCode: '+46', flag: '🇸🇪'),
  ShadowCountryCode(name: 'سويسرا', dialCode: '+41', flag: '🇨🇭'),
  ShadowCountryCode(name: 'تايوان', dialCode: '+886', flag: '🇹🇼'),
  ShadowCountryCode(name: 'طاجيكستان', dialCode: '+992', flag: '🇹🇯'),
  ShadowCountryCode(name: 'تنزانيا', dialCode: '+255', flag: '🇹🇿'),
  ShadowCountryCode(name: 'تايلاند', dialCode: '+66', flag: '🇹🇭'),
  ShadowCountryCode(name: 'تيمور الشرقية', dialCode: '+670', flag: '🇹🇱'),
  ShadowCountryCode(name: 'توغو', dialCode: '+228', flag: '🇹🇬'),
  ShadowCountryCode(name: 'تونغا', dialCode: '+676', flag: '🇹🇴'),
  ShadowCountryCode(name: 'ترينيداد وتوباغو', dialCode: '+1-868', flag: '🇹🇹'),
  ShadowCountryCode(name: 'تركيا', dialCode: '+90', flag: '🇹🇷'),
  ShadowCountryCode(name: 'تركمانستان', dialCode: '+993', flag: '🇹🇲'),
  ShadowCountryCode(name: 'توفالو', dialCode: '+688', flag: '🇹🇻'),
  ShadowCountryCode(name: 'أوغندا', dialCode: '+256', flag: '🇺🇬'),
  ShadowCountryCode(name: 'أوكرانيا', dialCode: '+380', flag: '🇺🇦'),
  ShadowCountryCode(name: 'المملكة المتحدة', dialCode: '+44', flag: '🇬🇧'),
  ShadowCountryCode(name: 'الولايات المتحدة', dialCode: '+1', flag: '🇺🇸'),
  ShadowCountryCode(name: 'أوروغواي', dialCode: '+598', flag: '🇺🇾'),
  ShadowCountryCode(name: 'أوزبكستان', dialCode: '+998', flag: '🇺🇿'),
  ShadowCountryCode(name: 'فانواتو', dialCode: '+678', flag: '🇻🇺'),
  ShadowCountryCode(name: 'الفاتيكان', dialCode: '+379', flag: '🇻🇦'),
  ShadowCountryCode(name: 'فنزويلا', dialCode: '+58', flag: '🇻🇪'),
  ShadowCountryCode(name: 'فيتنام', dialCode: '+84', flag: '🇻🇳'),
  ShadowCountryCode(name: 'زامبيا', dialCode: '+260', flag: '🇿🇲'),
  ShadowCountryCode(name: 'زيمبابوي', dialCode: '+263', flag: '🇿🇼'),
];

enum ShadowChatFilter { all, privateChats, groups }

enum ShadowDisappearDuration { off, hours24, days7 }

class ShadowChatMessage {
  final String id;
  final String sender;
  final bool isMe;
  String text;
  final String timeLabel;
  bool isEdited;
  bool isPinned;
  bool isLocked;
  bool isViewOnce;
  bool viewedOnce;
  bool isVoice;
  int voiceSeconds;
  int voiceResumeSeconds;
  String? attachmentName;
  String? attachmentKind;
  String? replyToSnippet;
  final List<String> mentionedUsers;
  final DateTime? scheduledFor;
  final String? forwardedFrom;

  ShadowChatMessage({
    required this.id,
    required this.sender,
    required this.isMe,
    required this.text,
    required this.timeLabel,
    this.isEdited = false,
    this.isPinned = false,
    this.isLocked = false,
    this.isViewOnce = false,
    this.viewedOnce = false,
    this.isVoice = false,
    this.voiceSeconds = 0,
    this.voiceResumeSeconds = 0,
    this.attachmentName,
    this.attachmentKind,
    this.replyToSnippet,
    this.mentionedUsers = const [],
    this.scheduledFor,
    this.forwardedFrom,
  });
}

class ShadowChatThread {
  final String id;
  final String title;
  final String username;
  final String subtitle;
  final bool isGroup;
  final bool isChannel;
  final bool isOnline;
  final String lastSeenLabel;
  bool isArchived;
  bool isHidden;
  bool isMuted;
  bool isFocusMode;
  String customTone;
  Color bubbleColor;
  Color wallpaperTint;
  String privateNote;
  String draftText;
  ShadowDisappearDuration disappearDuration;
  final List<String> topics;
  String activeTopic;
  final List<ShadowChatMessage> messages;

  ShadowChatThread({
    required this.id,
    required this.title,
    required this.username,
    required this.subtitle,
    this.isGroup = false,
    this.isChannel = false,
    this.isOnline = false,
    this.lastSeenLabel = 'آخر ظهور منذ قليل',
    this.isArchived = false,
    this.isHidden = false,
    this.isMuted = false,
    this.isFocusMode = false,
    this.customTone = 'افتراضي',
    this.bubbleColor = const Color(0xFF5A55E6),
    this.wallpaperTint = const Color(0xFF13142B),
    this.privateNote = '',
    this.draftText = '',
    this.disappearDuration = ShadowDisappearDuration.off,
    this.topics = const ['عام', 'إعلانات', 'مناقشات'],
    this.activeTopic = 'عام',
    required this.messages,
  });
}

class ShadowController extends ChangeNotifier {
  bool isAuthenticated = false;
  bool isBiometricLocked = false;
  bool autoLockEnabled = true;
  bool stealthReadReceipts = false;
  bool quietHoursEnabled = false;
  bool lumenAiEnabled = true;
  bool offlineBluetoothMode = false;
  bool hidePhoneNumber = true;
  bool twoStepPinEnabled = false;
  String twoStepPin = '1234';
  bool autoDownloadWifiOnly = true;
  bool liteEconomyMode = false;
  bool mentionsOnlyNotifications = false;
  bool newSessionAlerts = true;

  String currentUserName = 'سيف الدين';
  String currentUsername = '@shadow_user';
  String currentPhone = '+20 100 000 0000';
  String currentStatus = 'متاح • وضع التركيز';
  String currentBio = 'أحب الشغل السريع والواضح والخصوصية الحقيقية.';
  String themeModeName = 'ليلي عميق';
  Color accentColor = const Color(0xFF635BFF);

  final Map<String, String> customDictionary = {
    'تمام': 'موافق ومؤكد بالكامل',
    'بصراحة': 'بكل وضوح وصراحة',
  };

  final List<String> savedMessages = [];
  final List<String> blockedUsers = [];
  final List<String> activeSessions = [
    'أندرويد • القاهرة (الجلسة الحالية)',
    'ويندوز ويب • جلسة نشطة',
  ];

  final List<ShadowChatThread> threads = [
    ShadowChatThread(
      id: 'chat_1',
      title: 'LUMEN AI',
      username: '@lumen_ai',
      subtitle: 'مساعد ذكي: تلخيص، صياغة، ترجمة، مهام',
      isOnline: true,
      lastSeenLabel: 'متصل الآن',
      messages: [
        ShadowChatMessage(
          id: 'm1',
          sender: 'LUMEN AI',
          isMe: false,
          text: 'أهلًا بك في Shadow Chat. أقدر ألخصلك محادثة، أعيد صياغة رسالة، أترجم، أو أطلعلك مهام من أي كلام طويل.',
          timeLabel: 'الآن',
        ),
      ],
    ),
    ShadowChatThread(
      id: 'chat_2',
      title: 'فريق العمل',
      username: '@shadow_team',
      subtitle: 'مجموعة عمل وتنسيق',
      isGroup: true,
      isOnline: true,
      lastSeenLabel: '5 أعضاء نشطون',
      messages: [
        ShadowChatMessage(
          id: 'm2',
          sender: 'كريم',
          isMe: false,
          text: 'اتفقنا نراجع الاتجاه العربي والأزرار العائمة والتسجيل الصوتي قبل أي رفع.',
          timeLabel: '03:40 م',
          mentionedUsers: ['@shadow_user'],
        ),
      ],
    ),
    ShadowChatThread(
      id: 'chat_3',
      title: 'أحمد محمود',
      username: '@ahmed_m',
      subtitle: 'محادثة خاصة',
      isOnline: false,
      lastSeenLabel: 'آخر ظهور منذ 12 دقيقة',
      messages: [
        ShadowChatMessage(
          id: 'm3',
          sender: 'أحمد محمود',
          isMe: false,
          text: 'لو وصلتلك نسخة البناء قولّي نجرّب الفويس والاختياري للعرض مرة واحدة.',
          timeLabel: '02:15 م',
        ),
      ],
    ),
  ];

  void authenticateUser({
    required String name,
    required String username,
    required String dialCode,
    required String phone,
  }) {
    final cleanName = name.trim().isEmpty ? 'مستخدم Shadow' : name.trim();
    final rawUser = username.trim().replaceAll('@', '');
    final cleanUser = rawUser.isEmpty ? 'shadow_user' : rawUser;
    currentUserName = cleanName;
    currentUsername = '@$cleanUser';
    currentPhone = '$dialCode ${phone.trim()}';
    isAuthenticated = true;
    isBiometricLocked = false;
    notifyListeners();
  }

  void lockAppNow() {
    if (!isAuthenticated) return;
    isBiometricLocked = true;
    notifyListeners();
  }

  void unlockApp(String? pinAttempt) {
    if (!twoStepPinEnabled || pinAttempt == twoStepPin) {
      isBiometricLocked = false;
      notifyListeners();
    }
  }

  void logout() {
    isAuthenticated = false;
    isBiometricLocked = false;
    notifyListeners();
  }

  void toggleBoolSetting(void Function() updater) {
    updater();
    notifyListeners();
  }
}

typedef ShadowApp = ShadowChatApp;

class ShadowChatApp extends StatefulWidget {
  const ShadowChatApp({super.key});

  @override
  State<ShadowChatApp> createState() => _ShadowChatAppState();
}

class _ShadowChatAppState extends State<ShadowChatApp> with WidgetsBindingObserver {
  final ShadowController _controller = ShadowController();
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _backgroundedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_controller.isAuthenticated &&
          _controller.autoLockEnabled &&
          _backgroundedAt != null &&
          DateTime.now().difference(_backgroundedAt!).inSeconds >= 8) {
        _controller.lockAppNow();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Shadow Chat',
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: _controller.accentColor,
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF0E1022),
          ),
          home: ShadowSplashScreen(controller: _controller),
        );
      },
    );
  }
}

class ShadowSplashScreen extends StatefulWidget {
  final ShadowController controller;

  const ShadowSplashScreen({super.key, required this.controller});

  @override
  State<ShadowSplashScreen> createState() => _ShadowSplashScreenState();
}

class _ShadowSplashScreenState extends State<ShadowSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _scaleAnim = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();

    _navTimer = Timer(const Duration(milliseconds: 1650), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (_, __, ___) => ShadowAuthScreen(controller: widget.controller),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF1A1B41), Color(0xFF0E1022), Color(0xFF090A16)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7367F0), Color(0xFF4338CA)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF635BFF).withValues(alpha: 0.45),
                          blurRadius: 28,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Shadow Chat',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'تواصل سريع • خصوصية واضحة • تحكم كامل',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ShadowAuthScreen extends StatefulWidget {
  final ShadowController controller;

  const ShadowAuthScreen({super.key, required this.controller});

  @override
  State<ShadowAuthScreen> createState() => _ShadowAuthScreenState();
}

class _ShadowAuthScreenState extends State<ShadowAuthScreen> {
  bool _isRegisterTab = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorText;
  ShadowCountryCode _selectedCountry = kShadowCountries.first;

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitAuth() async {
    if (_submitting) return;
    final phoneDigits = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final password = _passwordController.text;

    if (phoneDigits.length < 7) {
      setState(() => _errorText = 'اكتب رقم هاتف صحيح بعد كود الدولة.');
      return;
    }
    if (password.length < 4) {
      setState(() => _errorText = 'كلمة المرور يجب أن تكون 4 أحرف أو أرقام على الأقل.');
      return;
    }
    if (_isRegisterTab && _nameController.text.trim().isEmpty) {
      setState(() => _errorText = 'اكتب الاسم الظاهر لإنشاء الحساب الجديد.');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    widget.controller.authenticateUser(
      name: _nameController.text.trim().isEmpty
          ? 'مستخدم ${_selectedCountry.name}'
          : _nameController.text,
      username: _usernameController.text,
      dialCode: _selectedCountry.dialCode,
      phone: phoneDigits,
    );

    setState(() => _submitting = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ShadowMainShell(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF635BFF).withValues(alpha: 0.2),
                  border: Border.all(color: const Color(0xFF635BFF).withValues(alpha: 0.5)),
                ),
                child: const Icon(Icons.send_rounded, size: 38, color: Color(0xFF8B84FF)),
              ),
              const SizedBox(height: 12),
              const Text(
                'Shadow Chat',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                _isRegisterTab
                    ? 'أنشئ حسابًا جديدًا واختر كود دولتك'
                    : 'سجّل الدخول للمتابعة أو أنشئ حسابًا جديدًا',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF171A36),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _isRegisterTab = false;
                          _errorText = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: !_isRegisterTab
                                ? const Color(0xFF635BFF)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'تسجيل الدخول',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _isRegisterTab = true;
                          _errorText = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _isRegisterTab
                                ? const Color(0xFF635BFF)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'حساب جديد',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF151832),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Column(
                  children: [
                    if (_isRegisterTab) ...[
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'الاسم الكامل أو الظاهر',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _usernameController,
                        decoration: const InputDecoration(
                          labelText: 'اسم المستخدم (مثال: shadow_ali)',
                          prefixIcon: Icon(Icons.alternate_email),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        DropdownButton<ShadowCountryCode>(
                          value: _selectedCountry,
                          borderRadius: BorderRadius.circular(14),
                          dropdownColor: const Color(0xFF1C2042),
                          items: kShadowCountries.map((country) {
                            return DropdownMenuItem(
                              value: country,
                              child: Text(
                                '${country.flag} ${country.dialCode}',
                                textDirection: TextDirection.ltr,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedCountry = val);
                            }
                          },
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textDirection: TextDirection.ltr,
                            decoration: InputDecoration(
                              labelText: 'رقم الهاتف (${_selectedCountry.name})',
                              hintText: '1001234567',
                              prefixIcon: const Icon(Icons.phone_outlined),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'كلمة السر',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          _errorText!,
                          style: const TextStyle(color: Color(0xFFFF6B81), fontSize: 13),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submitAuth,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF635BFF),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _submitting
                              ? 'جاري المتابعة...'
                              : (_isRegisterTab ? 'إنشاء الحساب والدخول' : 'دخول'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ShadowMainShell extends StatefulWidget {
  final ShadowController controller;

  const ShadowMainShell({super.key, required this.controller});

  @override
  State<ShadowMainShell> createState() => _ShadowMainShellState();
}

class _ShadowMainShellState extends State<ShadowMainShell> {
  int _navIndex = 0;
  ShadowChatFilter _activeFilter = ShadowChatFilter.all;
  String _searchQuery = '';
  bool _showHiddenChats = false;
  bool _showArchivedChats = false;

  final _searchController = TextEditingController();
  final _pinUnlockController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _pinUnlockController.dispose();
    super.dispose();
  }

  List<ShadowChatThread> _filteredThreads() {
    return widget.controller.threads.where((t) {
      if (!_showHiddenChats && t.isHidden) return false;
      if (_showHiddenChats && !t.isHidden) return false;
      if (!_showArchivedChats && t.isArchived) return false;
      if (_showArchivedChats && !t.isArchived) return false;

      if (_activeFilter == ShadowChatFilter.privateChats && (t.isGroup || t.isChannel)) {
        return false;
      }
      if (_activeFilter == ShadowChatFilter.groups && !t.isGroup) {
        return false;
      }

      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchTitle = t.title.toLowerCase().contains(q);
        final matchUser = t.username.toLowerCase().contains(q);
        final matchMsg = t.messages.any((m) => m.text.toLowerCase().contains(q));
        if (!matchTitle && !matchUser && !matchMsg) return false;
      }
      return true;
    }).toList();
  }

  void _openNewChatSheet() {
    final nameCtrl = TextEditingController();
    final userCtrl = TextEditingController();
    bool makeGroup = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151832),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'محادثة أو مجموعة جديدة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'الاسم أو عنوان المجموعة',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: userCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم المستخدم (مثال: @tarek_s)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('إنشاء كمجموعة'),
                    value: makeGroup,
                    onChanged: (v) => setSheetState(() => makeGroup = v),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF635BFF),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      final title = nameCtrl.text.trim();
                      if (title.isEmpty) return;
                      final rawHandle = userCtrl.text.trim().replaceAll('@', '');
                      final handle = rawHandle.isEmpty
                          ? 'user_${widget.controller.threads.length + 1}'
                          : rawHandle;

                      final newThread = ShadowChatThread(
                        id: 'chat_${DateTime.now().millisecondsSinceEpoch}',
                        title: title,
                        username: '@$handle',
                        subtitle: makeGroup ? 'مجموعة جديدة' : 'محادثة خاصة',
                        isGroup: makeGroup,
                        isOnline: true,
                        lastSeenLabel: 'متصل الآن',
                        messages: [
                          ShadowChatMessage(
                            id: 'm_${DateTime.now().millisecondsSinceEpoch}',
                            sender: widget.controller.currentUserName,
                            isMe: true,
                            text: 'أهلًا بك في Shadow Chat.',
                            timeLabel: 'الآن',
                          ),
                        ],
                      );

                      setState(() {
                        widget.controller.threads.insert(0, newThread);
                        _showHiddenChats = false;
                        _showArchivedChats = false;
                      });
                      Navigator.pop(ctx);
                      _openThread(newThread);
                    },
                    child: const Text('بدء المحادثة'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openThread(ShadowChatThread thread) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShadowChatDetailScreen(
          controller: widget.controller,
          thread: thread,
        ),
      ),
    );
  }

  Widget _buildLockOverlay() {
    return Container(
      color: const Color(0xFF0B0D1C).withValues(alpha: 0.97),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF151832),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_rounded, size: 44, color: Color(0xFF8B84FF)),
              const SizedBox(height: 12),
              const Text(
                'التطبيق مقفل للحماية',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'تم تفعيل القفل التلقائي لحماية محادثاتك.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              if (widget.controller.twoStepPinEnabled) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _pinUnlockController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    labelText: 'أدخل رمز الأمان (PIN)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF635BFF),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    widget.controller.unlockApp(_pinUnlockController.text.trim());
                    _pinUnlockController.clear();
                    setState(() {});
                  },
                  child: const Text('فتح القفل'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatsTab() {
    final items = _filteredThreads();

    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'Shadow Chat',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'الشاتات المخفية',
                    icon: Icon(
                      _showHiddenChats ? Icons.visibility : Icons.visibility_off_outlined,
                      color: _showHiddenChats ? const Color(0xFF8B84FF) : null,
                    ),
                    onPressed: () => setState(() {
                      _showHiddenChats = !_showHiddenChats;
                      if (_showHiddenChats) _showArchivedChats = false;
                    }),
                  ),
                  IconButton(
                    tooltip: 'الأرشيف',
                    icon: Icon(
                      Icons.archive_outlined,
                      color: _showArchivedChats ? const Color(0xFF8B84FF) : null,
                    ),
                    onPressed: () => setState(() {
                      _showArchivedChats = !_showArchivedChats;
                      if (_showArchivedChats) _showHiddenChats = false;
                    }),
                  ),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF23274D),
                    child: Text(
                      widget.controller.currentUserName.characters.first,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'ابحث في المحادثات أو @اسم_المستخدم أو الرسائل',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF161935),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _FilterChipItem(
                    label: 'الكل',
                    selected: _activeFilter == ShadowChatFilter.all,
                    onTap: () => setState(() => _activeFilter = ShadowChatFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipItem(
                    label: 'خاص',
                    selected: _activeFilter == ShadowChatFilter.privateChats,
                    onTap: () => setState(() => _activeFilter = ShadowChatFilter.privateChats),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipItem(
                    label: 'مجموعات',
                    selected: _activeFilter == ShadowChatFilter.groups,
                    onTap: () => setState(() => _activeFilter = ShadowChatFilter.groups),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        _showHiddenChats
                            ? 'لا توجد محادثات مخفية حالياً'
                            : _showArchivedChats
                                ? 'الأرشيف فارغ حالياً'
                                : 'لا توجد محادثات مطابقة',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 110),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, indent: 68),
                      itemBuilder: (context, index) {
                        final t = items[index];
                        final lastMsg = t.messages.isNotEmpty
                            ? t.messages.last.text
                            : t.subtitle;
                        return ListTile(
                          onTap: () => _openThread(t),
                          leading: Stack(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: const Color(0xFF282C57),
                                child: Icon(
                                  t.isGroup ? Icons.groups_rounded : Icons.person_rounded,
                                  color: const Color(0xFF9A94FF),
                                ),
                              ),
                              if (t.isOnline)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2ECC71),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF0E1022),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              if (t.isMuted)
                                const Padding(
                                  padding: EdgeInsets.only(right: 4),
                                  child: Icon(Icons.volume_off, size: 15, color: Colors.grey),
                                ),
                              if (t.isFocusMode)
                                const Padding(
                                  padding: EdgeInsets.only(right: 4),
                                  child: Icon(Icons.center_focus_strong, size: 15, color: Color(0xFF8B84FF)),
                                ),
                            ],
                          ),
                          subtitle: Text(
                            t.draftText.isNotEmpty ? 'مسودة: ${t.draftText}' : lastMsg,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: t.draftText.isNotEmpty
                                  ? const Color(0xFFFFB86C)
                                  : Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                          trailing: Text(
                            t.messages.isNotEmpty ? t.messages.last.timeLabel : '',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.55),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        Positioned(
          left: 16,
          bottom: 18,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.small(
                heroTag: 'lumen_ai_fab',
                backgroundColor: const Color(0xFF282C57),
                foregroundColor: const Color(0xFFA7A2FF),
                onPressed: () {
                  final aiThread = widget.controller.threads.firstWhere(
                    (e) => e.id == 'chat_1',
                    orElse: () => widget.controller.threads.first,
                  );
                  _openThread(aiThread);
                },
                child: const Icon(Icons.auto_awesome),
              ),
              const SizedBox(height: 10),
              FloatingActionButton(
                heroTag: 'new_chat_fab',
                backgroundColor: const Color(0xFF635BFF),
                foregroundColor: Colors.white,
                onPressed: _openNewChatSheet,
                child: const Icon(Icons.edit_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChannelsTab() {
    final channels = widget.controller.threads.where((t) => t.isChannel || t.isGroup).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'القنوات والمجتمعات',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'إدارة المجموعات، المواضيع، الاستطلاعات، وروابط الدعوة.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 16),
        ...channels.map(
          (ch) => Card(
            color: const Color(0xFF151832),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF282C57),
                child: Icon(Icons.campaign_rounded, color: Color(0xFF8B84FF)),
              ),
              title: Text(ch.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('الأقسام: ${ch.topics.join(" • ")}'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => _openThread(ch),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNearbyTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF22264B),
                border: Border.all(color: const Color(0xFF635BFF).withValues(alpha: 0.5)),
              ),
              child: const Icon(Icons.radar_rounded, size: 52, color: Color(0xFF8B84FF)),
            ),
            const SizedBox(height: 16),
            const Text(
              'القريبون منك ووضع عدم الاتصال',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.controller.offlineBluetoothMode
                  ? 'وضع البلوتوث / عدم الاتصال مفعّل وجاهز للاكتشاف القريب.'
                  : 'فعّل وضع عدم الاتصال من الإعدادات للبحث أو المراسلة القريبة بدون إنترنت.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF635BFF),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                widget.controller.toggleBoolSetting(() {
                  widget.controller.offlineBluetoothMode =
                      !widget.controller.offlineBluetoothMode;
                });
                setState(() {});
              },
              icon: Icon(
                widget.controller.offlineBluetoothMode
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth,
              ),
              label: Text(
                widget.controller.offlineBluetoothMode
                    ? 'إيقاف وضع عدم الاتصال'
                    : 'تفعيل وضع عدم الاتصال',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTab() {
    final c = widget.controller;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'الإعدادات والخصوصية والأمان',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF151832),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFF635BFF),
                child: Text(
                  c.currentUserName.characters.first,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.currentUserName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${c.currentUsername} • ${c.currentStatus}', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                    if (!c.hidePhoneNumber)
                      Text(c.currentPhone, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SettingSwitchTile(
          title: 'قفل التطبيق التلقائي (Auto-Lock)',
          subtitle: 'قفل الشاشة عند الخروج والعودة للتطبيق',
          value: c.autoLockEnabled,
          onChanged: (v) => c.toggleBoolSetting(() => c.autoLockEnabled = v),
        ),
        _SettingSwitchTile(
          title: 'تأكيد بخطوة إضافية (رمز PIN)',
          subtitle: 'طلب رمز حماية عند فتح القفل (الافتراضي: ${c.twoStepPin})',
          value: c.twoStepPinEnabled,
          onChanged: (v) => c.toggleBoolSetting(() => c.twoStepPinEnabled = v),
        ),
        _SettingSwitchTile(
          title: 'إخفاء رقم الهاتف تلقائيًا',
          subtitle: 'إظهار الهوية عبر @username بدل رقم الهاتف',
          value: c.hidePhoneNumber,
          onChanged: (v) => c.toggleBoolSetting(() => c.hidePhoneNumber = v),
        ),
        _SettingSwitchTile(
          title: 'وضع القراءة الصامتة (Stealth Mode)',
          subtitle: 'قراءة الرسائل بحذر والتحكم في مؤشر القراءة',
          value: c.stealthReadReceipts,
          onChanged: (v) => c.toggleBoolSetting(() => c.stealthReadReceipts = v),
        ),
        _SettingSwitchTile(
          title: 'ساعات الهدوء وعدم الإزعاج',
          subtitle: 'تقليل إزعاج التنبيهات في أوقات الراحة',
          value: c.quietHoursEnabled,
          onChanged: (v) => c.toggleBoolSetting(() => c.quietHoursEnabled = v),
        ),
        _SettingSwitchTile(
          title: 'إشعارات المذكورين فقط (@mentions)',
          subtitle: 'تنبيه خاص عند الإشارة إليك في المجموعات',
          value: c.mentionsOnlyNotifications,
          onChanged: (v) => c.toggleBoolSetting(() => c.mentionsOnlyNotifications = v),
        ),
        _SettingSwitchTile(
          title: 'تنزيل الوسائط عبر Wi-Fi فقط',
          subtitle: 'توفير بيانات الهاتف أثناء التنقل',
          value: c.autoDownloadWifiOnly,
          onChanged: (v) => c.toggleBoolSetting(() => c.autoDownloadWifiOnly = v),
        ),
        _SettingSwitchTile(
          title: 'وضع توفير البيانات والبطارية (Lite Mode)',
          subtitle: 'تقليل الأحمال الإضافية عند ضعف البطارية أو الباقة',
          value: c.liteEconomyMode,
          onChanged: (v) => c.toggleBoolSetting(() => c.liteEconomyMode = v),
        ),
        _SettingSwitchTile(
          title: 'تفعيل LUMEN AI',
          subtitle: 'أدوات التلخيص وإعادة الصياغة والترجمة والمهام',
          value: c.lumenAiEnabled,
          onChanged: (v) => c.toggleBoolSetting(() => c.lumenAiEnabled = v),
        ),
        _SettingSwitchTile(
          title: 'تنبيهات الجلسات الجديدة',
          subtitle: 'إشعار عند دخول جلسة جديدة أو تغيير بيانات',
          value: c.newSessionAlerts,
          onChanged: (v) => c.toggleBoolSetting(() => c.newSessionAlerts = v),
        ),
        const SizedBox(height: 10),
        Card(
          color: const Color(0xFF151832),
          child: ListTile(
            leading: const Icon(Icons.bookmark_outline, color: Color(0xFF8B84FF)),
            title: const Text('الرسائل المحفوظة'),
            subtitle: Text('${c.savedMessages.length} رسالة محفوظة'),
          ),
        ),
        Card(
          color: const Color(0xFF151832),
          child: ListTile(
            leading: const Icon(Icons.devices_other, color: Color(0xFF8B84FF)),
            title: const Text('الجلسات النشطة'),
            subtitle: Text(c.activeSessions.join(' • ')),
          ),
        ),
        Card(
          color: const Color(0xFF151832),
          child: ListTile(
            leading: const Icon(Icons.lock_reset, color: Color(0xFF8B84FF)),
            title: const Text('قفل التطبيق الآن'),
            onTap: () => c.lockAppNow(),
          ),
        ),
        Card(
          color: const Color(0xFF261624),
          child: ListTile(
            leading: const Icon(Icons.logout, color: Color(0xFFFF6B81)),
            title: const Text('تسجيل الخروج', style: TextStyle(color: Color(0xFFFF6B81))),
            onTap: () {
              c.logout();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => ShadowAuthScreen(controller: c)),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildChatsTab(),
      _buildChannelsTab(),
      _buildNearbyTab(),
      _buildSettingsTab(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(child: tabs[_navIndex]),
          if (widget.controller.isBiometricLocked) _buildLockOverlay(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        backgroundColor: const Color(0xFF13162E),
        indicatorColor: const Color(0xFF635BFF).withValues(alpha: 0.28),
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'المحادثات',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: 'القنوات',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'القريبون',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF635BFF) : const Color(0xFF161935),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF8B84FF) : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _SettingSwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingSwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF151832),
      margin: const EdgeInsets.only(bottom: 8),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.68))),
        value: value,
        activeThumbColor: const Color(0xFF8B84FF),
        onChanged: onChanged,
      ),
    );
  }
}

class ShadowChatDetailScreen extends StatefulWidget {
  final ShadowController controller;
  final ShadowChatThread thread;

  const ShadowChatDetailScreen({
    super.key,
    required this.controller,
    required this.thread,
  });

  @override
  State<ShadowChatDetailScreen> createState() => _ShadowChatDetailScreenState();
}

class _ShadowChatDetailScreenState extends State<ShadowChatDetailScreen> {
  final _msgController = TextEditingController();
  final _inlineSearchController = TextEditingController();

  bool _inlineSearchOpen = false;
  String _inlineSearchQuery = '';
  bool _viewOnceEnabled = false;
  DateTime? _scheduledTime;
  String? _replySnippet;

  bool _isRecording = false;
  bool _isPausedRecording = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;

  String? _playingMessageId;
  double _playbackSpeed = 1.0;
  Timer? _playbackTimer;

  @override
  void initState() {
    super.initState();
    _msgController.text = widget.thread.draftText;
  }

  @override
  void dispose() {
    widget.thread.draftText = _msgController.text;
    _recordTimer?.cancel();
    _playbackTimer?.cancel();
    _msgController.dispose();
    _inlineSearchController.dispose();
    super.dispose();
  }

  String _formatClock(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _startVoiceRecording() {
    _recordTimer?.cancel();
    setState(() {
      _isRecording = true;
      _isPausedRecording = false;
      _recordSeconds = 0;
    });
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isRecording || _isPausedRecording) return;
      setState(() => _recordSeconds++);
    });
  }

  void _togglePauseRecording() {
    if (!_isRecording) return;
    setState(() => _isPausedRecording = !_isPausedRecording);
  }

  void _cancelVoiceRecording() {
    _recordTimer?.cancel();
    setState(() {
      _isRecording = false;
      _isPausedRecording = false;
      _recordSeconds = 0;
    });
  }

  void _sendVoiceRecording() {
    final secs = _recordSeconds < 1 ? 3 : _recordSeconds;
    _cancelVoiceRecording();
    final msg = ShadowChatMessage(
      id: 'v_${DateTime.now().millisecondsSinceEpoch}',
      sender: widget.controller.currentUserName,
      isMe: true,
      text: 'رسالة صوتية (${_formatClock(secs)})',
      timeLabel: 'الآن',
      isVoice: true,
      voiceSeconds: secs,
      isViewOnce: _viewOnceEnabled,
      replyToSnippet: _replySnippet,
    );
    setState(() {
      widget.thread.messages.add(msg);
      _replySnippet = null;
      _viewOnceEnabled = false;
    });
  }

  void _togglePlayVoice(ShadowChatMessage msg) {
    _playbackTimer?.cancel();
    if (_playingMessageId == msg.id) {
      setState(() => _playingMessageId = null);
      return;
    }
    if (msg.isViewOnce && msg.viewedOnce) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هذه الرسالة الصوتية مخصصة للعرض مرة واحدة وقد تم فتحها.')),
      );
      return;
    }

    setState(() {
      _playingMessageId = msg.id;
      if (msg.isViewOnce) {
        msg.viewedOnce = true;
      }
    });

    final stepMs = (1000 / _playbackSpeed).round().clamp(350, 1000);
    _playbackTimer = Timer.periodic(Duration(milliseconds: stepMs), (timer) {
      if (!mounted || _playingMessageId != msg.id) {
        timer.cancel();
        return;
      }
      setState(() {
        if (msg.voiceResumeSeconds < msg.voiceSeconds) {
          msg.voiceResumeSeconds++;
        } else {
          msg.voiceResumeSeconds = 0;
          _playingMessageId = null;
          timer.cancel();
        }
      });
    });
  }

  void _cyclePlaybackSpeed() {
    setState(() {
      if (_playbackSpeed == 1.0) {
        _playbackSpeed = 1.5;
      } else if (_playbackSpeed == 1.5) {
        _playbackSpeed = 2.0;
      } else {
        _playbackSpeed = 1.0;
      }
    });
  }

  void _sendTextMessage({String? overrideText}) {
    final raw = (overrideText ?? _msgController.text).trim();
    if (raw.isEmpty) return;

    final mentions = RegExp(r'@([A-Za-z0-9_]+)')
        .allMatches(raw)
        .map((m) => m.group(0)!)
        .toList();

    final msg = ShadowChatMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      sender: widget.controller.currentUserName,
      isMe: true,
      text: raw,
      timeLabel: _scheduledTime != null ? 'مجدولة' : 'الآن',
      isViewOnce: _viewOnceEnabled,
      replyToSnippet: _replySnippet,
      mentionedUsers: mentions,
      scheduledFor: _scheduledTime,
    );

    setState(() {
      widget.thread.messages.add(msg);
      if (overrideText == null) {
        _msgController.clear();
        widget.thread.draftText = '';
      }
      _replySnippet = null;
      _scheduledTime = null;
      _viewOnceEnabled = false;
    });

    if (widget.thread.id == 'chat_1' && widget.controller.lumenAiEnabled) {
      final reply = ShadowChatMessage(
        id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
        sender: 'LUMEN AI',
        isMe: false,
        text: 'تم استلام طلبك: "$raw"\nأقدر ألخصه، أعيد صياغته بأسلوب أوضح، أو أستخرج منه نقاط عملية.',
        timeLabel: 'الآن',
      );
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => widget.thread.messages.add(reply));
      });
    }
  }

  void _sendMediaAttachment(String kind, String label) {
    final captionCtrl = TextEditingController();
    bool onceForThisItem = _viewOnceEnabled;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDlg) {
            return AlertDialog(
              backgroundColor: const Color(0xFF151832),
              title: Text('معاينة $label قبل الإرسال'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 92,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF22264B),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      kind == 'image'
                          ? Icons.image_outlined
                          : kind == 'video'
                              ? Icons.videocam_outlined
                              : Icons.insert_drive_file_outlined,
                      size: 40,
                      color: const Color(0xFF8B84FF),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: captionCtrl,
                    decoration: const InputDecoration(
                      labelText: 'تعليق اختياري على الملف',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('عرض مرة واحدة فقط (اختياري)'),
                    value: onceForThisItem,
                    onChanged: (v) => setDlg(() => onceForThisItem = v),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF635BFF),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final cap = captionCtrl.text.trim();
                    final msg = ShadowChatMessage(
                      id: 'att_${DateTime.now().millisecondsSinceEpoch}',
                      sender: widget.controller.currentUserName,
                      isMe: true,
                      text: cap.isEmpty ? label : '$label • $cap',
                      timeLabel: 'الآن',
                      attachmentName: label,
                      attachmentKind: kind,
                      isViewOnce: onceForThisItem,
                    );
                    setState(() {
                      widget.thread.messages.add(msg);
                      _viewOnceEnabled = false;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('إرسال'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _editMessage(ShadowChatMessage msg) {
    final ctrl = TextEditingController(text: msg.text);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151832),
        title: const Text('تحرير الرسالة'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF635BFF),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final next = ctrl.text.trim();
              if (next.isNotEmpty) {
                setState(() {
                  msg.text = next;
                  msg.isEdited = true;
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('حفظ التعديل'),
          ),
        ],
      ),
    );
  }

  void _forwardMessage(ShadowChatMessage msg) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151832),
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(14),
        children: [
          const Text(
            'إعادة توجيه ذكية إلى محادثة',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...widget.controller.threads.where((t) => t.id != widget.thread.id).map(
                (target) => ListTile(
                  title: Text(target.title),
                  subtitle: Text(target.username),
                  onTap: () {
                    target.messages.add(
                      ShadowChatMessage(
                        id: 'fwd_${DateTime.now().millisecondsSinceEpoch}',
                        sender: widget.controller.currentUserName,
                        isMe: true,
                        text: msg.text,
                        timeLabel: 'الآن',
                        forwardedFrom: msg.sender,
                      ),
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم التوجيه إلى ${target.title}')),
                    );
                  },
                ),
              ),
        ],
      ),
    );
  }

  void _createPollDialog() {
    final qCtrl = TextEditingController();
    final o1Ctrl = TextEditingController();
    final o2Ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151832),
        title: const Text('إنشاء استطلاع رأي أو سؤال'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qCtrl,
              decoration: const InputDecoration(labelText: 'السؤال', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: o1Ctrl,
              decoration: const InputDecoration(labelText: 'الاختيار الأول', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: o2Ctrl,
              decoration: const InputDecoration(labelText: 'الاختيار الثاني', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF635BFF),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (qCtrl.text.trim().isEmpty) return;
              final opt1 = o1Ctrl.text.trim().isEmpty ? 'نعم' : o1Ctrl.text.trim();
              final opt2 = o2Ctrl.text.trim().isEmpty ? 'لا' : o2Ctrl.text.trim();
              setState(() {
                widget.thread.messages.add(
                  ShadowChatMessage(
                    id: 'poll_${DateTime.now().millisecondsSinceEpoch}',
                    sender: widget.controller.currentUserName,
                    isMe: true,
                    text: 'استطلاع: ${qCtrl.text.trim()}\n• $opt1\n• $opt2',
                    timeLabel: 'الآن',
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('نشر الاستطلاع'),
          ),
        ],
      ),
    );
  }

  void _openPrivateNoteDialog() {
    final noteCtrl = TextEditingController(text: widget.thread.privateNote);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151832),
        title: const Text('ملاحظة خاصة على هذه المحادثة'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'اكتب ملاحظة لك وحدك بخصوص هذا الشات...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF635BFF),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() => widget.thread.privateNote = noteCtrl.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _runAiHelper(String mode) {
    final base = _msgController.text.trim().isNotEmpty
        ? _msgController.text.trim()
        : (widget.thread.messages.isNotEmpty
            ? widget.thread.messages.last.text
            : 'تفاصيل المحادثة');

    String result;
    switch (mode) {
      case 'summarize':
        result = 'ملخص سريع: تم تناول "$base" وتحديد الخطوات الأساسية بوضوح.';
        break;
      case 'rewrite':
        result = '$base — بصياغة واضحة ومباشرة.';
        break;
      case 'translate':
        result = 'Translated / ترجمة فورية: $base';
        break;
      case 'tasks':
        result = 'مهام مستخرجة:\n1. مراجعة النقطة الأساسية ($base)\n2. تأكيد التنفيذ مع الطرف الآخر.';
        break;
      default:
        result = 'رد مقترح: تمام، وصلت الفكرة وهنكمل عليها خطوة بخطوة.';
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151832),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'LUMEN AI — نتيجة سريعة',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(result),
            const SizedBox(height: 14),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF635BFF),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                _msgController.text = result;
                Navigator.pop(ctx);
              },
              child: const Text('وضع النص في حقل الكتابة'),
            ),
          ],
        ),
      ),
    );
  }

  List<ShadowChatMessage> _visibleMessages() {
    if (_inlineSearchQuery.trim().isEmpty) return widget.thread.messages;
    final q = _inlineSearchQuery.trim().toLowerCase();
    return widget.thread.messages.where((m) => m.text.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final pinned = widget.thread.messages.where((m) => m.isPinned).toList();
    final msgs = _visibleMessages();

    return Scaffold(
      backgroundColor: widget.thread.wallpaperTint,
      appBar: AppBar(
        backgroundColor: const Color(0xFF13162E),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.thread.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(
              _isRecording
                  ? (_isPausedRecording ? 'التسجيل متوقف مؤقتًا...' : 'جاري التسجيل الصوتي...')
                  : widget.thread.lastSeenLabel,
              style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7)),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_inlineSearchOpen ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              _inlineSearchOpen = !_inlineSearchOpen;
              if (!_inlineSearchOpen) {
                _inlineSearchController.clear();
                _inlineSearchQuery = '';
              }
            }),
          ),
          PopupMenuButton<String>(
            color: const Color(0xFF181C3B),
            onSelected: (value) {
              setState(() {
                switch (value) {
                  case 'disappear_off':
                    widget.thread.disappearDuration = ShadowDisappearDuration.off;
                    break;
                  case 'disappear_24h':
                    widget.thread.disappearDuration = ShadowDisappearDuration.hours24;
                    break;
                  case 'disappear_7d':
                    widget.thread.disappearDuration = ShadowDisappearDuration.days7;
                    break;
                  case 'mute':
                    widget.thread.isMuted = !widget.thread.isMuted;
                    break;
                  case 'focus':
                    widget.thread.isFocusMode = !widget.thread.isFocusMode;
                    break;
                  case 'archive':
                    widget.thread.isArchived = !widget.thread.isArchived;
                    break;
                  case 'hide':
                    widget.thread.isHidden = !widget.thread.isHidden;
                    break;
                  case 'note':
                    _openPrivateNoteDialog();
                    break;
                  case 'poll':
                    _createPollDialog();
                    break;
                  case 'schedule':
                    _scheduledTime = DateTime.now().add(const Duration(hours: 1));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم ضبط الرسالة القادمة كرسالة مجدولة.')),
                    );
                    break;
                  case 'ai_summary':
                    _runAiHelper('summarize');
                    break;
                  case 'ai_tasks':
                    _runAiHelper('tasks');
                    break;
                }
              });
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'disappear_off', child: Text('الرسائل المؤقتة: إيقاف')),
              const PopupMenuItem(value: 'disappear_24h', child: Text('الرسائل المؤقتة: 24 ساعة')),
              const PopupMenuItem(value: 'disappear_7d', child: Text('الرسائل المؤقتة: 7 أيام')),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'mute',
                child: Text(widget.thread.isMuted ? 'إلغاء كتم المحادثة' : 'كتم المحادثة'),
              ),
              PopupMenuItem(
                value: 'focus',
                child: Text(widget.thread.isFocusMode ? 'إلغاء وضع التركيز' : 'تفعيل وضع التركيز'),
              ),
              PopupMenuItem(
                value: 'archive',
                child: Text(widget.thread.isArchived ? 'إخراج من الأرشيف' : 'أرشفة المحادثة'),
              ),
              PopupMenuItem(
                value: 'hide',
                child: Text(widget.thread.isHidden ? 'إظهار المحادثة' : 'إخفاء المحادثة'),
              ),
              const PopupMenuItem(value: 'note', child: Text('ملاحظة خاصة على الشات')),
              const PopupMenuItem(value: 'poll', child: Text('إنشاء استطلاع رأي')),
              const PopupMenuItem(value: 'schedule', child: Text('جدولة الرسالة القادمة')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'ai_summary', child: Text('LUMEN AI: تلخيص المحادثة')),
              const PopupMenuItem(value: 'ai_tasks', child: Text('LUMEN AI: استخراج المهام')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (_inlineSearchOpen)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: TextField(
                controller: _inlineSearchController,
                onChanged: (v) => setState(() => _inlineSearchQuery = v),
                decoration: InputDecoration(
                  hintText: 'ابحث داخل هذه المحادثة...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFF181C3B),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          if (widget.thread.isGroup)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: widget.thread.topics.map((topic) {
                  final active = widget.thread.activeTopic == topic;
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(topic),
                      selected: active,
                      onSelected: (_) => setState(() => widget.thread.activeTopic = topic),
                    ),
                  );
                }).toList(),
              ),
            ),
          if (pinned.isNotEmpty)
            Container(
              width: double.infinity,
              color: const Color(0xFF1B1F42),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                'مثبّت (${pinned.length}): ${pinned.last.text}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Color(0xFFA7A2FF)),
              ),
            ),
          if (widget.thread.privateNote.isNotEmpty)
            Container(
              width: double.infinity,
              color: const Color(0xFF231F3A),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Text(
                'ملاحظتك الخاصة: ${widget.thread.privateNote}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Color(0xFFFFD166)),
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: msgs.length,
              itemBuilder: (context, index) {
                final m = msgs[index];
                final isPlaying = _playingMessageId == m.id;
                final hiddenViewOnce = m.isViewOnce && m.viewedOnce && !m.isVoice;

                return Dismissible(
                  key: ValueKey(m.id),
                  direction: DismissDirection.startToEnd,
                  confirmDismiss: (_) async {
                    setState(() => _replySnippet = m.text);
                    return false;
                  },
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: const Icon(Icons.reply, color: Color(0xFF8B84FF)),
                  ),
                  child: Align(
                    alignment: m.isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: GestureDetector(
                      onLongPress: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: const Color(0xFF151832),
                          builder: (ctx) => Wrap(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.reply),
                                title: const Text('رد على الرسالة'),
                                onTap: () {
                                  setState(() => _replySnippet = m.text);
                                  Navigator.pop(ctx);
                                },
                              ),
                              if (m.isMe && !m.isVoice)
                                ListTile(
                                  leading: const Icon(Icons.edit),
                                  title: const Text('تحرير الرسالة'),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    _editMessage(m);
                                  },
                                ),
                              ListTile(
                                leading: const Icon(Icons.push_pin_outlined),
                                title: Text(m.isPinned ? 'إلغاء التثبيت' : 'تثبيت الرسالة'),
                                onTap: () {
                                  setState(() => m.isPinned = !m.isPinned);
                                  Navigator.pop(ctx);
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.bookmark_add_outlined),
                                title: const Text('حفظ في الرسائل المحفوظة'),
                                onTap: () {
                                  widget.controller.savedMessages.add(m.text);
                                  Navigator.pop(ctx);
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.forward_outlined),
                                title: const Text('إعادة توجيه ذكية'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _forwardMessage(m);
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.translate),
                                title: const Text('ترجمة سريعة'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _runAiHelper('translate');
                                },
                              ),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: m.isMe ? widget.thread.bubbleColor : const Color(0xFF1B1F3F),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (m.forwardedFrom != null)
                              Text(
                                'محوّلة من ${m.forwardedFrom}',
                                style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                              ),
                            if (m.replyToSnippet != null)
                              Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  m.replyToSnippet!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            if (m.isVoice)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                                      color: Colors.white,
                                    ),
                                    onPressed: () => _togglePlayVoice(m),
                                  ),
                                  Text(
                                    '${_formatClock(m.voiceResumeSeconds)} / ${_formatClock(m.voiceSeconds)}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  TextButton(
                                    onPressed: _cyclePlaybackSpeed,
                                    child: Text(
                                      '${_playbackSpeed}x',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              )
                            else
                              GestureDetector(
                                onTap: () {
                                  if (m.isViewOnce && !m.viewedOnce) {
                                    setState(() => m.viewedOnce = true);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('تم عرض المحتوى المخصص لمرة واحدة.')),
                                    );
                                  }
                                },
                                child: Text(
                                  hiddenViewOnce
                                      ? 'محتوى للعرض مرة واحدة تم فتحه'
                                      : m.text,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (m.isViewOnce)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 4),
                                    child: Icon(Icons.looks_one_outlined, size: 14),
                                  ),
                                if (m.isEdited)
                                  const Text('معدّلة • ', style: TextStyle(fontSize: 10)),
                                Text(
                                  m.timeLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white.withValues(alpha: 0.72),
                                  ),
                                ),
                                if (m.isMe && !widget.controller.stealthReadReceipts)
                                  const Padding(
                                    padding: EdgeInsets.only(right: 4),
                                    child: Icon(Icons.done_all, size: 14, color: Colors.white70),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_replySnippet != null || _scheduledTime != null || _viewOnceEnabled)
            Container(
              color: const Color(0xFF171B38),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _replySnippet != null
                          ? 'رد على: $_replySnippet'
                          : (_scheduledTime != null
                              ? 'رسالة مجدولة بعد ساعة'
                              : 'وضع العرض مرة واحدة مفعّل للرسالة القادمة'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Color(0xFFA7A2FF)),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() {
                      _replySnippet = null;
                      _scheduledTime = null;
                      _viewOnceEnabled = false;
                    }),
                  ),
                ],
              ),
            ),
          if (widget.controller.lumenAiEnabled)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                children: [
                  ActionChip(
                    label: const Text('صياغة'),
                    onPressed: () => _runAiHelper('rewrite'),
                  ),
                  const SizedBox(width: 6),
                  ActionChip(
                    label: const Text('اقتراح رد'),
                    onPressed: () => _runAiHelper('suggest'),
                  ),
                  const SizedBox(width: 6),
                  ActionChip(
                    label: const Text('ترجمة'),
                    onPressed: () => _runAiHelper('translate'),
                  ),
                  const SizedBox(width: 6),
                  ActionChip(
                    label: const Text('تلخيص'),
                    onPressed: () => _runAiHelper('summarize'),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
            color: const Color(0xFF13162E),
            child: _isRecording
                ? Row(
                    children: [
                      IconButton(
                        tooltip: 'إلغاء التسجيل',
                        icon: const Icon(Icons.delete_outline, color: Color(0xFFFF6B81)),
                        onPressed: _cancelVoiceRecording,
                      ),
                      Text(
                        _formatClock(_recordSeconds),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: _isPausedRecording ? 'استئناف' : 'إيقاف مؤقت',
                        icon: Icon(
                          _isPausedRecording ? Icons.play_arrow : Icons.pause,
                          color: const Color(0xFFFFD166),
                        ),
                        onPressed: _togglePauseRecording,
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF635BFF),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _sendVoiceRecording,
                        icon: const Icon(Icons.send, size: 16),
                        label: const Text('إرسال'),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      IconButton(
                        tooltip: 'مرفقات',
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: const Color(0xFF151832),
                            builder: (ctx) => Wrap(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.image_outlined),
                                  title: const Text('إرسال صورة (مع اختيار عرض مرة واحدة)'),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    _sendMediaAttachment('image', 'صورة');
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.videocam_outlined),
                                  title: const Text('إرسال فيديو'),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    _sendMediaAttachment('video', 'فيديو');
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.insert_drive_file_outlined),
                                  title: const Text('إرسال ملف / مستند'),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    _sendMediaAttachment('file', 'مستند.pdf');
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: 'عرض مرة واحدة (اختياري)',
                        icon: Icon(
                          Icons.looks_one_outlined,
                          color: _viewOnceEnabled ? const Color(0xFF8B84FF) : Colors.white60,
                        ),
                        onPressed: () => setState(() => _viewOnceEnabled = !_viewOnceEnabled),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _msgController,
                          onChanged: (v) => widget.thread.draftText = v,
                          decoration: InputDecoration(
                            hintText: 'اكتب رسالة...',
                            filled: true,
                            fillColor: const Color(0xFF1B1F3F),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      CircleAvatar(
                        backgroundColor: const Color(0xFF635BFF),
                        child: IconButton(
                          icon: const Icon(Icons.mic, color: Colors.white),
                          onPressed: _startVoiceRecording,
                        ),
                      ),
                      const SizedBox(width: 4),
                      CircleAvatar(
                        backgroundColor: const Color(0xFF4338CA),
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white, size: 18),
                          onPressed: () => _sendTextMessage(),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
