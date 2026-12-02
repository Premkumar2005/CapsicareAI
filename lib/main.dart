import 'package:material_ui/material_ui.dart';

import 'data/disease_info.dart';
import 'models/scan_record.dart';
import 'screens/leaf_scan_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/scan_history_screen.dart';
import 'services/localization_service.dart';
import 'services/scan_history_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final profile = await ScanHistoryDatabase.instance.getProfile();
    if (profile.preferredLanguage.isNotEmpty) {
      LocalizationService.instance.setLocale(profile.preferredLanguage);
    }
  } catch (_) {}
  runApp(const CapsiCareApp());
}

class CapsiCareApp extends StatelessWidget {
  const CapsiCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LocalizationService.instance.currentLocale,
      builder: (context, locale, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CapsiCare AI',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF237A45)),
            scaffoldBackgroundColor: const Color(0xFFF5F8F3),
            fontFamily: 'Roboto',
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  final LocalizationService _loc = LocalizationService.instance;

  @override
  void initState() {
    super.initState();
    _loc.currentLocale.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    _loc.currentLocale.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  void setTab(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onNavigateTab: setTab),
      const LeafScanScreen(),
      const ScanHistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: screens[selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: setTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: _loc.tr('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.document_scanner_outlined),
            selectedIcon: const Icon(Icons.document_scanner),
            label: _loc.tr('nav_scan'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: _loc.tr('nav_history'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: _loc.tr('nav_profile'),
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  final void Function(int) onNavigateTab;

  const DashboardScreen({required this.onNavigateTab, super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final LocalizationService _loc = LocalizationService.instance;
  Map<String, dynamic> _stats = {
    'total': 0,
    'healthy': 0,
    'diseased': 0,
    'healthRate': 100.0,
    'mostFrequent': 'None',
    'distribution': <String, int>{},
  };
  List<ScanRecord> _recentScans = [];
  FarmerProfile _profile = const FarmerProfile();

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final stats = await ScanHistoryDatabase.instance.getDashboardStats();
    final scans = await ScanHistoryDatabase.instance.getScans();
    final profile = await ScanHistoryDatabase.instance.getProfile();

    if (mounted) {
      setState(() {
        _stats = stats;
        _recentScans = scans.take(4).toList();
        _profile = profile;
      });
    }
  }

  void _showDiseaseGuideSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.88,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.menu_book_outlined, color: Color(0xFF237A45)),
                  const SizedBox(width: 10),
                  Text(
                    _loc.tr('disease_guide'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF194D31),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: DiseaseInfo.all.values.map((d) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: ExpansionTile(
                      shape: const Border(),
                      title: Text(
                        d.getLocalizedTitle(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      subtitle: Text(
                        d.scientificName,
                        style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Text(
                          d.getLocalizedOverview(),
                          style: const TextStyle(fontSize: 12.5, height: 1.4),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _loc.tr('symptoms_title'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Color(0xFF237A45),
                          ),
                        ),
                        for (final s in d.getLocalizedSymptoms().take(3))
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text('• $s', style: const TextStyle(fontSize: 11.5)),
                          ),
                        const SizedBox(height: 10),
                        Text(
                          _loc.tr('chemical_treatment'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Color(0xFF6A1B9A),
                          ),
                        ),
                        for (final c in d.getLocalizedChemical().take(2))
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text('• $c', style: const TextStyle(fontSize: 11.5)),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKn = _loc.isKannada;

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top App Bar / Greeting
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1F0E3),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.eco, color: Color(0xFF237A45), size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _loc.tr('app_title'),
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF194D31),
                        ),
                      ),
                      Text(
                        '${_profile.farmName} • ${_profile.location}',
                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: isKn ? 'Switch to English' : 'ಕನ್ನಡಕ್ಕೆ ಬದಲಿಸಿ',
                  onPressed: () {
                    _loc.toggleLocale();
                  },
                  icon: Text(
                    isKn ? 'EN' : 'ಕನ್ನಡ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFF194D31),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Welcome Greeting
            Text(
              '${_loc.tr('hello_farmer')} ${_profile.farmerName}',
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              _loc.tr('greeting_subtitle'),
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),

            const SizedBox(height: 20),

            // Main Scan Call-To-Action Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF216B3E), Color(0xFF39965A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF237A45).withValues(alpha: 0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.energy_savings_leaf,
                    color: Colors.white,
                    size: 36,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _loc.tr('quick_scan'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _loc.tr('quick_scan_desc'),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => widget.onNavigateTab(1),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF216B3E),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.camera_alt),
                    label: Text(
                      _loc.tr('quick_scan'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Farm Health Statistics Overview
            Text(
              _loc.tr('stats_title'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF194D31),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: _loc.tr('total_scans'),
                    value: '${_stats['total']}',
                    icon: Icons.document_scanner,
                    color: const Color(0xFF237A45),
                    bg: const Color(0xFFE1F0E3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    title: _loc.tr('healthy_leaves'),
                    value: '${_stats['healthy']}',
                    icon: Icons.check_circle_outline,
                    color: Colors.green.shade800,
                    bg: Colors.green.shade50,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    title: _loc.tr('diseased_leaves'),
                    value: '${_stats['diseased']}',
                    icon: Icons.coronavirus_outlined,
                    color: Colors.orange.shade800,
                    bg: Colors.orange.shade50,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Disease Distribution Breakdown (if any scans exist)
            if (_stats['total'] > 0) ...[
              Text(
                _loc.tr('disease_distribution'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF194D31),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: (_stats['distribution'] as Map<String, int>)
                      .entries
                      .map((entry) {
                    final percent = (entry.value / (_stats['total'] as int));
                    final isH = entry.key == 'Healthy';
                    final dObj = DiseaseInfo.fromLabel(entry.key);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  dObj.getLocalizedTitle(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${entry.value} (${(percent * 100).toStringAsFixed(0)}%)',
                                style: const TextStyle(fontSize: 11, color: Colors.black54),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: percent,
                              minHeight: 6,
                              backgroundColor: Colors.grey.shade100,
                              color: isH ? const Color(0xFF237A45) : Colors.orange.shade700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Quick Access Navigation Cards
            Text(
              _loc.tr('quick_access'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF194D31),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _DashboardActionCard(
                    icon: Icons.biotech_outlined,
                    title: _loc.tr('disease_guide'),
                    subtitle: _loc.tr('disease_guide_desc'),
                    color: const Color(0xFFE5F1E6),
                    onTap: _showDiseaseGuideSheet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DashboardActionCard(
                    icon: Icons.document_scanner_outlined,
                    title: _loc.tr('quick_scan'),
                    subtitle: _loc.tr('select_photo_prompt'),
                    color: const Color(0xFFFFF3CD),
                    onTap: () => widget.onNavigateTab(1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _DashboardActionCard(
                    icon: Icons.history,
                    title: _loc.tr('scan_history'),
                    subtitle: _loc.tr('scan_history_desc'),
                    color: const Color(0xFFE8EFF8),
                    onTap: () => widget.onNavigateTab(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DashboardActionCard(
                    icon: Icons.person_outline,
                    title: _loc.tr('farmer_profile'),
                    subtitle: _loc.tr('farmer_profile_desc'),
                    color: const Color(0xFFE1F0E3),
                    onTap: () => widget.onNavigateTab(3),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // Recent Scans Activity
            if (_recentScans.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _loc.tr('recent_scans'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF194D31),
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onNavigateTab(2),
                    child: Text(
                      _loc.tr('view_all'),
                      style: const TextStyle(color: Color(0xFF237A45)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              for (final scan in _recentScans)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        scan.imageBytes,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      DiseaseInfo.fromLabel(scan.label).getLocalizedTitle(),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: Text(
                      '${(scan.score * 100).toStringAsFixed(1)}% ${_loc.tr('model_score')}',
                      style: const TextStyle(color: Color(0xFF237A45), fontSize: 11),
                    ),
                    trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.black38),
                    onTap: () => widget.onNavigateTab(2),
                  ),
                ),
              const SizedBox(height: 16),
            ],

            // 100% Offline AI Detection Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.offline_bolt_outlined, color: Color(0xFF237A45), size: 30),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _loc.tr('offline_status'),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _loc.tr('offline_desc'),
                          style: const TextStyle(color: Colors.black54, fontSize: 11),
                        ),
                      ],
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

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color bg;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: bg,
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(fontSize: 10, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _DashboardActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DashboardActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: color,
              child: Icon(icon, color: const Color(0xFF237A45), size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.black54, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}
