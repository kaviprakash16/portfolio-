import 'dart:ui';
import 'package:flutter/material.dart';

enum PortfolioTheme {
  cyberNeon,
  linenWalnut,
}

class ThemeConfig {
  final String name;
  final Color bg;
  final Color card;
  final Color border;
  final Color accent1;
  final Color accent2;
  final Color accent3;
  final Color textPrimary;
  final Color textSecondary;
  final bool isDark;
  final IconData icon;

  const ThemeConfig({
    required this.name,
    required this.bg,
    required this.card,
    required this.border,
    required this.accent1,
    required this.accent2,
    required this.accent3,
    required this.textPrimary,
    required this.textSecondary,
    required this.isDark,
    required this.icon,
  });
}

const Map<PortfolioTheme, ThemeConfig> kThemes = {
  PortfolioTheme.cyberNeon: ThemeConfig(
    name: 'Cyber Neon',
    bg: Color(0xFF080B14),
    card: Color(0xFF0D1117),
    border: Color(0xFF1C2333),
    accent1: Color(0xFF00F5FF),
    accent2: Color(0xFFBF00FF),
    accent3: Color(0xFFFF006E),
    textPrimary: Colors.white,
    textSecondary: Color(0xFF8B9BB4),
    isDark: true,
    icon: Icons.bolt_rounded,
  ),
  PortfolioTheme.linenWalnut: ThemeConfig(
    name: 'Linen & Walnut',
    bg: Color(0xFFFAF6F0),
    card: Color(0xFFFFFFFF),
    border: Color(0xFFE8D5B7),
    accent1: Color(0xFF7A5C30),
    accent2: Color(0xFFC8A97A),
    accent3: Color(0xFF8B4513),
    textPrimary: Color(0xFF3A2A14),
    textSecondary: Color(0xFF8B6914),
    isDark: false,
    icon: Icons.coffee_rounded,
  ),
};
