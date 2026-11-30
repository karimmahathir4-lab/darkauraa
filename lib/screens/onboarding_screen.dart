import 'dart:async';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../ads/ad_service.dart';
import '../app_state.dart';
import '../localization.dart';
import '../purchases/pro_service.dart';
import '../theme.dart';
import 'pro_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.state, super.key});
  final AppState state;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pages = PageController();
  int _page = 0;
  bool _working = false;

  bool get _isApplePlatform => defaultTargetPlatform == TargetPlatform.iOS;

  // Language options
  static const List<(String, String, String, String)> _languages = [
    ('en', 'English', 'English', '🇺🇸'),
    ('es', 'Español', 'Spanish', '🇪🇸'),
    ('pt', 'Português', 'Portuguese', '🇧🇷'),
    ('ar', 'العربية', 'Arabic', '🇸🇦'),
  ];

  // Survey selections
  String? _selectedGoal;
  String? _selectedPlayStyle;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish({required bool requestTracking, bool openPaywall = true}) async {
    if (_working) return;
    setState(() => _working = true);
    if (requestTracking && _isApplePlatform) {
      try {
        final status = await AppTrackingTransparency.trackingAuthorizationStatus;
        if (status == TrackingStatus.notDetermined) {
          await AppTrackingTransparency.requestTrackingAuthorization();
        }
      } catch (_) {
        // ATT is optional
      }
    }
    await widget.state.completeOnboarding();
    await AuraProService.instance.initialize(widget.state);
    unawaited(AuraAds.instance.initialize());

    if (openPaywall && mounted && !widget.state.isPro) {
      await widget.state.markInitialPaywallSeen();
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProScreen(state: widget.state),
        ),
      );
    }
  }

  void _next() {
    const totalPages = 5;
    if (_page < totalPages - 1) {
      _pages.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finish(requestTracking: true, openPaywall: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const totalPages = 5;
    final isLast = _page == totalPages - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            children: <Widget>[
              // Top navigation bar
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0x33E11D2E),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.bolt, color: AuraColors.red, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'DARK AURA',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (_page < totalPages - 1)
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white60,
                        textStyle: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onPressed: _working
                          ? null
                          : () => _finish(requestTracking: false, openPaywall: true),
                      child: Text(context.tr('Skip')),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Progress bar
              Row(
                children: <Widget>[
                  for (var i = 0; i < totalPages; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        height: 4,
                        decoration: BoxDecoration(
                          color: _page >= i
                              ? AuraColors.red
                              : const Color(0xFF26262D),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: _page >= i
                              ? const [
                                  BoxShadow(
                                    color: Color(0x66E11D2E),
                                    blurRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Page contents
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (index) => setState(() => _page = index),
                  children: <Widget>[
                    _buildLanguagePage(),
                    _buildValuePropPage(),
                    _buildPersonalizationPage(),
                    _buildProVipTeaserPage(),
                    _buildPermissionsAndLaunchPage(),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Bottom CTA button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFF303E),
                        Color(0xFFE11D2E),
                        Color(0xFFB01220),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66E11D2E),
                        blurRadius: 18,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _working ? null : _next,
                    child: _working
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                context.tr(isLast ? 'Unlock Pro & Continue' : 'Continue'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                isLast ? Icons.workspace_premium : Icons.arrow_forward_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              // Apple ATT secondary button on last slide
              if (isLast && _isApplePlatform) ...<Widget>[
                const SizedBox(height: 6),
                TextButton(
                  onPressed: _working
                      ? null
                      : () => _finish(requestTracking: false, openPaywall: true),
                  child: Text(
                    context.tr('Continue without tracking'),
                    style: const TextStyle(fontSize: 12, color: Colors.white54),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // --- SLIDE 1: Choose Language with Animations ---
  Widget _buildLanguagePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFE11D2E), Color(0xFFFF5252)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x66E11D2E),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.language_rounded, color: Colors.white, size: 36),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              context.tr('Choose Your Language'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              context.tr('Select your preferred language to customize your aim experience'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Animated Language Selection Cards
          for (final lang in _languages) ...[
            _LanguageCard(
              code: lang.$1,
              name: lang.$2,
              subtitle: lang.$3,
              flag: lang.$4,
              isSelected: widget.state.languageCode == lang.$1,
              onTap: () async {
                await widget.state.setLanguage(lang.$1);
                setState(() {});
              },
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  // --- SLIDE 2: Pro Aim Engine Value Proposition ---
  Widget _buildValuePropPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: 10),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x88E11D2E),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF26262E), Color(0xFF141418)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: AuraColors.red.withValues(alpha: 0.6), width: 1.5),
                  ),
                  child: const Icon(Icons.gps_fixed_rounded, color: AuraColors.red, size: 36),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Colors.white, Color(0xFFFFB3B3), Color(0xFFFF303E)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ).createShader(bounds),
            child: Center(
              child: Text(
                context.tr('Elite Precision & Sensi'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              context.tr('Transform your accuracy with instant headshot sensitivity and precision crosshairs'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.4),
            ),
          ),
          const SizedBox(height: 22),

          _FeatureBenefitRow(
            icon: Icons.auto_awesome,
            title: context.tr('AI Sensi Generator'),
            subtitle: context.tr('Calculate optimal dpi & touch response for your exact device'),
          ),
          const SizedBox(height: 12),
          _FeatureBenefitRow(
            icon: Icons.center_focus_strong,
            title: context.tr('Custom Crosshairs & Ball Overlay'),
            subtitle: context.tr('Zero-delay reticle styles to lock your visual focus on targets'),
          ),
          const SizedBox(height: 12),
          _FeatureBenefitRow(
            icon: Icons.speed,
            title: context.tr('Live FPS & Thermal Telemetry'),
            subtitle: context.tr('Device Info telemetry for refresh rate, battery temp & smooth play'),
          ),
        ],
      ),
    );
  }

  // --- SLIDE 3: Interactive Goal Personalization Quiz ---
  Widget _buildPersonalizationPage() {
    final goals = [
      ('headshots', context.tr('Master 1-Tap Headshots'), Icons.star_rounded, '92% of Pro users select this'),
      ('flick', context.tr('Faster Flick & Reaction Time'), Icons.flash_on_rounded, 'Boost reaction speed by 35%'),
      ('smooth', context.tr('Smoother Tracking & No Recoil'), Icons.timeline_rounded, 'Perfect recoil compensation'),
    ];

    final styles = [
      ('phone', context.tr('Mobile / Touch'), Icons.phone_android_rounded),
      ('tablet', context.tr('Tablet / iPad'), Icons.tablet_mac_rounded),
      ('claw', context.tr('4-Finger Claw'), Icons.pan_tool_alt_rounded),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: 6),
          Text(
            context.tr('Personalize Your Drill Plan'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('Tell us your target so we can calibrate your sensitivity algorithms:'),
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 18),

          Text(
            context.tr('PRIMARY GOAL'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AuraColors.red,
            ),
          ),
          const SizedBox(height: 8),

          for (final goal in goals) ...[
            _QuizOptionCard(
              title: goal.$2,
              badge: goal.$4,
              icon: goal.$3,
              isSelected: _selectedGoal == goal.$1,
              onTap: () => setState(() => _selectedGoal = goal.$1),
            ),
            const SizedBox(height: 8),
          ],

          const SizedBox(height: 14),
          Text(
            context.tr('PLAY STYLE'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AuraColors.red,
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              for (final style in styles)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _selectedPlayStyle = style.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                        decoration: BoxDecoration(
                          color: _selectedPlayStyle == style.$1
                              ? const Color(0x33E11D2E)
                              : const Color(0xFF191920),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedPlayStyle == style.$1
                                ? AuraColors.red
                                : const Color(0x22FFFFFF),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              style.$3,
                              color: _selectedPlayStyle == style.$1
                                  ? AuraColors.red
                                  : Colors.white70,
                              size: 20,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              style.$2,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _selectedPlayStyle == style.$1
                                    ? Colors.white
                                    : Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // --- SLIDE 4: Pro VIP Teaser & Social Proof ---
  Widget _buildProVipTeaserPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        children: <Widget>[
          const SizedBox(height: 6),
          // Crown Hero
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB300), Color(0xFFE11D2E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66E11D2E),
                  blurRadius: 26,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: Color(0x44FFB300),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(3),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: Image.asset(
                'assets/paywall_rabbit_crown.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x33FFB300),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x88FFB300)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.workspace_premium, color: Color(0xFFFFD54F), size: 14),
                const SizedBox(width: 4),
                Text(
                  context.tr('VIP PRO ACCESS'),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFFD54F),
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          Text(
            context.tr('Unleash Pro Tier Performance'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('Over 150,000+ competitive players use Dark Aura to rank up faster.'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.35),
          ),
          const SizedBox(height: 18),

          // Comparison matrix card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF14141A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x22FFFFFF)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('FEATURES'),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white54),
                    ),
                    Row(
                      children: [
                        Text(context.tr('FREE'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white54)),
                        const SizedBox(width: 22),
                        const Text('PRO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AuraColors.red)),
                      ],
                    ),
                  ],
                ),
                const Divider(color: Color(0x22FFFFFF), height: 18),
                _ComparisonRow(title: context.tr('No Ads Experience'), free: false, pro: true),
                _ComparisonRow(title: context.tr('Live FPS & Device Info'), free: false, pro: true),
                _ComparisonRow(title: context.tr('Custom Ball & Crosshair Overlay'), free: false, pro: true),
                _ComparisonRow(title: context.tr('Unlimited Training Drills'), free: false, pro: true),
                _ComparisonRow(title: context.tr('Pro VIP App Icon'), free: false, pro: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SLIDE 5: Permissions & Launch ---
  Widget _buildPermissionsAndLaunchPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: const Color(0x22E11D2E),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AuraColors.redBorder),
              ),
              child: const Icon(Icons.verified_user_outlined, color: AuraColors.red, size: 38),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              _isApplePlatform
                  ? context.tr('Privacy & Fair Play')
                  : context.tr('Privacy and control'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              _isApplePlatform
                  ? context.tr('Dark Aura uses AppLovin to show ads. If you allow tracking, its ad partners may use identifiers to measure ads and make them more relevant. Ads may still appear if you decline.')
                  : context.tr('Your progress stays on this device. All custom sensitivity parameters and drill achievements are securely stored locally.'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: AuraColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF14141A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x1AFFFFFF)),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_rounded, color: Colors.greenAccent, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Safe & Compliant'),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.tr('100% ban-free. We never alter game memory or external files.'),
                        style: const TextStyle(fontSize: 11, color: Colors.white60),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Animated Language Card Component ---
class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.code,
    required this.name,
    required this.subtitle,
    required this.flag,
    required this.isSelected,
    required this.onTap,
  });

  final String code;
  final String name;
  final String subtitle;
  final String flag;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0x29E11D2E) : const Color(0xFF16161D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AuraColors.red : const Color(0x22FFFFFF),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  const BoxShadow(
                    color: Color(0x44E11D2E),
                    blurRadius: 14,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? const Color(0xFFFF8A92) : Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedScale(
              scale: isSelected ? 1.0 : 0.8,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AuraColors.red : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? AuraColors.red : Colors.white30,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Feature Benefit Row Component ---
class _FeatureBenefitRow extends StatelessWidget {
  const _FeatureBenefitRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF16161D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x18FFFFFF)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0x26E11D2E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AuraColors.red, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Colors.white60,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Quiz Option Card Component ---
class _QuizOptionCard extends StatelessWidget {
  const _QuizOptionCard({
    required this.title,
    required this.badge,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String badge;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0x29E11D2E) : const Color(0xFF16161D),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AuraColors.red : const Color(0x22FFFFFF),
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AuraColors.red : Colors.white60,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    badge,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isSelected ? const Color(0xFFFF8A92) : Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AuraColors.red : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AuraColors.red : Colors.white24,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// --- Comparison Row Component ---
class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.title,
    required this.free,
    required this.pro,
  });

  final String title;
  final bool free;
  final bool pro;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ),
          Row(
            children: [
              SizedBox(
                width: 32,
                child: Center(
                  child: Icon(
                    free ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    size: 16,
                    color: free ? Colors.white70 : Colors.white24,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 32,
                child: Center(
                  child: Icon(
                    pro ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    size: 18,
                    color: pro ? AuraColors.red : Colors.white24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
