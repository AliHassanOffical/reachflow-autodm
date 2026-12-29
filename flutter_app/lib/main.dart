import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/brand_ui.dart';
import 'widgets/splash_overlay.dart';

const String apiUrl = 'http://localhost:4000';

void main() {
  runApp(const ReachFlowApp());
}

enum AppThemeMode { light, dark, ocean }

class ReachFlowApp extends StatefulWidget {
  const ReachFlowApp({super.key});

  @override
  State<ReachFlowApp> createState() => _ReachFlowAppState();
}

class _ReachFlowAppState extends State<ReachFlowApp> {
  AppThemeMode _themeMode = AppThemeMode.light;

  ThemeData _applyUnifiedButtonTheme(ThemeData base) {
    final cs = base.colorScheme;
    final poppinsFamily = GoogleFonts.poppins().fontFamily;
    GoogleFonts.inter();
    GoogleFonts.jetBrainsMono();
    final pillShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
    );
    return base.copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          shape: pillShape,
          elevation: 0,
          textStyle: TextStyle(
            fontFamily: poppinsFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.primary,
          backgroundColor: cs.primary.withValues(alpha: 0.08),
          side: BorderSide(color: cs.primary.withValues(alpha: 0.35), width: 1.1),
          shape: pillShape,
          textStyle: TextStyle(
            fontFamily: poppinsFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          shape: pillShape,
          textStyle: TextStyle(
            fontFamily: poppinsFamily,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: pillShape,
        side: BorderSide(color: cs.primary.withValues(alpha: 0.18)),
        selectedColor: cs.primary,
        backgroundColor: cs.primary.withValues(alpha: 0.08),
      ),
    );
  }

  ThemeData _buildTheme(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return _applyUnifiedButtonTheme(ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          fontFamily: GoogleFonts.poppins().fontFamily,
          scaffoldBackgroundColor: const Color(0xFFFAFAFC),
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF5551FF), // Subtle Light-Neon Indigo
            onPrimary: Color(0xFFFFFFFF),
            primaryContainer: Color(0xFF7A77FF),
            secondary: Color(0xFFFF6B35),
            surface: Color(0xFFFFFFFF),
            onSurface: Color(0xFF181826),
            surfaceContainerLow: Color(0xFFF3F3FB),
            surfaceContainerLowest: Color(0xFFFFFFFF),
            outlineVariant: Color(0xFFE4E4F0),
            onSurfaceVariant: Color(0xFF555568),
          ),
        ));
      case AppThemeMode.dark:
        return _applyUnifiedButtonTheme(ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          fontFamily: GoogleFonts.poppins().fontFamily,
          scaffoldBackgroundColor: const Color(0xFF111414),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF5EF2C3), // Soft Light-Neon Mint
            onPrimary: Color(0xFF003827),
            secondary: Color(0xFFFFB599),
            surface: Color(0xFF1D2020),
            onSurface: Color(0xFFE1E3E2),
            surfaceContainerLow: Color(0xFF191C1C),
            surfaceContainerLowest: Color(0xFF1D2020),
            outlineVariant: Color(0xFF3E4943),
            onSurfaceVariant: Color(0xFFBDC9C1),
          ),
        ));
      case AppThemeMode.ocean:
        return _applyUnifiedButtonTheme(ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          fontFamily: GoogleFonts.poppins().fontFamily,
          scaffoldBackgroundColor: const Color(0xFFF0F9FF),
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF00A8FF), // Soft Light-Neon Cyan
            onPrimary: Color(0xFFFFFFFF),
            secondary: Color(0xFFFF6B35),
            surface: Color(0xFFFFFFFF),
            onSurface: Color(0xFF0F172A),
            surfaceContainerLow: Color(0xFFE0F2FE),
            surfaceContainerLowest: Color(0xFFFFFFFF),
            outlineVariant: Color(0xFFBAE6FD),
            onSurfaceVariant: Color(0xFF475569),
          ),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReachFlow — Home',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(_themeMode),
      home: HomeScreen(
        themeMode: _themeMode,
        onThemeChanged: (m) => setState(() => _themeMode = m),
      ),
    );
  }
}

class SocialAccount {
  final String id;
  final String name;
  final Color color;
  bool connected;
  bool autoDmEnabled;
  String handle;
  String token;

  SocialAccount({
    required this.id,
    required this.name,
    required this.color,
    this.connected = false,
    this.autoDmEnabled = true,
    this.handle = '',
    this.token = '',
  });
}

class AutomationItem {
  final String id;
  final String title;
  final String type;
  final String? thumbAsset;
  final String trigger;
  final List<String> tags;
  final String date;
  final List<String> platforms;
  final String views;
  final String likes;
  final String comments;
  final String shares;
  final String dmsSent;
  final String dmsSeen;
  final String followers;

  const AutomationItem({
    required this.id,
    required this.title,
    required this.type,
    this.thumbAsset,
    required this.trigger,
    required this.tags,
    required this.date,
    required this.platforms,
    required this.views,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.dmsSent,
    required this.dmsSeen,
    required this.followers,
  });
}

class UpcomingItem {
  final String title;
  final String status;
  final String schedule;
  final List<String> tags;
  final List<String> platforms;
  final String? thumbAsset;

  const UpcomingItem({
    required this.title,
    required this.status,
    required this.schedule,
    required this.tags,
    required this.platforms,
    this.thumbAsset,
  });
}

class HomeScreen extends StatefulWidget {
  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;
  String _statusTab = 'live'; // 'live' | 'upcoming'
  String _reelsFilter = 'all'; // 'all' | 'live' | 'upcoming'
  String _metricsRange = 'Last 30 Days';
  String _searchQuery = '';

  bool _checkingBotStatus = false;
  Map<String, dynamic>? _botStatus;
  String? _botStatusError;
  final _metaTokenCtrl = TextEditingController();
  bool _connectingMeta = false;
  bool _showSplash = true;

  List<dynamic> _reels = [];
  List<dynamic> _dms = [];
  Timer? _liveSyncTimer;

  // 100% real data only — no demo/fake cards
  final List<AutomationItem> _defaultAutomations = const [];
  final List<UpcomingItem> _upcomingReels = [];

  final _titleCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _repoCtrl = TextEditingController();
  final _keywordCtrl = TextEditingController(text: 'link');
  PlatformFile? _pickedVideo;
  bool _uploading = false;
  String _scheduleOption = 'Post Now';
  DateTime? _customScheduleDateTime;
  final Set<String> _selectedUploadPlatforms = {'Instagram', 'Telegram'};

  final Map<String, TextEditingController> _commentCtrls = {};
  final _dmCtrl = TextEditingController();

  final List<SocialAccount> _accounts = [
    SocialAccount(
      id: 'instagram',
      name: 'Instagram',
      color: const Color(0xFFE1306C),
    ),
    SocialAccount(
      id: 'facebook',
      name: 'Facebook',
      color: const Color(0xFF1877F2),
    ),
    SocialAccount(
      id: 'twitter',
      name: 'Twitter / X',
      color: const Color(0xFF0F172A),
    ),
    SocialAccount(
      id: 'telegram',
      name: 'Telegram',
      color: const Color(0xFF26A5E4),
      connected: true,
      handle: '@instautodm_bot',
    ),
  ];

  static const List<NavItemSpec> _navItems = [
    NavItemSpec(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    NavItemSpec(
      label: 'Reels',
      icon: Icons.movie_outlined,
      activeIcon: Icons.movie_rounded,
    ),
    NavItemSpec(
      label: 'Upload',
      icon: Icons.cloud_upload_outlined,
      activeIcon: Icons.cloud_upload_rounded,
    ),
    NavItemSpec(
      label: 'Bot Status',
      icon: Icons.monitor_heart_outlined,
      activeIcon: Icons.monitor_heart_rounded,
    ),
    NavItemSpec(
      label: 'Connect',
      icon: Icons.hub_outlined,
      activeIcon: Icons.hub_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _syncAll();
    // Real-time fast polling every 5 seconds
    _liveSyncTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _syncAll(),
    );
  }

  @override
  void dispose() {
    _liveSyncTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncAll() async {
    await Future.wait([
      _fetchReels(),
      _fetchDms(),
      _fetchConnectedAccounts(),
    ]);
  }

  Future<void> _fetchConnectedAccounts() async {
    try {
      final res = await http.get(Uri.parse('$apiUrl/api/accounts'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final list = (data['accounts'] as List?) ?? [];
        if (!mounted) return;
        setState(() {
          for (final acc in _accounts) {
            if (acc.id == 'telegram') continue; // Telegram verified via .env
            final match = list.cast<Map<String, dynamic>>().where(
                  (a) => a['platform'] == acc.id,
                );
            if (match.isNotEmpty) {
              acc.connected = true;
              acc.handle = match.first['handle']?.toString() ?? 'Connected';
            } else {
              acc.connected = false;
              acc.handle = '';
            }
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _disconnectPlatform(SocialAccount acc) async {
    try {
      if (acc.id == 'instagram' || acc.id == 'facebook') {
        await http.delete(Uri.parse('$apiUrl/api/accounts/${acc.id}'));
      }
      setState(() {
        acc.connected = false;
        acc.handle = '';
        acc.token = '';
      });
      _showSnack('${acc.name} disconnected');
    } catch (e) {
      _showSnack('Disconnect failed: $e');
    }
  }

  Future<void> _fetchReels() async {
    try {
      final res = await http.get(Uri.parse('$apiUrl/api/reels'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) setState(() => _reels = data['reels'] ?? []);
      }
    } catch (_) {}
  }

  Future<void> _fetchDms() async {
    try {
      final res = await http.get(Uri.parse('$apiUrl/api/dm'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) setState(() => _dms = data['dms'] ?? []);
      }
    } catch (_) {}
  }

  Future<void> _pickVideo() async {
    final result = await FilePicker.pickFiles(
      type: FileType.video,
      withData: true,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _pickedVideo = result.files.first);
    }
  }

  String _formattedCustomSchedule() {
    if (_customScheduleDateTime == null) return 'Custom Time';
    final d = _customScheduleDateTime!;
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour12 = d.hour == 0 ? 12 : (d.hour > 12 ? d.hour - 12 : d.hour);
    final ampm = d.hour >= 12 ? 'PM' : 'AM';
    final min = d.minute.toString().padLeft(2, '0');
    return '${months[d.month - 1]} ${d.day} · $hour12:$min $ampm';
  }

  Future<void> _pickCustomDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _customScheduleDateTime ?? now.add(const Duration(hours: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _customScheduleDateTime ?? now.add(const Duration(hours: 2)),
      ),
    );
    if (time == null || !mounted) return;
    setState(() {
      _customScheduleDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _scheduleOption = 'Custom';
    });
  }

  Future<void> _uploadReel() async {
    if (_pickedVideo == null) {
      _showSnack('First, please upload a reel video.');
      return;
    }
    if (_titleCtrl.text.trim().isEmpty) {
      _showSnack('Please enter a reel title.');
      return;
    }
    if (_repoCtrl.text.trim().isEmpty) {
      _showSnack('Please enter an Auto-DM link.');
      return;
    }
    if (_selectedUploadPlatforms.isEmpty) {
      _showSnack('Please select at least one social media platform.');
      return;
    }
    setState(() => _uploading = true);
    final scheduleLabel = _scheduleOption == 'Custom'
        ? _formattedCustomSchedule()
        : _scheduleOption;
    final selectedList = _selectedUploadPlatforms.toList();
    try {
      final req = http.MultipartRequest('POST', Uri.parse('$apiUrl/api/reels'));
      req.fields['title'] = _titleCtrl.text.trim();
      req.fields['bio'] = _bioCtrl.text.trim();
      req.fields['repoLink'] = _repoCtrl.text.trim();
      req.fields['triggerKeyword'] =
          _keywordCtrl.text.trim().isEmpty ? 'link' : _keywordCtrl.text.trim();
      req.fields['schedule'] = scheduleLabel;
      req.fields['platforms'] = selectedList.join(', ');

      if (_pickedVideo!.bytes != null) {
        req.files.add(http.MultipartFile.fromBytes(
          'video',
          _pickedVideo!.bytes!,
          filename: _pickedVideo!.name,
        ));
      } else if (_pickedVideo!.path != null) {
        req.files.add(await http.MultipartFile.fromPath(
          'video',
          _pickedVideo!.path!,
          filename: _pickedVideo!.name,
        ));
      }

      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      if (res.statusCode == 201) {
        final respData = jsonDecode(res.body) as Map<String, dynamic>;
        final pub = (respData['publishResults'] as Map<String, dynamic>?) ?? {};
        final summaryParts = <String>[];
        for (final entry in pub.entries) {
          final info = entry.value as Map<String, dynamic>;
          final name = entry.key[0].toUpperCase() + entry.key.substring(1);
          if (info['ok'] == true) {
            summaryParts.add('$name ✅');
          } else {
            summaryParts.add('$name ❌ (${info['error'] ?? 'failed'})');
          }
        }
        _showSnack(
          summaryParts.isNotEmpty
              ? '$scheduleLabel: ${summaryParts.join(" · ")}'
              : '$scheduleLabel: Sent to ${selectedList.join(", ")}!',
        );
        _titleCtrl.clear();
        _bioCtrl.clear();
        _repoCtrl.clear();
        setState(() {
          _pickedVideo = null;
          _customScheduleDateTime = null;
          _scheduleOption = 'Post Now';
          _tabIndex = 0;
          if (scheduleLabel != 'Post Now') _statusTab = 'upcoming';
        });
        _syncAll();
      } else {
        _showSnack('Upload failed: ${res.body}');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      setState(() => _uploading = false);
    }
  }

  Future<void> _sendComment(String reelId) async {
    final ctrl = _commentCtrls[reelId];
    if (ctrl == null || ctrl.text.trim().isEmpty) return;
    final text = ctrl.text.trim();
    ctrl.clear();

    try {
      final res = await http.post(
        Uri.parse('$apiUrl/api/reels/$reelId/comments'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user': 'viewer_1', 'text': text}),
      );
      if (res.statusCode == 201) {
        final data = jsonDecode(res.body);
        if (data['autoDmSent'] != null) {
          _showSnack('Auto-DM Triggered: ${data['autoDmSent']['message']}');
          _fetchDms();
        } else {
          _showSnack('Comment posted!');
        }
      }
    } catch (e) {
      _showSnack('Error: $e');
    }
  }

  Future<void> _sendDm() async {
    final text = _dmCtrl.text.trim();
    if (text.isEmpty) return;
    _dmCtrl.clear();
    try {
      await http.post(
        Uri.parse('$apiUrl/api/dm'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'fromUser': 'viewer_1', 'message': text}),
      );
      _fetchDms();
    } catch (e) {
      _showSnack('Error: $e');
    }
  }

  void _openConnectDialog(SocialAccount acc) {
    final handleCtrl = TextEditingController(text: acc.handle);
    final tokenCtrl = TextEditingController(text: acc.token);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            PlatformBrandIcon(platform: acc.name, size: 22),
            const SizedBox(width: 10),
            Text('Connect ${acc.name}',
                style: TextStyle(
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: handleCtrl,
              decoration: const InputDecoration(
                labelText: 'Username / Page Handle',
                hintText: '@yourhandle',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: tokenCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'API / Access Token',
                hintText: 'Paste platform token...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          if (acc.connected)
            TextButton(
              onPressed: () {
                setState(() {
                  acc.connected = false;
                  acc.handle = '';
                  acc.token = '';
                });
                Navigator.pop(ctx);
                _showSnack('${acc.name} disconnected');
              },
              child: const Text('Disconnect',
                  style: TextStyle(color: Colors.red)),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                acc.handle = handleCtrl.text.trim();
                acc.token = tokenCtrl.text.trim();
                acc.connected = true;
              });
              Navigator.pop(ctx);
              _showSnack('${acc.name} connected!');
            },
            child: const Text('Save & Connect'),
          ),
        ],
      ),
    );
  }

  void _openMediaDetailModal(AutomationItem item) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceLow = cs.surfaceContainerLow;
    final borderColor = cs.outlineVariant;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: borderColor)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: borderColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: borderColor),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ReelThumbnail(
                        assetPath: item.thumbAsset,
                        width: 64,
                        height: 80,
                        borderRadius: 15,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF3E4943)
                                  : const Color(0xFFEAE8FA),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.type,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: cs.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.title,
                            style: TextStyle(
                              fontFamily: GoogleFonts.poppins().fontFamily,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.trigger,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: surfaceLow,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close,
                            size: 18, color: cs.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: surfaceLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Active on',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant)),
                      Wrap(
                        spacing: 6,
                        children: item.platforms
                            .map((p) => PlatformPill(
                                  name: p,
                                  bgColor: cs.surface,
                                  borderColor: borderColor,
                                  textColor: cs.onSurface,
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('Media & DM Performance',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _modalStatCard('Views', item.views,
                        const Color(0xFFE7F6FF), Icons.visibility_rounded,
                        const Color(0xFF87D4F5)),
                    const SizedBox(width: 8),
                    _modalStatCard('Likes', item.likes,
                        const Color(0xFFFFF0EA), Icons.favorite_rounded,
                        const Color(0xFFF6B195)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _modalStatCard('Comments', item.comments, surfaceLow,
                        Icons.chat_bubble_rounded, cs.onSurfaceVariant),
                    const SizedBox(width: 8),
                    _modalStatCard('Shares', item.shares, surfaceLow,
                        Icons.share_rounded, cs.onSurfaceVariant),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECEEFF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Color(0xFF281A8A),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.send_rounded,
                                size: 18, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('DMs Sent',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0xFF555568))),
                              Text(item.dmsSent,
                                  style: TextStyle(
                                      fontFamily: GoogleFonts.poppins().fontFamily,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF181826))),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(item.dmsSeen,
                                  style: TextStyle(
                                      fontFamily: GoogleFonts.poppins().fontFamily,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF181826))),
                              const Text('Seen',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0xFF555568))),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(item.followers,
                                  style: TextStyle(
                                      fontFamily: GoogleFonts.poppins().fontFamily,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF181826))),
                              const Text('Followers',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0xFF555568))),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _modalStatCard(
      String label, String value, Color bg, IconData icon, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF555568))),
                Text(value,
                    style: TextStyle(
                        fontFamily: GoogleFonts.poppins().fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF181826))),
              ],
            ),
            Icon(icon, size: 22, color: iconColor),
          ],
        ),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: Stack(
              children: [
                // Full-screen responsive body spanning entire viewport
                Column(
                  children: [
                    _buildTopHeader(cs),
                    Expanded(
                      child: IndexedStack(
                        index: _tabIndex,
                        children: [
                          _buildHomeTab(cs, isDark),
                          _buildReelsTab(cs),
                          _buildUploadTab(cs),
                          _buildBotStatusTab(cs),
                          _buildConnectTab(cs),
                        ],
                      ),
                    ),
                  ],
                ),

                // Full-width curved-notch floating bottom nav overlaid at bottom
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: NotchedFloatingNavBar(
                    selectedIndex: _tabIndex,
                    onTap: (i) => setState(() => _tabIndex = i),
                    items: _navItems,
                    surfaceColor: cs.surface,
                    borderColor: cs.outlineVariant,
                    primaryColor: cs.primary,
                    activeTextColor: cs.onSurface,
                    inactiveColor: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Smooth animated flying-logo splash screen landing on top-left corner
          if (_showSplash)
            Positioned.fill(
              child: ReachFlowSplashOverlay(
                primaryColor: cs.primary,
                bgColor: Theme.of(context).scaffoldBackgroundColor,
                onFinished: () {
                  if (mounted) setState(() => _showSplash = false);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Indigo rounded-md send logo button
          GestureDetector(
            onTap: () => setState(() => _tabIndex = 0),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.send_rounded, color: cs.onPrimary, size: 20),
            ),
          ),
          // Notification bell with subtle theme switcher on long-press / popup
          Row(
            children: [
              PopupMenuButton<AppThemeMode>(
                tooltip: 'Switch Theme',
                onSelected: widget.onThemeChanged,
                offset: const Offset(0, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                itemBuilder: (ctx) => const [
                  PopupMenuItem(
                    value: AppThemeMode.light,
                    child: Text('Clean Light'),
                  ),
                  PopupMenuItem(
                    value: AppThemeMode.ocean,
                    child: Text('Ocean Blue'),
                  ),
                  PopupMenuItem(
                    value: AppThemeMode.dark,
                    child: Text('Midnight Dark'),
                  ),
                ],
                child: Stack(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: cs.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: cs.outlineVariant, width: 1),
                      ),
                      child: Icon(
                        Icons.notifications_outlined,
                        color: cs.onSurface,
                        size: 20,
                      ),
                    ),
                    Positioned(
                      top: 9,
                      right: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: cs.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(ColorScheme cs, bool isDark) {
    final realDmsSent = _dms.where((d) => d['from'] == 'AutoDM Bot').length;
    final liveItems = _reels
        .where((r) => (r['schedule'] ?? 'Post Now') == 'Post Now')
        .map((r) {
      final rawPlatforms = r['platforms'];
      final platforms = rawPlatforms is List
          ? rawPlatforms.map((e) => e.toString()).toList()
          : ['Telegram'];
      final reelId = r['id'].toString();
      final reelDms = _dms
          .where((d) => d['from'] == 'AutoDM Bot' && d['reelId']?.toString() == reelId)
          .length;
      return AutomationItem(
        id: reelId,
        title: r['title'] ?? 'Untitled Reel',
        type: 'Reel',
        thumbAsset: null,
        trigger: 'When someone comments "${r['triggerKeyword'] ?? 'link'}"',
        tags: [(r['triggerKeyword'] ?? 'link').toString()],
        date: (r['createdAt']?.toString() ?? '').split('T').first,
        platforms: platforms.isEmpty ? ['Telegram'] : platforms,
        views: '0',
        likes: '0',
        comments: '0',
        shares: '0',
        dmsSent: '$reelDms',
        dmsSeen: '0',
        followers: '0',
      );
    }).where((item) {
      if (_searchQuery.trim().isEmpty) return true;
      return item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.tags.any((t) =>
              t.toLowerCase().contains(_searchQuery.toLowerCase()));
    }).toList();

    final scheduledFromBackend = _reels
        .where((r) => (r['schedule'] ?? 'Post Now') != 'Post Now')
        .map((r) {
      final rawPlatforms = r['platforms'];
      final platforms = rawPlatforms is List
          ? rawPlatforms.map((e) => e.toString()).toList()
          : ['Telegram'];
      return UpcomingItem(
        title: r['title'] ?? 'Scheduled Reel',
        status: 'Scheduled',
        schedule: (r['schedule'] ?? '').toString(),
        tags: [(r['triggerKeyword'] ?? 'link').toString()],
        platforms: platforms.isEmpty ? ['Telegram'] : platforms,
      );
    }).toList();

    final filteredUpcoming = [...scheduledFromBackend, ..._upcomingReels].where((u) {
      if (_searchQuery.trim().isEmpty) return true;
      return u.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
      children: [
        // Metrics Heading Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Metrics',
                  style: TextStyle(
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(width: 5),
                Icon(Icons.info_outline, size: 18, color: cs.onSurfaceVariant),
              ],
            ),
            PopupMenuButton<String>(
              onSelected: (v) => setState(() => _metricsRange = v),
              itemBuilder: (ctx) => const [
                PopupMenuItem(value: 'Last 7 Days', child: Text('Last 7 Days')),
                PopupMenuItem(
                    value: 'Last 30 Days', child: Text('Last 30 Days')),
                PopupMenuItem(value: 'All Time', child: Text('All Time')),
              ],
              child: Row(
                children: [
                  Text(
                    _metricsRange,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.expand_more, size: 18, color: cs.onSurface),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 3 Pastel Metric Cards (100% Real Live Data)
        Row(
          children: [
            _pastelMetricCard(
              label: 'DMs\nSent',
              value: '$realDmsSent',
              bgColor: const Color(0xFFECEEFF),
              iconColor: const Color(0xFFA7AEFA),
              icon: Icons.send_rounded,
              iconOpacity: 0.65,
            ),
            const SizedBox(width: 8),
            _pastelMetricCard(
              label: 'DMs\nSeen',
              value: '0',
              bgColor: const Color(0xFFE7F6FF),
              iconColor: const Color(0xFF87D4F5),
              icon: Icons.visibility_rounded,
              iconOpacity: 0.75,
            ),
            const SizedBox(width: 8),
            _pastelMetricCard(
              label: 'Followers\nGained',
              value: '0',
              bgColor: const Color(0xFFFFF0EA),
              iconColor: const Color(0xFFF6B195),
              icon: Icons.group_add_rounded,
              iconOpacity: 0.75,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Status Filter Pill Tabs (Real Live Count | Upcoming)
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _statusTab = 'live'),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _statusTab == 'live'
                          ? cs.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Live',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _statusTab == 'live'
                                ? cs.onPrimary
                                : cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: _statusTab == 'live'
                                ? cs.onPrimary
                                : cs.outlineVariant.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${liveItems.length}',
                            style: TextStyle(
                              fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: _statusTab == 'live'
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _statusTab = 'upcoming'),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _statusTab == 'upcoming'
                          ? cs.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Center(
                      child: Text(
                        'Upcoming',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _statusTab == 'upcoming'
                              ? cs.onPrimary
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Search Automations Pill Bar
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: cs.outlineVariant, width: 1),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, size: 20, color: cs.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: TextStyle(fontSize: 14, color: cs.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search automations',
                    hintStyle:
                        TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              Icon(Icons.tune_rounded, size: 20, color: cs.onSurfaceVariant),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Section Header (Latest sort filter removed; Show All added)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _statusTab == 'live' ? 'Live Automations' : 'Upcoming Reels',
              style: TextStyle(
                fontFamily: GoogleFonts.poppins().fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() {
                _reelsFilter = _statusTab == 'live' ? 'live' : 'upcoming';
                _tabIndex = 1;
              }),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              iconAlignment: IconAlignment.end,
              icon: Icon(Icons.chevron_right_rounded,
                  size: 18, color: cs.primary),
              label: Text(
                'Show All',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: cs.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Automation Cards List / Responsive Grid (capped cleanly so it doesn't crowd under nav bar)
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final cols = w >= 1120 ? 3 : (w >= 720 ? 2 : 1);
            final maxPreview = cols == 3 ? 3 : 2;
            final isSearching = _searchQuery.trim().isNotEmpty;

            if (_statusTab == 'live') {
              final visible = isSearching
                  ? liveItems
                  : liveItems.take(maxPreview).toList();
              final hasMore = !isSearching && liveItems.length > maxPreview;

              Widget grid;
              if (cols == 1) {
                grid = Column(
                  children: visible
                      .map((item) => _buildLiveAutomationCard(item, cs))
                      .toList(),
                );
              } else {
                final gap = 12.0;
                final cardWidth = (w - gap * (cols - 1)) / cols;
                grid = Wrap(
                  spacing: gap,
                  runSpacing: 0,
                  children: visible
                      .map((item) => SizedBox(
                            width: cardWidth,
                            child: _buildLiveAutomationCard(item, cs),
                          ))
                      .toList(),
                );
              }

              return Column(
                children: [
                  grid,
                  if (hasMore)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _reelsFilter = 'live';
                          _tabIndex = 1;
                        }),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          side: BorderSide(color: cs.outlineVariant),
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: Icon(Icons.arrow_forward_rounded,
                            size: 16, color: cs.primary),
                        label: Text(
                          'Show All ${liveItems.length} Reels',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: cs.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            } else {
              final visible = isSearching
                  ? filteredUpcoming
                  : filteredUpcoming.take(maxPreview).toList();
              final hasMore =
                  !isSearching && filteredUpcoming.length > maxPreview;

              Widget grid;
              if (cols == 1) {
                grid = Column(
                  children: visible
                      .map((item) => _buildUpcomingCard(item, cs))
                      .toList(),
                );
              } else {
                final gap = 12.0;
                final cardWidth = (w - gap * (cols - 1)) / cols;
                grid = Wrap(
                  spacing: gap,
                  runSpacing: 0,
                  children: visible
                      .map((item) => SizedBox(
                            width: cardWidth,
                            child: _buildUpcomingCard(item, cs),
                          ))
                      .toList(),
                );
              }

              return Column(
                children: [
                  grid,
                  if (hasMore)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _reelsFilter = 'upcoming';
                          _tabIndex = 1;
                        }),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          side: BorderSide(color: cs.outlineVariant),
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: Icon(Icons.arrow_forward_rounded,
                            size: 16, color: cs.primary),
                        label: Text(
                          'Show All ${filteredUpcoming.length} Upcoming',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: cs.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }
          },
        ),
      ],
    );
  }

  Widget _pastelMetricCard({
    required String label,
    required String value,
    required Color bgColor,
    required Color iconColor,
    required IconData icon,
    required double iconOpacity,
  }) {
    return Expanded(
      child: Container(
        height: 108,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Positioned(
              bottom: -6,
              right: -5,
              child: Icon(
                icon,
                size: 44,
                color: iconColor.withOpacity(iconOpacity),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF555568),
                      height: 1.3,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: Color(0xFF181826),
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

  Widget _buildLiveAutomationCard(AutomationItem item, ColorScheme cs) {
    final surfaceLow = cs.surfaceContainerLow;
    final borderColor = cs.outlineVariant;

    return GestureDetector(
      onTap: () => _openMediaDetailModal(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          children: [
            // Top Row: Thumbnail + Info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReelThumbnail(
                  assetPath: item.thumbAsset,
                  width: 80,
                  height: 96,
                  borderRadius: 16,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: GoogleFonts.poppins().fontFamily,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.1,
                                color: cs.onSurface,
                                height: 1.25,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.more_vert_rounded,
                              size: 20,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 14,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              item.trigger,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: item.tags.map((tag) {
                                final isCount = tag.startsWith('+');
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3.5),
                                  decoration: BoxDecoration(
                                    color: surfaceLow,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tag,
                                    style: TextStyle(
                                      fontFamily: isCount
                                          ? GoogleFonts.jetBrainsMono().fontFamily
                                          : GoogleFonts.poppins().fontFamily,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today_outlined,
                                  size: 12.5, color: cs.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text(
                                item.date,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Middle Strip: Sending DM on [Platform Pills]
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: surfaceLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Sending DM on',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 5,
                      runSpacing: 5,
                      children: item.platforms
                          .map((p) => PlatformPill(
                                name: p,
                                bgColor: cs.surface,
                                borderColor: borderColor,
                                textColor: cs.onSurface,
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Bottom Strip: 4-column stats bar with hairline dividers
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
              decoration: BoxDecoration(
                color: surfaceLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    _cardMiniStat(item.dmsSent, 'DMs sent', cs),
                    VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: borderColor.withOpacity(0.7)),
                    _cardMiniStat(item.dmsSeen, 'DMs seen', cs),
                    VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: borderColor.withOpacity(0.7)),
                    _cardMiniStat(item.followers, 'Followers', cs),
                    VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: borderColor.withOpacity(0.7)),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'View\nMore',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              height: 1.15,
                              color: cs.primary,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.chevron_right_rounded,
                              size: 16, color: cs.primary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardMiniStat(String value, String label, ColorScheme cs) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: GoogleFonts.poppins().fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingCard(UpcomingItem item, ColorScheme cs) {
    final surfaceLow = cs.surfaceContainerLow;
    final borderColor = cs.outlineVariant;
    final isScheduled = item.status == 'Scheduled';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReelThumbnail(
                assetPath: item.thumbAsset,
                width: 80,
                height: 96,
                borderRadius: 16,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontFamily: GoogleFonts.poppins().fontFamily,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: isScheduled
                                ? const Color(0xFFEAE8FA)
                                : surfaceLow,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.status,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isScheduled
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded,
                            size: 15, color: cs.onSurfaceVariant),
                        const SizedBox(width: 5),
                        Text(
                          item.schedule,
                          style: TextStyle(
                            fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 4,
                      children: item.tags
                          .map((t) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: surfaceLow,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  t,
                                  style: TextStyle(
                                    fontFamily: t.startsWith('+')
                                        ? GoogleFonts.jetBrainsMono().fontFamily
                                        : GoogleFonts.poppins().fontFamily,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: surfaceLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Upload to',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 5,
                    runSpacing: 5,
                    children: item.platforms
                        .map((p) => PlatformPill(
                              name: p,
                              bgColor: cs.surface,
                              borderColor: borderColor,
                              textColor: cs.onSurface,
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReelsTab(ColorScheme cs) {
    final uploadedLiveItems = _reels
        .where((r) => (r['schedule'] ?? 'Post Now') == 'Post Now')
        .map((r) {
      final rawPlatforms = r['platforms'];
      final platforms = rawPlatforms is List
          ? rawPlatforms.map((e) => e.toString()).toList()
          : ['Telegram'];
      final reelId = r['id'].toString();
      final reelDms = _dms
          .where((d) => d['from'] == 'AutoDM Bot' && d['reelId']?.toString() == reelId)
          .length;
      return AutomationItem(
        id: reelId,
        title: r['title'] ?? 'Untitled Reel',
        type: 'Reel',
        thumbAsset: null,
        trigger: r['telegramFileId'] != null
            ? 'Stored in Telegram Cloud • Key: "${r['triggerKeyword'] ?? 'link'}"'
            : 'Comment "${r['triggerKeyword'] ?? 'link'}" to Auto-DM',
        tags: [(r['triggerKeyword'] ?? 'link').toString()],
        date: (r['createdAt']?.toString() ?? '').split('T').first,
        platforms: platforms.isEmpty ? ['Telegram'] : platforms,
        views: '0',
        likes: '0',
        comments: '0',
        shares: '0',
        dmsSent: '$reelDms',
        dmsSeen: '0',
        followers: '0',
      );
    }).toList();

    final scheduledFromBackend = _reels
        .where((r) => (r['schedule'] ?? 'Post Now') != 'Post Now')
        .map((r) {
      final rawPlatforms = r['platforms'];
      final platforms = rawPlatforms is List
          ? rawPlatforms.map((e) => e.toString()).toList()
          : ['Telegram'];
      return UpcomingItem(
        title: r['title'] ?? 'Scheduled Reel',
        status: 'Scheduled',
        schedule: (r['schedule'] ?? '').toString(),
        tags: [(r['triggerKeyword'] ?? 'link').toString()],
        platforms: platforms.isEmpty ? ['Telegram'] : platforms,
      );
    }).toList();

    final allLive = [...uploadedLiveItems, ..._defaultAutomations];
    final allUpcoming = [...scheduledFromBackend, ..._upcomingReels];
    final totalCount = allLive.length + allUpcoming.length;

    Widget buildFilterChip(String key, String label, int count) {
      final selected = _reelsFilter == key;
      return GestureDetector(
        onTap: () => setState(() => _reelsFilter = key),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? cs.primary : cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? cs.onPrimary : cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6.5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: selected
                      ? cs.onPrimary
                      : cs.outlineVariant.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: selected ? cs.primary : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final showLive = _reelsFilter == 'all' || _reelsFilter == 'live';
    final showUpcoming = _reelsFilter == 'all' || _reelsFilter == 'upcoming';

    final cards = <Widget>[
      if (showLive)
        ...allLive.map((item) => _buildLiveAutomationCard(item, cs)),
      if (showUpcoming)
        ...allUpcoming.map((u) => _buildUpcomingCard(u, cs)),
    ];

    return RefreshIndicator(
      onRefresh: _fetchReels,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 112),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All Reels',
                    style: TextStyle(
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    '$totalCount total reels across Live & Upcoming',
                    style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
              FilledButton.tonalIcon(
                onPressed: () => setState(() => _tabIndex = 2),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New Reel'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              buildFilterChip('all', 'All', totalCount),
              buildFilterChip('live', 'Live', allLive.length),
              buildFilterChip('upcoming', 'Upcoming', allUpcoming.length),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cols = w >= 1120 ? 3 : (w >= 720 ? 2 : 1);
              if (cols == 1) {
                return Column(children: cards);
              }
              final gap = 12.0;
              final cardWidth = (w - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: 0,
                children: cards
                    .map((c) => SizedBox(width: cardWidth, child: c))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReelShowcaseCard(
    AutomationItem item,
    ColorScheme cs, {
    required bool isUploaded,
  }) {
    final surfaceLow = cs.surfaceContainerLow;
    final borderColor = cs.outlineVariant;
    final keyword = item.tags.isNotEmpty ? item.tags.first : 'link';
    _commentCtrls.putIfAbsent(item.id, () => TextEditingController());

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _openMediaDetailModal(item),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ReelThumbnail(
                      assetPath: item.thumbAsset,
                      width: 80,
                      height: 96,
                      borderRadius: 16,
                    ),
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded,
                            color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF047857).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              isUploaded ? 'Live · Cloud' : 'Live',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            item.date,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: GoogleFonts.poppins().fontFamily,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Views ${item.views} · Likes ${item.likes} · DMs ${item.dmsSent}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: surfaceLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Platforms',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant)),
                Wrap(
                  spacing: 5,
                  children: item.platforms
                      .map((p) => PlatformPill(
                            name: p,
                            bgColor: cs.surface,
                            borderColor: borderColor,
                            textColor: cs.onSurface,
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentCtrls[item.id],
                  decoration: InputDecoration(
                    hintText: 'Comment "$keyword" to test Auto-DM...',
                    hintStyle:
                        TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                    filled: true,
                    fillColor: surfaceLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  if (isUploaded) {
                    _sendComment(item.id);
                  } else {
                    final txt = _commentCtrls[item.id]!.text.trim();
                    if (txt.isEmpty) return;
                    _commentCtrls[item.id]!.clear();
                    _showSnack(
                        'Auto-DM simulated for "${item.title}" ($txt)!');
                  }
                },
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                ),
                child: const Text('Send', style: TextStyle(fontSize: 12.5)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUploadStepHeader(int step, String title, bool done, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: done ? const Color(0xFF047857) : cs.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: done
                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                  : Text(
                      '$step',
                      style: TextStyle(
                        fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onPrimary,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontFamily: GoogleFonts.poppins().fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Widget _buildUploadTab(ColorScheme cs) {
    final hasVideo = _pickedVideo != null;
    final allPlatforms = [
      'Instagram',
      'Facebook',
      'LinkedIn',
      'Twitter / X',
      'Telegram',
    ];
    final scheduleLabel = _scheduleOption == 'Custom'
        ? _formattedCustomSchedule()
        : _scheduleOption;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Upload Reel',
                  style: TextStyle(
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Upload your video first, then add details, Auto-DM link, schedule & platforms.',
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 16),

                // STEP 1: Upload Video FIRST
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: hasVideo ? const Color(0xFF047857) : cs.outlineVariant,
                      width: hasVideo ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildUploadStepHeader(1, 'Upload Video', hasVideo, cs),
                      GestureDetector(
                        onTap: _pickVideo,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 28, horizontal: 16),
                          decoration: BoxDecoration(
                            color: hasVideo
                                ? const Color(0xFFE7F6FF)
                                : cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: hasVideo
                                  ? const Color(0xFF87D4F5)
                                  : cs.outlineVariant,
                            ),
                          ),
                          child: hasVideo
                              ? Row(
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: cs.primary,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _pickedVideo!.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: GoogleFonts.poppins().fontFamily,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF181826),
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${_formatBytes(_pickedVideo!.size)} · Ready to publish',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF047857),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _pickVideo,
                                      child: const Text('Change'),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFECEEFF),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.cloud_upload_rounded,
                                        size: 28,
                                        color: cs.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Tap to select reel video',
                                      style: TextStyle(
                                        fontFamily: GoogleFonts.poppins().fontFamily,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'MP4, MOV or WebM · Stored on Telegram Cloud',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Steps 2–5 appear clearly right after uploading video
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 240),
                  crossFadeState: hasVideo
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lock_outline_rounded,
                              size: 18, color: cs.onSurfaceVariant),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Upload a video first to unlock Title, Bio, Auto-DM Link, Scheduling & Social Media selections.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 14),

                      // STEP 2: Title & Bio
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildUploadStepHeader(
                              2,
                              'Title & Bio',
                              _titleCtrl.text.trim().isNotEmpty,
                              cs,
                            ),
                            TextField(
                              controller: _titleCtrl,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: 'Reel Title',
                                hintText: 'e.g. Cafe Location Reveal - Reel',
                                filled: true,
                                fillColor: cs.surfaceContainerLow,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _bioCtrl,
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: 'Bio / Caption',
                                hintText:
                                    'Write caption, hashtags & call-to-action...',
                                alignLabelWithHint: true,
                                filled: true,
                                fillColor: cs.surfaceContainerLow,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // STEP 3: Auto-DM Link & Trigger Keyword
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildUploadStepHeader(
                              3,
                              'Auto-DM Link',
                              _repoCtrl.text.trim().isNotEmpty,
                              cs,
                            ),
                            TextField(
                              controller: _repoCtrl,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: 'Auto-DM Link / Repository URL',
                                hintText: 'https://github.com/... or resource link',
                                prefixIcon:
                                    const Icon(Icons.link_rounded, size: 20),
                                filled: true,
                                fillColor: cs.surfaceContainerLow,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _keywordCtrl,
                              decoration: InputDecoration(
                                labelText: 'Trigger Keyword',
                                hintText: 'link, repo, code',
                                prefixIcon: const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 18),
                                filled: true,
                                fillColor: cs.surfaceContainerLow,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // STEP 4: Scheduling Time Setup
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildUploadStepHeader(
                                4, 'Scheduling Time Setup', true, cs),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                'Post Now',
                                'In 15 mins',
                                'In 1 hour',
                                'In 24 hours',
                              ].map((opt) {
                                final selected = _scheduleOption == opt;
                                return ChoiceChip(
                                  label: Text(
                                    opt,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? cs.onPrimary
                                          : cs.onSurface,
                                    ),
                                  ),
                                  selected: selected,
                                  selectedColor: cs.primary,
                                  backgroundColor: cs.surfaceContainerLow,
                                  showCheckmark: false,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                    side: BorderSide.none,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => _scheduleOption = opt),
                                );
                              }).toList()
                                ..add(
                                  ChoiceChip(
                                    avatar: Icon(
                                      Icons.calendar_today_outlined,
                                      size: 14,
                                      color: _scheduleOption == 'Custom'
                                          ? cs.onPrimary
                                          : cs.primary,
                                    ),
                                    label: Text(
                                      _scheduleOption == 'Custom'
                                          ? _formattedCustomSchedule()
                                          : 'Custom Date & Time',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: _scheduleOption == 'Custom'
                                            ? cs.onPrimary
                                            : cs.primary,
                                      ),
                                    ),
                                    selected: _scheduleOption == 'Custom',
                                    selectedColor: cs.primary,
                                    backgroundColor: const Color(0xFFECEEFF),
                                    showCheckmark: false,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                      side: BorderSide.none,
                                    ),
                                    onSelected: (_) => _pickCustomDateTime(),
                                  ),
                                ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // STEP 5: Social Media Selections
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildUploadStepHeader(
                              5,
                              'Social Media Selections',
                              _selectedUploadPlatforms.isNotEmpty,
                              cs,
                            ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: allPlatforms.map((platform) {
                                final selected =
                                    _selectedUploadPlatforms.contains(platform);
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (selected) {
                                        _selectedUploadPlatforms
                                            .remove(platform);
                                      } else {
                                        _selectedUploadPlatforms.add(platform);
                                      }
                                    });
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 140),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? cs.primary
                                          : cs.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: selected
                                            ? cs.primary
                                            : cs.outlineVariant,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: PlatformBrandIcon(
                                              platform: platform, size: 14),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          platform,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: selected
                                                ? cs.onPrimary
                                                : cs.onSurface,
                                          ),
                                        ),
                                        if (selected) ...[
                                          const SizedBox(width: 5),
                                          Icon(Icons.check_rounded,
                                              size: 14, color: cs.onPrimary),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Final Publish / Schedule Button
                      FilledButton.icon(
                        onPressed: _uploading ? null : _uploadReel,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: Icon(
                          _scheduleOption == 'Post Now'
                              ? Icons.send_rounded
                              : Icons.schedule_send_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _uploading
                              ? 'Uploading to Telegram Cloud...'
                              : (_scheduleOption == 'Post Now'
                                  ? 'Publish Now to ${_selectedUploadPlatforms.length} Platform${_selectedUploadPlatforms.length == 1 ? "" : "s"}'
                                  : 'Schedule ($scheduleLabel) on ${_selectedUploadPlatforms.length} Platform${_selectedUploadPlatforms.length == 1 ? "" : "s"}'),
                          style: TextStyle(
                            fontFamily: GoogleFonts.poppins().fontFamily,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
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
      ],
    );
  }

  Future<void> _checkBotStatus() async {
    setState(() {
      _checkingBotStatus = true;
      _botStatusError = null;
    });
    try {
      final res = await http
          .get(Uri.parse('$apiUrl/api/bot-status'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          _botStatus = data;
          _botStatusError = data['error']?.toString();
        });
      } else {
        setState(() {
          _botStatus = {'live': false, 'backendOnline': true};
          _botStatusError = 'HTTP ${res.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _botStatus = {'live': false, 'backendOnline': false};
        _botStatusError = 'Backend unreachable ($apiUrl)';
      });
    } finally {
      if (mounted) setState(() => _checkingBotStatus = false);
    }
  }

  Widget _buildBotStatusTab(ColorScheme cs) {
    final hasChecked = _botStatus != null;
    final isLive = _botStatus?['live'] == true;
    final backendOnline = _botStatus?['backendOnline'] == true;
    final botUsername = _botStatus?['botUsername']?.toString() ?? '@instautodm_bot';
    final channelTitle = _botStatus?['channelTitle']?.toString() ?? 'autodm';
    final latencyMs = _botStatus?['latencyMs'];
    final checkedAt = _botStatus?['checkedAt']?.toString();

    final statusColor = !hasChecked
        ? cs.primary
        : (isLive ? const Color(0xFF047857) : const Color(0xFFBA1A1A));
    final statusBg = !hasChecked
        ? const Color(0xFFECEEFF)
        : (isLive ? const Color(0xFFE6F9F1) : const Color(0xFFFFDAD6));
    final statusTitle = !hasChecked
        ? 'Not Checked Yet'
        : (isLive ? 'Bot is LIVE' : 'Bot is DEAD / Offline');
    final statusSubtitle = !hasChecked
        ? 'Tap the button below to verify your Telegram bot & cloud channel.'
        : (isLive
            ? 'Your bot and Telegram Cloud channel are online and responding.'
            : (_botStatusError ?? 'Could not reach the Telegram bot.'));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 112),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Bot Status Check-In',
                  style: TextStyle(
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Instantly verify whether your Telegram automation bot is Live or Dead.',
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 16),

                // Hero Status Card
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: _checkingBotStatus
                            ? Padding(
                                padding: const EdgeInsets.all(18),
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: statusColor,
                                ),
                              )
                            : Icon(
                                !hasChecked
                                    ? Icons.monitor_heart_rounded
                                    : (isLive
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded),
                                size: 36,
                                color: statusColor,
                              ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _checkingBotStatus ? 'Checking Status...' : statusTitle,
                        style: TextStyle(
                          fontFamily: GoogleFonts.poppins().fontFamily,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        statusSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF424753),
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _checkingBotStatus ? null : _checkBotStatus,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(
                          _checkingBotStatus
                              ? 'Pinging Bot...'
                              : 'Check Bot Status',
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 26, vertical: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Live Diagnostic Details Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      _statusDetailRow(
                        'Telegram Bot',
                        botUsername,
                        hasChecked
                            ? (isLive ? 'LIVE' : 'DEAD')
                            : 'PENDING',
                        !hasChecked
                            ? cs.onSurfaceVariant
                            : (isLive
                                ? const Color(0xFF047857)
                                : const Color(0xFFBA1A1A)),
                        cs,
                      ),
                      Divider(color: cs.outlineVariant, height: 22),
                      _statusDetailRow(
                        'Cloud Channel',
                        channelTitle,
                        hasChecked
                            ? (isLive ? 'CONNECTED' : 'OFFLINE')
                            : 'PENDING',
                        !hasChecked
                            ? cs.onSurfaceVariant
                            : (isLive
                                ? const Color(0xFF047857)
                                : const Color(0xFFBA1A1A)),
                        cs,
                      ),
                      Divider(color: cs.outlineVariant, height: 22),
                      _statusDetailRow(
                        'Backend API',
                        apiUrl,
                        hasChecked
                            ? (backendOnline ? 'ONLINE' : 'DEAD')
                            : 'PENDING',
                        !hasChecked
                            ? cs.onSurfaceVariant
                            : (backendOnline
                                ? const Color(0xFF047857)
                                : const Color(0xFFBA1A1A)),
                        cs,
                      ),
                      if (latencyMs != null) ...[
                        Divider(color: cs.outlineVariant, height: 22),
                        _statusDetailRow(
                          'Response Time',
                          '$latencyMs ms',
                          isLive ? 'HEALTHY' : 'SLOW/ERR',
                          isLive
                              ? const Color(0xFF047857)
                              : const Color(0xFFBA1A1A),
                          cs,
                        ),
                      ],
                      if (checkedAt != null) ...[
                        Divider(color: cs.outlineVariant, height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Last Checked',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              checkedAt.replaceFirst('T', ' ').split('.').first,
                              style: TextStyle(
                                fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
                                fontSize: 11.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusDetailRow(
    String label,
    String subtitle,
    String badge,
    Color badgeColor,
    ColorScheme cs,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: GoogleFonts.poppins().fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badge,
            style: TextStyle(
              fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: badgeColor,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _connectWithMetaToken() async {
    final token = _metaTokenCtrl.text.trim();
    if (token.isEmpty) {
      _showSnack('Paste your Meta User Access Token (EAA...) first.');
      return;
    }
    setState(() => _connectingMeta = true);
    try {
      final res = await http.post(
        Uri.parse('$apiUrl/api/accounts/meta-token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userToken': token}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['ok'] == true) {
        _metaTokenCtrl.clear();
        final list = (data['connected'] as List?) ?? [];
        if (list.isEmpty) {
          _showSnack('Token valid, but no Facebook Pages found on this account.');
        } else {
          _showSnack('Connected: ${list.map((e) => "${e['platform']} (${e['handle']})").join(", ")}');
        }
        await _fetchConnectedAccounts();
      } else {
        _showSnack('Failed: ${data['error'] ?? res.body}');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      if (mounted) setState(() => _connectingMeta = false);
    }
  }

  Widget _buildConnectTab(ColorScheme cs) {
    const metaOauthUrl = '$apiUrl/auth/meta/login';
    return RefreshIndicator(
      onRefresh: _fetchConnectedAccounts,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Connect Channels',
                    style: TextStyle(
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    'Synced live with your backend OAuth accounts',
                    style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
              IconButton.filledTonal(
                onPressed: _fetchConnectedAccounts,
                tooltip: 'Refresh connected accounts',
                icon: const Icon(Icons.refresh_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Real Meta OAuth 1-Click Card
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFECEEFF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connect Instagram & Facebook (Meta OAuth)',
                  style: TextStyle(
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF181826),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Open the OAuth login link below in your browser, approve permissions, then tap Refresh.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF424753)),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    metaOauthUrl,
                    style: TextStyle(
                      fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
                      fontSize: 11.5,
                      color: const Color(0xFF181826),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () {
                        Clipboard.setData(
                          const ClipboardData(text: metaOauthUrl),
                        );
                        _showSnack('OAuth Login link copied! Open it in a browser tab.');
                      },
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Copy Login Link'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _fetchConnectedAccounts,
                      icon: const Icon(Icons.sync_rounded, size: 16),
                      label: const Text('Refresh Status'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
                const Text(
                  'Or paste User Access Token from developers.facebook.com/tools/explorer',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF424753), fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _metaTokenCtrl,
                        decoration: InputDecoration(
                          hintText: 'EAA...',
                          filled: true,
                          fillColor: Colors.white,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _connectingMeta ? null : _connectWithMetaToken,
                      child: Text(_connectingMeta ? 'Linking...' : 'Connect'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          ..._accounts.map((acc) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: acc.color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: PlatformBrandIcon(platform: acc.name, size: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(acc.name,
                            style: TextStyle(
                                fontFamily: GoogleFonts.poppins().fontFamily,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface)),
                        const SizedBox(height: 2),
                        Text(
                          acc.connected
                              ? 'Connected · ${acc.handle.isNotEmpty ? acc.handle : "Active"}'
                              : 'Not connected',
                          style: TextStyle(
                            fontSize: 12,
                            color: acc.connected
                                ? const Color(0xFF047857)
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (acc.connected && acc.id != 'telegram')
                    TextButton(
                      onPressed: () => _disconnectPlatform(acc),
                      child: const Text('Disconnect',
                          style: TextStyle(color: Color(0xFFBA1A1A))),
                    )
                  else
                    FilledButton.tonal(
                      onPressed: () {
                        if (acc.id == 'instagram' || acc.id == 'facebook') {
                          Clipboard.setData(
                            const ClipboardData(text: metaOauthUrl),
                          );
                          _showSnack('Copied Meta OAuth URL — paste in browser to connect!');
                        } else {
                          _openConnectDialog(acc);
                        }
                      },
                      child: Text(acc.connected ? 'Manage' : 'Connect'),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
