import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:math' as math;
import 'dart:async';
import 'theme.dart';
import 'constant.dart';

void main() {
  runApp(const PortfolioApp());
}

// ─── THEME NOTIFIER ──────────────────────────────────────────────────────────

class ThemeNotifier extends ChangeNotifier {
  PortfolioTheme _current = PortfolioTheme.cyberNeon;
  PortfolioTheme get current => _current;
  ThemeConfig get config => kThemes[_current]!;

  void set(PortfolioTheme t) {
    _current = t;
    notifyListeners();
  }
}

final themeNotifier = ThemeNotifier();

// ── HOW TO ADD YOUR PHOTO ────────────────────────────────────────────────────
// 1. Create folder: assets/images/
// 2. Copy your photo in, e.g. assets/images/photo.jpg
// 3. In pubspec.yaml uncomment:
//      assets:
//        - assets/images/photo.jpg
// 4. Change kPhotoAsset below to: 'assets/images/photo.jpg'
// ← set your path here when ready

// ── HOW TO ADD YOUR RESUME ───────────────────────────────────────────────────
// 1. Upload your resume PDF to Google Drive
// 2. Share → "Anyone with the link can view" → Copy link
// 3. Link looks like: https://drive.google.com/file/d/YOUR_FILE_ID/view
// 4. Replace YOUR_FILE_ID below with the ID from that link
const String kResumeUrl =
    'https://drive.google.com/file/d/1iVsWQs-jqY23iRh1R1zahAYRq7f51wGA/view?usp=drive_link';

Future<void> _launchResume() async {
  final uri = Uri.parse(kResumeUrl);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Future<void> _launchURL(String url) async {
  final Uri uri = Uri.parse(url);

  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    throw 'Could not launch $url';
  }
}

// ─── SKILLS ──────────────────────────────────────────────────────────────────

final List<Map<String, dynamic>> kSkills = [
  {'name': 'Business Analysis (CCBA)', 'level': 0.95},
  {'name': 'Frappe / ERPNext', 'level': 0.85},
  {'name': 'SQL / Databases', 'level': 0.88},
  {'name': 'Flutter / Dart', 'level': 0.82},
  {'name': 'Requirement Engineering', 'level': 0.92},
  {'name': 'Agile / Scrum', 'level': 0.84},
];

// ─── PROJECTS ────────────────────────────────────────────────────────────────

final List<Map<String, dynamic>> kProjects = [
  {
    'title': 'EXCISE & TASMAC SCM',
    'desc':
        'Worked as Business Analyst on the Integrated Supply Chain Management System for Tamil Nadu TASMAC & Excise Dept — leading requirement gathering, process mapping and stakeholder coordination across procurement, inventory and distribution.',
    'tags': ['ERP', 'Supply Chain', 'Node.js'],
    'icon': Icons.local_shipping_rounded,
  },
  {
    'title': 'TANCEM ERP',
    'desc':
        'Contributed as Business Analyst in the ERP implementation for Tamil Nadu Cements Corporation — eliciting requirements, authoring FRS documents and liaising between business units and the dev team across manufacturing, HR modules.',
    'tags': ['ERPNext', 'Frappe', 'Business Analysis'],
    'icon': Icons.precision_manufacturing_rounded,
  },
  {
    'title': 'IRT ERP',
    'desc':
        'Engaged as Business Analyst throughout the full project lifecycle for IRT — conducting requirement elicitation, preparing FRS documentation, coordinating UAT and supporting go-live across multiple departments.',
    'tags': ['ERP', 'Requirements', 'UAT'],
    'icon': Icons.account_tree_rounded,
  },
  {
    'title': 'ClientSync CRM',
    'desc':
        'Took dual ownership as Business Analyst and Developer — running stakeholder interviews, preparing the BRD and delivering the solution end-to-end using Flutter, showcasing full BA-to-Dev capability.',
    'tags': ['Flutter', 'Dart', 'Supabase'],
    'icon': Icons.people_rounded,
  },
];

// ─── RESPONSIVE HELPER ───────────────────────────────────────────────────────

bool isWide(BuildContext context) => MediaQuery.of(context).size.width > 700;

// ─── APP ─────────────────────────────────────────────────────────────────────

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key});

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  @override
  void initState() {
    super.initState();
    themeNotifier.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final cfg = themeNotifier.config;
    return MaterialApp(
      title: 'Kaviprakash T A — Portfolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: cfg.isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: cfg.bg,
        colorScheme: ColorScheme(
          brightness: cfg.isDark ? Brightness.dark : Brightness.light,
          primary: cfg.accent1,
          secondary: cfg.accent2,
          surface: cfg.card,
          error: Colors.red,
          onPrimary: cfg.isDark ? Colors.black : Colors.white,
          onSecondary: cfg.isDark ? Colors.black : Colors.white,
          onSurface: cfg.textPrimary,
          onError: Colors.white,
        ),
      ),
      home: const PortfolioHome(),
    );
  }
}

// ─── HOME ────────────────────────────────────────────────────────────────────

class PortfolioHome extends StatefulWidget {
  const PortfolioHome({super.key});

  @override
  State<PortfolioHome> createState() => _PortfolioHomeState();
}

class _PortfolioHomeState extends State<PortfolioHome>
    with TickerProviderStateMixin {
  late final AnimationController _bgCtrl;
  late final AnimationController _entranceCtrl;
  late final ScrollController _scroll;
  int _activeNav = 0;
  final List<GlobalKey> _sectionKeys = List.generate(4, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..forward();
    _scroll = ScrollController();
    themeNotifier.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _entranceCtrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollTo(int index) {
    setState(() => _activeNav = index);
    final ctx = _sectionKeys[index].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = themeNotifier.config;
    return Scaffold(
      backgroundColor: cfg.bg,
      body: Stack(
        children: [
          cfg.isDark
              ? AnimatedBackground(controller: _bgCtrl, cfg: cfg)
              : _LightBackground(cfg: cfg),
          CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverToBoxAdapter(
                child: _NavBar(
                  active: _activeNav,
                  onTap: _scrollTo,
                  entranceCtrl: _entranceCtrl,
                  cfg: cfg,
                ),
              ),
              SliverToBoxAdapter(
                child: HeroSection(
                  key: _sectionKeys[0],
                  entranceCtrl: _entranceCtrl,
                  onCTATap: () => _scrollTo(2),
                  cfg: cfg,
                ),
              ),
              SliverToBoxAdapter(
                  child: AboutSection(key: _sectionKeys[1], cfg: cfg)),
              SliverToBoxAdapter(
                  child: SkillsSection(key: _sectionKeys[2], cfg: cfg)),
              SliverToBoxAdapter(
                  child: ProjectsSection(key: _sectionKeys[3], cfg: cfg)),
              SliverToBoxAdapter(child: ContactSection(cfg: cfg)),
              SliverToBoxAdapter(child: _Footer(cfg: cfg)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── BACKGROUNDS ─────────────────────────────────────────────────────────────

class AnimatedBackground extends StatelessWidget {
  final AnimationController controller;
  final ThemeConfig cfg;
  const AnimatedBackground(
      {super.key, required this.controller, required this.cfg});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) => CustomPaint(
        painter: _DarkBgPainter(controller.value, cfg),
        size: Size.infinite,
      ),
    );
  }
}

class _DarkBgPainter extends CustomPainter {
  final double t;
  final ThemeConfig cfg;
  _DarkBgPainter(this.t, this.cfg);

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = cfg.border.withOpacity(0.4)
      ..strokeWidth = 0.5;
    const step = 60.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    _drawOrb(canvas, size, 0.15, 0.18, cfg.accent1, t);
    _drawOrb(canvas, size, 0.85, 0.35, cfg.accent2, 1 - t);
    _drawOrb(canvas, size, 0.50, 0.75, cfg.accent3, t * 0.7 + 0.15);
  }

  void _drawOrb(
      Canvas c, Size s, double fx, double fy, Color color, double phase) {
    final x = s.width * fx + math.sin(phase * math.pi * 2) * 40;
    final y = s.height * fy + math.cos(phase * math.pi * 2) * 30;
    final paint = Paint()
      ..shader =
          RadialGradient(colors: [color.withOpacity(0.18), Colors.transparent])
              .createShader(Rect.fromCircle(center: Offset(x, y), radius: 280));
    c.drawCircle(Offset(x, y), 280, paint);
  }

  @override
  bool shouldRepaint(_DarkBgPainter old) => old.t != t;
}

class _LightBackground extends StatelessWidget {
  final ThemeConfig cfg;
  const _LightBackground({required this.cfg});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LightBgPainter(cfg),
      size: Size.infinite,
    );
  }
}

class _LightBgPainter extends CustomPainter {
  final ThemeConfig cfg;
  _LightBgPainter(this.cfg);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = cfg.bg);
    final dotPaint = Paint()..color = cfg.accent1.withOpacity(0.07);
    const step = 38.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_LightBgPainter old) => false;
}

// ─── NAV BAR ─────────────────────────────────────────────────────────────────

class _NavBar extends StatelessWidget {
  final int active;
  final ValueChanged<int> onTap;
  final AnimationController entranceCtrl;
  final ThemeConfig cfg;
  const _NavBar({
    required this.active,
    required this.onTap,
    required this.entranceCtrl,
    required this.cfg,
  });

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final slide = Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: entranceCtrl,
            curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic)));
    final labels = ['Home', 'About', 'Skills', 'Projects'];

    return SlideTransition(
      position: slide,
      child: Container(
        margin: EdgeInsets.fromLTRB(wide ? 40 : 14, 14, wide ? 40 : 14, 0),
        padding: EdgeInsets.symmetric(
            horizontal: wide ? 26 : 14, vertical: wide ? 13 : 10),
        decoration: BoxDecoration(
          color: cfg.card.withOpacity(0.95),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cfg.border),
          boxShadow: [
            BoxShadow(
                color: cfg.accent1.withOpacity(0.07),
                blurRadius: 20,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (r) =>
                  LinearGradient(colors: [cfg.accent1, cfg.accent2])
                      .createShader(r),
              child: Text('KT.',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: wide ? 22 : 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white)),
            ),
            const Spacer(),
            ...List.generate(labels.length, (i) {
              final isActive = active == i;
              return GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(left: 4),
                  padding: EdgeInsets.symmetric(
                      horizontal: wide ? 14 : 8, vertical: 7),
                  decoration: BoxDecoration(
                    color: isActive
                        ? cfg.accent1.withOpacity(0.13)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: isActive ? cfg.accent1 : Colors.transparent),
                  ),
                  child: Text(
                    wide ? labels[i] : labels[i][0],
                    style: TextStyle(
                      color: isActive ? cfg.accent1 : cfg.textSecondary,
                      fontSize: wide ? 13 : 12,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(width: 8),
            _ThemeSwitcherBtn(cfg: cfg),
          ],
        ),
      ),
    );
  }
}

// ─── THEME SWITCHER ──────────────────────────────────────────────────────────

class _ThemeSwitcherBtn extends StatelessWidget {
  final ThemeConfig cfg;
  const _ThemeSwitcherBtn({required this.cfg});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => _ThemeSheet(cfg: cfg),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: cfg.accent1.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cfg.accent1.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.palette_rounded, color: cfg.accent1, size: 15),
            const SizedBox(width: 5),
            Text('Theme',
                style: TextStyle(
                    color: cfg.accent1,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _ThemeSheet extends StatelessWidget {
  final ThemeConfig cfg;
  const _ThemeSheet({required this.cfg});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cfg.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cfg.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                  color: cfg.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Row(children: [
            Icon(Icons.palette_rounded, color: cfg.accent1, size: 20),
            const SizedBox(width: 10),
            Text('Choose Theme',
                style: TextStyle(
                    color: cfg.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: kThemes.entries.map((entry) {
              final isSelected = themeNotifier.current == entry.key;
              final t = entry.value;
              return GestureDetector(
                onTap: () {
                  themeNotifier.set(entry.key);
                  Navigator.pop(context);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? t.accent1.withOpacity(0.12) : cfg.bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: isSelected ? t.accent1 : cfg.border,
                        width: isSelected ? 2 : 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              colors: [t.accent1, t.accent2],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight),
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t.name,
                              style: TextStyle(
                                  color:
                                      isSelected ? t.accent1 : cfg.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700)),
                          Text(t.isDark ? 'Dark' : 'Light',
                              style: TextStyle(
                                  color: cfg.textSecondary, fontSize: 10)),
                        ],
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.check_circle_rounded,
                            color: t.accent1, size: 16),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─── HERO SECTION ────────────────────────────────────────────────────────────

class HeroSection extends StatefulWidget {
  final AnimationController entranceCtrl;
  final VoidCallback onCTATap;
  final ThemeConfig cfg;
  const HeroSection({
    super.key,
    required this.entranceCtrl,
    required this.onCTATap,
    required this.cfg,
  });

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final cfg = widget.cfg;
    final fade = CurvedAnimation(
        parent: widget.entranceCtrl,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOut));
    final slide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: widget.entranceCtrl,
            curve: const Interval(0.3, 0.9, curve: Curves.easeOutCubic)));

    final textCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GlowBadge(pulse: _pulse, cfg: cfg),
        const SizedBox(height: 24),
        ShaderMask(
          shaderCallback: (r) =>
              LinearGradient(colors: [cfg.textPrimary, cfg.textSecondary])
                  .createShader(r),
          child: Text(kName,
              style: TextStyle(
                  fontSize: wide ? 52 : 34,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.05,
                  letterSpacing: -1.5)),
        ),
        const SizedBox(height: 8),
        _TypewriterText(text: kRole, cfg: cfg),
        const SizedBox(height: 20),
        Text(kBio,
            style: TextStyle(
                color: cfg.textSecondary,
                fontSize: wide ? 15 : 13,
                height: 1.7)),
        const SizedBox(height: 32),
        Wrap(spacing: 14, runSpacing: 12, children: [
          _AccentButton(
              label: 'View Projects',
              onTap: widget.onCTATap,
              filled: true,
              cfg: cfg),
          _AccentButton(
              label: 'Download CV',
              onTap: _launchResume,
              filled: false,
              cfg: cfg),
        ]),
        const SizedBox(height: 44),
        _StatsRow(cfg: cfg),
      ],
    );

    final avatar = _AvatarWidget(cfg: cfg, size: wide ? 200 : 130);

    return Padding(
      padding: EdgeInsets.fromLTRB(
          wide ? 48 : 20, wide ? 80 : 48, wide ? 48 : 20, wide ? 80 : 48),
      child: FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: slide,
          child: wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(flex: 3, child: textCol),
                  const SizedBox(width: 48),
                  avatar,
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(child: avatar),
                  const SizedBox(height: 32),
                  textCol,
                ]),
        ),
      ),
    );
  }
}

// ─── AVATAR ──────────────────────────────────────────────────────────────────

class _AvatarWidget extends StatelessWidget {
  final ThemeConfig cfg;
  final double size;
  const _AvatarWidget({required this.cfg, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
            colors: [cfg.accent1, cfg.accent2, cfg.accent3],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        boxShadow: [
          BoxShadow(
              color: cfg.accent1.withOpacity(0.4),
              blurRadius: 32,
              spreadRadius: 2),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: ClipOval(
        // Only try to load asset if kPhotoAsset is not null AND not empty
        child: (kPhotoAsset != null && kPhotoAsset!.isNotEmpty)
            ? Image.asset(
                kPhotoAsset!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _initials(),
              )
            : _initials(),
      ),
    );
  }

  Widget _initials() {
    return Container(
      color: cfg.card,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.7,
            height: size * 0.7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border:
                  Border.all(color: cfg.accent1.withOpacity(0.15), width: 1),
            ),
          ),
          Container(
            width: size * 0.5,
            height: size * 0.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: cfg.accent2.withOpacity(0.2), width: 1),
            ),
          ),
          Text('KT',
              style: TextStyle(
                  color: cfg.accent1,
                  fontSize: size * 0.28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3)),
        ],
      ),
    );
  }
}

class _GlowBadge extends StatelessWidget {
  final AnimationController pulse;
  final ThemeConfig cfg;
  const _GlowBadge({required this.pulse, required this.cfg});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulse,
      builder: (_, __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: cfg.accent1.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(50),
          color: cfg.accent1.withOpacity(0.07 + pulse.value * 0.05),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: cfg.accent1,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: cfg.accent1.withOpacity(0.6 + pulse.value * 0.4),
                    blurRadius: 8,
                    spreadRadius: 2)
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text('CCBA® Certified • Open to Opportunities',
              style: TextStyle(
                  color: cfg.accent1,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _TypewriterText extends StatefulWidget {
  final String text;
  final ThemeConfig cfg;
  const _TypewriterText({required this.text, required this.cfg});

  @override
  State<_TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<_TypewriterText> {
  String _displayed = '';
  int _idx = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), _start);
  }

  void _start() {
    _timer = Timer.periodic(const Duration(milliseconds: 45), (t) {
      if (_idx >= widget.text.length) {
        t.cancel();
        return;
      }
      if (mounted) {
        setState(() => _displayed = widget.text.substring(0, ++_idx));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      ShaderMask(
        shaderCallback: (r) =>
            LinearGradient(colors: [widget.cfg.accent1, widget.cfg.accent2])
                .createShader(r),
        child: Text(_displayed,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0.3)),
      ),
      Container(
          width: 2,
          height: 20,
          margin: const EdgeInsets.only(left: 2),
          color: widget.cfg.accent1),
    ]);
  }
}

class _AccentButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;
  final ThemeConfig cfg;
  const _AccentButton(
      {required this.label,
      required this.onTap,
      required this.filled,
      required this.cfg});

  @override
  State<_AccentButton> createState() => _AccentButtonState();
}

class _AccentButtonState extends State<_AccentButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final cfg = widget.cfg;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
          decoration: BoxDecoration(
            gradient: widget.filled
                ? LinearGradient(colors: [cfg.accent1, cfg.accent2])
                : null,
            border: widget.filled ? null : Border.all(color: cfg.accent1),
            borderRadius: BorderRadius.circular(14),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                        color: cfg.accent1.withOpacity(0.35), blurRadius: 20)
                  ]
                : [],
          ),
          child: Text(widget.label,
              style: TextStyle(
                  color: widget.filled
                      ? (cfg.isDark ? Colors.black : Colors.white)
                      : cfg.accent1,
                  fontWeight: FontWeight.w700,
                  fontSize: 14)),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final ThemeConfig cfg;
  const _StatsRow({required this.cfg});

  @override
  Widget build(BuildContext context) {
    final stats = [
      {'value': '3+', 'label': 'Years Experience'},
      {'value': '15+', 'label': 'Projects Delivered'},
      {'value': 'BA+Dev', 'label': 'Dual Expertise'},
    ];
    return Row(
      children: stats.map((s) {
        return Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ShaderMask(
              shaderCallback: (r) =>
                  LinearGradient(colors: [cfg.accent1, cfg.accent2])
                      .createShader(r),
              child: Text(s['value']!,
                  style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Colors.white)),
            ),
            Text(s['label']!,
                style: TextStyle(color: cfg.textSecondary, fontSize: 11)),
          ]),
        );
      }).toList(),
    );
  }
}

// ─── ABOUT SECTION ───────────────────────────────────────────────────────────

class AboutSection extends StatelessWidget {
  final ThemeConfig cfg;
  const AboutSection({super.key, required this.cfg});

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return _SectionWrapper(
      label: 'ABOUT ME',
      title: 'The Story Behind',
      cfg: cfg,
      child: Column(children: [
        _ThemedCard(
          cfg: cfg,
          child: wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _AvatarWidget(cfg: cfg, size: 90),
                  const SizedBox(width: 22),
                  Expanded(child: _AboutText(cfg: cfg)),
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(child: _AvatarWidget(cfg: cfg, size: 80)),
                  const SizedBox(height: 18),
                  _AboutText(cfg: cfg),
                ]),
        ),
        const SizedBox(height: 14),
        wide
            ? Row(children: [
                Expanded(
                    child: _InfoCard(
                        icon: Icons.location_on_rounded,
                        label: 'Location',
                        value: 'Tamil Nadu, India',
                        cfg: cfg)),
                const SizedBox(width: 12),
                Expanded(
                    child: _InfoCard(
                        icon: Icons.work_rounded,
                        label: 'Experience',
                        value: '3 Years BA + Dev',
                        cfg: cfg)),
                const SizedBox(width: 12),
                Expanded(
                    child: _InfoCard(
                        icon: Icons.psychology_rounded,
                        label: 'Passion',
                        value: 'Building Products',
                        cfg: cfg)),
              ])
            : Column(children: [
                _InfoCard(
                    icon: Icons.location_on_rounded,
                    label: 'Location',
                    value: 'Tamil Nadu, India',
                    cfg: cfg),
                const SizedBox(height: 10),
                _InfoCard(
                    icon: Icons.work_rounded,
                    label: 'Experience',
                    value: '3 Years BA + Dev',
                    cfg: cfg),
                const SizedBox(height: 10),
                _InfoCard(
                    icon: Icons.psychology_rounded,
                    label: 'Passion',
                    value: 'Building Products',
                    cfg: cfg),
              ]),
      ]),
    );
  }
}

class _AboutText extends StatelessWidget {
  final ThemeConfig cfg;
  const _AboutText({required this.cfg});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(kNameFull,
          style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: cfg.textPrimary)),
      const SizedBox(height: 4),
      Text(kRole, style: TextStyle(color: cfg.accent1, fontSize: 13)),
      const SizedBox(height: 10),
      Text(kBio,
          style:
              TextStyle(color: cfg.textSecondary, height: 1.65, fontSize: 13)),
    ]);
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final ThemeConfig cfg;
  const _InfoCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.cfg});

  @override
  Widget build(BuildContext context) {
    return _ThemedCard(
      cfg: cfg,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: cfg.accent1, size: 20),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: cfg.textSecondary, fontSize: 11)),
        const SizedBox(height: 3),
        Text(value,
            style: TextStyle(
                color: cfg.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 13)),
      ]),
    );
  }
}

// ─── SKILLS SECTION ──────────────────────────────────────────────────────────

class SkillsSection extends StatefulWidget {
  final ThemeConfig cfg;
  const SkillsSection({super.key, required this.cfg});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final cfg = widget.cfg;
    final colors = [cfg.accent1, cfg.accent2, cfg.accent3];

    Widget buildBar(int i) {
      final delay = i * 0.12;
      final anim = Tween<double>(begin: 0, end: kSkills[i]['level']).animate(
          CurvedAnimation(
              parent: _ctrl,
              curve: Interval(delay, (delay + 0.5).clamp(0.0, 1.0),
                  curve: Curves.easeOutCubic)));
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: _SkillBar(
            name: kSkills[i]['name'],
            anim: anim,
            color: colors[i % 3],
            cfg: cfg),
      );
    }

    return _SectionWrapper(
      label: 'SKILLS',
      title: 'Tools of the Trade',
      cfg: cfg,
      child: wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child:
                      Column(children: List.generate(3, (i) => buildBar(i)))),
              const SizedBox(width: 32),
              Expanded(
                  child: Column(
                      children: List.generate(3, (i) => buildBar(i + 3)))),
            ])
          : Column(children: List.generate(kSkills.length, buildBar)),
    );
  }
}

class _SkillBar extends StatelessWidget {
  final String name;
  final Animation<double> anim;
  final Color color;
  final ThemeConfig cfg;
  const _SkillBar(
      {required this.name,
      required this.anim,
      required this.color,
      required this.cfg});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(name,
                style: TextStyle(
                    color: cfg.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            Text('${(anim.value * 100).round()}%',
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w700, fontSize: 12)),
          ]),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: Stack(children: [
              Container(height: 7, color: cfg.border),
              FractionallySizedBox(
                widthFactor: anim.value,
                child: Container(
                  height: 7,
                  decoration: BoxDecoration(
                    gradient:
                        LinearGradient(colors: [color, color.withOpacity(0.5)]),
                    borderRadius: BorderRadius.circular(100),
                    boxShadow: [
                      BoxShadow(color: color.withOpacity(0.4), blurRadius: 6)
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

// ─── PROJECTS SECTION ────────────────────────────────────────────────────────

class ProjectsSection extends StatelessWidget {
  final ThemeConfig cfg;
  const ProjectsSection({super.key, required this.cfg});

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final cfg = this.cfg;
    final colors = [cfg.accent1, cfg.accent2, cfg.accent3, cfg.accent1];

    final List<Widget> cards = List.generate(
        kProjects.length,
        (i) => _ProjectCard(
            project: kProjects[i], color: colors[i % 3], cfg: cfg));

    return _SectionWrapper(
      label: 'MY WORK AS BA',
      title: "Projects I've\nAnalysed & Delivered",
      cfg: cfg,
      child: wide
          ? Column(children: [
              Row(children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 14),
                Expanded(child: cards[1]),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: cards[2]),
                const SizedBox(width: 14),
                Expanded(child: cards[3]),
              ]),
            ])
          : Column(
              children: cards
                  .map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 12), child: c))
                  .toList()),
    );
  }
}

class _ProjectCard extends StatefulWidget {
  final Map<String, dynamic> project;
  final Color color;
  final ThemeConfig cfg;
  const _ProjectCard(
      {required this.project, required this.color, required this.cfg});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
    _scale = Tween<double>(begin: 1.0, end: 1.02)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final color = widget.color;
    final cfg = widget.cfg;
    return MouseRegion(
      onEnter: (_) {
        setState(() => _hovered = true);
        _ctrl.forward();
      },
      onExit: (_) {
        setState(() => _hovered = false);
        _ctrl.reverse();
      },
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cfg.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: _hovered ? color.withOpacity(0.6) : cfg.border),
            boxShadow: _hovered
                ? [BoxShadow(color: color.withOpacity(0.18), blurRadius: 24)]
                : [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04), blurRadius: 8)
                  ],
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Icon(p['icon'] as IconData, color: color, size: 22),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_ios_rounded,
                  color: _hovered ? color : cfg.border, size: 15),
            ]),
            const SizedBox(height: 12),
            Text(p['title'],
                style: TextStyle(
                    color: cfg.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 15)),
            const SizedBox(height: 5),
            Text(p['desc'],
                style: TextStyle(
                    color: cfg.textSecondary, fontSize: 12, height: 1.5)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 5,
              children: (p['tags'] as List<String>).map((tag) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Text(tag,
                      style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w600)),
                );
              }).toList(),
            ),
          ]),
        ),
      ),
    );
  }
}

// ─── CONTACT SECTION ─────────────────────────────────────────────────────────

class ContactSection extends StatelessWidget {
  final ThemeConfig cfg;
  const ContactSection({required this.cfg});

  @override
  Widget build(BuildContext context) {
    return _SectionWrapper(
      label: 'CONTACT',
      title: "Let's Build\nSomething Great",
      cfg: cfg,
      child: _ThemedCard(
        cfg: cfg,
        child: Column(children: [
          ShaderMask(
            shaderCallback: (r) =>
                LinearGradient(colors: [cfg.accent1, cfg.accent2])
                    .createShader(r),
            child:
                const Icon(Icons.send_rounded, size: 40, color: Colors.white),
          ),
          const SizedBox(height: 14),
          Text(
            'Got a project that needs a BA who can also build it?\nOr just want to talk tech — my inbox is always open.',
            textAlign: TextAlign.center,
            style:
                TextStyle(color: cfg.textSecondary, fontSize: 13, height: 1.65),
          ),
          const SizedBox(height: 24),
          _AccentButton(
            label: 'takaviprakash@gmail.com',
            onTap: () {
              _launchURL('mailto:takaviprakash@gmail.com');
            },
            filled: true,
            cfg: cfg,
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              _SocialChip(
                icon: Icons.work_outline,
                label: 'LinkedIn',
                cfg: cfg,
                onTap: () {
                  _launchURL(
                      'https://www.linkedin.com/in/kaviprakash-thangamani-angamuthu-1a03aa193/');
                },
              ),
              _SocialChip(
                icon: Icons.work_outline,
                label: 'GitHub',
                cfg: cfg,
                onTap: () {
                  _launchURL('https://github.com/kaviprakash16');
                },
              ),
              _SocialChip(
                  icon: Icons.alternate_email, label: 'Twitter', cfg: cfg),
            ],
          ),
        ]),
      ),
    );
  }
}

class _SocialChip extends StatefulWidget {
  final IconData icon;
  final String label;
  final ThemeConfig cfg;
  final VoidCallback? onTap;
  const _SocialChip(
      {required this.icon, required this.label, required this.cfg, this.onTap});

  @override
  State<_SocialChip> createState() => _SocialChipState();
}

class _SocialChipState extends State<_SocialChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final cfg = widget.cfg;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: _hovered ? cfg.accent1.withOpacity(0.12) : cfg.border,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _hovered ? cfg.accent1 : cfg.border),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(widget.icon,
                color: _hovered ? cfg.accent1 : cfg.textSecondary, size: 15),
            const SizedBox(width: 7),
            Text(widget.label,
                style: TextStyle(
                    color: _hovered ? cfg.accent1 : cfg.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

// ─── SHARED ──────────────────────────────────────────────────────────────────

class _SectionWrapper extends StatelessWidget {
  final String label, title;
  final Widget child;
  final ThemeConfig cfg;
  const _SectionWrapper({
    required this.label,
    required this.title,
    required this.child,
    required this.cfg,
  });

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 48 : 20, 56, wide ? 48 : 20, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: TextStyle(
                color: cfg.accent1,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 3)),
        const SizedBox(height: 8),
        Text(title,
            style: TextStyle(
                color: cfg.textPrimary,
                fontSize: wide ? 34 : 26,
                fontWeight: FontWeight.w900,
                height: 1.15,
                letterSpacing: -0.8)),
        const SizedBox(height: 26),
        child,
      ]),
    );
  }
}

class _ThemedCard extends StatelessWidget {
  final Widget child;
  final ThemeConfig cfg;
  const _ThemedCard({required this.child, required this.cfg});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cfg.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cfg.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)
        ],
      ),
      child: child,
    );
  }
}

// ─── FOOTER ──────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  final ThemeConfig cfg;
  const _Footer({required this.cfg});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          '© 2026 Kaviprakash T A • Crafted with Flutter & ❤️',
          style: TextStyle(color: cfg.textSecondary, fontSize: 12),
        ),
      ),
    );
  }
}
