import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

// The PeraPal logo, drawn with Flutter widgets (no image file needed).
// A gradient rounded square with a piggy bank and a small gold peso coin.
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none, // lets the coin stick out of the corner
        children: [
          // Main rounded square with the gradient and a soft shadow.
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(size * 0.3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.savings_rounded,
              color: Colors.white,
              size: size * 0.55,
            ),
          ),
          // Gold coin with a peso sign in the top-right corner.
          Positioned(
            right: -size * 0.12,
            top: -size * 0.12,
            child: Container(
              width: size * 0.38,
              height: size * 0.38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.warning,
                shape: BoxShape.circle,
                // Border matches the background so the coin looks "cut out".
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 2,
                ),
              ),
              child: Text(
                '₱',
                style: TextStyle(
                  fontSize: size * 0.22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// The top bar of the Home tab: logo, app name, greeting, settings button.
class AppHeader extends StatelessWidget {
  final VoidCallback onSettings;

  const AppHeader({super.key, required this.onSettings});

  // Changes the message depending on the time of day.
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const titleStyle = TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.5,
    );

    return Row(
      children: [
        const AppLogo(),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Two-tone name: "Pera" in the normal text colour, "Pal" in teal.
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Pera',
                      style: titleStyle.copyWith(color: scheme.onSurface),
                    ),
                    const TextSpan(
                      text: 'Pal',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${_greeting()}! Let\'s track your pera.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: scheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
        // Soft round button for settings.
        Container(
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.settings_rounded, color: AppColors.primary),
            onPressed: onSettings,
          ),
        ),
      ],
    );
  }
}