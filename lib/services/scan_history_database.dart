import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/scan_record.dart';

class FarmerProfile {
  final String farmerName;
  final String farmName;
  final String location;
  final double acreage;
  final int cropAgeWeeks;
  final String preferredLanguage;

  const FarmerProfile({
    this.farmerName = 'Farmer',
    this.farmName = 'Farmer Farm',
    this.location = 'Mysuru, Karnataka',
    this.acreage = 2.5,
    this.cropAgeWeeks = 6,
    this.preferredLanguage = 'en',
  });

  factory FarmerProfile.fromMap(Map<String, Object?> map) {
    return FarmerProfile(
      farmerName: (map['farmer_name'] as String?) ?? 'Farmer',
      farmName: (map['farm_name'] as String?) ?? 'Farmer Farm',
      location: (map['location'] as String?) ?? 'Mysuru, Karnataka',
      acreage: ((map['acreage'] as num?) ?? 2.5).toDouble(),
      cropAgeWeeks: (map['crop_age_weeks'] as int?) ?? 6,
      preferredLanguage: (map['preferred_language'] as String?) ?? 'en',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': 1,
      'farmer_name': farmerName,
      'farm_name': farmName,
      'location': location,
      'acreage': acreage,
      'crop_age_weeks': cropAgeWeeks,
      'preferred_language': preferredLanguage,
    };
  }
}

class CropReminder {
  final int id;
  final String title;
  final String description;
  final String scheduledDate;
  final bool isCompleted;

  const CropReminder({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledDate,
    required this.isCompleted,
  });

  factory CropReminder.fromMap(Map<String, Object?> map) {
    return CropReminder(
      id: map['id'] as int,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      scheduledDate: map['scheduled_date'] as String,
      isCompleted: (map['is_completed'] as int) == 1,
    );
  }
}

class ScanHistoryDatabase {
  ScanHistoryDatabase._();

  static final ScanHistoryDatabase instance = ScanHistoryDatabase._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databaseFolder = await getDatabasesPath();
    final databasePath = p.join(
      databaseFolder,
      'capsicare_history.db',
    );

    _database = await openDatabase(
      databasePath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE scans (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            label TEXT NOT NULL,
            score REAL NOT NULL,
            scanned_at INTEGER NOT NULL,
            image BLOB NOT NULL,
            heatmap BLOB,
            confidence_tier TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE farmer_profile (
            id INTEGER PRIMARY KEY,
            farmer_name TEXT,
            farm_name TEXT,
            location TEXT,
            acreage REAL,
            crop_age_weeks INTEGER,
            preferred_language TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE crop_reminders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            scheduled_date TEXT NOT NULL,
            is_completed INTEGER NOT NULL DEFAULT 0
          )
        ''');

        // Seed default profile
        await db.insert('farmer_profile', const FarmerProfile().toMap());

        // Seed initial inspection reminders
        await db.insert('crop_reminders', {
          'title': 'Weekly foliar scouting',
          'description': 'Inspect underside of bottom leaves for Cercospora & Thrips',
          'scheduled_date': 'Every Monday',
          'is_completed': 0,
        });
        await db.insert('crop_reminders', {
          'title': 'Preventive Neem spray',
          'description': 'Apply Neem oil 1500ppm @ 3ml/L late evening',
          'scheduled_date': 'Every 15 days',
          'is_completed': 0,
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          try {
            await db.execute('ALTER TABLE scans ADD COLUMN heatmap BLOB');
            await db.execute('ALTER TABLE scans ADD COLUMN confidence_tier TEXT');
          } catch (_) {}

          await db.execute('''
            CREATE TABLE IF NOT EXISTS farmer_profile (
              id INTEGER PRIMARY KEY,
              farmer_name TEXT,
              farm_name TEXT,
              location TEXT,
              acreage REAL,
              crop_age_weeks INTEGER,
              preferred_language TEXT
            )
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS crop_reminders (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              description TEXT,
              scheduled_date TEXT NOT NULL,
              is_completed INTEGER NOT NULL DEFAULT 0
            )
          ''');

          final profiles = await db.query('farmer_profile');
          if (profiles.isEmpty) {
            await db.insert('farmer_profile', const FarmerProfile().toMap());
          }
        }
      },
    );

    return _database!;
  }

  Uint8List _compressImage(Uint8List imageBytes, int maxSide, int quality) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) return imageBytes;

    final scale = math.min(1.0, maxSide / math.max(decoded.width, decoded.height));
    final resized = img.copyResize(
      decoded,
      width: math.max(1, (decoded.width * scale).round()),
      height: math.max(1, (decoded.height * scale).round()),
      interpolation: img.Interpolation.linear,
    );

    return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
  }

  Future<int> saveScan({
    required String label,
    required double score,
    required Uint8List imageBytes,
    Uint8List? heatmapBytes,
    String confidenceTier = 'high',
  }) async {
    final compressedImage = _compressImage(imageBytes, 480, 75);
    Uint8List? compressedHeatmap;
    if (heatmapBytes != null) {
      compressedHeatmap = _compressImage(heatmapBytes, 480, 75);
    }

    final db = await database;

    return db.insert('scans', {
      'label': label,
      'score': score,
      'scanned_at': DateTime.now().millisecondsSinceEpoch,
      'image': compressedImage,
      'heatmap': compressedHeatmap,
      'confidence_tier': confidenceTier,
    });
  }

  Future<List<ScanRecord>> getScans({
    String? searchQuery,
    String? filterLabel,
    String sortBy = 'newest',
  }) async {
    final db = await database;

    String? whereClause;
    List<Object?> whereArgs = [];

    if (filterLabel != null && filterLabel != 'All') {
      if (filterLabel == 'Healthy') {
        whereClause = 'label = ?';
        whereArgs.add('Healthy');
      } else if (filterLabel == 'Diseased') {
        whereClause = 'label != ?';
        whereArgs.add('Healthy');
      } else {
        whereClause = 'label = ?';
        whereArgs.add(filterLabel);
      }
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final queryStr = '%${searchQuery.trim()}%';
      if (whereClause != null) {
        whereClause += ' AND label LIKE ?';
      } else {
        whereClause = 'label LIKE ?';
      }
      whereArgs.add(queryStr);
    }

    String orderBy;
    switch (sortBy) {
      case 'oldest':
        orderBy = 'scanned_at ASC';
        break;
      case 'score':
        orderBy = 'score DESC';
        break;
      case 'newest':
      default:
        orderBy = 'scanned_at DESC';
    }

    final rows = await db.query(
      'scans',
      where: whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: orderBy,
    );

    return rows.map((row) => ScanRecord.fromMap(row)).toList();
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final db = await database;
    final scans = await db.query('scans');

    final total = scans.length;
    int healthy = 0;
    int diseased = 0;
    final Map<String, int> counts = {};

    for (final s in scans) {
      final label = s['label'] as String;
      if (label == 'Healthy') {
        healthy++;
      } else {
        diseased++;
      }
      counts[label] = (counts[label] ?? 0) + 1;
    }

    String mostFrequent = 'None';
    int maxCount = 0;
    counts.forEach((k, v) {
      if (k != 'Healthy' && v > maxCount) {
        maxCount = v;
        mostFrequent = k;
      }
    });

    return {
      'total': total,
      'healthy': healthy,
      'diseased': diseased,
      'healthRate': total > 0 ? (healthy / total) * 100 : 100.0,
      'mostFrequent': mostFrequent,
      'distribution': counts,
    };
  }

  Future<FarmerProfile> getProfile() async {
    final db = await database;
    final rows = await db.query('farmer_profile', limit: 1);
    if (rows.isNotEmpty) {
      return FarmerProfile.fromMap(rows.first);
    }
    return const FarmerProfile();
  }

  Future<void> saveProfile(FarmerProfile profile) async {
    final db = await database;
    await db.insert(
      'farmer_profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<CropReminder>> getReminders() async {
    final db = await database;
    final rows = await db.query('crop_reminders', orderBy: 'id ASC');
    return rows.map((r) => CropReminder.fromMap(r)).toList();
  }

  Future<void> addReminder(String title, String description, String scheduledDate) async {
    final db = await database;
    await db.insert('crop_reminders', {
      'title': title,
      'description': description,
      'scheduled_date': scheduledDate,
      'is_completed': 0,
    });
  }

  Future<void> toggleReminder(int id, bool isCompleted) async {
    final db = await database;
    await db.update(
      'crop_reminders',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteReminder(int id) async {
    final db = await database;
    await db.delete('crop_reminders', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteScan(int id) async {
    final db = await database;
    return db.delete(
      'scans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateScanHeatmap(int id, Uint8List heatmapBytes) async {
    final db = await database;
    final compressedHeatmap = _compressImage(heatmapBytes, 480, 75);
    await db.update(
      'scans',
      {'heatmap': compressedHeatmap},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> clearHistory() async {
    final db = await database;
    return db.delete('scans');
  }
}
