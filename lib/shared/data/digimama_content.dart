import '../../shared/models/maternal_models.dart';

/// Migrated DigiMama insights, verified provider directory, Ugandan nutrition
/// guidance, and Duolingo-inspired maternal learning curriculum (100% offline).
abstract final class DigiMamaContent {
  static const List<InsightArticle> insightArticles = [
    InsightArticle(
      id: 'growth',
      title: 'Baby Growth',
      summary: 'Week 16 – bone development',
      imageAsset: 'assets/images/insight-growth.png',
      tintStartHex: 0xFFFDF3F2,
      category: 'Development',
      fullGuidance:
          'At this stage your baby\'s tiny bones are strengthening, delicate facial muscles are moving, and baby is practicing gentle stretches inside the womb.',
      localTip:
          'Take a quiet five minutes each evening to rest with a hand on your belly and note any new flutters for your next antenatal check.',
    ),
    InsightArticle(
      id: 'nutrition',
      title: 'Nutrition Tip',
      summary: 'Add calcium-rich foods today',
      imageAsset: 'assets/images/insight-nutrition.png',
      tintStartHex: 0xFFEDF9F4,
      category: 'Daily Nutrition',
      fullGuidance:
          'Calcium and iron support strong bone growth for your baby and steady energy for you. Pair dark leafy greens like nakati or dodo with beans, groundnuts, mukene, milk, or fresh citrus.',
      localTip:
          'Drink clean boiled or treated water throughout the day and keep your prenatal iron-folate tablets beside your evening meal.',
    ),
    InsightArticle(
      id: 'symptom',
      title: 'Symptom Alert',
      summary: 'Mild fatigue, back pain',
      imageAsset: 'assets/images/insight-symptom.png',
      tintStartHex: 0xFFEEF6FD,
      category: 'Symptom Awareness',
      fullGuidance:
          'Mild lower-back ache and tiredness are common as your baby grows. Rest on your left side with a pillow between your knees and avoid heavy lifting.',
      localTip:
          'General educational guidance is never a medical diagnosis. Share ongoing discomfort with your midwife.',
      urgentNote:
          'Seek urgent medical care right away for heavy bleeding, severe headache, blurred vision, high fever, fits, or reduced baby movement.',
    ),
  ];

  static const List<CareProviderProfile> providers = [
    CareProviderProfile(
      id: 'dr-grace',
      name: 'Dr. Grace Nambasa',
      specialty: 'Obstetrician & Gynaecologist',
      facility: 'Kampala Women\'s Hospital',
      location: 'Nakasero, Kampala',
      experience: '11 yrs experience',
      type: 'Doctor',
      verified: true,
      availableLabel: 'Today · 3:30 PM',
      consultationModes: ['In-person visit', 'Phone consultation'],
      imageAsset: 'assets/images/dr-grace.jpg',
      bio:
          'Specialist in antenatal risk care, gentle birth planning, and maternal-foetal wellbeing across central Uganda.',
      phone: '+256 414 231 800',
    ),
    CareProviderProfile(
      id: 'midwife-sarah',
      name: 'Midwife Sarah Nakato',
      specialty: 'Maternal & Newborn Care',
      facility: 'Kawempe Community Health Clinic',
      location: 'Kawempe, Kampala',
      experience: '8 yrs experience',
      type: 'Midwife',
      verified: true,
      availableLabel: 'Tomorrow · 9:00 AM',
      consultationModes: ['In-person visit', 'Callback', 'Home follow-up'],
      imageAsset: 'assets/images/midwife-sarah.jpg',
      bio:
          'Registered midwife supporting mothers from first antenatal visits through safe delivery, breastfeeding, and newborn checks.',
      phone: '+256 772 419 200',
    ),
    CareProviderProfile(
      id: 'kawempe-clinic',
      name: 'Kawempe Maternal Clinic',
      specialty: 'Antenatal & Delivery Centre',
      facility: 'Kawempe Division Health IV',
      location: 'Kawempe, Kampala',
      experience: '24/7 Maternity Ward',
      type: 'Clinic',
      verified: true,
      availableLabel: 'Open 24 Hours',
      consultationModes: ['Walk-in antenatal', 'Emergency delivery'],
      imageAsset: 'assets/images/midwife-sarah.jpg',
      bio:
          'Community maternity clinic offering routine antenatal visits, immunizations, laboratory checks, and skilled delivery.',
      phone: '+256 414 567 110',
    ),
    CareProviderProfile(
      id: 'mulago-hospital',
      name: 'Mulago Specialized Women\'s Hospital',
      specialty: 'Referral Maternity Hospital',
      facility: 'Mulago Hill, Kampala',
      location: 'Mulago, Kampala',
      experience: 'National Referral Centre',
      type: 'Hospital',
      verified: true,
      availableLabel: '24/7 Emergency Care',
      consultationModes: ['Referral care', 'Emergency maternity', 'NICU'],
      imageAsset: 'assets/images/dr-grace.jpg',
      bio:
          'Specialized maternal and neonatal referral hospital equipped for high-risk pregnancies, caesarean care, and newborn support.',
      phone: '+256 414 554 001',
    ),
  ];

  static const List<Map<String, String>> localNutritionIdeas = [
    {
      'title': 'Dodo or Nakati + Beans',
      'benefit': 'Iron & folate for healthy blood and baby growth',
      'tip': 'Add a squeeze of fresh orange or lemon to help your body absorb iron.',
    },
    {
      'title': 'Mukene (Silver Fish) + Groundnut Sauce',
      'benefit': 'Rich in calcium, protein, and healthy fats for baby bones',
      'tip': 'Pair with posho, matooke, or sweet potatoes for lasting energy.',
    },
    {
      'title': 'Warm Milk, Millet Porridge & Mango',
      'benefit': 'Calcium, vitamin A, and gentle hydration',
      'tip': 'Great evening snack alongside your daily prenatal iron-folate tablet.',
    },
  ];
}

class LearningActivity {
  const LearningActivity({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class LearningLesson {
  const LearningLesson({
    required this.id,
    required this.title,
    required this.category,
    required this.durationLabel,
    required this.ashaIntro,
    required this.objective,
    required this.cards,
    required this.activity,
    required this.summary,
    required this.accentHex,
    this.isSafetyCritical = false,
  });

  final String id;
  final String title;
  final String category;
  final String durationLabel;
  final String ashaIntro;
  final String objective;
  final List<String> cards;
  final LearningActivity activity;
  final String summary;
  final int accentHex;
  final bool isSafetyCritical;
}

abstract final class MaternalCurriculum {
  static const List<LearningLesson> lessons = [
    LearningLesson(
      id: 'lesson-week-understanding',
      title: 'Understanding Your Pregnancy Week',
      category: 'Pregnancy Basics',
      durationLabel: '3 min',
      ashaIntro:
          'Hi Mama! Let\'s explore how your baby is growing this week and simple ways to feel comfortable.',
      objective: 'Know what changes are normal in the second trimester.',
      cards: [
        'Around weeks 14–20, your baby\'s bones are hardening and facial muscles begin practicing tiny expressions.',
        'You may start noticing gentle flutters — often felt like bubbles or soft butterflies.',
        'Resting on your left side helps healthy blood flow to both you and your baby.',
      ],
      activity: LearningActivity(
        question: 'Which sleeping position supports healthy blood flow as your belly grows?',
        options: [
          'Resting on your left side with a pillow for support',
          'Standing upright all night',
          'Skipping rest completely',
        ],
        correctIndex: 0,
        explanation:
            'Sleeping on your left side with a pillow between your knees eases back pressure and supports circulation.',
      ),
      summary:
          'You\'re doing great! Share any new baby movements or questions at your next antenatal check.',
      accentHex: 0xFF6DD2AC,
    ),
    LearningLesson(
      id: 'lesson-anc-prep',
      title: 'Preparing for Antenatal Care',
      category: 'Antenatal Visits',
      durationLabel: '4 min',
      ashaIntro:
          'Every antenatal visit helps protect you and your baby. Let\'s prepare together so you feel confident.',
      objective: 'Bring the right items and questions to your midwife visit.',
      cards: [
        'WHO and Uganda Ministry of Health recommend regular antenatal visits starting in the first trimester.',
        'Always carry your Maternity Health Card (booklet) so your midwife can track blood pressure, weight, and tests.',
        'Write down 2–3 questions ahead of time — no question is ever too small!',
      ],
      activity: LearningActivity(
        question: 'What is the most helpful item to carry to every antenatal visit?',
        options: [
          'Your Maternity Health Card and written questions',
          'Heavy luggage',
          'Nothing is needed',
        ],
        correctIndex: 0,
        explanation:
            'Your Maternity Health Card helps your midwife track trends safely across every visit.',
      ),
      summary:
          'Need help getting to the clinic? Use DigiMama\'s Care Journey transport support anytime.',
      accentHex: 0xFFFFE6A4,
    ),
    LearningLesson(
      id: 'lesson-nutrition-uganda',
      title: 'Everyday Pregnancy Nutrition',
      category: 'Nutrition',
      durationLabel: '3 min',
      ashaIntro:
          'Healthy pregnancy meals don\'t have to be expensive. Local Ugandan foods are packed with nutrients!',
      objective: 'Combine affordable local iron, calcium, and vitamin-rich foods.',
      cards: [
        'Dark greens (dodo, nakati, sukuma), beans, and mukene provide iron and calcium for baby\'s bones and your energy.',
        'Pair iron-rich meals with vitamin C (orange, mango, guava, tomatoes) to boost absorption.',
        'Drink clean boiled or treated water throughout the day and take iron-folate tablets as advised by your midwife.',
      ],
      activity: LearningActivity(
        question: 'Which fruit helps your body absorb iron from dodo and beans?',
        options: [
          'Fresh orange or mango (Vitamin C)',
          'Very strong tea right with the meal',
          'Salty soda',
        ],
        correctIndex: 0,
        explanation:
            'Vitamin C from oranges, mangoes, or tomatoes boosts iron absorption, while strong tea right with meals can reduce it.',
      ),
      summary:
          'Small daily food choices nourish both you and your baby. Log your meals in Nutrition anytime!',
      accentHex: 0xFFF8C2BA,
    ),
    LearningLesson(
      id: 'lesson-danger-signs',
      title: 'Recognizing Danger Signs Early',
      category: 'Maternal Safety',
      durationLabel: '3 min',
      ashaIntro:
          'Knowing when to seek urgent care is one of the strongest ways to stay safe. Let\'s review these calmly together.',
      objective: 'Recognize symptoms that require immediate clinic or hospital care.',
      cards: [
        'Seek urgent care right away for: vaginal bleeding, severe headache with blurred vision, high fever, or convulsions/fits.',
        'Also go to a health facility promptly if your water breaks early, you have severe belly pain, or baby moves much less than usual.',
        'Never wait for an app or message to sync in an emergency — go straight to the nearest health facility.',
      ],
      activity: LearningActivity(
        question: 'If you experience heavy bleeding or severe headache with blurred vision, what should you do?',
        options: [
          'Go straight to the nearest health facility immediately',
          'Wait several days to see if it stops',
          'Only read articles online',
        ],
        correctIndex: 0,
        explanation:
            'These are urgent maternal warning signs. Prompt care from a skilled midwife or doctor saves lives.',
      ),
      summary:
          'You now know the key warning signs. Keep your emergency transport contact ready in your Birth Plan.',
      accentHex: 0xFFC4E4FA,
      isSafetyCritical: true,
    ),
    LearningLesson(
      id: 'lesson-breastfeeding-newborn',
      title: 'Newborn Care & Breastfeeding',
      category: 'Postpartum & Baby',
      durationLabel: '4 min',
      ashaIntro:
          'Whether baby is coming soon or already in your arms, skin-to-skin warmth and early breastfeeding give a wonderful start.',
      objective: 'Understand early initiation of breastfeeding and newborn warmth.',
      cards: [
        'Start breastfeeding within the first hour after birth — the first thick golden milk (colostrum) protects baby like a first vaccine.',
        'Keep your newborn warm with skin-to-skin contact (Kangaroo Mother Care) and a soft hat.',
        'Exclusive breastfeeding for the first 6 months gives baby all the nutrition and hydration needed.',
      ],
      activity: LearningActivity(
        question: 'Why is colostrum (the first golden breastmilk) so valuable?',
        options: [
          'It is rich in antibodies that protect your newborn from infection',
          'It should be thrown away',
          'It only has water',
        ],
        correctIndex: 0,
        explanation:
            'Colostrum is concentrated with protective antibodies and nutrients designed specifically for your newborn.',
      ),
      summary:
          'Every mother learns breastfeeding step by step — ask your midwife for latch support whenever you need.',
      accentHex: 0xFF6DD2AC,
    ),
  ];
}
