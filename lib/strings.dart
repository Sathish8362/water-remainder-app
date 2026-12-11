import 'package:flutter/foundation.dart';

/// Tiny offline translation table (English / Tamil).
class S {
  static final ValueNotifier<String> lang = ValueNotifier<String>('en');

  static String t(String key, [Map<String, String> args = const {}]) {
    final table = lang.value == 'ta' ? _ta : _en;
    var s = table[key] ?? _en[key] ?? key;
    args.forEach((k, v) {
      s = s.replaceAll('{$k}', v);
    });
    return s;
  }

  /// weekday: 1 = Monday ... 7 = Sunday
  static String weekday(int weekday) {
    final names = lang.value == 'ta' ? _taDays : _enDays;
    return names[(weekday - 1) % 7];
  }

  static const List<String> _enDays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];
  static const List<String> _taDays = [
    'திங்', 'செவ்', 'புத', 'வியா', 'வெள்', 'சனி', 'ஞாயி'
  ];

  static const Map<String, String> _en = {
    'app_title': 'Water Reminder',
    'ml': 'ml',
    'settings': 'Settings',
    'set_weight_first': 'Enter your weight to get your daily water goal.',
    'set_up': 'Set up',
    'goal_line': 'Daily goal {goal} ml ({w} kg x {k} ml) = {b} bottles of {bottle} ml',
    'left_line': 'Left: {ml} ml ({b} bottles)',
    'goal_done': 'Great! You reached today\'s goal.',
    'add_bottle': 'Full bottle ({ml} ml)',
    'add_half': 'Half bottle ({ml} ml)',
    'add_glass': 'Glass (250 ml)',
    'add_other': 'Other amount',
    'custom_title': 'How much did you drink?',
    'cancel': 'Cancel',
    'add': 'Add',
    'undo': 'Undo last ({ml} ml)',
    'history': 'Last 7 days',
    'note': 'General guide only, not medical advice. If a doctor has limited your fluids (for example kidney or heart problems), follow your doctor.',
    'battery_tip': 'If reminders come late, set this app\'s battery option to "No restrictions" in phone settings.',
    'weight': 'Your weight (kg)',
    'bottle_size': 'Bottle size (ml)',
    'activity': 'Activity level',
    'act_low': 'Low (mostly sitting)',
    'act_normal': 'Normal',
    'act_high': 'High (exercise / hot work)',
    'wake': 'Wake-up time',
    'sleep': 'Sleep time',
    'reminders': 'Reminders',
    'interval': 'Gap between reminders',
    'auto': 'Automatic',
    'min_fmt': '{n} min',
    'language': 'Language',
    'save': 'Save',
    'weight_error': 'Enter a weight between 20 and 200 kg.',
    'bottle_error': 'Enter a bottle size between 200 and 3000 ml.',
    'preview_goal': 'Your daily goal: {goal} ml = {b} bottles of {bottle} ml',
    'preview_rem': '{n} reminders a day, about {ml} ml each',
    'perm_denied': 'Allow notifications in phone settings to get reminders.',
    'notif_title': 'Time to drink water',
    'notif_body': 'Drink about {ml} ml now.',
  };

  static const Map<String, String> _ta = {
    'app_title': 'தண்ணீர் நினைவூட்டி',
    'ml': 'மி.லி',
    'settings': 'அமைப்புகள்',
    'set_weight_first': 'தினசரி தண்ணீர் இலக்கை அறிய உங்கள் எடையை உள்ளிடுங்கள்.',
    'set_up': 'அமைக்க',
    'goal_line': 'தினசரி இலக்கு {goal} மி.லி ({w} கிலோ x {k} மி.லி) = {bottle} மி.லி பாட்டில் {b}',
    'left_line': 'மீதம்: {ml} மி.லி ({b} பாட்டில்)',
    'goal_done': 'அருமை! இன்றைய இலக்கை அடைந்துவிட்டீர்கள்.',
    'add_bottle': 'முழு பாட்டில் ({ml} மி.லி)',
    'add_half': 'அரை பாட்டில் ({ml} மி.லி)',
    'add_glass': 'டம்ளர் (250 மி.லி)',
    'add_other': 'வேறு அளவு',
    'custom_title': 'எவ்வளவு குடித்தீர்கள்?',
    'cancel': 'ரத்து',
    'add': 'சேர்',
    'undo': 'கடைசியை நீக்கு ({ml} மி.லி)',
    'history': 'கடந்த 7 நாட்கள்',
    'note': 'இது பொதுவான வழிகாட்டி மட்டுமே, மருத்துவ ஆலோசனை அல்ல. சிறுநீரகம் அல்லது இதய பிரச்சனைக்காக மருத்துவர் நீர் அளவை கட்டுப்படுத்தியிருந்தால், மருத்துவர் சொல்வதைப் பின்பற்றுங்கள்.',
    'battery_tip': 'நினைவூட்டல் தாமதமாக வந்தால், போன் அமைப்பில் இந்த செயலிக்கு பேட்டரி "கட்டுப்பாடு இல்லை" என அமைக்கவும்.',
    'weight': 'உங்கள் எடை (கிலோ)',
    'bottle_size': 'பாட்டில் அளவு (மி.லி)',
    'activity': 'செயல்பாட்டு நிலை',
    'act_low': 'குறைவு (பெரும்பாலும் உட்கார்ந்து)',
    'act_normal': 'சாதாரணம்',
    'act_high': 'அதிகம் (உடற்பயிற்சி / வெயிலில் வேலை)',
    'wake': 'எழும் நேரம்',
    'sleep': 'தூங்கும் நேரம்',
    'reminders': 'நினைவூட்டல்கள்',
    'interval': 'நினைவூட்டல் இடைவெளி',
    'auto': 'தானியங்கி',
    'min_fmt': '{n} நிமிடம்',
    'language': 'மொழி',
    'save': 'சேமி',
    'weight_error': '20 முதல் 200 கிலோவுக்குள் எடையை உள்ளிடுங்கள்.',
    'bottle_error': '200 முதல் 3000 மி.லிக்குள் பாட்டில் அளவை உள்ளிடுங்கள்.',
    'preview_goal': 'உங்கள் தினசரி இலக்கு: {goal} மி.லி = {bottle} மி.லி பாட்டில் {b}',
    'preview_rem': 'ஒரு நாளில் {n} நினைவூட்டல்கள், ஒவ்வொன்றிலும் சுமார் {ml} மி.லி',
    'perm_denied': 'நினைவூட்டல்கள் வர, போன் அமைப்பில் அறிவிப்புகளை அனுமதியுங்கள்.',
    'notif_title': 'தண்ணீர் குடிக்க நேரம்',
    'notif_body': 'இப்போது சுமார் {ml} மி.லி குடியுங்கள்.',
  };
}
