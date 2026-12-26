import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

/// LUMEN AI assistant.
/// Works offline with a smart local rule engine (summarize / translate /
/// formal writing / math / plans / reminders / jokes / ideas / greeting),
/// and can optionally use a full LLM when the user pastes an OpenAI API key
/// in Settings (stored only on the device).
class AiEngine {
  final bool isAr;
  AiEngine(this.isAr);

  bool get _ar => isAr;

  /// Main entry: returns the assistant reply for a user [input].
  /// [remote] — when provided with apiKey+model, calls the LLM first and
  /// falls back to the local engine on any error.
  Future<String> reply(String input,
      {String? apiKey, String? model}) async {
    final text = input.trim();
    if (text.isEmpty) return _ar ? 'اكتب سؤالك أو اطلب مني أي حاجة ✨' : 'Type your question or ask me anything ✨';
    if (apiKey != null && apiKey.isNotEmpty) {
      final remote = await _remoteReply(text, apiKey, model ?? 'gpt-4o-mini');
      if (remote != null && remote.trim().isNotEmpty) return remote.trim();
    }
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return localReply(text);
  }

  Future<String?> _remoteReply(String text, String apiKey, String model) async {
    try {
      final system = _ar
          ? 'أنت LUMEN، مساعد ذكي داخل تطبيق Shadow Chat للمراسلة. أجب بالعربية الفصحى البسيطة والمختصرة والمفيدة، بلهجة ودودة محترفة. لو طلب المستخدم تلخيصاً لخّص، ولو طلب ترجمة ترجم، ولو طلب حساباً احسب بدقة.'
          : 'You are LUMEN, a smart assistant inside the Shadow Chat messaging app. Answer concisely and helpfully in a friendly professional tone. Summarize when asked, translate when asked, calculate accurately.';
      final resp = await http
          .post(
            Uri.parse('https://api.openai.com/v1/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': model,
              'messages': [
                {'role': 'system', 'content': system},
                {'role': 'user', 'content': text},
              ],
              'temperature': 0.6,
              'max_tokens': 700,
            }),
          )
          .timeout(const Duration(seconds: 25));
      if (resp.statusCode == 200) {
        final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
        final choices = data['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final msg = (choices.first as Map)['message'] as Map?;
          return msg?['content']?.toString();
        }
      }
    } catch (_) {
      // Fall back to the local engine silently.
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Local rule-based engine
  // ---------------------------------------------------------------------------
  String localReply(String raw) {
    final text = raw.trim();
    final lower = text.toLowerCase();

    // Commands with payload: "لخص: ..." / "summarize: ..."
    final summarizeMatch = RegExp(r'(?:لخص|ملخص|تلخيص|summarize|summary)\s*[:：]?\s*(.+)',
            caseSensitive: false, dotAll: true)
        .firstMatch(text);
    if (summarizeMatch != null) {
      return _summarize(summarizeMatch.group(1)!.trim());
    }

    final translateMatch = RegExp(
            r'(?:ترجم|ترجمة|translate|to english|to arabic)\s*[:：]?\s*(.+)',
            caseSensitive: false, dotAll: true)
        .firstMatch(text);
    if (translateMatch != null) {
      return _translate(translateMatch.group(1)!.trim());
    }

    final formalMatch = RegExp(
            r'(?:رسالة رسمية|صياغة|اكتب لي|اكتبلي|formal|draft)\s*[:：]?\s*(.*)',
            caseSensitive: false, dotAll: true)
        .firstMatch(text);
    if (formalMatch != null) {
      return _formalMessage(formalMatch.group(1)?.trim() ?? '');
    }

    final remindMatch = RegExp(r'(?:ذكّرني|ذكرني|remind me)\s*(?:بـ|ب|to)?\s*(.+)',
            caseSensitive: false, dotAll: true)
        .firstMatch(text);
    if (remindMatch != null) {
      final what = remindMatch.group(1)!.trim();
      return _ar
          ? 'تمام ✅ حفظتها في مهامك: «$what». هتلاقيها تحت في قائمة مهامي وتذكيراتي.'
          : 'Done ✅ Saved to your tasks: "$what". You will find it below in My tasks & reminders.';
    }

    // Math: expressions like "احسب 12*8" or a bare "15+25"
    final mathText = text
        .replaceAll(RegExp(r'(?:احسب|حساب|calculate|compute)\s*[:：]?', caseSensitive: false), '')
        .trim();
    if (RegExp(r'^[\d\s\.\+\-\*/\(\)%xX÷×]+$').hasMatch(mathText) &&
        RegExp(r'\d').hasMatch(mathText) &&
        RegExp(r'[\+\-\*/%xX÷×]').hasMatch(mathText)) {
      final answer = _calculate(mathText);
      if (answer != null) {
        return _ar
            ? 'الحساب: $mathText = **$answer**'
            : 'Calculation: $mathText = **$answer**';
      }
    }

    if (_containsAny(lower, ['خطة', 'plan my day', 'خطة اليوم', 'جدول'])) {
      return _dayPlan();
    }
    if (_containsAny(lower, ['نكتة', 'joke', 'ضحكني'])) {
      return _joke();
    }
    if (_containsAny(lower, ['فكرة مشروع', 'أفكار مشروع', 'project idea', 'business idea', 'مشروع'])) {
      return _projectIdeas();
    }
    if (_containsAny(lower, ['مرحبا', 'سلام', 'هلا', 'اهلا', 'أهلا', 'hello', 'hi', 'hey'])) {
      return _ar
          ? 'أهلاً وسهلاً 👋 أنا LUMEN، مساعدك الذكي في Shadow Chat.\n\nأقدر أساعدك في:\n• تلخيص أي نص طويل (اكتب: لخص: …)\n• الترجمة لأي كلمة أو جملة\n• صياغة رسالة رسمية جاهزة للإرسال\n• الحسابات السريعة\n• خطة يومك وتنظيم مهامك وتذكيراتك\n• أفكار مشاريع ونصائح عامة\n\nجرّب تطلب مني أي حاجة دلوقتي.'
          : 'Hello 👋 I am LUMEN, your smart assistant in Shadow Chat.\n\nI can help you with:\n• Summarizing long text (type: Summarize: …)\n• Translating any word or sentence\n• Drafting a ready-to-send formal message\n• Quick calculations\n• Planning your day and reminders\n• Project ideas and general tips\n\nTry asking me anything now.';
    }
    if (_containsAny(lower, ['شكرا', 'thanks', 'thank you', 'ممتاز', 'رائع', 'احسنت', 'أحسنت'])) {
      return _ar
          ? 'العفو 😊 سعيد إنه عجبك. لو احتجت أي مساعدة تانية — تلخيص، ترجمة، صياغة، حسابات أو تنظيم يومك — أنا هنا دايماً.'
          : 'You are welcome 😊 Glad you liked it. If you need anything else — summarizing, translating, drafting, calculations or planning — I am always here.';
    }
    if (_containsAny(lower, ['من انت', 'من أنت', 'مين انت', 'who are you', 'what are you'])) {
      return _ar
          ? 'أنا LUMEN AI، المساعد الذكي المدمج في Shadow Chat. شغّال محلياً على جهازك بسرعة وبدون إنترنت، وتقدر تفعّل نموذجاً متقدماً اختيارياً من الإعدادات لو حطيت مفتاح OpenAI.'
          : 'I am LUMEN AI, the smart assistant built into Shadow Chat. I run locally on your device fast and offline, and you can enable an advanced model from Settings by adding an OpenAI key.';
    }
    if (_containsAny(lower, ['توثيق', 'verified', 'علامة التوثيق'])) {
      return _ar
          ? 'علامة التوثيق في Shadow Chat تُمنح يدوياً من مالك التطبيق فقط عبر لوحة المالك داخل الإعدادات — لا يوجد توثيق تلقائي ولا شراء. لو إنت المالك، افتح الإعدادات وهتلاقي لوحة التوثيق.'
          : 'The verified badge in Shadow Chat is granted manually by the app owner only, from the Owner panel in Settings — there is no automatic or paid verification. If you are the owner, open Settings to find the panel.';
    }
    if (_containsAny(lower, ['قريبون', 'nearby', 'القريبين'])) {
      return _ar
          ? 'ميزة القريبون هتلاقيها في التبويب السفلي «القريبون». فعّل إذن الموقع وهتظهر لك المسافات الحقيقية بالأمتار والكيلومترات، وتقدر تراسل أي حد قريب منك مباشرة.'
          : 'You will find Nearby in the bottom tab. Enable location permission and you will see real distances in meters and kilometers, and you can message anyone near you directly.';
    }
    if (_containsAny(lower, ['قناة', 'channel'])) {
      return _ar
          ? 'القنوات هتلاقيها في تبويب «القنوات». تقدر تنشئ قناة جديدة بالضغط على زر + وتكتب اسمها ويوزرها ووصفها، وتنشر فيها منشورات تظهر للمشتركين، والمالك يقدر يوثّق القنوات من لوحة التحكم.'
          : 'Channels are in the Channels tab. Tap + to create a channel with a name, username and description, publish posts for subscribers, and the owner can verify channels from the control panel.';
    }

    // Generic helpful fallback that echoes intent smartly.
    return _ar
        ? 'فهمتك 👍\n\nبالنسبة لـ «${_shorten(text, 80)}»: \n\nأنا شغّال بالمحرك المحلي الذكي حالياً، وأقدر أنفذ فوراً: التلخيص (لخص: …)، الترجمة، صياغة الرسائل الرسمية، الحسابات، خطط اليوم، والتذكيرات (ذكّرني بـ …).\n\nلو عايز إجابات أعمق وأذكى على أي سؤال عام، فعّل مفتاح OpenAI الاختياري من الإعدادات وهشتغل بنموذج متقدم كامل.'
        : 'Got it 👍\n\nAbout "$text":\n\nI am currently running on the local smart engine and can instantly: summarize (Summarize: …), translate, draft formal messages, calculate, plan your day, and set reminders (Remind me to …).\n\nFor deeper answers to general questions, enable the optional OpenAI key in Settings and I will switch to a full advanced model.';
  }

  bool _containsAny(String haystack, List<String> needles) =>
      needles.any((n) => haystack.contains(n.toLowerCase()));

  String _shorten(String s, int max) =>
      s.length <= max ? s : '${s.substring(0, max)}…';

  String _summarize(String input) {
    if (input.isEmpty) {
      return _ar
          ? 'اكتب النص بعد «لخص:» وهلخصهولك فوراً.'
          : 'Write the text after "Summarize:" and I will summarize it instantly.';
    }
    final sentences = input
        .split(RegExp(r'(?<=[.!؟?])\s+|\n+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (sentences.length <= 2) {
      return _ar
          ? 'ملخص سريع:\n${sentences.join(' ')}'
          : 'Quick summary:\n${sentences.join(' ')}';
    }
    // Score sentences by keyword-ish density (length + numbers + emphasis words).
    final scored = <MapEntry<int, int>>[];
    for (var i = 0; i < sentences.length; i++) {
      final s = sentences[i];
      var score = 0;
      if (RegExp(r'\d').hasMatch(s)) score += 3;
      if (_containsAny(s.toLowerCase(),
          ['مهم', 'يجب', 'لازم', 'نتيجة', 'هدف', 'خطة', 'important', 'must', 'result', 'goal'])) {
        score += 3;
      }
      score += math.min(s.length ~/ 40, 3);
      scored.add(MapEntry(i, score));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));
    final keepCount = math.max(2, (sentences.length * 0.4).ceil());
    final keptIdx = scored.take(keepCount).map((e) => e.key).toList()..sort();
    final summary = keptIdx.map((i) => sentences[i]).join(' ');
    final words = input.split(RegExp(r'\s+')).length;
    final summaryWords = summary.split(RegExp(r'\s+')).length;
    return _ar
        ? 'ملخص (${summaryWords} كلمة من أصل $words):\n$summary'
        : 'Summary ($summaryWords of $words words):\n$summary';
  }

  static const Map<String, String> _dictArEn = {
    'مرحبا': 'Hello', 'سلام': 'Peace', 'شكرا': 'Thank you',
    'صباح الخير': 'Good morning', 'مساء الخير': 'Good evening',
    'كيف حالك': 'How are you', 'أحبك': 'I love you',
    'العمل': 'Work', 'المدرسة': 'School', 'الجامعة': 'University',
    'المشروع': 'The project', 'الاجتماع': 'The meeting',
    'الموعد': 'The appointment', 'غدا': 'Tomorrow', 'اليوم': 'Today',
    'الان': 'Now', 'الآن': 'Now', 'نعم': 'Yes', 'لا': 'No',
    'من فضلك': 'Please', 'عذرا': 'Sorry', 'مع السلامة': 'Goodbye',
    'السلام عليكم': 'Peace be upon you', 'أهلا': 'Welcome',
    'اهلا': 'Welcome', 'هلا': 'Hello', 'النجاح': 'Success',
    'التفوق': 'Excellence', 'الصديق': 'Friend', 'العائلة': 'Family',
    'السفر': 'Travel', 'الطعام': 'Food', 'الماء': 'Water',
    'القاهرة': 'Cairo', 'مصر': 'Egypt', 'الرياض': 'Riyadh',
  };
  static const Map<String, String> _dictEnAr = {
    'hello': 'مرحباً', 'hi': 'أهلاً', 'good morning': 'صباح الخير',
    'good evening': 'مساء الخير', 'goodbye': 'مع السلامة',
    'thank you': 'شكراً لك', 'thanks': 'شكراً', 'please': 'من فضلك',
    'sorry': 'آسف', 'yes': 'نعم', 'no': 'لا', 'now': 'الآن',
    'today': 'اليوم', 'tomorrow': 'غداً', 'yesterday': 'أمس',
    'work': 'العمل', 'school': 'المدرسة', 'university': 'الجامعة',
    'project': 'المشروع', 'meeting': 'الاجتماع', 'friend': 'صديق',
    'family': 'العائلة', 'travel': 'السفر', 'food': 'الطعام',
    'water': 'الماء', 'success': 'النجاح', 'love': 'الحب',
    'cairo': 'القاهرة', 'egypt': 'مصر', 'riyadh': 'الرياض',
    'how are you': 'كيف حالك', 'welcome': 'أهلاً وسهلاً',
    'peace': 'السلام',
  };

  String _translate(String input) {
    if (input.isEmpty) {
      return _ar
          ? 'اكتب الكلمة أو الجملة بعد «ترجم» وهترجمها فوراً.'
          : 'Type the word or sentence after "Translate" and I will translate it instantly.';
    }
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(input);
    final lower = input.toLowerCase().trim();
    if (!isArabic) {
      final hit = _dictEnAr[lower];
      if (hit != null) return _ar ? 'الترجمة: $hit' : 'Translation: $hit';
      // Word-by-word fallback for known words.
      final parts = lower.split(RegExp(r'\s+')).map((w) {
        final clean = w.replaceAll(RegExp(r'[^\w]'), '');
        return _dictEnAr[clean] ?? w;
      }).toList();
      return _ar
          ? 'الترجمة (تقريبية محلياً): ${parts.join(' ')}\n\nللترجمة الكاملة لأي جملة فعّل مفتاح OpenAI من الإعدادات.'
          : 'Translation (local approximation): ${parts.join(' ')}\n\nFor full-sentence translation enable the OpenAI key in Settings.';
    } else {
      final hit = _dictArEn[input.trim()];
      if (hit != null) return _ar ? 'الترجمة: $hit' : 'Translation: $hit';
      final parts = input.split(RegExp(r'\s+')).map((w) {
        final clean = w.replaceAll(RegExp(r'[^\w\u0600-\u06FF]'), '');
        return _dictArEn[clean] ?? w;
      }).toList();
      return _ar
          ? 'الترجمة (تقريبية محلياً): ${parts.join(' ')}\n\nللترجمة الكاملة لأي جملة فعّل مفتاح OpenAI من الإعدادات.'
          : 'Translation (local approximation): ${parts.join(' ')}\n\nFor full-sentence translation enable the OpenAI key in Settings.';
    }
  }

  String _formalMessage(String topic) {
    final subject = topic.isEmpty
        ? (_ar ? 'طلب رسمي' : 'Formal request')
        : topic;
    if (_ar) {
      return 'صياغة رسالة رسمية جاهزة:\n\n'
          'الموضوع: $subject\n\n'
          'السيد/ة المحترم/ة،\n'
          'تحية طيبة وبعد،\n\n'
          'أتقدم إليكم بهذه الرسالة بخصوص «$subject»، راجياً من سيادتكم التفضل بالاطلاع والموافقة.\n'
          'وأؤكد استعدادي الكامل لتقديم أي مستندات إضافية عند الحاجة.\n\n'
          'وتفضلوا بقبول فائق الاحترام والتقدير.\n'
          'مع تحياتي،\n[اسمك]\n[رقم الهاتف]';
    }
    return 'Ready formal message:\n\n'
        'Subject: $subject\n\n'
        'Dear Sir/Madam,\n'
        'Greetings,\n\n'
        'I am writing regarding "$subject", and kindly request your review and approval.\n'
        'I am fully prepared to provide any additional documents if needed.\n\n'
        'Please accept my sincere regards.\n'
        'Kind regards,\n[Your name]\n[Phone number]';
  }

  double? _calculate(String expr) {
    try {
      var e = expr
          .replaceAll('×', '*')
          .replaceAll('x', '*')
          .replaceAll('X', '*')
          .replaceAll('÷', '/')
          .replaceAll(' ', '');
      // Percentages: "50%" -> "*0.01" is ambiguous; convert "N%" to "(N/100)".
      e = e.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)%'), (m) => '(${m.group(1)}/100)');
      final parser = _ExprParser(e);
      final value = parser.parseExpression();
      if (!parser.atEnd) return null;
      if (value == value.roundToDouble()) return value.toDouble();
      return double.parse(value.toStringAsFixed(6));
    } catch (_) {
      return null;
    }
  }

  String _dayPlan() {
    if (_ar) {
      return 'خطة يوم متوازنة ليك 💪\n\n'
          '☀️ الصباح (8–10): ابدأ بأهم مهمة واحدة فقط وركّز فيها 90 دقيقة بدون موبايل.\n'
          '💼 قبل الظهر (10–1): مهام الشغل والردود السريعة على الرسائل المهمة.\n'
          '🍽️ الظهر (1–3): غداء وراحة قصيرة — الرياضة الخفيفة بتجدد طاقتك.\n'
          '🎯 العصر (3–6): شغل عميق أو تعلّم مهارة جديدة (30–60 دقيقة).\n'
          '📵 المساء (6–9): عيلة وأصدقاء، وقلل السوشيال ميديا.\n'
          '🌙 قبل النوم: اكتب 3 مهام بكرة و3 حاجات أنجزتها النهاردة.\n\n'
          'قاعدة ذهبية: 3 مهام كبيرة في اليوم = يوم ناجح. عايز أحوّلها لمهام وتذكيرات فعلية؟ اكتب «ذكّرني بـ …»';
    }
    return 'A balanced day plan for you 💪\n\n'
        '☀️ Morning (8–10): Start with ONE most important task, focus 90 minutes phone-free.\n'
        '💼 Late morning (10–1): Work tasks and quick replies to important messages.\n'
        '🍽️ Midday (1–3): Lunch and a short rest — light exercise recharges you.\n'
        '🎯 Afternoon (3–6): Deep work or learn a new skill (30–60 min).\n'
        '📵 Evening (6–9): Family and friends, less social media.\n'
        '🌙 Before bed: Write tomorrow\'s 3 tasks and today\'s 3 wins.\n\n'
        'Golden rule: 3 big tasks a day = a successful day. Want me to turn this into real tasks? Type "Remind me to …"';
  }

  String _joke() {
    const arJokes = [
      'مرة واحد راح للدكتور قاله: يا دكتور كل ما أشرب شاي بحس بوجع في عيني. الدكتور قاله: جرّب تشيل الملعقة من الكوباية الأول 😂',
      'مرة واحد بخيل اتجوز بخيلة، جابولهم ولد سموه «حرص» عشان يبقى حريص عليهم 😄',
      'مرة واحد محشش سأل صاحبه: الساعة كام؟ قاله: 5 وربع. قاله: انت متأكد؟ أنا سامع دقة واحدة بس 😂',
      'مرة واحد طلع على المعاش، جاب كرسي وقعد على الرصيف، سألوه بتعمل إيه؟ قالهم: مستني المعاش يعدي 😂',
    ];
    const enJokes = [
      'Why did the smartphone go to therapy? Too many notifications and not enough attention 😄',
      'I told my computer I needed a break, and now it won\'t stop sending me KitKat ads.',
      'Why do programmers prefer dark mode? Because light attracts bugs 🐛',
    ];
    final list = _ar ? arJokes : enJokes;
    return list[DateTime.now().millisecond % list.length];
  }

  String _projectIdeas() {
    if (_ar) {
      return 'أفكار مشاريع عملية تبدأ برأس مال صغير 🚀\n\n'
          '1) خدمات تصميم ومونتاج للشركات الصغيرة عبر السوشيال ميديا.\n'
          '2) متجر إلكتروني متخصص في منتج واحد نيتش (صابون طبيعي، قهوة مختصة…).\n'
          '3) خدمة توصيل طلبات محلية سريعة داخل الحي أو المدينة.\n'
          '4) دروس أونلاين في مهارة مطلوبة (لغات، برمجة، تصميم).\n'
          '5) طباعة حسب الطلب (تيشيرتات، هدايا) بدون مخزون.\n\n'
          'ابدأ بواحدة، اختبرها بأول 10 عملاء، وبعدين كبّر اللي يشتغل. تحب أكتبلك خطة تشغيل لأي فكرة؟';
    }
    return 'Practical small-capital project ideas 🚀\n\n'
        '1) Design & video editing services for small businesses.\n'
        '2) A niche one-product store (natural soap, specialty coffee…).\n'
        '3) Fast local delivery service within your city.\n'
        '4) Online lessons in an in-demand skill (languages, coding, design).\n'
        '5) Print-on-demand (t-shirts, gifts) with zero inventory.\n\n'
        'Start with one, test it with your first 10 customers, then scale what works. Want a step-by-step plan for any idea?';
  }
}

/// Tiny recursive-descent calculator: + - * / parentheses, unary minus.
class _ExprParser {
  final String s;
  int pos = 0;
  _ExprParser(this.s);

  bool get atEnd => pos >= s.length;

  double parseExpression() {
    var value = parseTerm();
    while (!atEnd && (s[pos] == '+' || s[pos] == '-')) {
      final op = s[pos++];
      final rhs = parseTerm();
      value = op == '+' ? value + rhs : value - rhs;
    }
    return value;
  }

  double parseTerm() {
    var value = parseFactor();
    while (!atEnd && (s[pos] == '*' || s[pos] == '/')) {
      final op = s[pos++];
      final rhs = parseFactor();
      value = op == '*' ? value * rhs : value / rhs;
    }
    return value;
  }

  double parseFactor() {
    if (!atEnd && s[pos] == '-') {
      pos++;
      return -parseFactor();
    }
    if (!atEnd && s[pos] == '+') {
      pos++;
      return parseFactor();
    }
    if (!atEnd && s[pos] == '(') {
      pos++;
      final value = parseExpression();
      if (atEnd || s[pos] != ')') throw const FormatException(')');
      pos++;
      return value;
    }
    final start = pos;
    while (!atEnd && (RegExp(r'[0-9.]').hasMatch(s[pos]))) {
      pos++;
    }
    if (start == pos) throw const FormatException('number');
    return double.parse(s.substring(start, pos));
  }
}
