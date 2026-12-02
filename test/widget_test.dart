import 'package:flutter_test/flutter_test.dart';
import 'package:capsicare_ai/data/disease_info.dart';
import 'package:capsicare_ai/services/localization_service.dart';
import 'package:capsicare_ai/services/scan_history_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalizationService Tests', () {
    final loc = LocalizationService.instance;

    test('All 6 languages are supported', () {
      expect(LocalizationService.supportedLanguages.length, 6);
      expect(LocalizationService.supportedLanguages.containsKey('en'), isTrue);
      expect(LocalizationService.supportedLanguages.containsKey('kn'), isTrue);
      expect(LocalizationService.supportedLanguages.containsKey('te'), isTrue);
      expect(LocalizationService.supportedLanguages.containsKey('ta'), isTrue);
      expect(LocalizationService.supportedLanguages.containsKey('ml'), isTrue);
      expect(LocalizationService.supportedLanguages.containsKey('hi'), isTrue);
    });

    test('Translations return non-empty strings across all supported locales', () {
      const testKey = 'app_title';
      for (final code in LocalizationService.supportedLanguages.keys) {
        loc.setLocale(code);
        final val = loc.tr(testKey);
        expect(val.isNotEmpty, isTrue, reason: 'Key $testKey missing for $code');
      }
      loc.setLocale('en'); // Reset to English
    });

    test('Unsupported locale falls back to English', () {
      loc.setLocale('fr');
      expect(loc.currentLocale.value, 'en');
    });
  });

  group('DiseaseInfo Agronomic Dossier Tests', () {
    test('Exactly 6 disease classes exist', () {
      expect(DiseaseInfo.all.length, 6);
    });

    test('Healthy foliage recommends NO synthetic chemicals', () {
      final healthy = DiseaseInfo.fromLabel('Healthy');
      expect(healthy.chemicalTreatments.first.contains('No chemical'), isTrue);
      expect(healthy.organicTreatments.isNotEmpty, isTrue);
    });

    test('All diseases provide localized titles and treatments in 6 languages', () {
      final languages = ['en', 'kn', 'te', 'ta', 'ml', 'hi'];
      for (final disease in DiseaseInfo.all.values) {
        for (final lang in languages) {
          final title = disease.getLocalizedTitle(lang);
          expect(title.isNotEmpty, isTrue);
          final symptoms = disease.getLocalizedSymptoms(lang);
          expect(symptoms.isNotEmpty, isTrue);
          final prevention = disease.getLocalizedPrevention(lang);
          expect(prevention.isNotEmpty, isTrue);
        }
      }
    });
  });

  group('Model Serialization Tests', () {
    test('FarmerProfile fromMap and toMap roundtrip', () {
      const original = FarmerProfile(
        farmerName: 'Ramesh',
        farmName: 'Green Farm',
        location: 'Belagavi, Karnataka',
        acreage: 3.5,
        cropAgeWeeks: 8,
        preferredLanguage: 'kn',
      );

      final map = original.toMap();
      final restored = FarmerProfile.fromMap(map);

      expect(restored.farmerName, 'Ramesh');
      expect(restored.farmName, 'Green Farm');
      expect(restored.location, 'Belagavi, Karnataka');
      expect(restored.acreage, 3.5);
      expect(restored.cropAgeWeeks, 8);
      expect(restored.preferredLanguage, 'kn');
    });

    test('CropReminder fromMap works correctly', () {
      final reminder = CropReminder.fromMap({
        'id': 101,
        'title': 'Neem Spray',
        'description': 'Evening spray',
        'scheduled_date': 'Every 10 days',
        'is_completed': 1,
      });

      expect(reminder.id, 101);
      expect(reminder.title, 'Neem Spray');
      expect(reminder.isCompleted, isTrue);
    });
  });
}
