import 'package:flutter/material.dart';

/// Exact DigiMama design tokens preserved from the Figma Make React codebase
/// with WCAG 2.2 AA contrast-safe pairings.
abstract final class DigiMamaColors {
  // Surfaces & Canvas
  static const Color canvas = Color(0xFFF3F4F6);
  static const Color canvasAsha = Color(0xFFF4F5F6);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF7FAF9);
  static const Color borderSubtle = Color(0xFFECEFF2);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color inputBorder = Color(0xFFE2E8F0);

  // Brand Mint & Teal
  static const Color deepTeal = Color(0xFF123047);
  static const Color primaryTeal = Color(0xFF087E8B);
  static const Color mintTop = Color(0xFF6ED3AC);
  static const Color mintBottom = Color(0xFF63C89F);
  static const Color mintProfileBottom = Color(0xFF57C198);
  static const Color mintAccent = Color(0xFF75D5B5);
  static const Color mintPill = Color(0xFF6DD2AC);
  static const Color lightMint = Color(0xFFE5F7F0);
  static const Color lightMintActive = Color(0xFFE8F8F1);
  static const Color onlineGreen = Color(0xFF38B78C);

  // Insights Screen Gradient
  static const Color insightsGradientTop = Color(0xFFCEF2E6);
  static const Color insightsGradientMid = Color(0xFFE8F4FA);
  static const Color insightsGradientBottom = Color(0xFFF4F6F8);

  // Pastel Bento Cards & Icon Circles
  static const Color coralCard = Color(0xFFF8C2BA);
  static const Color coralCircle = Color(0xFFC79690);
  static const Color coralBadge = Color(0xFFF6C4BD);
  static const Color coralTintStart = Color(0xFFFDF3F2);

  static const Color butterCard = Color(0xFFFFE6A4);
  static const Color butterPrompt = Color(0xFFFFE7A5);
  static const Color butterCircle = Color(0xFFCCBA8B);
  static const Color butterTint = Color(0xFFFFF4D6);
  static const Color butterBadgeBg = Color(0xFFFFF3CC);
  static const Color butterBadgeText = Color(0xFF8B6410);
  static const Color butterSubtext = Color(0xFF5D5337);
  static const Color butterHeadingAccent = Color(0xFF7D5B14);

  static const Color skyCard = Color(0xFFC4E4FA);
  static const Color skyCircle = Color(0xFFC7E3FA);
  static const Color skyTintStart = Color(0xFFEEF6FD);
  static const Color mintTintStart = Color(0xFFEDF9F4);

  // Neutrals & Text (WCAG AA compliant on white & canvas)
  static const Color charcoal = Color(0xFF16181A);
  static const Color textHeading = Color(0xFF111315);
  static const Color textPrimary = Color(0xFF14171A);
  static const Color textBody = Color(0xFF374151);
  static const Color textSecondary = Color(0xFF5C646C);
  static const Color textMuted = Color(0xFF4B5563);
  static const Color textSubtle = Color(0xFF6B7280);
  static const Color textPlaceholder = Color(0xFF9CA3AF);

  // Semantic Alerts & Status
  static const Color notificationDot = Color(0xFFF27D72);
  static const Color urgentBg = Color(0xFFFEF2F2);
  static const Color urgentBorder = Color(0xFFFECACA);
  static const Color urgentTitle = Color(0xFF991B1B);
  static const Color urgentBody = Color(0xFF7F1D1D);
  static const Color warningText = Color(0xFFC2410C);

  // Gradients
  static const LinearGradient mintPanelGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [mintTop, mintBottom],
  );

  static const LinearGradient profileCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mintTop, mintProfileBottom],
  );

  static const LinearGradient insightsBackgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [insightsGradientTop, insightsGradientMid, insightsGradientBottom],
  );

  static const LinearGradient progressBarGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [mintTop, butterCard],
  );
}
