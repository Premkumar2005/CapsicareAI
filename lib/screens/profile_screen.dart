import 'package:material_ui/material_ui.dart';

import '../services/localization_service.dart';
import '../services/scan_history_database.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final LocalizationService _loc = LocalizationService.instance;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _farmerNameController;
  late TextEditingController _farmNameController;
  late TextEditingController _locationController;
  late TextEditingController _acreageController;
  late TextEditingController _cropAgeController;

  bool _isLoading = true;
  List<CropReminder> _reminders = [];

  @override
  void initState() {
    super.initState();
    _farmerNameController = TextEditingController();
    _farmNameController = TextEditingController();
    _locationController = TextEditingController();
    _acreageController = TextEditingController();
    _cropAgeController = TextEditingController();

    _loadData();
    _loc.currentLocale.addListener(_onLocaleChanged);
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadData() async {
    final profile = await ScanHistoryDatabase.instance.getProfile();
    final reminders = await ScanHistoryDatabase.instance.getReminders();

    if (mounted) {
      setState(() {
        _farmerNameController.text = profile.farmerName;
        _farmNameController.text = profile.farmName;
        _locationController.text = profile.location;
        _acreageController.text = profile.acreage.toString();
        _cropAgeController.text = profile.cropAgeWeeks.toString();
        _reminders = reminders;
        _isLoading = false;
      });
    }
  }

  Future<void> _onLanguageChanged(String newLang) async {
    _loc.setLocale(newLang);
    try {
      final current = await ScanHistoryDatabase.instance.getProfile();
      final updated = FarmerProfile(
        farmerName: _farmerNameController.text.trim().isNotEmpty
            ? _farmerNameController.text.trim()
            : current.farmerName,
        farmName: _farmNameController.text.trim().isNotEmpty
            ? _farmNameController.text.trim()
            : current.farmName,
        location: _locationController.text.trim().isNotEmpty
            ? _locationController.text.trim()
            : current.location,
        acreage: double.tryParse(_acreageController.text.trim()) ?? current.acreage,
        cropAgeWeeks: int.tryParse(_cropAgeController.text.trim()) ?? current.cropAgeWeeks,
        preferredLanguage: newLang,
      );
      await ScanHistoryDatabase.instance.saveProfile(updated);
    } catch (_) {}
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final profile = FarmerProfile(
      farmerName: _farmerNameController.text.trim(),
      farmName: _farmNameController.text.trim(),
      location: _locationController.text.trim(),
      acreage: double.tryParse(_acreageController.text.trim()) ?? 2.5,
      cropAgeWeeks: int.tryParse(_cropAgeController.text.trim()) ?? 6,
      preferredLanguage: _loc.currentLocale.value,
    );

    await ScanHistoryDatabase.instance.saveProfile(profile);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF237A45),
          content: Text(_loc.tr('profile_saved')),
        ),
      );
    }
  }

  Future<void> _addReminderDialog() async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final dateController = TextEditingController(text: 'Next inspection');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_loc.tr('add_reminder')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Task title'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Notes / Chemical name'),
            ),
            TextField(
              controller: dateController,
              decoration: const InputDecoration(labelText: 'Schedule / Date'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_loc.tr('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              if (titleController.text.trim().isNotEmpty) {
                await ScanHistoryDatabase.instance.addReminder(
                  titleController.text.trim(),
                  descController.text.trim(),
                  dateController.text.trim(),
                );
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (mounted) {
                  _loadData();
                }
              }
            },
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF237A45)),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _loc.currentLocale.removeListener(_onLocaleChanged);
    _farmerNameController.dispose();
    _farmNameController.dispose();
    _locationController.dispose();
    _acreageController.dispose();
    _cropAgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF237A45)),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _loc.tr('profile_title'),
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF194D31),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _loc.tr('profile_subtitle'),
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),

            const SizedBox(height: 20),

            // Language Selector Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.language, color: Color(0xFF237A45), size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _loc.tr('language_setting'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF237A45).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF237A45).withValues(alpha: 0.25),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: LocalizationService.supportedLanguages.containsKey(_loc.currentLocale.value)
                            ? _loc.currentLocale.value
                            : 'en',
                        icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF194D31)),
                        style: const TextStyle(
                          color: Color(0xFF194D31),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        onChanged: (String? val) {
                          if (val != null) {
                            _onLanguageChanged(val);
                          }
                        },
                        items: LocalizationService.supportedLanguages.entries.map((e) {
                          return DropdownMenuItem<String>(
                            value: e.key,
                            child: Text(e.value),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Farm Details Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person_pin_circle_outlined,
                          color: Color(0xFF237A45), size: 22),
                      const SizedBox(width: 8),
                      Text(
                        _loc.tr('farmer_profile'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF194D31),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _farmerNameController,
                    decoration: InputDecoration(
                      labelText: _loc.tr('farmer_name'),
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _farmNameController,
                    decoration: InputDecoration(
                      labelText: _loc.tr('farm_name'),
                      prefixIcon: const Icon(Icons.agriculture_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _locationController,
                    decoration: InputDecoration(
                      labelText: _loc.tr('farm_location'),
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _acreageController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: _loc.tr('acreage'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _cropAgeController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: '${_loc.tr('crop_age')} (${_loc.tr('weeks')})',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saveProfile,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(_loc.tr('save_profile')),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF237A45),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Crop Monitoring Reminders Card
            Row(
              children: [
                Expanded(
                  child: Text(
                    _loc.tr('reminders_title'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF194D31),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  onPressed: _addReminderDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(_loc.tr('add_reminder_btn')),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF237A45),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            for (final rem in _reminders)
              Card(
                elevation: 0,
                color: rem.isCompleted ? Colors.grey.shade100 : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: Checkbox(
                    value: rem.isCompleted,
                    activeColor: const Color(0xFF237A45),
                    onChanged: (val) async {
                      await ScanHistoryDatabase.instance.toggleReminder(rem.id, val ?? false);
                      _loadData();
                    },
                  ),
                  title: Text(
                    rem.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: rem.isCompleted ? TextDecoration.lineThrough : null,
                      color: rem.isCompleted ? Colors.black45 : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    '${rem.description} • ${rem.scheduledDate}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.black45),
                    onPressed: () async {
                      await ScanHistoryDatabase.instance.deleteReminder(rem.id);
                      _loadData();
                    },
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // App About / System Architecture Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFE1F0E3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF237A45),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.eco, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _loc.tr('app_title'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF194D31),
                            ),
                          ),
                          Text(
                            _loc.tr('app_version'),
                            style: const TextStyle(fontSize: 11, color: Colors.black54),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _loc.tr('offline_desc'),
                    style: const TextStyle(fontSize: 12, height: 1.5, color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _loc.tr('developed_for'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF237A45),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
