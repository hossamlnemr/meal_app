/// مرادفات المكونات بالمسميات المصرية الشعبية.
/// المفتاح هو الاسم الأساسي المستخدم في ملف الوصفات،
/// والقيم أسماء بديلة قد يكتبها المستخدم.
const Map<String, List<String>> ingredientSynonyms = {
  'طماطم': ['قوطة', 'قوته', 'طماطماية'],
  'بطاطس': ['بطاطا حادقة'],
  'باذنجان': ['بتنجان', 'باذنجان رومي'],
  'كوسة': ['كوسا'],
  'فلفل أخضر': ['فلفل رومي', 'فلفل'],
  'فلفل حار': ['شطة خضرا', 'قرن شطة', 'فلفل شطة'],
  'بصل': ['بصلة'],
  'ثوم': ['توم'],
  'ليمون': ['ليمونة', 'ليمون أضاليا'],
  'خيار': ['خيارة'],
  'جزر': ['جزرة'],
  'بقدونس': ['معدنوس'],
  'كزبرة خضراء': ['كزبرة خضرا'],
  'شبت': ['شبت أخضر'],
  'نعناع': ['نعناع أخضر'],
  'ملوخية': ['ملوخية خضراء', 'ملوخية ناشفة'],
  'فول مدمس': ['فول', 'فول بلدي'],
  'عدس أصفر': ['عدس'],
  'عدس بجبة': ['عدس بني', 'عدس أبو جبة'],
  'حمص': ['حمص الشام', 'حمص مسلوق'],
  'أرز': ['رز', 'أرز مصري'],
  'مكرونة': ['مكرونه', 'معكرونة'],
  'دقيق': ['طحين'],
  'سكر': ['سكر أبيض'],
  'لبن': ['حليب'],
  'زبادي': ['زبادى', 'روب'],
  'جبنة بيضاء': ['جبنة بيضا', 'جبنة قريش', 'جبن أبيض'],
  'جبنة رومي': ['جبنة تركي', 'جبن رومي'],
  'جبنة موتزاريلا': ['موتزاريلا', 'جبنة مبشورة'],
  'بيض': ['بيضة'],
  'فراخ': ['دجاج', 'فرخة', 'صدور فراخ', 'وراك فراخ'],
  'لحم بقري': ['لحمة', 'لحم', 'لحمة بلدي'],
  'لحم مفروم': ['لحمة مفرومة', 'مفروم'],
  'كبدة': ['كبدة بلدي', 'كبده'],
  'سجق': ['سجق بلدي'],
  'سمك': ['سمك بلطي', 'بلطي', 'بوري'],
  'جمبري': ['روبيان'],
  'زيت': ['زيت نباتي', 'زيت عباد الشمس', 'زيت ذرة'],
  'سمنة': ['سمن', 'سمنة بلدي'],
  'زبدة': ['زبده'],
  'صلصة طماطم': ['صلصة', 'معجون طماطم'],
  'خل': ['خل أبيض'],
  'طحينة': ['طحينه'],
  'عيش بلدي': ['عيش', 'خبز بلدي', 'عيش مصري'],
  'عيش فينو': ['فينو', 'خبز فينو'],
  'تورتيلا': ['عيش صاج', 'عيش سوري'],
  'بطاطا': ['بطاطا حلوة'],
  'قرع عسل': ['قرع'],
  'بسلة': ['بازلاء'],
  'فاصوليا بيضاء': ['فاصوليا'],
  'لوبيا': ['لوبيا ناشفة'],
  'كرنب': ['ملفوف'],
  'ورق عنب': ['ورق العنب'],
  'مانجو': ['منجا'],
  'فراولة': ['فريز'],
  'موز': ['موزة'],
  'برتقال': ['برتقان'],
  'تفاح': ['تفاحة'],
  'عنب': ['عنب أخضر'],
  'تمر': ['بلح', 'تمر هندي منقوع'],
  'مكسرات': ['لوز', 'بندق', 'عين جمل', 'فستق', 'كاجو'],
  'قشطة': ['قشطه'],
  'كريمة طبخ': ['كريمة', 'كريمة خفق'],
  'شوكولاتة': ['شيكولاتة', 'كاكاو خام'],
  'قهوة': ['بن'],
  'شاي': ['شاي أسود'],
};

/// تطبيع النص العربي للمقارنة: توحيد الهمزات والتاء المربوطة
/// والألف المقصورة وحذف التشكيل والمسافات الزائدة.
String normalizeIngredient(String input) {
  var text = input.trim().toLowerCase();
  const replacements = {
    'أ': 'ا',
    'إ': 'ا',
    'آ': 'ا',
    'ة': 'ه',
    'ى': 'ي',
    'ؤ': 'و',
    'ئ': 'ي',
  };
  replacements.forEach((from, to) => text = text.replaceAll(from, to));
  // حذف التشكيل والتطويل
  text = text.replaceAll(RegExp(r'[\u064B-\u0652\u0640]'), '');
  text = text.replaceAll(RegExp(r'\s+'), ' ');
  return text;
}

/// خريطة عكسية: أي مرادف (بعد التطبيع) -> الاسم الأساسي.
final Map<String, String> _aliasToCanonical = {
  for (final entry in ingredientSynonyms.entries) ...{
    normalizeIngredient(entry.key): entry.key,
    for (final alias in entry.value) normalizeIngredient(alias): entry.key,
  },
};

/// تحويل ما كتبه المستخدم إلى الاسم الأساسي للمكون إن وُجد مرادف،
/// وإلا يُرجع النص المطبّع كما هو ليُقارن مباشرة بأسماء الوصفات.
String canonicalIngredient(String input) {
  final normalized = normalizeIngredient(input);
  return _aliasToCanonical[normalized] ?? normalized;
}

/// كلمات لا تُعد مكونات في الكلام المنطوق.
const _spokenStopWords = {
  'عندي', 'في', 'التلاجة', 'الثلاجة', 'عندنا', 'كمان', 'و', 'مع',
  'شوية', 'حبة', 'كيلو', 'نص', 'ربع', 'عايز', 'أعمل', 'اعمل',
};

/// استخراج المكونات من جملة منطوقة مثل:
/// "عندي طماطم وبيض وبصل وفلفل رومي" -> [طماطم، بيض، بصل، فلفل أخضر].
/// يبحث أولًا عن أسماء مكونات معروفة ومرادفاتها (الأطول أولًا حتى
/// لا يبتلع "فلفل" عبارة "فلفل رومي")، ولو لم يجد شيئًا يقسم
/// الجملة على "و" والفواصل ويتجاهل كلمات الحشو.
List<String> parseSpokenIngredients(
  String spoken, {
  Iterable<String> knownIngredients = const [],
}) {
  var text = ' ${normalizeIngredient(spoken)} ';
  text = text.replaceAll(RegExp(r'[،,.!؟?]'), ' ');

  final phrases = <String, String>{
    for (final entry in ingredientSynonyms.entries) ...{
      normalizeIngredient(entry.key): entry.key,
      for (final alias in entry.value) normalizeIngredient(alias): entry.key,
    },
    for (final name in knownIngredients)
      normalizeIngredient(name): canonicalIngredient(name),
  };
  final sorted = phrases.keys.where((p) => p.isNotEmpty).toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  final found = <String>[];
  for (final phrase in sorted) {
    var index = text.indexOf(phrase);
    while (index >= 0) {
      final before = index == 0 ? ' ' : text[index - 1];
      final afterIndex = index + phrase.length;
      final after = afterIndex >= text.length ? ' ' : text[afterIndex];
      // حدود كلمة: مسافة أو واو العطف الملتصقة (وبيض).
      if ((before == ' ' || before == 'و') && after == ' ') {
        final canonical = phrases[phrase]!;
        if (!found.contains(canonical)) found.add(canonical);
        text = text.replaceRange(index, afterIndex, ' ' * phrase.length);
        break;
      }
      index = text.indexOf(phrase, index + 1);
    }
  }
  if (found.isNotEmpty) return found;

  return spoken
      .split(RegExp(r'[،,\n]|\s+و\s+'))
      .map((s) => s.trim())
      .map((s) => s.startsWith('و') && s.length > 2 ? s.substring(1) : s)
      .where((s) => s.isNotEmpty && !_spokenStopWords.contains(s))
      .map(canonicalIngredient)
      .toSet()
      .toList();
}
