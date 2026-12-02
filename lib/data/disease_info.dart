// Comprehensive disease information and agricultural advisory for CapsiCare AI.
// Multilingual support across English (en), Kannada (kn), Telugu (te), Tamil (ta), Malayalam (ml), and Hindi (hi).

import '../services/localization_service.dart';

class DiseaseTranslation {
  final String title;
  final String overview;
  final List<String> symptoms;
  final List<String> causes;
  final String favorableConditions;
  final List<String> culturalPrevention;
  final List<String> organicTreatments;
  final List<String> chemicalTreatments;
  final String caution;

  const DiseaseTranslation({
    required this.title,
    required this.overview,
    required this.symptoms,
    required this.causes,
    required this.favorableConditions,
    required this.culturalPrevention,
    required this.organicTreatments,
    required this.chemicalTreatments,
    required this.caution,
  });
}

class DiseaseInfo {
  final String id;
  final String title;
  final String titleKn;
  final String scientificName;
  final String overview;
  final String overviewKn;
  final List<String> symptoms;
  final List<String> symptomsKn;
  final List<String> causes;
  final List<String> causesKn;
  final String favorableConditions;
  final String favorableConditionsKn;
  final List<String> culturalPrevention;
  final List<String> culturalPreventionKn;
  final List<String> organicTreatments;
  final List<String> organicTreatmentsKn;
  final List<String> chemicalTreatments;
  final List<String> chemicalTreatmentsKn;
  final String caution;
  final String cautionKn;

  // Regional translations for Telugu, Tamil, Malayalam, Hindi
  final Map<String, DiseaseTranslation> translations;

  // Backward compatibility getter
  List<String> get recommendations => culturalPrevention;

  const DiseaseInfo({
    required this.id,
    required this.title,
    required this.titleKn,
    required this.scientificName,
    required this.overview,
    required this.overviewKn,
    required this.symptoms,
    required this.symptomsKn,
    required this.causes,
    required this.causesKn,
    required this.favorableConditions,
    required this.favorableConditionsKn,
    required this.culturalPrevention,
    required this.culturalPreventionKn,
    required this.organicTreatments,
    required this.organicTreatmentsKn,
    required this.chemicalTreatments,
    required this.chemicalTreatmentsKn,
    required this.caution,
    required this.cautionKn,
    this.translations = const {},
  });

  String _resolveLang(dynamic arg) {
    if (arg is String) return arg;
    if (arg is bool) return arg ? 'kn' : 'en';
    return LocalizationService.instance.currentLocale.value;
  }

  String getLocalizedTitle([dynamic langOrKn]) {
    final lang = _resolveLang(langOrKn);
    if (lang == 'kn') return titleKn;
    if (lang == 'en') return title;
    return translations[lang]?.title ?? title;
  }

  String getLocalizedOverview([dynamic langOrKn]) {
    final lang = _resolveLang(langOrKn);
    if (lang == 'kn') return overviewKn;
    if (lang == 'en') return overview;
    return translations[lang]?.overview ?? overview;
  }

  List<String> getLocalizedSymptoms([dynamic langOrKn]) {
    final lang = _resolveLang(langOrKn);
    if (lang == 'kn') return symptomsKn;
    if (lang == 'en') return symptoms;
    return translations[lang]?.symptoms ?? symptoms;
  }

  List<String> getLocalizedCauses([dynamic langOrKn]) {
    final lang = _resolveLang(langOrKn);
    if (lang == 'kn') return causesKn;
    if (lang == 'en') return causes;
    return translations[lang]?.causes ?? causes;
  }

  String getLocalizedConditions([dynamic langOrKn]) {
    final lang = _resolveLang(langOrKn);
    if (lang == 'kn') return favorableConditionsKn;
    if (lang == 'en') return favorableConditions;
    return translations[lang]?.favorableConditions ?? favorableConditions;
  }

  List<String> getLocalizedPrevention([dynamic langOrKn]) {
    final lang = _resolveLang(langOrKn);
    if (lang == 'kn') return culturalPreventionKn;
    if (lang == 'en') return culturalPrevention;
    return translations[lang]?.culturalPrevention ?? culturalPrevention;
  }

  List<String> getLocalizedOrganic([dynamic langOrKn]) {
    final lang = _resolveLang(langOrKn);
    if (lang == 'kn') return organicTreatmentsKn;
    if (lang == 'en') return organicTreatments;
    return translations[lang]?.organicTreatments ?? organicTreatments;
  }

  List<String> getLocalizedChemical([dynamic langOrKn]) {
    final lang = _resolveLang(langOrKn);
    if (lang == 'kn') return chemicalTreatmentsKn;
    if (lang == 'en') return chemicalTreatments;
    return translations[lang]?.chemicalTreatments ?? chemicalTreatments;
  }

  String getLocalizedCaution([dynamic langOrKn]) {
    final lang = _resolveLang(langOrKn);
    if (lang == 'kn') return cautionKn;
    if (lang == 'en') return caution;
    return translations[lang]?.caution ?? caution;
  }

  static const Map<String, DiseaseInfo> all = {
    'Bacterial_Spot': DiseaseInfo(
      id: 'Bacterial_Spot',
      title: 'Bacterial Spot',
      titleKn: 'ಬ್ಯಾಕ್ಟೀರಿಯಾದ ಎಲೆ ಚುಕ್ಕೆ',
      scientificName: 'Xanthomonas euvesicatoria / campestris',
      overview:
          'A severe bacterial disease causing necrotic spots on capsicum leaves, stems, and fruit, resulting in extensive defoliation and yield loss.',
      overviewKn:
          'ಕ್ಯಾಪ್ಸಿಕಂ ಎಲೆಗಳು, ಕಾಂಡ ಮತ್ತು ಹಣ್ಣುಗಳ ಮೇಲೆ ಕಂದು ಅಥವಾ ಕಪ್ಪು ಚುಕ್ಕೆಗಳನ್ನು ಉಂಟುಮಾಡುವ ಬ್ಯಾಕ್ಟೀರಿಯಾ ರೋಗ. ಇದು ಎಲೆ ಉದುರುವಿಕೆಗೆ ಕಾರಣವಾಗುತ್ತದೆ.',
      symptoms: [
        'Small, circular, water-soaked lesions on lower leaf surfaces.',
        'Lesions expand into dark brown or black angular spots with greasy borders.',
        'Yellow halos (chlorosis) surround mature leaf spots.',
        'Severe premature defoliation exposing bell peppers to sunscald.',
      ],
      symptomsKn: [
        'ಎಲೆಗಳ ಕೆಳಭಾಗದಲ್ಲಿ ಸಣ್ಣ, ನೀರು ಹೀರಿಕೊಂಡಂತಹ ವೃತ್ತಾಕಾರದ ಚುಕ್ಕೆಗಳು.',
        'ಚುಕ್ಕೆಗಳು ಕಂದು ಅಥವಾ ಕಪ್ಪು ಬಣ್ಣಕ್ಕೆ ತಿರುಗಿ ಒಣಗುತ್ತವೆ.',
        'ಚುಕ್ಕೆಗಳ ಸುತ್ತ ಹಳದಿ ಬಣ್ಣದ ವಲಯ (Yellow halo) ಕಾಣಿಸಿಕೊಳ್ಳುತ್ತದೆ.',
        'ತೀವ್ರ ಹಾನಿಯಾದ ಎಲೆಗಳು ಉದುರಿ ಹಣ್ಣುಗಳು ಬಿಸಿಲಿಗೆ ಬಾಡುತ್ತವೆ.',
      ],
      causes: [
        'Bacterium Xanthomonas seed-borne or surviving in infected crop debris.',
        'Dispersed rapidly through splashing rain, sprinkler irrigation, and wet foliage contact.',
        'Enters plant tissue through natural stomata or windblown insect wounds.',
      ],
      causesKn: [
        'ಸೋಂಕಿತ ಬೀಜಗಳು ಅಥವಾ ಹಳೆಯ ಬೆಳೆ ಉಳಿಕೆಗಳಲ್ಲಿ ಬ್ಯಾಕ್ಟೀರಿಯಾ ಜೀವಂತವಾಗಿರುತ್ತದೆ.',
        'ಮಳೆಯ ಹನಿಗಳು, ತುಂತುರು ನೀರಾವರಿ ಮತ್ತು ಗಾಳಿಯ ಮೂಲಕ ವೇಗವಾಗಿ ಹರಡುತ್ತದೆ.',
        'ಎಲೆಯ ನೈಸರ್ಗಿಕ ರಂಧ್ರಗಳು ಮತ್ತು ಕೀಟಗಳ ಕಡಿತದ ಮೂಲಕ ಸಸ್ಯದೊಳಗೆ ಪ್ರವೇಶಿಸುತ್ತದೆ.',
      ],
      favorableConditions:
          'Warm temperatures (24°C–30°C) with persistent leaf wetness and high relative humidity (>85%).',
      favorableConditionsKn:
          'ಬೆಚ್ಚಗಿನ ವಾತಾವರಣ (೨೪°C - ೩೦°C), ನಿರಂತರ ಎಲೆ ತೇವಾಂಶ ಮತ್ತು ಅಧಿಕ ಆರ್ದ್ರತೆ (>೮೫%).',
      culturalPrevention: [
        'Sow certified disease-free, hot-water treated seeds or healthy nursery seedlings.',
        'Switch from overhead sprinkler irrigation to drip irrigation to keep canopy dry.',
        'Maintain 2 to 3-year crop rotation avoiding Solanaceae family (tomato, chilli, brinjal).',
        'Disinfect pruners and stakes; rogue out and burn early infected plants immediately.',
      ],
      culturalPreventionKn: [
        'ಪ್ರಮಾಣೀಕೃತ ರೋಗಮುಕ್ತ ಬೀಜಗಳನ್ನು ಮತ್ತು ಆರೋಗ್ಯಕರ ಸಸಿಗಳನ್ನು ಬಳಸಿ.',
        'ತುಂತುರು ನೀರಾವರಿ ಬದಲು ಹನಿ ನೀರಾವರಿ (Drip) ಬಳಸಿ ಎಲೆಗಳು ಒಣಗಿರುವಂತೆ ನೋಡಿಕೊಳ್ಳಿ.',
        'ಟೊಮೆಟೊ, ಮೆಣಸಿನಕಾಯಿ, ಬದನೆ ಬೆಳೆಗಳೊಂದಿಗೆ ೨-೩ ವರ್ಷ ಬೆಳೆ ಪರಿವರ್ತನೆ ಮಾಡಿ.',
        'ಸೋಂಕಿತ ಗಿಡಗಳನ್ನು ತಕ್ಷಣ ಕಿತ್ತು ನಾಶಮಾಡಿ, ಉಪಕರಣಗಳನ್ನು ಸೋಂಕುಮುಕ್ತಗೊಳಿಸಿ.',
      ],
      organicTreatments: [
        'Foliar spray with Copper Hydroxide (Kocide) @ 2.0g/L water.',
        'Apply Pseudomonas fluorescens 1% WP biological bactericide @ 5g/L water at nursery and early field stage.',
        'Spray Neem seed kernel extract (NSKE 5%) or 10,000 ppm Neem oil @ 2ml/L as preventive barrier.',
      ],
      organicTreatmentsKn: [
        'ತಾಮ್ರದ ಹೈಡ್ರಾಕ್ಸೈಡ್ (Copper Hydroxide) @ ೨.೦ ಗ್ರಾಂ/ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ ಸಿಂಪಡಿಸಿ.',
        'ಸ್ಯೂಡೋಮೊನಾಸ್ ಫ್ಲೋರೊಸೆನ್ಸ್ (Pseudomonas fluorescens) ಜೈವಿಕ ಬ್ಯಾಕ್ಟೀರಿಯಾನಾಶಕ @ ೫ ಗ್ರಾಂ/ಲೀಟರ್ ಸಿಂಪಡಿಸಿ.',
        'ಬೇವಿನ ಎಣ್ಣೆ (Neem Oil 10,000 ppm) @ ೨ ಮಿ.ಲೀ/ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ ತಡೆಗಟ್ಟುವ ಕ್ರಮವಾಗಿ ಸಿಂಪಡಿಸಿ.',
      ],
      chemicalTreatments: [
        'Spray Copper Oxychloride 50 WP (COC) @ 2.5g/L + Streptocycline (Plantomycin) @ 0.5g per 10L water.',
        'Alternative: Kasugamycin 3% SL @ 2.0ml/L of water at first symptom appearance.',
        'Repeat after 10–12 days if rainy conditions persist.',
      ],
      chemicalTreatmentsKn: [
        'ಕಾಪರ್ ಆಕ್ಸಿಕ್ಲೋರೈಡ್ (COC 50 WP) @ ೨.೫ ಗ್ರಾಂ + ಸ್ಟ್ರೆಪ್ಟೊಸೈಕ್ಲಿನ್ @ ೦.೫ ಗ್ರಾಂ/೧೦ ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ ಸಿಂಪಡಿಸಿ.',
        'ಪರ್ಯಾಯವಾಗಿ: ಕಸುಗಾಮೈಸಿನ್ (Kasugamycin 3% SL) @ ೨.೦ ಮಿ.ಲೀ/ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ.',
        'ಮಳೆ ಮುಂದುವರಿದರೆ ೧೦-೧೨ ದಿನಗಳ ನಂತರ ಮತ್ತೊಮ್ಮೆ ಸಿಂಪಡಿಸಿ.',
      ],
      caution:
        'Avoid applying copper sprays during peak noon heat to prevent foliar phytotoxicity. Confirm with your local Krishi Vigyan Kendra (KVK).',
      cautionKn:
        'ಬಿಸಿಲಿನಲ್ಲಿ ತಾಮ್ರದ ಔಷಧ ಸಿಂಪಡಿಸಬೇಡಿ (ಎಲೆ ಸುಡಬಹುದು). ಸ್ಥಳೀಯ ಕೃಷಿ ವಿಸ್ತರಣಾಧಿಕಾರಿ ಅಥವಾ ಕೆ.ವಿ.ಕೆ ತಜ್ಞರ ಸಲಹೆ ಪಡೆಯಿರಿ.',
      translations: {
        'te': DiseaseTranslation(
          title: 'బ్యాక్టీరియల్ మచ్చల తెగులు',
          overview:
              'క్యాప్సికమ్ ఆకులు, కాండం మరియు కాయలపై చీకటి మచ్చలను కలిగించే తీవ్రమైన బ్యాక్టీరియా వ్యాధి. దీనివల్ల ఆకులు రాలిపోయి దిగుబడి తగ్గుతుంది.',
          symptoms: [
            'ఆకుల అడుగు భాగంలో చిన్న, నీటితో నిండిన వృత్తాకార మచ్చలు.',
            'మచ్చలు క్రమంగా ముదురు గోధుమ లేదా నలుపు రంగు కోణీయ మచ్చలుగా మారడం.',
            'ముదిరిన మచ్చల చుట్టూ పసుపు రంగు వలయం (Yellow halo) ఏర్పడటం.',
            'ఆకులు రాలిపోవడం వల్ల కాయలు ఎండకు కమిలిపోవడం.',
          ],
          causes: [
            'జాంతోమోనాస్ బ్యాక్టీరియా విత్తనాల ద్వారా లేదా పాత పంట వ్యర్థాలలో జీవిస్తుంది.',
            'వర్షపు తుంపర్లు, స్ప్రింక్లర్ సాగు మరియు తడి ఆకుల తాకిడి ద్వారా వ్యాపిస్తుంది.',
            'సహజ ఆకు రంధ్రాలు లేదా గాయాల ద్వారా మొక్కలోకి ప్రవేశిస్తుంది.',
          ],
          favorableConditions:
              'వెచ్చని ఉష్ణోగ్రత (24°C–30°C), నిరంతర ఆకు తడి మరియు అధిక తేమ (>85%).',
          culturalPrevention: [
            'ధృవీకరించబడిన వ్యాధి రహిత విత్తనాలు మరియు ఆరోగ్యకరమైన నారును వాడండి.',
            'స్ప్రింక్లర్ సాగుకు బదులుగా డ్రిప్ ఇరిగేషన్ ఉపయోగించండి.',
            'టమోటా, మిరప, వంగ పంటలతో 2-3 సంవత్సరాలు పంట మార్పిడి చేయండి.',
            'వ్యాధి సోకిన మొక్కలను తీసివేసి నాశనం చేయండి.',
          ],
          organicTreatments: [
            'కాపర్ హైడ్రాక్సైడ్ @ 2.0 గ్రా/లీటరు నీటిలో పిచికారీ చేయండి.',
            'సూడోమోనాస్ ఫ్లోరోసెన్స్ 1% WP జీవ బ్యాక్టీరియానాశిని @ 5 గ్రా/లీటరు పిచికారీ చేయండి.',
            'వేప నూనె (10,000 ppm) @ 2 మి.లీ/లీటరు నీటిలో నివారణగా పిచికారీ చేయండి.',
          ],
          chemicalTreatments: [
            'కాపర్ ఆక్సిక్లోరైడ్ 50 WP @ 2.5 గ్రా + స్ట్రెప్టోసైక్లిన్ @ 0.5 గ్రా/10 లీటర్ల నీటిలో కలపండి.',
            'ప్రత్యామ్నాయంగా: కాసుగామైసిన్ 3% SL @ 2.0 మి.లీ/లీటరు నీటిలో పిచికారీ చేయండి.',
            'వర్షాలు కొనసాగితే 10-12 రోజుల తర్వాత మళ్లీ పిచికారీ చేయండి.',
          ],
          caution:
              'ఎండ తీవ్రంగా ఉన్నప్పుడు కాపర్ పిచికారీ చేయవద్దు. స్థానిక KVK లేదా వ్యవసాయ అధికారిని సంప్రదించండి.',
        ),
        'ta': DiseaseTranslation(
          title: 'பாக்டீரியா இலைப்புள்ளி நோய்',
          overview:
              'குடைமிளகாய் இலைகள், தண்டுகள் மற்றும் காய்களில் புள்ளிகளை ஏற்படுத்தும் தீவிர பாக்டீரியா நோய். இதனால் இலைகள் உதிர்ந்து மகசூல் குறைகிறது.',
          symptoms: [
            'இலையின் அடிப்பகுதியில் சிறிய, நீர் ஊறிய வட்டப்புள்ளிகள் தோன்றுதல்.',
            'புள்ளிகள் அடர் பழுப்பு அல்லது கருப்பு நிற கோணப் புள்ளிகளாக மாறுதல்.',
            'முதிர்ந்த புள்ளிகளைச் சுற்றி மஞ்சள் நிற வளையம் காணப்படுதல்.',
            'இலைகள் உதிர்வதால் காய்கள் வெயிலில் வெம்பி சேதமடைதல்.',
          ],
          causes: [
            'சாந்தோமோனாஸ் பாக்டீரியா விதைகள் அல்லது பழைய பயிர் எச்சங்களில் வாழ்கிறது.',
            'மழைத்துளிகள், தெளிப்பு நீர் மற்றும் காற்று மூலம் வேகமாகப் பரவுகிறது.',
            'இலையின் துளைகள் மற்றும் காயங்கள் வழியாக செடியினுள் நுழைகிறது.',
          ],
          favorableConditions:
              'மிதமான வெப்பம் (24°C–30°C), இலைகளில் தொடர்ந்து ஈரப்பதம் மற்றும் அதிக காற்றில் ஈரப்பதம் (>85%).',
          culturalPrevention: [
            'சான்றளிக்கப்பட்ட நோயற்ற விதைகள் மற்றும் ஆரோக்கியமான நாற்றுகளைப் பயன்படுத்துங்கள்.',
            'தெளிப்பு நீர்பாசனத்திற்குப் பதிலாக சொட்டு நீர்ப்பாசனம் அமைத்து இலைகளை உலர வைக்கவும்.',
            'தக்காளி, மிளகாய், கத்தரி பயிர்களுடன் 2-3 ஆண்டுகள் பயிர் சுழற்சி செய்யவும்.',
            'பாதிக்கப்பட்ட செடிகளைப் பிடுங்கி அழிக்கவும்.',
          ],
          organicTreatments: [
            'காப்பர் ஹைட்ராக்சைடு @ 2.0 கிராம்/லிட்டர் நீரில் தெளிக்கவும்.',
            'சூடோமோனாஸ் ஃப்ளோரசன்ஸ் 1% WP @ 5 கிராம்/லிட்டர் நீரில் தெளிக்கவும்.',
            'வேப்பெண்ணெய் (10,000 ppm) @ 2 மி.லி/லிட்டர் நீரில் தடுப்பு மருந்தாகத் தெளிக்கவும்.',
          ],
          chemicalTreatments: [
            'காப்பர் ஆக்ஸிகுளோரைடு 50 WP @ 2.5 கிராம் + ஸ்ட்ரெப்டோமைசின் @ 0.5 கிராம்/10 லிட்டர் நீரில் தெளிக்கவும்.',
            'மாற்று: காசுகாமைசின் 3% SL @ 2.0 மி.லி/லிட்டர் நீரில் தெளிக்கவும்.',
            'மழை தொடர்ந்தால் 10-12 நாட்களுக்குப் பின் மீண்டும் தெளிக்கவும்.',
          ],
          caution:
              'நண்பகல் வெயிலில் காப்பர் மருந்துகளைத் தெளிக்க வேண்டாம். உள்ளூர் வேளாண் விரிவாக்க மையத்தை அணுகவும்.',
        ),
        'ml': DiseaseTranslation(
          title: 'ബാക്ടീരിയൽ ഇലപ്പുള്ളി രോഗം',
          overview:
              'കാപ്സിക്കം ഇലകളിലും കായകളിലും പുള്ളികൾ ഉണ്ടാക്കുന്ന ഗുരുതരമായ ബാക്ടീരിയ രോഗം. ഇല കൊഴിച്ചിലിനും വിളവ് നഷ്ടത്തിനും കാരണമാകുന്നു.',
          symptoms: [
            'ഇലകളുടെ അടിഭാഗത്ത് ചെറിയ, നനഞ്ഞ പോലെയുള്ള വൃത്താകൃതിയിലുള്ള പുള്ളികൾ.',
            'പുള്ളികൾ കടും തവിട്ടുനിറമോ കറുപ്പോ ആയി വികസിക്കുന്നു.',
            'പുള്ളികൾക്ക് ചുറ്റും മഞ്ഞ വളയം (Yellow halo) കാണപ്പെടുന്നു.',
            'കഠിനമായ ഇല കൊഴിച്ചിൽ മൂലം കായ്കൾ വെയിലിൽ കരിഞ്ഞുപോകുന്നു.',
          ],
          causes: [
            'സാന്തോമോണസ് ബാക്ടീരിയ വിത്തുകളിലൂടെയോ പഴയ വിള അവശിഷ്ടങ്ങളിലൂടെയോ നിലനിൽക്കുന്നു.',
            'മഴത്തുള്ളികൾ, സ്പ്രിങ്ക്ലർ ജലസേചനം എന്നിവയിലൂടെ വേഗത്തിൽ പടരുന്നു.',
            'ഇലകളിലെ സ്വാഭാവിക സുഷിരങ്ങളിലൂടെ ചെടിക്കുള്ളിൽ പ്രവേശിക്കുന്നു.',
          ],
          favorableConditions:
              'ചൂടുള്ള കാലാവസ്ഥ (24°C–30°C), ഇലകളിൽ ഈർപ്പം, അന്തരീക്ഷ ആർദ്രത (>85%).',
          culturalPrevention: [
            'രോഗമില്ലാത്ത സാക്ഷ്യപ്പെടുത്തിയ വിത്തുകളും തൈകളും ഉപയോഗിക്കുക.',
            'സ്പ്രിങ്ക്ലറിന് പകരം തുള്ളിനന (Drip) ഉപയോഗിക്കുക.',
            'തക്കാളി, വഴുതന, മുളക് എന്നിവയുമായി വിള പരിക്രമണം നടത്തുക.',
            'രോഗം ബാധിച്ച ചെടികൾ നശിപ്പിക്കുക.',
          ],
          organicTreatments: [
            'കോപ്പർ ഹൈഡ്രോക്സൈഡ് @ 2.0 ഗ്രാം/ലിറ്റർ വെള്ളത്തിൽ തളിക്കുക.',
            'സ്യൂഡോമോണസ് ഫ്ലൂറസെൻസ് 1% WP @ 5 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
            'വേപ്പെണ്ണ (10,000 ppm) @ 2 മില്ലി/ലിറ്റർ തളിക്കുക.',
          ],
          chemicalTreatments: [
            'കോപ്പർ ഓക്സിക്ലോറൈഡ് 50 WP @ 2.5 ഗ്രാം + സ്ട്രെപ്റ്റോസൈക്ലിൻ @ 0.5 ഗ്രാം/10 ലിറ്റർ തളിക്കുക.',
            'മറ്റൊരു മാർഗ്ഗം: കാസുഗാമിസിൻ 3% SL @ 2.0 മില്ലി/ലിറ്റർ വെള്ളത്തിൽ തളിക്കുക.',
            'മഴ തുടരുകയാണെങ്കിൽ 10-12 ദിവസങ്ങൾക്ക് ശേഷം വീണ്ടും തളിക്കുക.',
          ],
          caution:
              'ഉച്ചവെയിലിൽ കോപ്പർ സ്പ്രേ ചെയ്യരുത്. പ്രാദേശിക കൃഷി ഭവൻ ഉദ്യോഗസ്ഥരുമായി ബന്ധപ്പെടുക.',
        ),
        'hi': DiseaseTranslation(
          title: 'जीवाणु पत्ती धब्बा रोग',
          overview:
              'शिमला मिर्च की पत्तियों, तनों और फलों पर नेक्रोटिक धब्बे पैदा करने वाला गंभीर जीवाणु रोग, जिससे पत्तियां गिर जाती हैं और भारी नुकसान होता है।',
          symptoms: [
            'निचली पत्तियों पर छोटे, पानी से भीगे हुए गोलाकार धब्बे।',
            'धब्बे गहरे भूरे या काले कोणीय धब्बों में बदल जाते हैं।',
            'पुराने धब्बों के चारों ओर पीले रंग का घेरा (Yellow halo) दिखाई देता है।',
            'पत्तियां समय से पहले गिर जाती हैं जिससे फल धूप से झुलस जाते हैं।',
          ],
          causes: [
            'जैंथोमोनास जीवाणु बीजों या पुरानी फसल के अवशेषों में जीवित रहता है।',
            'वर्षा की बूंदों, स्प्रिंकलर सिंचाई और गीली पत्तियों के संपर्क से तेजी से फैलता है।',
            'पत्ती के प्राकृतिक रंध्रों या कीटों के घावों से पौधे में प्रवेश करता है।',
          ],
          favorableConditions:
              'गर्म तापमान (24°C–30°C), पत्तियों पर लगातार नमी और उच्च आर्द्रता (>85%)।',
          culturalPrevention: [
            'प्रमाणित रोगमुक्त बीज और स्वस्थ पौध का उपयोग करें।',
            'फव्वारा सिंचाई के बजाय ड्रिप सिंचाई अपनाएं ताकि पत्तियां सूखी रहें।',
            'टमाटर, मिर्च और बैंगन के साथ 2-3 साल का फसल चक्र अपनाएं।',
            'रोगग्रस्त पौधों को तुरंत उखाड़कर नष्ट करें।',
          ],
          organicTreatments: [
            'कॉपर हाइड्रॉक्साइड @ 2.0 ग्राम/लीटर पानी में छिड़कें।',
            'स्यूडोमोनास फ्लोरोसेंस 1% WP @ 5 ग्राम/लीटर पानी में छिड़कें।',
            'नीम का तेल (10,000 ppm) @ 2 मिली/लीटर पानी में रोकथाम के रूप में छिड़कें।',
          ],
          chemicalTreatments: [
            'कॉपर ऑक्सीक्लोराइड 50 WP (COC) @ 2.5 ग्राम + स्ट्रेप्टोसाइक्लिन @ 0.5 ग्राम प्रति 10 लीटर पानी में मिलाकर छिड़कें।',
            'वैकल्पिक: कासुगामाइसिन 3% SL @ 2.0 मिली/लीटर पानी में छिड़कें।',
            'बारिश जारी रहने पर 10-12 दिनों बाद पुनः छिड़काव करें।',
          ],
          caution:
              'कड़ी धूप में कॉपर का छिड़काव न करें (पत्तियां जल सकती हैं)। स्थानीय कृषि विज्ञान केंद्र (KVK) से सलाह लें।',
        ),
      },
    ),

    'Cercospora_Leaf_Spot': DiseaseInfo(
      id: 'Cercospora_Leaf_Spot',
      title: 'Cercospora Leaf Spot',
      titleKn: 'ಸೆರ್ಕೋಸ್ಪೊರಾ ಎಲೆ ಚುಕ್ಕೆ',
      scientificName: 'Cercospora capsici',
      overview:
          'A damaging fungal pathogen creating circular frogeye lesions with light grey centers on capsicum foliage, causing severe leaf drop and stunted fruit.',
      overviewKn:
          'ಕ್ಯಾಪ್ಸಿಕಂ ಎಲೆಗಳ ಮೇಲೆ ಕಪ್ಪೆ ಕಣ್ಣಿನಂತಹ ಬಿಳಿ/ಬೂದು ಬಣ್ಣದ ಕೇಂದ್ರವಿರುವ ವೃತ್ತಾಕಾರದ ಚುಕ್ಕೆಗಳನ್ನು ಉಂಟುಮಾಡುವ ಶಿಲೀಂಧ್ರ ರೋಗ. ಎಲೆಗಳು ಹಳದಿಯಾಗಿ ಉದುರುತ್ತವೆ.',
      symptoms: [
        'Distinctive circular spots with bleached white-to-tan centers and dark reddish-brown margins ("frog-eye").',
        'Mature spots dry up, crack, or fall out creating a "shot-hole" pattern.',
        'Surrounding leaf tissue becomes chlorotic (yellow) and drops prematurely.',
        'Lesions occasionally appear on stems and petioles causing dieback.',
      ],
      symptomsKn: [
        'ಕೇಂದ್ರದಲ್ಲಿ ಬೂದು ಅಥವಾ ಬಿಳಿ ಬಣ್ಣ ಮತ್ತು ಅಂಚಿನಲ್ಲಿ ಕಂದು ಬಣ್ಣದ ವಿಶಿಷ್ಟ ವೃತ್ತಾಕಾರದ ಚುಕ್ಕೆಗಳು.',
        'ಚುಕ್ಕೆಗಳು ಒಣಗಿ ಎಲೆಯ ಮಧ್ಯದಲ್ಲಿ ಸಣ್ಣ ರಂಧ್ರಗಳು ಉಂಟಾಗುತ್ತವೆ (Shot-hole).',
        'ಎಲೆಗಳು ಹಳದಿಯಾಗಿ ಬಿದ್ದು ಗಿಡ ಬೋಳಾಗುತ್ತದೆ.',
        'ಕಾಂಡ ಮತ್ತು ರೆಂಬೆಗಳ ಮೇಲೂ ಕಂದು ಕಲೆಗಳು ಕಾಣಿಸಿಕೊಳ್ಳಬಹುದು.',
      ],
      causes: [
        'Airborne conidia of the fungus Cercospora capsici.',
        'Overwinters on infected crop debris and solanaceous weed hosts (black nightshade).',
        'Fungal spores germinate rapidly in free water droplets on the leaf.',
      ],
      causesKn: [
        'ಗಾಳಿಯ ಮೂಲಕ ಹರಡುವ ಸೆರ್ಕೋಸ್ಪೊರಾ ಶಿಲೀಂಧ್ರದ ಕಣಗಳು (Conidia).',
        'ಹಳೆಯ ಬೆಳೆ ತ್ಯಾಜ್ಯ ಮತ್ತು ಕಳೆ ಗಿಡಗಳ ಮೇಲೆ ಶಿಲೀಂಧ್ರ ಉಳಿದುಕೊಂಡಿರುತ್ತದೆ.',
        'ಎಲೆಗಳ ಮೇಲಿನ ನೀರಿನ ಹನಿಗಳಲ್ಲಿ ಶಿಲೀಂಧ್ರವು ತ್ವರಿತವಾಗಿ ಮೊಳಕೆಯೊಡೆದು ಒಳಹೊಗುತ್ತದೆ.',
      ],
      favorableConditions:
          'High relative humidity (85%–95%) combined with warm day temperatures (25°C–32°C) and frequent monsoon rains.',
      favorableConditionsKn:
          'ಹೆಚ್ಚಿನ ಆರ್ದ್ರತೆ (೮೫% - ೯೫%), ಬೆಚ್ಚಗಿನ ವಾತಾವರಣ (೨೫°C - ೩೨°C) ಮತ್ತು ಆಗಾಗ ಬೀಳುವ ಮಳೆ.',
      culturalPrevention: [
        'Ensure wide crop spacing (60 x 45 cm or 75 x 45 cm) for cross-ventilation and sunlight penetration.',
        'Eradicate solanaceous weeds around field borders.',
        'Avoid working in wet fields to prevent mechanical spread of fungal spores.',
        'Collect and deep-bury or burn infected lower fallen leaves.',
      ],
      culturalPreventionKn: [
        'ಸಾಕಷ್ಟು ಗಾಳಿ-ಬೆಳಕು ಸಿಗುವಂತೆ ಗಿಡಗಳ ನಡುವೆ ಸೂಕ್ತ ಅಂತರ (೬೦ x ೪೫ ಸೆಂ.ಮೀ) ಕಾಪಾಡಿ.',
        'ತೋಟದ ಸುತ್ತಲಿನ ಕಳೆ ಗಿಡಗಳನ್ನು ನಿಯಂತ್ರಿಸಿ ಸ್ವಚ್ಛವಾಗಿಡಿ.',
        'ಎಲೆಗಳು ತೇವವಾಗಿರುವಾಗ ತೋಟದಲ್ಲಿ ಕೆಲಸ ಮಾಡಬೇಡಿ.',
        'ಕೆಳಗೆ ಬಿದ್ದ ಸೋಂಕಿತ ಎಲೆಗಳನ್ನು ಆಯ್ದು ಮಣ್ಣಿನಲ್ಲಿ ಹೂತುಹಾಕಿ ಅಥವಾ ಸುಟ್ಟುಹಾಕಿ.',
      ],
      organicTreatments: [
        'Foliar spray Trichoderma viride or Trichoderma harzianum @ 5g/L water + jaggery solution.',
        'Bordeaux mixture 1% spray preventive before rainy spells.',
        'Cow urine (10%) + fermented sour buttermilk spray (20ml/L) as natural antifungal wash.',
      ],
      organicTreatmentsKn: [
        'ಟ್ರೈಕೋಡರ್ಮಾ ವಿರಿಡೆ (Trichoderma viride) @ ೫ ಗ್ರಾಂ/ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ ಸಿಂಪಡಿಸಿ.',
        'ಮಳೆಯ ಮುಂಚಿತವಾಗಿ ೧% ಬೋರ್ಡೋ ದ್ರಾವಣ (Bordeaux mixture) ಸಿಂಪಡಿಸಿ.',
        'ಹುಳಿ ಮಜ್ಜಿಗೆ (೨೦ ಮಿ.ಲೀ/ಲೀಟರ್) ಅಥವಾ ಜೀವಾಮೃತವನ್ನು ನೈಸರ್ಗಿಕ ಶಿಲೀಂಧ್ರನಾಶಕವಾಗಿ ಬಳಸಿ.',
      ],
      chemicalTreatments: [
        'Foliar spray Azoxystrobin 18.2% + Difenoconazole 11.4% SC (Amistar Top) @ 1.0ml/L water.',
        'Alternative: Mancozeb 75% WP @ 2.5g/L or Chlorothalonil 75% WP @ 2.0g/L water.',
        'For curative action: Carbendazim 12% + Mancozeb 63% WP (Saaf) @ 2.0g/L water.',
      ],
      chemicalTreatmentsKn: [
        'ಅಜಾಕ್ಸಿಸ್ಟ್ರೋಬಿನ್ + ಡೈಫೆನೊಕೊನಜೋಲ್ (Amistar Top) @ ೧.೦ ಮಿ.ಲೀ/ಲೀಟರ್ ನೀರಿಗೆ ಸಿಂಪಡಿಸಿ.',
        'ಪರ್ಯಾಯವಾಗಿ: ಮ್ಯಾಂಕೋಜೆಬ್ (Mancozeb 75% WP) @ ೨.೫ ಗ್ರಾಂ/ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ.',
        'ತೀವ್ರ ರೋಗಕ್ಕೆ: ಕಾರ್ಬೆಂಡಾಜಿಮ್ + ಮ್ಯಾಂಕೋಜೆಬ್ (Saaf) @ ೨.೦ ಗ್ರಾಂ/ಲೀಟರ್ ನೀರಿಗೆ ಸಿಂಪಡಿಸಿ.',
      ],
      caution:
        'Rotate chemical modes of action (FRAC codes) to prevent fungicide resistance. Always respect the pre-harvest interval (PHI).',
      cautionKn:
        'ಒಂದೇ ಶಿಲೀಂಧ್ರನಾಶಕವನ್ನು ಪದೇ ಪದೇ ಬಳಸಬೇಡಿ (ಔಷಧ ನಿರೋಧಕತೆ ತಪ್ಪಿಸಲು). ಕಟಾವಿಗೆ ಕನಿಷ್ಠ ೭ ದಿನಗಳ ಮೊದಲು ಸಿಂಪಡಣೆ ನಿಲ್ಲಿಸಿ.',
      translations: {
        'te': DiseaseTranslation(
          title: 'సెర్కోస్పోరా ఆకుమచ్చ తెగులు',
          overview:
              'క్యాప్సికమ్ ఆకులపై బూడిద రంగు కేంద్రం గల వృత్తాకార కప్ప కన్ను మచ్చలను కలిగించే శిలీంద్ర వ్యాధి. దీనివల్ల ఆకులు పసుపు రంగులోకి మారి రాలిపోతాయి.',
          symptoms: [
            'తెల్లటి లేదా బూడిద రంగు కేంద్రం, ఎరుపు-గోధుమ అంచులతో విలక్షణమైన కప్ప కన్ను మచ్చలు.',
            'ముదిరిన మచ్చలు ఎండిపోయి ఆకులో రంధ్రాలు పడటం (Shot-hole).',
            'చుట్టూ ఉన్న ఆకు పసుపు రంగులోకి మారి రాలిపోవడం.',
            'కాండం మరియు కొమ్మలపై కూడా మచ్చలు రావడం.',
          ],
          causes: [
            'గాలి ద్వారా వ్యాపించే సెర్కోస్పోరా శిలీంద్ర బీజాలు (Conidia).',
            'పాత పంట వ్యర్థాలు మరియు కలుపు మొక్కలపై శిలీంద్రం జీవిస్తుంది.',
            'ఆకులపై ఉన్న నీటి బిందువులలో శిలీంద్ర బీజాలు త్వరగా మొలకెత్తుతాయి.',
          ],
          favorableConditions:
              'అధిక తేమ (85%–95%), వెచ్చని ఉష్ణోగ్రత (25°C–32°C) మరియు తరచుగా పడే వర్షాలు.',
          culturalPrevention: [
            'మొక్కల మధ్య సరైన దూరం (60 x 45 సెం.మీ) పాటించండి.',
            'తోట చుట్టూ ఉన్న కలుపు మొక్కలను తొలగించండి.',
            'ఆకులు తడిగా ఉన్నప్పుడు తోటలో పనులు చేయవద్దు.',
            'రాలిపడిన వ్యాధిగ్రస్తుల ఆకులను సేకరించి నాశనం చేయండి.',
          ],
          organicTreatments: [
            'ట్రైకోడెర్మా విరిడే @ 5 గ్రా/లీటరు నీటిలో కలపండి.',
            'వర్షాలకు ముందు 1% బోర్డో మిశ్రమాన్ని నివారణగా పిచికారీ చేయండి.',
            'పులిసిన మజ్జిగ (20 మి.లీ/లీటరు) లేదా జీవామృతం సహజ శిలీంద్రనాశినిగా వాడండి.',
          ],
          chemicalTreatments: [
            'అజాక్సిస్ట్రోబిన్ + డైఫెనోకోనజోల్ (Amistar Top) @ 1.0 మి.లీ/లీటరు నీటిలో పిచికారీ చేయండి.',
            'ప్రత్యామ్నాయంగా: మాంకోజెబ్ 75% WP @ 2.5 గ్రా/లీటరు నీటిలో కలపండి.',
            'నివారణకు: కార్బెండజిమ్ + మాంకోజెబ్ (Saaf) @ 2.0 గ్రా/లీటరు పిచికారీ చేయండి.',
          ],
          caution:
              'ఒకే శిలీంద్రనాశినిని పదే పదే వాడవద్దు (నిరోధకత రాకుండా). కోతకు 7 రోజుల ముందు పిచికారీ ఆపండి.',
        ),
        'ta': DiseaseTranslation(
          title: 'செர்கோஸ்போரா இலைப்புள்ளி நோய்',
          overview:
              'இலைகளில் சாம்பல் நிற மையம் கொண்ட வட்ட வடிவ தவளைக்கண் புள்ளிகளை உருவாக்கும் பூஞ்சை நோய். இலைகள் மஞ்சள் நிறமாகி உதிர்ந்துவிடும்.',
          symptoms: [
            'சாம்பல் நிற மையமும் பழுப்பு நிற விளிம்பும் கொண்ட தவளைக்கண் போன்ற வட்டப் புள்ளிகள்.',
            'முதிர்ந்த புள்ளிகள் காய்ந்து இலைகளில் துளைகள் விழுதல்.',
            'இலைகள் மஞ்சள் நிறமாக மாறி முன்கூட்டியே உதிர்தல்.',
            'தண்டுகளிலும் புள்ளிகள் தோன்றி செடி காய்ந்து போதல்.',
          ],
          causes: [
            'செர்கோஸ்போரா பூஞ்சை வித்துக்கள் காற்று மூலம் பரவுகின்றன.',
            'பழைய பயிர் கழிவுகள் மற்றும் களைகளில் பூஞ்சை தங்கியிருக்கும்.',
            'இலைகளில் உள்ள நீர் துளிகளில் பூஞ்சை வேகமாக முளைக்கிறது.',
          ],
          favorableConditions:
              'அதிக ஈரப்பதம் (85%–95%), மிதமான வெப்பம் (25°C–32°C) மற்றும் தொடர் மழை.',
          culturalPrevention: [
            'செடிகளுக்கு இடையே போதுமான இடைவெளி (60 x 45 செ.மீ) பராமரிக்கவும்.',
            'பண்ணை ஓரங்களில் உள்ள களைகளை அகற்றவும்.',
            'இலைகள் ஈரமாக இருக்கும்போது பண்ணையில் வேலை செய்வதைத் தவிர்க்கவும்.',
            'கீழே விழுந்த பாதிக்கப்பட்ட இலைகளைச் சேகரித்து எரிக்கவும்.',
          ],
          organicTreatments: [
            'டிரைக்கோடெர்மா விரிடி @ 5 கிராம்/லிட்டர் நீரில் தெளிக்கவும்.',
            'மழைக்காலத்திற்கு முன் 1% போர்டோ கலவை தெளிக்கவும்.',
            'புளித்த மோர் (20 மி.லி/லிட்டர்) பூஞ்சை தடுப்பானாகப் பயன்படுத்தவும்.',
          ],
          chemicalTreatments: [
            'அசாக்ஸிஸ்ட்ரோபின் + டைபினோகோனசோல் (Amistar Top) @ 1.0 மி.லி/லிட்டர் நீரில் தெளிக்கவும்.',
            'மாற்று: மான்கோசெப் 75% WP @ 2.5 கிராம்/லிட்டர் நீரில் தெளிக்கவும்.',
            'தீவிர பாதிப்புக்கு: கார்பென்டாசிம் + மான்கோசெப் (Saaf) @ 2.0 கிராம்/லிட்டர் தெளிக்கவும்.',
          ],
          caution:
              'மருந்து எதிர்ப்பு உருவாவதைத் தடுக்க ஒரே மருந்தை மீண்டும் மீண்டும் பயன்படுத்த வேண்டாம்.',
        ),
        'ml': DiseaseTranslation(
          title: 'സെർക്കോസ്പോറ ഇലപ്പുള്ളി രോഗം',
          overview:
              'ഇലകളിൽ തവളക്കണ്ണ് പോലെയുള്ള വൃത്താകൃതിയിലുള്ള പുള്ളികൾ ഉണ്ടാക്കുന്ന കുമിൾ രോഗം. ഇലകൾ മഞ്ഞളിച്ച് കൊഴിയുന്നു.',
          symptoms: [
            'മധ്യഭാഗത്ത് ചാരനിറവും അരികുകളിൽ തവിട്ടുനിറവുമുള്ള സവിശേഷ പുള്ളികൾ.',
            'പുള്ളികൾ ഉണങ്ങി ഇലകളിൽ സുഷിരങ്ങൾ ഉണ്ടാവുന്നു (Shot-hole).',
            'ഇലകൾ മഞ്ഞനിറമായി കൊഴിഞ്ഞുപോവുന്നു.',
            'തണ്ടുകളിലും പുള്ളികൾ കാണപ്പെടാം.',
          ],
          causes: [
            'കാറ്റിലൂടെ പകരുന്ന സെർക്കോസ്പോറ കുമിൾ കണങ്ങൾ.',
            'പഴയ വിള അവശിഷ്ടങ്ങളിലും കളകളിലും കുമിൾ നിലനിൽക്കുന്നു.',
            'ഇലകളിലെ വെള്ളത്തുള്ളികളിൽ കുമിൾ വേഗത്തിൽ മുളയ്ക്കുന്നു.',
          ],
          favorableConditions:
              'ഉയർന്ന ആർദ്രത (85%–95%), ചൂടുള്ള കാലാവസ്ഥ (25°C–32°C), ഇടയ്ക്കിടെയുള്ള മഴ.',
          culturalPrevention: [
            'ചെടികൾ തമ്മിൽ ആവശ്യത്തിന് അകലം (60 x 45 സെ.മീ) നൽകുക.',
            'തോട്ടത്തിലെ കളകൾ നിയന്ത്രിക്കുക.',
            'ഇലകൾ നനഞ്ഞിരിക്കുമ്പോൾ തോട്ടത്തിൽ ജോലി ചെയ്യുന്നത് ഒഴിവാക്കുക.',
            'കൊഴിഞ്ഞുവീണ രോഗബാധിത ഇലകൾ നശിപ്പിക്കുക.',
          ],
          organicTreatments: [
            'ട്രൈക്കോഡെർമ വിറിഡി @ 5 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
            'മഴയ്ക്ക് മുൻപായി 1% ബോർഡോ മിശ്രിതം തളിക്കുക.',
            'പുളിച്ച മോര് (20 മില്ലി/ലിറ്റർ) പ്രകൃതിദത്ത കുമിൾനാശിനിയായി ഉപയോഗിക്കുക.',
          ],
          chemicalTreatments: [
            'അസോക്സിസ്ട്രോബിൻ + ഡൈഫെനൊകൊണസോൾ (Amistar Top) @ 1.0 മില്ലി/ലിറ്റർ തളിക്കുക.',
            'മറ്റൊരു മാർഗ്ഗം: മാങ്കോസെബ് 75% WP @ 2.5 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
            'രോഗശമനത്തിന്: കാർബെൻഡാസിം + മാങ്കോസെബ് (Saaf) @ 2.0 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
          ],
          caution:
              'കുമിൾനാശിനി പ്രതിരോധം ഒഴിവാക്കാൻ ഒരേ മരുന്ന് ആവർത്തിച്ച് തളിക്കരുത്.',
        ),
        'hi': DiseaseTranslation(
          title: 'सर्कोस्पोरा पत्ती धब्बा रोग',
          overview:
              'पत्तियों पर मेंढक की आंख जैसे गोलाकार धब्बे पैदा करने वाला विनाशकारी फफूंद रोग। पत्तियां पीली होकर झड़ जाती हैं।',
          symptoms: [
            'सफेद या भूरे केंद्र और गहरे लाल-भूरे किनारों वाले मेंढक आंख जैसे धब्बे।',
            'पुराने धब्बे सूखकर झड़ जाते हैं जिससे पत्ती में छेद हो जाते हैं (Shot-hole)।',
            'आस-पास का पत्ती का ऊतक पीला होकर समय से पहले गिर जाता है।',
            'तनों और टहनियों पर भी घाव दिखाई दे सकते हैं।',
          ],
          causes: [
            'सर्कोस्पोरा फफूंद के हवा से फैलने वाले बीजाणु (Conidia)।',
            'संक्रमित फसल अवशेषों और खरपतवारों पर फफूंद जीवित रहती है।',
            'पत्तियों पर पानी की बूंदों में फफूंद के बीजाणु तेजी से अंकुरित होते हैं।',
          ],
          favorableConditions:
              'उच्च सापेक्ष आर्द्रता (85%–95%), गर्म दिन का तापमान (25°C–32°C) और लगातार बारिश।',
          culturalPrevention: [
            'हवा और धूप के लिए पौधों के बीच उचित दूरी (60 x 45 सेमी) रखें।',
            'खेत की मेड़ों से खरपतवारों को नष्ट करें।',
            'गीले खेतों में काम करने से बचें ताकि बीजाणु न फैलें।',
            'नीचे गिरी रोगग्रस्त पत्तियों को इकट्ठा करके जलाएं या गाड़ें।',
          ],
          organicTreatments: [
            'ट्राइकोडर्मा विरिडी या हरजियनम @ 5 ग्राम/लीटर पानी में छिड़कें।',
            'बारिश से पहले 1% बोर्डो मिश्रण का निवारक छिड़काव करें।',
            'खट्टी छाछ (20 मिली/लीटर) प्राकृतिक कवकनाशी के रूप में छिड़कें।',
          ],
          chemicalTreatments: [
            'एज़ोक्सीस्ट्रोबिन 18.2% + डिफेनोकोनाज़ोल 11.4% SC (एमिस्टार टॉप) @ 1.0 मिली/लीटर पानी में छिड़कें।',
            'वैकल्पिक: मैंकोज़ेब 75% WP @ 2.5 ग्राम/लीटर या क्लोरोथैलोनिल 75% WP @ 2.0 ग्राम/लीटर।',
            'उपचारात्मक कार्रवाई के लिए: कार्बेन्डाजिम 12% + मैंकोज़ेब 63% WP (साफ) @ 2.0 ग्राम/लीटर।',
          ],
          caution:
              'फफूंदनाशक प्रतिरोध से बचने के लिए रसायनों को बदल-बदल कर उपयोग करें। तुड़ाई से पहले सुरक्षा अवधि का पालन करें।',
        ),
      },
    ),

    'Healthy': DiseaseInfo(
      id: 'Healthy',
      title: 'Healthy Leaf',
      titleKn: 'ಆರೋಗ್ಯಕರ ಎಲೆ',
      scientificName: 'Healthy Capsicum annuum foliage',
      overview:
          'The leaf displays normal chlorophyll distribution and healthy vascular structure. No visual indicators of fungal, bacterial, or pest damage were detected.',
      overviewKn:
          'ಎಲೆಯು ಉತ್ತಮ ಹಸಿರು ಬಣ್ಣ ಹೊಂದಿದ್ದು, ಯಾವುದೇ ಶಿಲೀಂಧ್ರ, ಬ್ಯಾಕ್ಟೀರಿಯಾ ಅಥವಾ ಕೀಟಬಾಧೆಯ ಲಕ್ಷಣಗಳು ಕಂಡುಬಂದಿಲ್ಲ.',
      symptoms: [
        'Vibrant, uniform green coloration across lamina.',
        'Smooth leaf margins without distortion, necrosis, or chlorosis.',
        'Clean upper and lower epidermal surface without fungal mycelium or powdery bloom.',
      ],
      symptomsKn: [
        'ಎಲೆಯ ತುಂಬ ಸಮಾನವಾದ ನೈಸರ್ಗಿಕ ಹಸಿರು ಬಣ್ಣ.',
        'ಎಲೆಗಳು ಸುರುಟಿಕೊಳ್ಳದೆ, ಚುಕ್ಕೆಗಳಿಲ್ಲದೆ ನೈಸರ್ಗಿಕವಾಗಿ ವಿಕಸಿತವಾಗಿವೆ.',
        'ಎಲೆಯ ಮೇಲ್ಭಾಗ ಮತ್ತು ಕೆಳಭಾಗದಲ್ಲಿ ಯಾವುದೇ ಶಿಲೀಂಧ್ರ ಅಥವಾ ಕಲೆಗಳಿಲ್ಲ.',
      ],
      causes: [
        'Optimum agronomic practices and balanced nutrition.',
        'Effective pest vector control and prophylactic biological protection.',
      ],
      causesKn: [
        'ಉತ್ತಮ ಕೃಷಿ ನಿರ್ವಹಣೆ, ಸಮತೋಲಿತ ಗೊಬ್ಬರ ಮತ್ತು ಸರಿಯಾದ ನೀರಾವರಿ.',
        'ರೋಗ ಬಾರದಂತೆ ಕೈಗೊಂಡ ಮುನ್ನೆಚ್ಚರಿಕೆ ಕ್ರಮಗಳು.',
      ],
      favorableConditions:
          'Ideal growing environment: daytime 22°C–28°C, balanced soil moisture (60%–70% field capacity), well-drained loamy soil.',
      favorableConditionsKn:
          'ಉತ್ತಮ ಬೆಳೆ ವಾತಾವರಣ: ೨೨°C - ೨೮°C ತಾಪಮಾನ, ಹದವಾದ ಮಣ್ಣಿನ ತೇವಾಂಶ ಮತ್ತು ಫಲವತ್ತಾದ ಮಣ್ಣು.',
      culturalPrevention: [
        'Continue regular weekly field scouting across random sample beds.',
        'Maintain balanced NPK fertigation schedule; avoid excess nitrogen.',
        'Keep sticky yellow/blue traps installed to monitor sucking pest vectors.',
      ],
      culturalPreventionKn: [
        'ವಾರಕ್ಕೊಮ್ಮೆ ತೋಟದ ವಿವಿಧ ಭಾಗಗಳಲ್ಲಿ ಎಲೆಗಳನ್ನು ಪರಿಶೀಲಿಸುತ್ತಿರಿ.',
        'ಹೆಚ್ಚು ಯೂರಿಯಾ ಬಳಸದೆ, ಸಮತೋಲಿತ ರಸಗೊಬ್ಬರ (NPK) ಮತ್ತು ಸೂಕ್ಷ್ಮ ಪೋಷಕಾಂಶ ನೀಡಿ.',
        'ಕೀಟಗಳ ಮೇಲ್ವಿಚಾರಣೆಗೆ ಹಳದಿ ಮತ್ತು ನೀಲಿ ಜಿಗುಟು ಬಲೆಗಳನ್ನು (Sticky traps) ಅಳವಡಿಸಿ.',
      ],
      organicTreatments: [
        'Fortify with periodic Jeevamrutha or seaweed extract @ 2ml/L.',
        'Prophylactic spray of Neem oil 1500 ppm @ 3ml/L every 15 days.',
      ],
      organicTreatmentsKn: [
        '೧೫ ದಿನಗಳಿಗೊಮ್ಮೆ ಜೀವಾಮೃತ ಅಥವಾ ಕಡಲಕಳೆ ಸಾರ (Seaweed extract) @ ೨ ಮಿ.ಲೀ/ಲೀಟರ್ ನೀಡಿ.',
        'ಮುನ್ನೆಚ್ಚರಿಕೆಯಾಗಿ ೧೫ ದಿನಕ್ಕೊಮ್ಮೆ ಬೇವಿನ ಎಣ್ಣೆ @ ೩ ಮಿ.ಲೀ/ಲೀಟರ್ ಸಿಂಪಡಿಸಿ.',
      ],
      chemicalTreatments: [
        'No chemical curative action required at this stage.',
        'Continue standard micronutrient spray (Grade-I/II) @ 2.5g/L for leaf vigor.',
      ],
      chemicalTreatmentsKn: [
        'ಯಾವುದೇ ರಾಸಾಯನಿಕ ಔಷಧಿ ಸಿಂಪಡಣೆ ಅಗತ್ಯವಿಲ್ಲ.',
        'ಗಿಡದ ಬಲವರ್ಧನೆಗೆ ಸೂಕ್ಷ್ಮ ಪೋಷಕಾಂಶಗಳ ದ್ರಾವಣವನ್ನು @ ೨.೫ ಗ್ರಾಂ/ಲೀಟರ್ ಸಿಂಪಡಿಸಬಹುದು.',
      ],
      caution:
        'Scout the reverse of lower foliage weekly as early infections often begin hidden in dense canopy.',
      cautionKn:
        'ಗಿಡದ ಕೆಳಗಿನ ಎಲೆಗಳ ಅಡಿಯಲ್ಲಿ ರೋಗ ಲಕ್ಷಣಗಳು ಮೊದಲು ಪ್ರಾರಂಭವಾಗುವುದರಿಂದ ನಿಯಮಿತವಾಗಿ ಪರಿಶೀಲಿಸಿ.',
      translations: {
        'te': DiseaseTranslation(
          title: 'ఆరోగ్యకరమైన ఆకు',
          overview:
              'ఆకు సాధారణ క్లోరోఫిల్ మరియు ఆరోగ్యకరమైన నిర్మాణాన్ని ప్రదర్శిస్తుంది. ఎటువంటి శిలీంద్ర, బ్యాక్టీరియా లేదా తెగుళ్ల నష్టం కనిపించలేదు.',
          symptoms: [
            'ఆకు అంతటా సహజమైన, ఏకరీతి ఆకుపచ్చ రంగు.',
            'మచ్చలు, ముడుతలు లేదా పసుపు రంగు లేకుండా మృదువైన అంచులు.',
            'ఎటువంటి శిలీంద్ర బూజు లేదా తెగులు గుర్తులు లేని పరిశుభ్రమైన ఉపరితలం.',
          ],
          causes: [
            'సరైన వ్యవసాయ పద్ధతులు మరియు సమతుల్య పోషకాలు.',
            'సకాలంలో తెగుళ్ల నియంత్రణ మరియు రక్షణ.',
          ],
          favorableConditions:
              'అనుకూల వాతావరణం: 22°C–28°C ఉష్ణోగ్రత, సమతుల్య నేల తేమ, మంచి నీటి పారుదల.',
          culturalPrevention: [
            'తోటలో క్రమం తప్పకుండా వారపు తనిఖీలను కొనసాగించండి.',
            'సమతుల్య ఎరువుల షెడ్యూల్ పాటించండి; అధిక యూరియా వాడవద్దు.',
            'రసం పీల్చే పురుగులను పర్యవేక్షించడానికి పసుపు, నీలి రంగు జిగురు బుట్టలను అమర్చండి.',
          ],
          organicTreatments: [
            '15 రోజులకు ఒకసారి జీవామృతం లేదా సముద్రపు నాచు సారం @ 2 మి.లీ/లీటరు ఇవ్వండి.',
            'ముందస్తు జాగ్రత్తగా 15 రోజులకు ఒకసారి వేప నూనె @ 3 మి.లీ/లీటరు పిచికారీ చేయండి.',
          ],
          chemicalTreatments: [
            'ప్రస్తుతం ఎటువంటి రసాయన మందుల పిచికారీ అవసరం లేదు.',
            'ఆకు పచ్చదనం కోసం మైక్రోన్యూట్రియెంట్ మిశ్రమం @ 2.5 గ్రా/లీటరు పిచికారీ చేయవచ్చు.',
          ],
          caution:
              'ప్రారంభ వ్యాధి లక్షణాలు క్రింది ఆకుల అడుగున మొదలవుతాయి కాబట్టి క్రమం తప్పకుండా పరిశీలించండి.',
        ),
        'ta': DiseaseTranslation(
          title: 'ஆரோக்கியமான இலை',
          overview:
              'இலையானது ஆரோக்கியமான பச்சை நிறத்துடன் காணப்படுகிறது. பூஞ்சை, பாக்டீரியா அல்லது பூச்சி தாக்குதலின் அறிகுறிகள் எதுவும் இல்லை.',
          symptoms: [
            'இலை முழுவதும் சீரான இயற்கை பச்சை நிறம்.',
            'சுருக்கங்கள், கருகல் அல்லது புள்ளிகள் இல்லாத மென்மையான விளிம்புகள்.',
            'பூஞ்சை படலம் இல்லாத சுத்தமான மேற்பரப்பு.',
          ],
          causes: [
            'சிறந்த விவசாய மேலாண்மை மற்றும் சீரான உரப் பயன்பாடு.',
            'சரியான பூச்சி கட்டுப்பாடு மற்றும் பராமரிப்பு.',
          ],
          favorableConditions:
              'சிறந்த வளர்ச்சிச் சூழல்: 22°C–28°C வெப்பநிலை, மிதமான ஈரப்பதம் மற்றும் நல்ல வடிகால் வசதி.',
          culturalPrevention: [
            'வாரந்தோறும் தோட்டத்தில் பயிர் கண்காணிப்பைத் தொடரவும்.',
            'சீரான NPK உரமிடுங்கள்; அதிக தழைச்சத்து இடுவதைத் தவிர்க்கவும்.',
            'சாறு உறிஞ்சும் பூச்சிகளைக் கண்காணிக்க மஞ்சள் மற்றும் நீல ஒட்டும் பொறிகளை அமைக்கவும்.',
          ],
          organicTreatments: [
            '15 நாட்களுக்கு ஒருமுறை ஜீவாமிர்தம் அல்லது கடற்பாசி சாறு @ 2 மி.லி/லிட்டர் கொடுக்கவும்.',
            'முன்னெச்சரிக்கையாக வேப்பெண்ணெய் @ 3 மி.லி/லிட்டர் தெளிக்கவும்.',
          ],
          chemicalTreatments: [
            'தற்போது ரசாயன மருந்து தெளிப்பு தேவையில்லை.',
            'வளர்ச்சிக்காக நுண்ணூட்டக் கலவை @ 2.5 கிராம்/லிட்டர் தெளிக்கலாம்.',
          ],
          caution:
              'அடர்ந்த இலைகளின் அடிப்பகுதியில் நோய்கள் ஆரம்பிக்கும் என்பதால் தொடர்ந்து கவனியுங்கள்.',
        ),
        'ml': DiseaseTranslation(
          title: 'ആരോഗ്യമുള്ള ഇല',
          overview:
              'ഇലയിൽ സ്വാഭാവിക പച്ചനിറവും ആരോഗ്യകരമായ ഘടനയും കാണപ്പെടുന്നു. രോഗബാധയുടെ ലക്ഷണങ്ങളൊന്നും കണ്ടെത്തിയിട്ടില്ല.',
          symptoms: [
            'ഇലയിലുടനീളം പ്രകൃതിദത്തമായ പച്ചനിറം.',
            'ചുളിവുകളോ പുള്ളികളോ ഇല്ലാത്ത ഇലകൾ.',
            'കുമിൾ പാടുകളോ രോഗലക്ഷണങ്ങളോ ഇല്ലാത്ത ഉപരിതലം.',
          ],
          causes: [
            'ശരിയായ കൃഷിപരിപാലനവും സമീകൃത വളപ്രയോഗവും.',
            'മുൻകരുതൽ പരിചരണങ്ങൾ.',
          ],
          favorableConditions:
              'അനുയോജ്യമായ അന്തരീക്ഷം: 22°C–28°C താപനില, ആവശ്യത്തിന് മണ്ണിലെ ഈർപ്പം.',
          culturalPrevention: [
            'ആഴ്ചയിലൊരിക്കൽ തോട്ടം നിരീക്ഷിക്കുക.',
            'മിതമായ വളപ്രയോഗം നടത്തുക; അമിത യൂറിയ ഒഴിവാക്കുക.',
            'കീടങ്ങളെ നിരീക്ഷിക്കാൻ മഞ്ഞ, നീല കെണികൾ സ്ഥാപിക്കുക.',
          ],
          organicTreatments: [
            '15 ദിവസത്തിലൊരിക്കൽ ജീവാമൃതം തളിക്കുക.',
            'പ്രതിരോധമായി 15 ദിവസത്തിലൊരിക്കൽ വേപ്പെണ്ണ @ 3 മില്ലി/ലിറ്റർ തളിക്കുക.',
          ],
          chemicalTreatments: [
            'രാസ മരുന്നുകൾ തളിക്കേണ്ടതില്ല.',
            'സൂക്ഷ്മ മൂലകങ്ങൾ @ 2.5 ഗ്രാം/ലിറ്റർ തളിക്കാവുന്നതാണ്.',
          ],
          caution:
              'താഴത്തെ ഇലകളുടെ അടിയിൽ രോഗങ്ങൾ ആരംഭിക്കാറുള്ളതിനാൽ പതിവായി പരിശോധിക്കുക.',
        ),
        'hi': DiseaseTranslation(
          title: 'स्वस्थ पत्ती',
          overview:
              'पत्ती में सामान्य क्लोरोफिल और स्वस्थ संरचना दिखाई देती है। किसी भी कवक, जीवाणु या कीट क्षति का कोई लक्षण नहीं मिला।',
          symptoms: [
            'पत्ती पर एक समान जीवंत हरा रंग।',
            'बिना किसी विकृति, झुलसा या पीलेपन के चिकने किनारे।',
            'फफूंद या पाउडर रहित साफ ऊपरी और निचली सतह।',
          ],
          causes: [
            'उत्तम कृषि प्रबंधन और संतुलित पोषण।',
            'समय पर कीट नियंत्रण और सुरक्षात्मक जैविक प्रबंधन।',
          ],
          favorableConditions:
              'आदर्श वातावरण: दिन का तापमान 22°C–28°C, संतुलित मिट्टी की नमी, अच्छी जल निकासी।',
          culturalPrevention: [
            'खेत का साप्ताहिक निरीक्षण जारी रखें।',
            'संतुलित एनपीके खाद दें; अधिक यूरिया के उपयोग से बचें।',
            'रस चूसक कीटों की निगरानी के लिए पीले और नीले चिपचिपे ट्रैप लगाएं।',
          ],
          organicTreatments: [
            '15 दिनों में एक बार जीवामृत या समुद्री शैवाल अर्क @ 2 मिली/लीटर दें।',
            'निवारक रूप में हर 15 दिन में नीम का तेल @ 3 मिली/लीटर छिड़कें।',
          ],
          chemicalTreatments: [
            'इस स्तर पर किसी भी रासायनिक उपचार की आवश्यकता नहीं है।',
            'पत्तियों के विकास के लिए सूक्ष्म पोषक तत्व @ 2.5 ग्राम/लीटर छिड़क सकते हैं।',
          ],
          caution:
              'निचली पत्तियों के नीचे साप्ताहिक रूप से जांच करें क्योंकि संक्रमण अक्सर वहीं से शुरू होता है।',
        ),
      },
    ),

    'Leaf_Curl': DiseaseInfo(
      id: 'Leaf_Curl',
      title: 'Leaf Curl',
      titleKn: 'ಎಲೆ ಮುದುರು ರೋಗ',
      scientificName: 'Chilli Leaf Curl Begomovirus (ChiLCV) / Polyphagotarsonemus latus / Scirtothrips dorsalis',
      overview:
          'A crippling syndrome characterized by severe upward boat-shaped curling or downward cup-shaped curling, stunted internodes, and poor fruit set.',
      overviewKn:
          'ಎಲೆಗಳು ದೋಣಿಯಾಕಾರದಲ್ಲಿ ಮೇಲ್ಮುಖವಾಗಿ ಅಥವಾ ಕೆಳಮುಖವಾಗಿ ಮುದುರಿಕೊಂಡು, ಗಿಡದ ಬೆಳವಣಿಗೆ ಕುಂಠಿತವಾಗಿ ಇಳುವರಿ ಕಳೆದುಹೋಗುವ ಗಂಭೀರ ಸಮಸ್ಯೆ.',
      symptoms: [
        'Upward curling of leaves indicates thrips infestation or Begomovirus.',
        'Downward inverted cup curling with brittle, leathery texture indicates yellow mite infestation.',
        'Shortened internodes, bushy "witch\'s broom" appearance.',
        'Drastic flower abortion and small, deformed, unmarketable bell peppers.',
      ],
      symptomsKn: [
        'ಎಲೆಗಳು ದೋಣಿಯಾಕಾರದಲ್ಲಿ ಮೇಲ್ಮುಖವಾಗಿ ಮುದುರಿಕೊಳ್ಳುವುದು (ಹೇನು/ಥ್ರಿಪ್ಸ್ ಅಥವಾ ವೈರಸ್ ಲಕ್ಷಣ).',
        'ಎಲೆಗಳು ಕೆಳಮುಖವಾಗಿ ಬಾಗಿ ಚರ್ಮದಂತೆ ಗಟ್ಟಿಯಾಗುವುದು (ನುಸಿ/ಮೈಟ್ಸ್ ಲಕ್ಷಣ).',
        'ಗಿಡದ ಗಿಣ್ಣುಗಳು ಕುಬ್ಜವಾಗಿ, ಪೊದೆಯಂತೆ ಬೆಳೆಯುವುದು.',
        'ಹೂವುಗಳು ಉದುರಿ, ಕಾಯಿ ಕಟ್ಟದೆ ಅಥವಾ ಸಣ್ಣದಾಗಿ ವಿಕಾರವಾಗುತ್ತವೆ.',
      ],
      causes: [
        'Vector transmission: Whiteflies (Bemisia tabaci) transmit Chilli Leaf Curl Virus.',
        'Sucking pests: Thrips (Scirtothrips dorsalis) scrape and suck sap from upper canopy.',
        'Yellow mites (Polyphagotarsonemus latus) inject toxins on leaf undersides.',
      ],
      causesKn: [
        'ಬಿಳಿ ನೊಣಗಳು (Whitefly) ಎಲೆ ಮುದುರು ವೈರಸ್ ರೋಗವನ್ನು ಗಿಡದಿಂದ ಗಿಡಕ್ಕೆ ಹರಡುತ್ತವೆ.',
        'ಥ್ರಿಪ್ಸ್ (ನುಸಿ ಕೀಟಗಳು) ಎಲೆಯ ರಸವನ್ನು ಹೀರುತ್ತವೆ.',
        'ಹಳದಿ ಮೈಟ್ಸ್ (ಚಿಬ್ಬು ನುಸಿ) ಎಲೆಯ ಕೆಳಭಾಗದಲ್ಲಿ ವಿಷಕಾರಿ ಲಾಲಾರಸ ಬಿಟ್ಟು ಹಾನಿ ಮಾಡುತ್ತವೆ.',
      ],
      favorableConditions:
          'Dry, hot weather (28°C–36°C) with dry spells dramatically accelerates whitefly and thrips populations.',
      favorableConditionsKn:
          'ಬಿಸಿ ಮತ್ತು ಒಣ ಹವೆ (೨೮°C - ೩೬°C) ಕೀಟಗಳ ಸಂತಾನೋತ್ಪತ್ತಿಗೆ ಅತ್ಯಂತ ಅನುಕೂಲಕರವಾಗಿದೆ.',
      culturalPrevention: [
        'Erect border barrier crops (3–4 rows of maize, sorghum or pearl millet) around the capsicum plot to block vectors.',
        'Install yellow sticky traps (15–20/acre) for whiteflies and blue sticky traps for thrips.',
        'Mulch planting beds with silver-on-black reflective plastic mulch to deter insects.',
        'Uproot and incinerate severely virus-stunted plants immediately.',
      ],
      culturalPreventionKn: [
        'ತೋಟದ ಸುತ್ತ ೩-೪ ಸಾಲು ಜೋಳ ಅಥವಾ ಮುಸುಕಿನ ಜೋಳವನ್ನು ಗಡಿ ಬೆಳೆಯಾಗಿ (Barrier crop) ಬೆಳೆಯಿರಿ.',
        'ಪ್ರತಿ ಎಕರೆಗೆ ೧೫-೨೦ ಹಳದಿ ಮತ್ತು ನೀಲಿ ಜಿಗುಟು ಬಲೆಗಳನ್ನು ಅಳವಡಿಸಿ.',
        'ಕೀಟಗಳನ್ನು ಹಿಮ್ಮೆಟ್ಟಿಸಲು ಬೆಳ್ಳಿಯ ಬಣ್ಣದ ಮಲ್ಚಿಂಗ್ ಶೀಟ್ (Silver mulch) ಬಳಸಿ.',
        'ವೈರಸ್ ತಗುಲಿ ತೀರಾ ಕುಬ್ಜವಾದ ಗಿಡಗಳನ್ನು ತಕ್ಷಣ ಕಿತ್ತು ಸುಟ್ಟುಹಾಕಿ.',
      ],
      organicTreatments: [
        'Spray Pongamia (Honge) oil or Neem oil (10,000 ppm) @ 3ml/L + soap emulsion.',
        'Apply Beauveria bassiana or Lecanicillium lecanii entomopathogenic fungi @ 5g/L water during late afternoon.',
        'Dust agricultural grade sulfur 80% WDG @ 3g/L for broad mite suppression.',
      ],
      organicTreatmentsKn: [
        'ಹೊಂಗೆ ಎಣ್ಣೆ ಅಥವಾ ಬೇವಿನ ಎಣ್ಣೆ (10,000 ppm) @ ೩ ಮಿ.ಲೀ/ಲೀಟರ್ ನೀರಿಗೆ ಸಾಬೂನಿನ ಪುಡಿ ಬೆರೆಸಿ ಸಿಂಪಡಿಸಿ.',
        'ಬ್ಯೂವೇರಿಯಾ ಬ್ಯಾಸಿಯಾನಾ (Beauveria bassiana) ಜೈವಿಕ ಕೀಟನಾಶಕ @ ೫ ಗ್ರಾಂ/ಲೀಟರ್ ಸಂಜೆ ವೇಳೆ ಸಿಂಪಡಿಸಿ.',
        'ನುಸಿ ಬಾಧೆಗೆ ಕರಗುವ ಗಂಧಕ (Sulfur 80% WDG) @ ೩ ಗ್ರಾಂ/ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ ಸಿಂಪಡಿಸಿ.',
      ],
      chemicalTreatments: [
        'For Thrips/Whiteflies: Fipronil 5% SC @ 1.5ml/L or Imidacloprid 17.8% SL @ 0.3ml/L or Spirotetramat 15.31% OD @ 1.0ml/L.',
        'For Yellow Mites: Diafenthiuron 50% WP @ 1.25g/L or Spiromesifen 22.9% SC (Oberon) @ 1.0ml/L or Propargite 57% EC @ 2ml/L.',
        'For mixed pest complexes: Cyantraniliprole 10.26% OD (Benevia) @ 1.7ml/L water.',
      ],
      chemicalTreatmentsKn: [
        'ನುಸಿ/ಹೇನಿಗೆ: ಫಿಪ್ರೋನಿಲ್ 5% SC @ ೧.೫ ಮಿ.ಲೀ/ಲೀ ಅಥವಾ ಇಮಿಡಾಕ್ಲೋಪ್ರಿಡ್ @ ೦.೩ ಮಿ.ಲೀ/ಲೀಟರ್ ನೀರಿಗೆ.',
        'ಮೈಟ್ಸ್ (ಚಿಬ್ಬು) ಬಾಧೆಗೆ: ಸ್ಪೈರೋಮೆಸಿಫೆನ್ (Oberon) @ ೧.೦ ಮಿ.ಲೀ/ಲೀ ಅಥವಾ ಡಯಾಫೆಂಥಿಯುರಾನ್ @ ೧.೨೫ ಗ್ರಾಂ/ಲೀಟರ್.',
        'ಮಿಶ್ರ ಕೀಟಬಾಧೆಗೆ: ಸಯಾಂಟ್ರಾನಿಲಿಪ್ರೋಲ್ (Benevia) @ ೧.೭ ಮಿ.ಲೀ/ಲೀಟರ್ ನೀರಿಗೆ ಸಿಂಪಡಿಸಿ.',
      ],
      caution:
        'Viral infections cannot be cured with chemicals once inside the vascular system; control the insect vector promptly to protect surrounding healthy plants.',
      cautionKn:
        'ವೈರಸ್ ರೋಗಕ್ಕೆ ನೇರ ಔಷಧವಿಲ್ಲ; ರೋಗ ಹರಡುವ ಬಿಳಿ ನೊಣ ಮತ್ತು ನುಸಿ ಕೀಟಗಳನ್ನು ನಿಯಂತ್ರಿಸುವುದೇ ಏಕೈಕ ಪರಿಹಾರ.',
      translations: {
        'te': DiseaseTranslation(
          title: 'ఆకు ముడుత తెగులు',
          overview:
              'ఆకులు పైకి లేదా కిందకి ముడుచుకుపోవడం, కణుపుల మధ్య దూరం తగ్గి మొక్క గిడసబారిపోయి పూత రాలిపోయే తీవ్రమైన సమస్య.',
          symptoms: [
            'ఆకులు పైకి దోనె ఆకారంలో ముడుచుకుపోవడం (తామర పురుగులు లేదా వైరస్ లక్షణం).',
            'ఆకులు క్రిందికి ముడుచుకుని మందంగా, గట్టిగా మారడం (నల్లి/మైట్స్ లక్షణం).',
            'మొక్క గిడసబారిపోయి పొదలాగా మారడం.',
            'పూత రాలిపోవడం మరియు కాయలు వంకరటింకరగా మారడం.',
          ],
          causes: [
            'తెల్లదోమ (Whitefly) ఆకు ముడుత వైరస్‌ను వ్యాప్తి చేస్తుంది.',
            'తామర పురుగులు (Thrips) ఆకుల రసాన్ని పీల్చుతాయి.',
            'నల్లి పురుగులు (Mites) ఆకుల అడుగున విషపూరిత లాలాజలాన్ని విడుదల చేస్తాయి.',
          ],
          favorableConditions:
              'పొడి మరియు వేడి వాతావరణం (28°C–36°C) కీటకాల వ్యాప్తికి అత్యంత అనుకూలం.',
          culturalPrevention: [
            'తోట చుట్టూ 3-4 వరుసల జొన్న లేదా మొక్కజొన్నను రక్షణ పంటగా వేయండి.',
            'ఎకరానికి 15-20 పసుపు మరియు నీలి రంగు జిగురు అట్టలను అమర్చండి.',
            'కీటకాలను అరికట్టడానికి సిల్వర్ మల్చింగ్ షీట్ వాడండి.',
            'వైరస్ సోకిన మొక్కలను పీకి నాశనం చేయండి.',
          ],
          organicTreatments: [
            'వేప నూనె (10,000 ppm) @ 3 మి.లీ/లీటరు నీటిలో సబ్బు పొడి కలిపి పిచికారీ చేయండి.',
            'బ్యూవేరియా బాసియానా @ 5 గ్రా/లీటరు సాయంత్రం వేళ పిచికారీ చేయండి.',
            'నల్లి నివారణకు నీటిలో కరిగే గంధకం 80% WDG @ 3 గ్రా/లీటరు పిచికారీ చేయండి.',
          ],
          chemicalTreatments: [
            'తామర పురుగులకు: ఫిప్రోనిల్ 5% SC @ 1.5 మి.లీ లేదా ఇమిడాక్లోప్రిడ్ 17.8% SL @ 0.3 మి.లీ/లీటరు.',
            'నల్లి పురుగులకు: స్పైరోమెసిఫెన్ 22.9% SC (Oberon) @ 1.0 మి.లీ లేదా డయాఫెంథియురాన్ @ 1.25 గ్రా/లీటరు.',
            'మిశ్రమ కీటకాలకు: సయాంట్రానిలిప్రోల్ 10.26% OD (Benevia) @ 1.7 మి.లీ/లీటరు.',
          ],
          caution:
              'మొక్కలో వైరస్ ప్రవేశించిన తర్వాత రసాయనాలతో నయం చేయలేము; వ్యాప్తిని ఆపడానికి కీటకాలను వెంటనే నియంత్రించండి.',
        ),
        'ta': DiseaseTranslation(
          title: 'இலை சுருள் நோய்',
          overview:
              'இலைகள் மேல்நோக்கியோ அல்லது கீழ்நோக்கியோ சுருண்டு, செடியின் வளர்ச்சி குன்றி, மகசூல் பாதிக்கப்படும் கடுமையான நோய்.',
          symptoms: [
            'இலைகள் படகு வடிவில் மேல்நோக்கி சுருளுதல் (இலைப்பேன் அல்லது வைரஸ்).',
            'இலைகள் கீழ்நோக்கி சுருண்டு தடிமனாக மாறுதல் (சிலந்தி/மைட்ஸ்).',
            'கணுவிடைப் பகுதி குறைந்து செடி குட்டையாக மாறுதல்.',
            'பூக்கள் உதிர்ந்து காய் பிடிக்காமல் போதல்.',
          ],
          causes: [
            'வெள்ளைப் பூச்சிகள் (Whitefly) வைரஸைப் பரப்புகின்றன.',
            'இலைப்பேன் (Thrips) மற்றும் சிலந்திகள் (Mites) சாற்றை உறிஞ்சுகின்றன.',
          ],
          favorableConditions:
              'வெப்பமான மற்றும் வறண்ட வானிலை (28°C–36°C) பூச்சிகளின் பெருக்கத்திற்கு உகந்தது.',
          culturalPrevention: [
            'பண்ணையைச் சுற்றி 3-4 வரிசைகளில் சோளம் அல்லது கம்பு பயிரிடுங்கள்.',
            'ஏக்கருக்கு 15-20 மஞ்சள் மற்றும் நீல ஒட்டும் பொறிகளை அமைக்கவும்.',
            'பூச்சிகளை விரட்ட வெள்ளி நிற மூடு பிளாஸ்டிக் (Silver mulch) பயன்படுத்தவும்.',
            'பாதிக்கப்பட்ட செடிகளைப் பிடுங்கி அழிக்கவும்.',
          ],
          organicTreatments: [
            'வேப்பெண்ணெய் (10,000 ppm) @ 3 மி.லி/லிட்டர் தெளிக்கவும்.',
            'பியூவேரியா பேசியானா @ 5 கிராம்/லிட்டர் மாலையில் தெளிக்கவும்.',
            'நனையும் கந்தகம் 80% WDG @ 3 கிராம்/லிட்டர் நீரில் தெளிக்கவும்.',
          ],
          chemicalTreatments: [
            'இலைப்பேனுக்கு: பிப்ரோனில் 5% SC @ 1.5 மி.லி அல்லது இமிடாக்ளோப்ரிட் @ 0.3 மி.லி/லிட்டர்.',
            'மைட்ஸ் தாக்குதலுக்கு: ஸ்பைரோமெசிஃபென் (Oberon) @ 1.0 மி.லி அல்லது டயாபென்தியூரான் @ 1.25 கிராம்/லிட்டர்.',
            'கூட்டுப் பூச்சிகளுக்கு: சயன்ட்ரானிலிப்ரோல் (Benevia) @ 1.7 மி.லி/லிட்டர்.',
          ],
          caution:
              'வைரஸ் செடியினுள் சென்றபின் மருந்துகளால் குணப்படுத்த முடியாது; பூச்சிகளைக் கட்டுப்படுத்துவதே தீர்வு.',
        ),
        'ml': DiseaseTranslation(
          title: 'ഇലച്ചുരുൾ രോഗം',
          overview:
              'ഇലകൾ മുകളിലേക്കോ താഴേക്കോ ചുരുണ്ട്, ചെടിയുടെ വളർച്ച മുരടിച്ച് ഉത്പാദനം കുറയുന്ന രോഗാവസ്ഥ.',
          symptoms: [
            'ഇലകൾ മുകളിലേക്ക് തോണി പോലെ ചുരുളുന്നു (ഇലപ്പേൻ അല്ലെങ്കിൽ വൈറസ്).',
            'ഇലകൾ താഴേക്ക് ചുരുണ്ട് കട്ടിയുള്ളതായി മാറുന്നു (മൈറ്റ്സ്).',
            'ചെടി മുരടിച്ച് വളർച്ച നിലയ്ക്കുന്നു.',
            'പൂക്കൾ കൊഴിയുകയും കായ്കൾ വികൃതമാവുകയും ചെയ്യുന്നു.',
          ],
          causes: [
            'വെള്ളീച്ചകൾ (Whitefly) വൈറസിനെ പരത്തുന്നു.',
            'ഇലപ്പേൻ, മഞ്ഞ ചിലന്തികൾ എന്നിവ നീരൂറ്റിക്കുടിക്കുന്നു.',
          ],
          favorableConditions:
              'ചൂടും വരണ്ടതുമായ കാലാവസ്ഥ (28°C–36°C) കീടങ്ങളുടെ പെരുപ്പത്തിന് അനുകൂലമാണ്.',
          culturalPrevention: [
            'തോട്ടത്തിന് ചുറ്റും ചോളം അതിർത്തി വിളയായി വളർത്തുക.',
            'മഞ്ഞ, നീല പശക്കെണികൾ (Sticky traps) സ്ഥാപിക്കുക.',
            'സിൽവർ മൾച്ചിംഗ് ഷീറ്റ് ഉപയോഗിക്കുക.',
            'രോഗം ബാധിച്ച ചെടികൾ നശിപ്പിക്കുക.',
          ],
          organicTreatments: [
            'വേപ്പെണ്ണ (10,000 ppm) @ 3 മില്ലി/ലിറ്റർ തളിക്കുക.',
            'ബ്യൂവേറിയ ബാസിയാന @ 5 ഗ്രാം/ലിറ്റർ വൈകുന്നേരം തളിക്കുക.',
            'ഗന്ധകം (Sulfur 80% WDG) @ 3 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
          ],
          chemicalTreatments: [
            'ഇലപ്പേനിന്: ഫിപ്രോനിൽ 5% SC @ 1.5 മില്ലി അല്ലെങ്കിൽ ഇമിഡാക്ലോപ്രിഡ് @ 0.3 മില്ലി/ലിറ്റർ.',
            'ചിലന്തിക്ക്: സ്പൈറോമെസിഫെൻ (Oberon) @ 1.0 മില്ലി അല്ലെങ്കിൽ ഡയാഫെന്തിയുറോൺ @ 1.25 ഗ്രാം/ലിറ്റർ.',
            'കൂട്ടുബാധയ്ക്ക്: സയൻട്രാനിലിപ്രോൾ (Benevia) @ 1.7 മില്ലി/ലിറ്റർ.',
          ],
          caution:
              'വൈറസ് രോഗത്തിന് നേരിട്ടുള്ള മരുന്നില്ല; രോഗം പരത്തുന്ന കീടങ്ങളെ നിയന്ത്രിക്കുകയാണ് പോംവഴി.',
        ),
        'hi': DiseaseTranslation(
          title: 'पत्ती मरोड़ रोग (लीफ कर्ल)',
          overview:
              'पत्तियों का ऊपर या नीचे की ओर मुड़ना, तने का छोटा होना और फल न लगना इस गंभीर सिंड्रोम की पहचान है।',
          symptoms: [
            'पत्तियों का नाव के आकार में ऊपर की ओर मुड़ना (थ्रिप्स या बेगोमोवायरस का लक्षण)।',
            'पत्तियों का नीचे की ओर मुड़ना और चमड़े जैसी खुरदरी बनावट (माइट्स का लक्षण)।',
            'पौधा बौना और झाड़ीनुमा हो जाता है।',
            'फूल झड़ जाते हैं और फल छोटे व विकृत हो जाते हैं।',
          ],
          causes: [
            'सफेद मक्खी (Bemisia tabaci) पत्ती मरोड़ वायरस को फैलाती है।',
            'थ्रिप्स (Scirtothrips dorsalis) और माइट्स पत्तियों से रस चूसते हैं।',
          ],
          favorableConditions:
              'गर्म और शुष्क मौसम (28°C–36°C) कीटों की संख्या में तीव्र वृद्धि करता है।',
          culturalPrevention: [
            'खेत के चारों ओर मक्का या ज्वार की 3-4 पंक्तियां अवरोधक फसल के रूप में लगाएं।',
            'प्रति एकड़ 15-20 पीले और नीले चिपचिपे ट्रैप लगाएं।',
            'कीटों को दूर रखने के लिए चांदी-काली रिफ्लेक्टिव प्लास्टिक मल्च का उपयोग करें।',
            'वायरस प्रभावित पौधों को तुरंत उखाड़कर नष्ट करें।',
          ],
          organicTreatments: [
            'नीम का तेल (10,000 ppm) @ 3 मिली/लीटर साबुन के घोल के साथ छिड़कें।',
            'ब्यूवेरिया बासियाना @ 5 ग्राम/लीटर देर शाम छिड़कें।',
            'माइट्स के नियंत्रण के लिए घुलनशील गंधक 80% WDG @ 3 ग्राम/लीटर छिड़कें।',
          ],
          chemicalTreatments: [
            'थ्रिप्स/सफेद मक्खी के लिए: फिप्रोनिल 5% SC @ 1.5 मिली/लीटर या इमिडाक्लोप्रिड 17.8% SL @ 0.3 मिली/लीटर।',
            'माइट्स के लिए: स्पाइरोमेसिफेन 22.9% SC (ओबेरॉन) @ 1.0 मिली/लीटर या डायफेन्थियूरोन 50% WP @ 1.25 ग्राम/लीटर।',
            'मिश्रित कीटों के लिए: सायनट्रानिलिप्रोल 10.26% OD (बेनेविया) @ 1.7 मिली/लीटर।',
          ],
          caution:
              'पौधे के अंदर वायरस जाने के बाद रसायनों से ठीक नहीं किया जा सकता; रोगवाहक कीटों को तुरंत नियंत्रित करें।',
        ),
      },
    ),

    'Nutrition_Deficiency': DiseaseInfo(
      id: 'Nutrition_Deficiency',
      title: 'Nutrient Deficiency',
      titleKn: 'ಪೋಷಕಾಂಶಗಳ ಕೊರತೆ',
      scientificName: 'Physiological Nutritional Imbalance',
      overview:
          'Non-pathogenic physiological disorders caused by inadequate uptake or imbalance of macro- or micronutrients, leading to chlorosis, poor vigor, and blossom-end rot.',
      overviewKn:
          'ಮಣ್ಣಿನಲ್ಲಿ ಅಥವಾ ಸಸ್ಯದಲ್ಲಿ ಮುಖ್ಯ ಮತ್ತು ಸೂಕ್ಷ್ಮ ಪೋಷಕಾಂಶಗಳ ಕೊರತೆಯಿಂದ ಎಲೆಗಳು ಹಳದಿಯಾಗುವುದು, ಬೆಳವಣಿಗೆ ಕುಂದುವುದು ಮತ್ತು ಹಣ್ಣು ಕೊಳೆಯುವುದು.',
      symptoms: [
        'Nitrogen (N) deficiency: Generalized yellowing (chlorosis) starting uniformly from older bottom leaves upwards.',
        'Magnesium (Mg) deficiency: Distinct interveinal chlorosis on older leaves (green veins, yellow leaf tissue).',
        'Iron (Fe) deficiency: Interveinal chlorosis beginning exclusively on youngest top leaves.',
        'Calcium (Ca) deficiency: Tip-burn on growing points and Blossom End Rot (black sunken base) on bell pepper fruits.',
        'Potassium (K) deficiency: Marginal scorching, browning and curling of older leaf edges.',
      ],
      symptomsKn: [
        'ಸಾರಜನಕ (N) ಕೊರತೆ: ಕೆಳಗಿನ ಹಳೆಯ ಎಲೆಗಳು ಸಂಪೂರ್ಣವಾಗಿ ಹಳದಿ ಬಣ್ಣಕ್ಕೆ ತಿರುಗುತ್ತವೆ.',
        'ಮೆಗ್ನೀಸಿಯಮ್ (Mg) ಕೊರತೆ: ಎಲೆಯ ನರಗಳು ಹಸಿರಾಗಿದ್ದು, ನರಗಳ ನಡುವಿನ ಭಾಗ ಹಳದಿಯಾಗುತ್ತದೆ.',
        'ಕಬ್ಬಿಣ (Fe) ಕೊರತೆ: ಹೊಸದಾಗಿ ಬರುವ ಮೇಲಿನ ಎಲೆಗಳು ಹಳದಿಯಾಗುತ್ತವೆ.',
        'ಕ್ಯಾಲ್ಸಿಯಂ (Ca) ಕೊರತೆ: ಹೊಸ ಚಿಗುರು ಒಣಗುವುದು ಮತ್ತು ಹಣ್ಣಿನ ತಳಭಾಗ ಕಪ್ಪಾಗಿ ಕೊಳೆಯುವುದು (Blossom End Rot).',
        'ಪೊಟ್ಯಾಶ್ (K) ಕೊರತೆ: ಎಲೆಗಳ ಅಂಚುಗಳು ಸುಟ್ಟಂತೆ ಕಂದು ಬಣ್ಣಕ್ಕೆ ತಿರುಗಿ ಮುರುಟಿಕೊಳ್ಳುತ್ತವೆ.',
      ],
      causes: [
        'Imbalanced soil pH (below 6.0 or above 7.5) binding nutrients in soil matrix.',
        'Erratic irrigation causing Calcium lockout.',
        'Depleted organic carbon content in soil.',
      ],
      causesKn: [
        'ಮಣ್ಣಿನ ಆಮ್ಲೀಯತೆ/ಕ್ಷಾರೀಯತೆ (pH) ಏರುಪೇರಾಗುವುದರಿಂದ ಬೇರುಗಳಿಗೆ ಪೋಷಕಾಂಶ ಸಿಗದಿರುವುದು.',
        'ಅಸಮರ್ಪಕ ನೀರಾವರಿಯಿಂದ ಕ್ಯಾಲ್ಸಿಯಂ ಹೀರಿಕೊಳ್ಳುವಿಕೆ ನಿಲ್ಲುವುದು.',
        'ಮಣ್ಣಿನಲ್ಲಿ ಸಾವಯವ ಇಂಗಾಲದ (Organic Carbon) ಕೊರತೆ.',
      ],
      favorableConditions:
          'Waterlogged soil, extreme drought, compacted root zones, or excessive unbalanced application of single fertilizers.',
      favorableConditionsKn:
          'ನೀರು ನಿಲ್ಲುವುದು, ತೀವ್ರ ಬರ, ಬೇರುಗಳಿಗೆ ಗಾಳಿ ಸಿಗದಿರುವುದು ಅಥವಾ ಅಸಮತೋಲಿತ ರಸಗೊಬ್ಬರ ಬಳಕೆ.',
      culturalPrevention: [
        'Conduct a comprehensive laboratory soil analysis before every planting season.',
        'Maintain soil pH within 6.2–6.8 by applying agricultural lime or gypsum accordingly.',
        'Incorporate 8–10 tons of well-decomposed Farm Yard Manure (FYM) or vermicompost per acre.',
        'Ensure steady, even soil moisture via automated drip fertigation.',
      ],
      culturalPreventionKn: [
        'ಬೆಳೆ ನಾಟಿ ಮಾಡುವ ಮೊದಲು ಕಡ್ಡಾಯವಾಗಿ ಮಣ್ಣು ಪರೀಕ್ಷೆ ಮಾಡಿಸಿ.',
        'ಮಣ್ಣಿನ pH ೬.೨ - ೬.೮ ಇರುವಂತೆ ನೋಡಿಕೊಳ್ಳಲು ಸುಣ್ಣ ಅಥವಾ ಜಿಪ್ಸಂ ಬಳಸಿ.',
        'ಎಕರೆಗೆ ೮-೧೦ ಟನ್ ಉತ್ತಮ ಕೊಟ್ಟಿಗೆ ಗೊಬ್ಬರ ಅಥವಾ ಎರೆಹುಳು ಗೊಬ್ಬರ ಬೆರೆಸಿ.',
        'ಹನಿ ನೀರಾವರಿ ಮೂಲಕ ಹದವಾದ ತೇವಾಂಶ ಕಾಪಾಡಿಕೊಳ್ಳಿ.',
      ],
      organicTreatments: [
        'Apply Panchagavya (3%) or Vermiwash (5%) foliar spray @ 30ml/L.',
        'Enrich root zone with mycorrhizal biofertilizers (VAM) @ 4kg/acre for enhanced phosphorus and micronutrient uptake.',
      ],
      organicTreatmentsKn: [
        'ಪಂಚಗವ್ಯ (೩%) ಅಥವಾ ಎರೆಹುಳು ದ್ರಾವಣ (Vermiwash) @ ೩೦ ಮಿ.ಲೀ/ಲೀಟರ್ ಸಿಂಪಡಿಸಿ.',
        'ಬೇರುಗಳ ಬಲವರ್ಧನೆಗೆ ಮತ್ತು ಪೋಷಕಾಂಶ ಹೀರಿಕೊಳ್ಳಲು ಮೈಕೋರೈಜಾ (VAM) @ ೪ ಕೆ.ಜಿ/ಎಕರೆಗೆ ನೀಡಿ.',
      ],
      chemicalTreatments: [
        'General Micronutrient spray: Multi-micronutrient mixture (Grade II) @ 2.5g/L water.',
        'For Calcium deficiency: Calcium Nitrate @ 5g/L foliar spray or Chelated Calcium @ 1.5g/L.',
        'For Magnesium deficiency: Magnesium Sulfate (Epsom salt) @ 5g/L foliar spray.',
        'For Potassium: 0:0:50 (Potassium Sulfate) @ 5g/L or 13:0:45 @ 5g/L spray.',
      ],
      chemicalTreatmentsKn: [
        'ಸಾಮಾನ್ಯ ಕೊರತೆಗೆ: ಗ್ರೇಡ್-೨ ಸೂಕ್ಷ್ಮ ಪೋಷಕಾಂಶಗಳ ಮಿಶ್ರಣ @ ೨.೫ ಗ್ರಾಂ/ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ ಸಿಂಪಡಿಸಿ.',
        'ಕ್ಯಾಲ್ಸಿಯಂ ಕೊರತೆಗೆ: ಕ್ಯಾಲ್ಸಿಯಂ ನೈಟ್ರೇಟ್ @ ೫ ಗ್ರಾಂ/ಲೀಟರ್ ಅಥವಾ ಚೀಲೇಟೆಡ್ ಕ್ಯಾಲ್ಸಿಯಂ @ ೧.೫ ಗ್ರಾಂ/ಲೀಟರ್.',
        'ಮೆಗ್ನೀಸಿಯಮ್ ಕೊರತೆಗೆ: ಮೆಗ್ನೀಸಿಯಮ್ ಸಲ್ಫೇಟ್ (ಎಪ್ಸಮ್ ಉಪ್ಪು) @ ೫ ಗ್ರಾಂ/ಲೀಟರ್ ಸಿಂಪಡಿಸಿ.',
        'ಪೊಟ್ಯಾಶ್ ಕೊರತೆಗೆ: ೦:೦:೫೦ ಅಥವಾ ೧೩:೦:೪೫ ಗೊಬ್ಬರವನ್ನು @ ೫ ಗ್ರಾಂ/ಲೀಟರ್ ಸಿಂಪಡಿಸಿ.',
      ],
      caution:
        'Do not mix Calcium Nitrate with Phosphorus or Sulfate fertilizers in the same tank to prevent chemical precipitation.',
      cautionKn:
        'ಕ್ಯಾಲ್ಸಿಯಂ ನೈಟ್ರೇಟ್ ಅನ್ನು ರಂಜಕ ಅಥವಾ ಸಲ್ಫೇಟ್ ಗೊಬ್ಬರಗಳ ಜೊತೆ ಒಂದೇ ಟ್ಯಾಂಕಿನಲ್ಲಿ ಬೆರೆಸಬೇಡಿ (ಔಷಧ ಒಡೆಯುತ್ತದೆ).',
      translations: {
        'te': DiseaseTranslation(
          title: 'పోషకాల లోపం',
          overview:
              'నేలలో లేదా మొక్కలో స్థూల మరియు సూక్ష్మ పోషకాల లోపం వల్ల ఆకులు పసుపు రంగులోకి మారడం, పెరుగుదల ఆగడం మరియు కాయ కుళ్ళు ఏర్పడటం.',
          symptoms: [
            'నత్రజని (N) లోపం: క్రింది పాత ఆకులు సమానంగా పసుపు రంగులోకి మారడం.',
            'మెగ్నీషియం (Mg) లోపం: పాత ఆకుల ఈనెలు ఆకుపచ్చగా ఉండి, నడుమ భాగం పసుపుగా మారడం.',
            'ఇనుము (Fe) లోపం: లేత పై ఆకులు పసుపు రంగులోకి మారడం.',
            'కాల్షియం (Ca) లోపం: కొత్త చిగుళ్ళు మాడిపోవడం, కాయల అడుగుభాగం నల్లగా కుళ్ళడం (Blossom End Rot).',
            'పొటాషియం (K) లోపం: ఆకుల అంచులు కాలినట్లుగా గోధుమ రంగులోకి మారడం.',
          ],
          causes: [
            'నేల pH అసమతుల్యత (6.0 కంటే తక్కువ లేదా 7.5 కంటే ఎక్కువ) వల్ల పోషకాలు అందకపోవడం.',
            'అసమాన నీటిపారుదల వల్ల కాల్షియం గ్రహించలేకపోవడం.',
            'నేలలో సేంద్రీయ కర్బనం లోపించడం.',
          ],
          favorableConditions:
              'నీరు నిలబడటం, తీవ్రమైన కరువు లేదా అసమతుల్య ఎరువుల వాడకం.',
          culturalPrevention: [
            'పంట నాటే ముందు తప్పనిసరిగా నేల పరీక్ష చేయించండి.',
            'నేల pH 6.2–6.8 ఉండేలా సున్నం లేదా జిప్సం వాడండి.',
            'ఎకరానికి 8-10 టన్నుల పశువుల ఎరువు లేదా వర్మీకంపోస్ట్ వేయండి.',
            'డ్రిప్ ద్వారా తగినంత తేమను నిరంతరం కాపాడండి.',
          ],
          organicTreatments: [
            'పంచగవ్య (3%) లేదా వర్మివాష్ @ 30 మి.లీ/లీటరు పిచికారీ చేయండి.',
            'వేర్లు బలపడటానికి మైకోరైజా (VAM) @ 4 కిలోలు/ఎకరానికి ఇవ్వండి.',
          ],
          chemicalTreatments: [
            'సాధారణ లోపానికి: గ్రేడ్-II సూక్ష్మ పోషకాల మిశ్రమం @ 2.5 గ్రా/లీటరు.',
            'కాల్షియం లోపానికి: కాల్షియం నైట్రేట్ @ 5 గ్రా/లీటరు లేదా చీలేటెడ్ కాల్షియం @ 1.5 గ్రా/లీటరు.',
            'మెగ్నీషియం లోపానికి: మెగ్నీషియం సల్ఫేట్ (ఎప్సమ్ సాల్ట్) @ 5 గ్రా/లీటరు.',
            'పొటాషియం లోపానికి: 0:0:50 లేదా 13:0:45 ఎరువును @ 5 గ్రా/లీటరు పిచికారీ చేయండి.',
          ],
          caution:
              'కాల్షియం నైట్రేట్‌ను భాస్వరం లేదా సల్ఫేట్ ఎరువులతో ఒకే ట్యాంకులో కలపవద్దు (అవక్షేపం ఏర్పడుతుంది).',
        ),
        'ta': DiseaseTranslation(
          title: 'ஊட்டச்சத்து குறைபாடு',
          overview:
              'மண்ணில் அல்லது செடியில் முதன்மை மற்றும் நுண்ணூட்டச்சத்துக்களின் பற்றாக்குறையால் இலைகள் மஞ்சளாதல் மற்றும் பழம் அழுகும் குறைபாடு.',
          symptoms: [
            'நைட்ரஜன் குறைபாடு: கீழ் இலைகள் சீராக மஞ்சள் நிறமாக மாறுதல்.',
            'மெக்னீசியம் குறைபாடு: நரம்புகள் பச்சையாகவும், இடைப்பட்ட பகுதிகள் மஞ்சளாகவும் மாறுதல்.',
            'இரும்பு குறைபாடு: இளம் மேல் இலைகள் மஞ்சளாதல்.',
            'கால்சியம் குறைபாடு: காய்களின் அடிப்பகுதி கருப்பாக அழுகுதல் (Blossom End Rot).',
            'பொட்டாசியம் குறைபாடு: இலை விளிம்புகள் தீய்ந்தது போல் பழுப்பு நிறமாக மாறுதல்.',
          ],
          causes: [
            'மண் கார அமிலத்தன்மை (pH) சீரற்றதாக இருத்தல்.',
            'சீரற்ற நீர்ப்பாசனத்தால் சத்துக்கள் கிரகிக்கப்படாமல் போதல்.',
          ],
          favorableConditions:
              'தேங்கி நிற்கும் நீர், கடுமையான வறட்சி அல்லது சமநிலையற்ற உர பயன்பாடு.',
          culturalPrevention: [
            'பயிரிடுவதற்கு முன் மண் பரிசோதனை செய்யுங்கள்.',
            'மண் pH 6.2–6.8 ஆக இருக்க சுண்ணாம்பு அல்லது ஜிப்சம் இடுங்கள்.',
            'ஏக்கருக்கு 8-10 டன் மக்கிய தொழுவுரம் இடவும்.',
            'சொட்டு நீர்ப்பாசனம் மூலம் சீரான ஈரப்பதத்தைப் பராமரிக்கவும்.',
          ],
          organicTreatments: [
            'பஞ்சகவ்யா (3%) அல்லது மண்புழு வடித்த நீர் @ 30 மி.லி/லிட்டர் தெளிக்கவும்.',
            'வேர் வளர்ச்சிக்கு மைக்கோரைசா @ 4 கிலோ/ஏக்கர் இடவும்.',
          ],
          chemicalTreatments: [
            'நுண்ணூட்டக் கலவை @ 2.5 கிராம்/லிட்டர் நீரில் தெளிக்கவும்.',
            'கால்சியம் குறைபாட்டிற்கு: கால்சியம் நைட்ரேட் @ 5 கிராம்/லிட்டர்.',
            'மெக்னீசியம் குறைபாட்டிற்கு: மெக்னீசியம் சல்பேட் @ 5 கிராம்/லிட்டர் தெளிக்கவும்.',
            'பொட்டாஷ் சத்திற்கு: 0:0:50 அல்லது 13:0:45 உரம் @ 5 கிராம்/லிட்டர் தெளிக்கவும்.',
          ],
          caution:
              'கால்சியம் நைட்ரேட்டை பாஸ்பரஸ் அல்லது சல்பேட் உரங்களுடன் ஒன்றாகக் கலக்க வேண்டாம்.',
        ),
        'ml': DiseaseTranslation(
          title: 'പോഷകക്കുറവ്',
          overview:
              'പ്രധാന-സൂക്ഷ്മ മൂലകങ്ങളുടെ കുറവ് മൂലം ഇലകൾ മഞ്ഞളിക്കുകയും വളർച്ച കുറയുകയും കായ്കൾ ചീയുകയും ചെയ്യുന്ന അവസ്ഥ.',
          symptoms: [
            'നൈട്രജൻ കുറവ്: പഴയ താഴത്തെ ഇലകൾ പൂർണ്ണമായും മഞ്ഞളിക്കുന്നു.',
            'മഗ്നീഷ്യം കുറവ്: ഇലയുടെ ഞരമ്പുകൾ പച്ചയായും ഇടയിലുള്ള ഭാഗം മഞ്ഞയായും മാറുന്നു.',
            'ഇരുമ്പ് കുറവ്: പുതിയ ഇളം ഇലകൾ മഞ്ഞനിറമാകുന്നു.',
            'കാൽസ്യം കുറവ്: കായ്കളുടെ അഗ്രഭാഗം കറുത്ത് ചീയുന്നു (Blossom End Rot).',
            'പൊട്ടാസ്യം കുറവ്: ഇലയുടെ അരികുകൾ കരിഞ്ഞതുപോലെ തവിട്ടുനിറമാകുന്നു.',
          ],
          causes: [
            'മണ്ണിന്റെ അമ്ല-ക്ഷാര നിലയിലെ (pH) വ്യതിയാനങ്ങൾ.',
            'ക്രമരഹിതമായ നന മൂലം പോഷകങ്ങൾ വലിച്ചെടുക്കാൻ കഴിയാത്ത അവസ്ഥ.',
          ],
          favorableConditions:
              'വെള്ളക്കെട്ട്, കഠിനമായ വരൾച്ച, അസന്തുലിതമായ രാസവള പ്രയോഗം.',
          culturalPrevention: [
            'വിളയിറക്കുന്നതിന് മുൻപ് മണ്ണുപരിശോധന നടത്തുക.',
            'മണ്ണിന്റെ pH 6.2–6.8 ആക്കാൻ കുമ്മായമോ ജിപ്സമോ ചേർക്കുക.',
            'ഏക്കറിന് 8-10 ടൺ ചാണകവളമോ കമ്പോസ്റ്റോ ചേർക്കുക.',
            'തുള്ളിനനയിലൂടെ കൃത്യമായ ഈർപ്പം നിലനിർത്തുക.',
          ],
          organicTreatments: [
            'പഞ്ചഗവ്യം (3%) അല്ലെങ്കിൽ വെർമിവാഷ് @ 30 മില്ലി/ലിറ്റർ തളിക്കുക.',
            'മൈക്കോറൈസ @ 4 കി.ഗ്രാം/ഏക്കർ നൽകുക.',
          ],
          chemicalTreatments: [
            'സൂക്ഷ്മ മൂലക മിശ്രിതം @ 2.5 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
            'കാൽസ്യം കുറവിന്: കാൽസ്യം നൈട്രേറ്റ് @ 5 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
            'മഗ്നീഷ്യം കുറവിന്: മഗ്നീഷ്യം സൾഫേറ്റ് (എപ്സം സാൾട്ട്) @ 5 ഗ്രാം/ലിറ്റർ.',
            'പൊട്ടാഷിന്: 0:0:50 അല്ലെങ്കിൽ 13:0:45 വളം @ 5 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
          ],
          caution:
              'കാൽസ്യം നൈട്രേറ്റ് ഫോസ്ഫറസ് അല്ലെങ്കിൽ സൾഫേറ്റ് വളങ്ങളുമായി ചേർക്കരുത്.',
        ),
        'hi': DiseaseTranslation(
          title: 'पोषक तत्वों की कमी',
          overview:
              'मुख्य और सूक्ष्म पोषक तत्वों की कमी से होने वाला विकार, जिससे पत्तियां पीली पड़ जाती हैं, वृद्धि रुक जाती है और फल सड़ने लगते हैं।',
          symptoms: [
            'नाइट्रोजन (N) की कमी: निचली पुरानी पत्तियों का एक समान पीला पड़ना।',
            'मैग्नीशियम (Mg) की कमी: पुरानी पत्तियों की नसें हरी और बीच का भाग पीला होना।',
            'आयरन (Fe) की कमी: नई ऊपरी पत्तियों का पीला पड़ना।',
            'कैल्शियम (Ca) की कमी: पत्तियों के छोर जलना और फल का निचला हिस्सा काला होकर सड़ना (Blossom End Rot)।',
            'पोटेशियम (K) की कमी: पत्ती के किनारों का झुलसना और मुड़ना।',
          ],
          causes: [
            'मिट्टी का असंतुलित पीएच (6.0 से कम या 7.5 से अधिक) पोषक तत्वों को बांध देता है।',
            'अनियमित सिंचाई से कैल्शियम का अवशोषण रुकना।',
            'मिट्टी में जैविक कार्बन की कमी।',
          ],
          favorableConditions:
              'जलभराव, अत्यधिक सूखा, या किसी एक उर्वरक का असंतुलित प्रयोग।',
          culturalPrevention: [
            'फसल बोने से पहले मिट्टी की जांच अवश्य करवाएं।',
            'मिट्टी का पीएच 6.2–6.8 रखने के लिए चूना या जिप्सम का प्रयोग करें।',
            'प्रति एकड़ 8-10 टन अच्छी सड़ी गोबर की खाद या केंचुआ खाद मिलाएं।',
            'ड्रिप द्वारा मिट्टी में एक समान नमी बनाए रखें।',
          ],
          organicTreatments: [
            'पंचगव्य (3%) या वर्मीवॉश (5%) @ 30 मिली/लीटर का छिड़काव करें।',
            'जड़ों के विकास के लिए माइकोराइजा (VAM) @ 4 किग्रा/एकड़ दें।',
          ],
          chemicalTreatments: [
            'सामान्य कमी के लिए: सूक्ष्म पोषक तत्व मिश्रण (ग्रेड II) @ 2.5 ग्राम/लीटर पानी।',
            'कैल्शियम की कमी: कैल्शियम नाइट्रेट @ 5 ग्राम/लीटर या चिलेटेड कैल्शियम @ 1.5 ग्राम/लीटर।',
            'मैग्नीशियम की कमी: मैग्नीशियम सल्फेट (एप्सम साल्ट) @ 5 ग्राम/लीटर।',
            'पोटेशियम के लिए: 0:0:50 या 13:0:45 @ 5 ग्राम/लीटर का छिड़काव करें।',
          ],
          caution:
              'कैल्शियम नाइट्रेट को फास्फोरस या सल्फेट उर्वरकों के साथ एक ही टैंक में न मिलाएं (घोल फट जाता है)।',
        ),
      },
    ),

    'Powdery_Mildew': DiseaseInfo(
      id: 'Powdery_Mildew',
      title: 'Powdery Mildew',
      titleKn: 'ಬೂದಿ ರೋಗ (ಶಿಲೀಂಧ್ರ ರೋಗ)',
      scientificName: 'Leveillula taurica (Oidiopsis taurica)',
      overview:
          'A pervasive endophytic fungal disease producing white powdery fungal growth predominantly on leaf undersides with yellowish patches on upper surfaces.',
      overviewKn:
          'ಕ್ಯಾಪ್ಸಿಕಂ ಎಲೆಯ ಕೆಳಭಾಗದಲ್ಲಿ ಬಿಳಿ ಬೂದಿಯಂತಹ ಶಿಲೀಂಧ್ರ ಮತ್ತು ಮೇಲ್ಭಾಗದಲ್ಲಿ ಹಳದಿ ಕಲೆಗಳನ್ನು ಉಂಟುಮಾಡುವ ರೋಗ. ಎಲೆಗಳು ಸುರುಟಿಕೊಂಡು ಉದುರುತ್ತವೆ.',
      symptoms: [
        'White talcum-powder-like patches on the abaxial (under) surface of leaves.',
        'Bright yellow (chlorotic) irregular blotches on the upper leaf surface directly opposite powdery patches.',
        'Leaves curl upwards exposing white sporulation to airflow.',
        'Premature senescence and extensive defoliation, severely reducing fruit size.',
      ],
      symptomsKn: [
        'ಎಲೆಯ ಕೆಳಭಾಗದಲ್ಲಿ ಬಿಳಿ ಬಣ್ಣದ ಬೂದಿಯಂತಹ ಶಿಲೀಂಧ್ರದ ಬೆಳವಣಿಗೆ.',
        'ಎಲೆಯ ಮೇಲ್ಭಾಗದಲ್ಲಿ ಹಳದಿ ಬಣ್ಣದ ಕಲೆಗಳು ಕಾಣಿಸಿಕೊಳ್ಳುವುದು.',
        'ಎಲೆಯ ಅಂಚುಗಳು ಮೇಲ್ಮುಖವಾಗಿ ಸುರುಟಿಕೊಳ್ಳುವುದು.',
        'ಎಲೆಗಳು ಪೂರ್ತಿ ಉದುರಿ ಗಿಡ ಬೋಳಾಗುವುದು ಮತ್ತು ಇಳುವರಿ ಕುಸಿಯುವುದು.',
      ],
      causes: [
        'Fungus Leveillula taurica penetrating deep into mesophyll tissue (endophytic habit).',
        'Windblown airborne conidia travelling across large field distances.',
        'Can survive in low relative humidity unlike most foliar fungi.',
      ],
      causesKn: [
        'ಲೆವೆಯಿಲ್ಲುಲಾ ಟೌರಿಕಾ ಎಂಬ ಶಿಲೀಂಧ್ರ ಎಲೆಯ ಜೀವಕೋಶಗಳ ಒಳಹೊಕ್ಕು ಬೆಳೆಯುತ್ತದೆ.',
        'ಗಾಳಿಯ ಮೂಲಕ ಶಿಲೀಂಧ್ರದ ಕಣಗಳು ಬಹು ದೂರದವರೆಗೂ ಸುಲಭವಾಗಿ ಹರಡುತ್ತವೆ.',
        'ಕಡಿಮೆ ತೇವಾಂಶವಿರುವ ಒಣ ಹವೆಯಲ್ಲೂ ಈ ಶಿಲೀಂಧ್ರ ಬದುಕಬಲ್ಲದು.',
      ],
      favorableConditions:
          'Warm days (25°C–32°C) followed by high humidity at night; prevalent under shade-net and polyhouse microclimates.',
      favorableConditionsKn:
          'ಬೆಚ್ಚಗಿನ ದಿನಗಳು (೨೫°C - ೩೨°C), ರಾತ್ರಿಯ ಹೆಚ್ಚಿನ ಆರ್ದ್ರತೆ. ಪಾಲಿಹೌಸ್ ಮತ್ತು ನೆಟ್‌ಹೌಸ್‌ಗಳಲ್ಲಿ ಈ ರೋಗ ಅತಿ ಹೆಚ್ಚು.',
      culturalPrevention: [
        'Avoid excessive dense crop canopy; prune lower side-shoots to improve air movement.',
        'Avoid heavy late-season applications of pure nitrogenous fertilizers.',
        'Scout underside of older and mid-canopy leaves twice weekly.',
        'Sanitize greenhouse vents and remove alternative weed hosts.',
      ],
      culturalPreventionKn: [
        'ತೋಟದಲ್ಲಿ ಗಾಳಿ ಬೆಳಕು ಚೆನ್ನಾಗಿರುವಂತೆ ಕೆಳಗಿನ ಬದಿಯ ರೆಂಬೆಗಳನ್ನು ಕತ್ತರಿಸಿ (Pruning).',
        'ಅತಿಯಾಗಿ ಯೂರಿಯಾ ಗೊಬ್ಬರ ಬಳಸುವುದನ್ನು ತಪ್ಪಿಸಿ.',
        'ವಾರಕ್ಕೆ ಎರಡು ಬಾರಿ ಎಲೆಗಳ ಅಡಿಯಲ್ಲಿ ಬಿಳಿ ಬೂದಿ ಕಾಣಿಸಿಕೊಂಡಿದೆಯೇ ಎಂದು ಪರಿಶೀಲಿಸಿ.',
        'ಪಾಲಿಹೌಸ್ ಅಥವಾ ನೆಟ್‌ಹೌಸ್ ಕಿಟಕಿಗಳು ಮತ್ತು ಗಾಳಿಯ ಸಂಚಾರವನ್ನು ಸ್ವಚ್ಛವಾಗಿಡಿ.',
      ],
      organicTreatments: [
        'Wettable Sulfur 80% WDG @ 3g/L of water applied thoroughly under leaf surface.',
        'Spray Ampelomyces quisqualis bio-fungicide or Bacillus subtilis @ 5g/L water.',
        'Potassium bicarbonate @ 3g/L + botanical oil (0.5ml/L) as eco-friendly eradicant.',
      ],
      organicTreatmentsKn: [
        'ಕರಗುವ ಗಂಧಕ (Wettable Sulfur 80% WDG) @ ೩ ಗ್ರಾಂ/ಲೀಟರ್ ಎಲೆಯ ಕೆಳಭಾಗಕ್ಕೆ ತಾಗುವಂತೆ ಸಿಂಪಡಿಸಿ.',
        'ಬ್ಯಾಸಿಲಸ್ ಸಬ್ಟಿಲಿಸ್ (Bacillus subtilis) ಜೈವಿಕ ಶಿಲೀಂಧ್ರನಾಶಕ @ ೫ ಗ್ರಾಂ/ಲೀಟರ್ ಸಿಂಪಡಿಸಿ.',
        'ಪೊಟ್ಯಾಸಿಯಮ್ ಬೈಕಾರ್ಬನೇಟ್ @ ೩ ಗ್ರಾಂ/ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ ಸಿಂಪಡಿಸಿ.',
      ],
      chemicalTreatments: [
        'Penconazole 10% EC (Topas) @ 0.5ml/L or Difenoconazole 25% EC (Score) @ 0.5ml/L water.',
        'Hexaconazole 5% SC (Contaf) @ 1.5ml/L or Myclobutanil 10% WP @ 1g/L water.',
        'For severe outbreak: Kresoxim-methyl 44.3% SC @ 1.0ml/L or Tebuconazole 25.9% EC @ 1.0ml/L.',
      ],
      chemicalTreatmentsKn: [
        'ಪೆನ್‌ಕೊನಜೋಲ್ (Topas) @ ೦.೫ ಮಿ.ಲೀ/ಲೀ ಅಥವಾ ಡೈಫೆನೊಕೊನಜೋಲ್ (Score) @ ೦.೫ ಮಿ.ಲೀ/ಲೀಟರ್ ನೀರಿಗೆ.',
        'ಹೆಕ್ಸಾಕೊನಜೋಲ್ (Contaf 5% SC) @ ೧.೫ ಮಿ.ಲೀ/ಲೀಟರ್ ನೀರಿಗೆ ಬೆರೆಸಿ ಸಿಂಪಡಿಸಿ.',
        'ತೀವ್ರ ಹಾನಿಗೆ: ಕ್ರೆಸೋಕ್ಸಿಮ್ ಮಿಥೈಲ್ @ ೧.೦ ಮಿ.ಲೀ/ಲೀ ಅಥವಾ ಟೆಬುಕೊನಜೋಲ್ @ ೧.೦ ಮಿ.ಲೀ/ಲೀಟರ್ ಸಿಂಪಡಿಸಿ.',
      ],
      caution:
        'Do not apply sulfur-based sprays when temperatures exceed 35°C, or within 14 days of an oil spray, to avoid severe leaf burning.',
      cautionKn:
        'ತಾಪಮಾನ ೩೫°C ಗಿಂತ ಹೆಚ್ಚಿದ್ದಾಗ ಅಥವಾ ಎಣ್ಣೆ ಔಷಧಿ ಸಿಂಪಡಿಸಿದ ೧೪ ದಿನಗಳ ಒಳಗೆ ಗಂಧಕವನ್ನು ಸಿಂಪಡಿಸಬೇಡಿ (ಎಲೆ ಸುಡುತ್ತದೆ).',
      translations: {
        'te': DiseaseTranslation(
          title: 'బూడిద తెగులు',
          overview:
              'ఆకుల అడుగున తెల్లటి పౌడర్ లాంటి శిలీంధ్రం, పైభాగంలో పసుపు మచ్చలు ఏర్పరిచే వ్యాధి. దీనివల్ల ఆకులు ముడుచుకుని రాలిపోతాయి.',
          symptoms: [
            'ఆకుల అడుగు భాగంలో తెల్లటి టాల్కమ్ పౌడర్ వంటి పొర ఏర్పడటం.',
            'ఆకుల పైభాగంలో పసుపు రంగు మచ్చలు కనిపించడం.',
            'ఆకుల అంచులు పైకి ముడుచుకోవడం.',
            'ఆకులు రాలిపోయి కాయల పరిమాణం మరియు నాణ్యత తగ్గడం.',
          ],
          causes: [
            'లెవెయిలులా టౌరికా అనే శిలీంధ్రం ఆకు కణజాలం లోపలికి చొచ్చుకుపోతుంది.',
            'గాలి ద్వారా శిలీంధ్ర బీజాలు సుదూర ప్రాంతాలకు వ్యాపిస్తాయి.',
            'తక్కువ తేమ ఉన్న పొడి వాతావరణంలో కూడా జీవించగలదు.',
          ],
          favorableConditions:
              'పగటిపూట వెచ్చదనం (25°C–32°C), రాత్రిపూట తేమ. పాలీహౌస్‌లలో ఈ తెగులు ఎక్కువగా వ్యాపిస్తుంది.',
          culturalPrevention: [
            'తోటలో గాలి వెలుతురు బాగా ప్రసరించేలా క్రింది కొమ్మలను కత్తిరించండి.',
            'అధిక నత్రజని ఎరువుల వాడకాన్ని తగ్గించండి.',
            'ఆకుల అడుగుభాగాన్ని క్రమం తప్పకుండా తనిఖీ చేయండి.',
            'పాలీహౌస్ కిటికీలు మరియు వెంటిలేషన్‌ను శుభ్రంగా ఉంచండి.',
          ],
          organicTreatments: [
            'నీటిలో కరిగే గంధకం 80% WDG @ 3 గ్రా/లీటరు ఆకుల అడుగున బాగా తడిసేలా పిచికారీ చేయండి.',
            'బాసిల్లస్ సబ్టిలిస్ @ 5 గ్రా/లీటరు పిచికారీ చేయండి.',
            'పొటాషియం బైకార్బోనేట్ @ 3 గ్రా/లీటరు నీటిలో కలిపి పిచికారీ చేయండి.',
          ],
          chemicalTreatments: [
            'పెన్‌కోనాజోల్ (Topas) @ 0.5 మి.లీ లేదా డైఫెనోకోనాజోల్ (Score) @ 0.5 మి.లీ/లీటరు.',
            'హెక్సాకోనాజోల్ 5% SC (Contaf) @ 1.5 మి.లీ/లీటరు పిచికారీ చేయండి.',
            'తీవ్రమైన తెగులుకు: టెబుకోనాజోల్ 25.9% EC @ 1.0 మి.లీ/లీటరు.',
          ],
          caution:
              'ఉష్ణోగ్రత 35°C దాటినప్పుడు లేదా నూనె మందులు కొట్టిన 14 రోజులలోపు గంధకం వాడవద్దు (ఆకులు మాడిపోతాయి).',
        ),
        'ta': DiseaseTranslation(
          title: 'சாம்பல் நோய்',
          overview:
              'இலைகளின் அடியில் வெள்ளை சாம்பல் போன்ற படலத்தையும், மேல் பகுதியில் மஞ்சள் புள்ளிகளையும் ஏற்படுத்தும் பூஞ்சை நோய். இலைகள் காய்ந்து உதிரும்.',
          symptoms: [
            'இலையின் அடிப்பகுதியில் வெள்ளை நிற சாம்பல் போன்ற பூஞ்சை வளர்ச்சி.',
            'இலையின் மேல் பகுதியில் மஞ்சள் நிற திட்டுகள் தோன்றுதல்.',
            'இலை விளிம்புகள் மேல்நோக்கி சுருளுதல்.',
            'இலைகள் உதிர்ந்து காய் உற்பத்தி குறைதல்.',
          ],
          causes: [
            'லெவெல்லுலா பூஞ்சை இலை செல்களுக்குள் வளர்கிறது.',
            'காற்று மூலம் பூஞ்சை வித்துக்கள் எளிதாகப் பரவுகின்றன.',
          ],
          favorableConditions:
              'வெப்பமான பகல் (25°C–32°C), இரவில் அதிக ஈரப்பதம். பாலிஹவுஸ்களில் அதிகம் காணப்படுகிறது.',
          culturalPrevention: [
            'செடிகளுக்குள் நல்ல காற்றோட்டம் இருக்க கீழ் கிளைகளை கவாத்து செய்யவும்.',
            'அதிகப்படியான தழைச்சத்து உரங்களைத் தவிர்க்கவும்.',
            'இலைகளின் அடிப்பகுதியை வாரமிருமுறை பரிசோதிக்கவும்.',
          ],
          organicTreatments: [
            'நனையும் கந்தகம் 80% WDG @ 3 கிராம்/லிட்டர் இலைகளின் அடியில் படுமாறு தெளிக்கவும்.',
            'பேசில்லஸ் சப்டிலிஸ் @ 5 கிராம்/லிட்டர் தெளிக்கவும்.',
            'பொட்டாசியம் பைகார்பனேட் @ 3 கிராம்/லிட்டர் தெளிக்கவும்.',
          ],
          chemicalTreatments: [
            'பென்கோனசோல் (Topas) @ 0.5 மி.லி அல்லது டைபினோகோனசோல் (Score) @ 0.5 மி.லி/லிட்டர்.',
            'ஹெக்சாகோனசோல் 5% SC @ 1.5 மி.லி/லிட்டர் நீரில் தெளிக்கவும்.',
            'தீவிர தாக்குதலுக்கு: டெபுகோனசோல் @ 1.0 மி.லி/லிட்டர் தெளிக்கவும்.',
          ],
          caution:
              'வெப்பநிலை 35°C மேல் இருக்கும் போதோ அல்லது எண்ணெய் தெளித்த 14 நாட்களுக்குள்ளோ கந்தகம் பயன்படுத்த வேண்டாம்.',
        ),
        'ml': DiseaseTranslation(
          title: 'ചാരപ്പൂപ്പ് രോഗം (പൊടിപ്പൂപ്പ്)',
          overview:
              'ഇലകളുടെ അടിയിൽ വെളുത്ത പൊടി പോലെയുള്ള വളർച്ചയും മുകൾഭാഗത്ത് മഞ്ഞപ്പാടുകളും ഉണ്ടാക്കുന്ന രോഗം. ഇലകൾ കൊഴിഞ്ഞുപോകുന്നു.',
          symptoms: [
            'ഇലകളുടെ അടിവശത്ത് വെളുത്ത പൊടി പോലെയുള്ള കുമിൾ ബാധ.',
            'ഇലയുടെ മുകൾവശത്ത് മഞ്ഞനിറത്തിലുള്ള പാടുകൾ.',
            'ഇലകളുടെ അരികുകൾ മുകളിലേക്ക് ചുരുളുന്നു.',
            'ഇലകൾ കൊഴിഞ്ഞ് വിളവ് കുറയുന്നു.',
          ],
          causes: [
            'ലെവില്ലുല ടൗറിക്ക എന്ന കുമിൾ ചെടിയുടെ കോശങ്ങളിൽ വളരുന്നു.',
            'കാറ്റിലൂടെ കുമിൾ കണങ്ങൾ വേഗത്തിൽ വ്യാപിക്കുന്നു.',
          ],
          favorableConditions:
              'ചൂടുള്ള പകലും (25°C–32°C) തണുപ്പുള്ള രാത്രിയും. പോളിഹൗസുകളിൽ രോഗസാധ്യത കൂടുതൽ.',
          culturalPrevention: [
            'കാറ്റും വെളിച്ചവും കിട്ടാൻ താഴത്തെ ശാഖകൾ കോതി ഒതുക്കുക.',
            'അമിതമായി യൂറിയ നൽകുന്നത് ഒഴിവാക്കുക.',
            'ഇലകളുടെ അടിഭാഗം പതിവായി പരിശോധിക്കുക.',
          ],
          organicTreatments: [
            'നനയ്ക്കാവുന്ന ഗന്ധകം (Sulfur 80% WDG) @ 3 ഗ്രാം/ലിറ്റർ ഇലയുടെ അടിയിൽ തളിക്കുക.',
            'ബാസിലസ് സബ്റ്റിലിസ് @ 5 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
            'പൊട്ടാസ്യം ബൈകാർബണേറ്റ് @ 3 ഗ്രാം/ലിറ്റർ തളിക്കുക.',
          ],
          chemicalTreatments: [
            'പെൻകോണസോൾ (Topas) @ 0.5 മില്ലി അല്ലെങ്കിൽ ഡൈഫെനൊകൊണസോൾ (Score) @ 0.5 മില്ലി/ലിറ്റർ.',
            'ഹെക്സാകൊണസോൾ 5% SC @ 1.5 മില്ലി/ലിറ്റർ തളിക്കുക.',
            'കഠിനമായ ബാധയ്ക്ക്: ടെബുകോണസോൾ @ 1.0 മില്ലി/ലിറ്റർ തളിക്കുക.',
          ],
          caution:
              'താപനില 35°C ന് മുകളിലാകുമ്പോഴോ എണ്ണ തളിച്ച് 14 ദിവസത്തിനകമോ ഗന്ധകം പ്രയോഗിക്കരുത്.',
        ),
        'hi': DiseaseTranslation(
          title: 'चूर्णिल आसिता (पाउडरी मिल्ड्यू)',
          overview:
              'पत्तियों की निचली सतह पर सफेद चूर्ण जैसी फफूंद और ऊपरी सतह पर पीले धब्बे पैदा करने वाला अंतःपरजीवी रोग। पत्तियां मुड़कर गिर जाती हैं।',
          symptoms: [
            'पत्तियों की निचली सतह पर टेलकम पाउडर जैसे सफेद धब्बे।',
            'पाउडर वाले धब्बों के ठीक सामने पत्ती की ऊपरी सतह पर चमकीले पीले धब्बे।',
            'पत्तियां ऊपर की ओर मुड़ जाती हैं।',
            'पत्तियां समय से पहले गिर जाती हैं जिससे फल का आकार बहुत छोटा रह जाता है।',
          ],
          causes: [
            'लेवेइलुला टौरिका फफूंद पत्ती के ऊतकों के अंदर गहराई तक प्रवेश करती है।',
            'हवा से उड़ने वाले बीजाणु लंबी दूरी तय करके फैलते हैं।',
            'अधिकांश फफूंदों के विपरीत यह कम आर्द्रता में भी जीवित रह सकती है।',
          ],
          favorableConditions:
              'गर्म दिन (25°C–32°C) और रात में अधिक नमी; पॉलीहाउस और नेट-हाउस में अधिक प्रकोप।',
          culturalPrevention: [
            'घनी फसल से बचें; हवा के आवागमन के लिए निचली शाखाओं की छंटाई करें।',
            'फसल के अंतिम चरण में अधिक नाइट्रोजन उर्वरक के उपयोग से बचें।',
            'सप्ताह में दो बार पत्तियों के नीचे सफेद पाउडर की जांच करें।',
          ],
          organicTreatments: [
            'घुलनशील गंधक (वेटेबल सल्फर 80% WDG) @ 3 ग्राम/लीटर पत्तियों के नीचे अच्छी तरह छिड़कें।',
            'बैसिलस सबटिलिस जैव-कवकनाशी @ 5 ग्राम/लीटर पानी में छिड़कें।',
            'पोटेशियम बाइकार्बोनेट @ 3 ग्राम/लीटर पानी में मिलाकर छिड़कें।',
          ],
          chemicalTreatments: [
            'पेनकोनाज़ोल 10% EC (टोपास) @ 0.5 मिली/लीटर या डिफेनोकोनाज़ोल 25% EC (स्कोर) @ 0.5 मिली/लीटर।',
            'हेक्साकोनाज़ोल 5% SC (कॉन्टाफ) @ 1.5 मिली/लीटर पानी में छिड़कें।',
            'गंभीर प्रकोप के लिए: टेबुकोनाज़ोल 25.9% EC @ 1.0 मिली/लीटर छिड़कें।',
          ],
          caution:
              'तापमान 35°C से अधिक होने पर या तेल छिड़काव के 14 दिनों के भीतर सल्फर का छिड़काव न करें (पत्तियां जल सकती हैं)।',
        ),
      },
    ),
  };

  static DiseaseInfo fromLabel(String label) {
    if (all.containsKey(label)) {
      return all[label]!;
    }

    final key = label.replaceAll(' ', '_');
    if (all.containsKey(key)) {
      return all[key]!;
    }

    return DiseaseInfo(
      id: label,
      title: label.replaceAll('_', ' '),
      titleKn: label.replaceAll('_', ' '),
      scientificName: 'Capsicum condition',
      overview: 'Analysis record for capsicum condition.',
      overviewKn: 'ಕ್ಯಾಪ್ಸಿಕಂ ಸ್ಥಿತಿಯ ವಿಶ್ಲೇಷಣೆ ದಾಖಲೆ.',
      symptoms: const ['Observe foliage carefully for irregular patches or curling.'],
      symptomsKn: const ['ಎಲೆಗಳ ಮೇಲೆ ಯಾವುದೇ ಚುಕ್ಕೆ ಅಥವಾ ಮುದುಡುವಿಕೆ ಇದೆಯೇ ಗಮನಿಸಿ.'],
      causes: const ['Biological or environmental factor.'],
      causesKn: const ['ಜೈವಿಕ ಅಥವಾ ಹವಾಮಾನದ ಪ್ರಭಾವ.'],
      favorableConditions: 'Field conditions.',
      favorableConditionsKn: 'ತೋಟದ ಸಾಮಾನ್ಯ ವಾತಾವರಣ.',
      culturalPrevention: const ['Follow standard field sanitation practices.'],
      culturalPreventionKn: const ['ಸಾಮಾನ್ಯ ತೋಟದ ನೈರ್ಮಲ್ಯ ಕಾಪಾಡಿಕೊಳ್ಳಿ.'],
      organicTreatments: const ['Apply neem-based formulations preventively.'],
      organicTreatmentsKn: const ['ಮುನ್ನೆಚ್ಚರಿಕೆಯಾಗಿ ಬೇವಿನ ದ್ರಾವಣ ಸಿಂಪಡಿಸಿ.'],
      chemicalTreatments: const ['Consult local agricultural extension center.'],
      chemicalTreatmentsKn: const ['ಸ್ಥಳೀಯ ಕೃಷಿ ಅಧಿಕಾರಿಯ ಸಲಹೆ ಪಡೆಯಿರಿ.'],
      caution: 'Confirm diagnosis with local agronomic expert before treatment.',
      cautionKn: 'ಚಿಕಿತ್ಸೆ ನೀಡುವ ಮುನ್ನ ಕೃಷಿ ತಜ್ಞರ ದೃಢೀಕರಣ ಪಡೆಯಿರಿ.',
    );
  }
}
