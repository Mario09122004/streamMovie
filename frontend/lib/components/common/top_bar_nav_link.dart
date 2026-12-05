import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class TopBarNavLink extends StatefulWidget {
  const TopBarNavLink({
    super.key,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<TopBarNavLink> createState() => _TopBarNavLinkState();
}

class _TopBarNavLinkState extends State<TopBarNavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.isActive
        ? AppColors.textPrimary
        : _hovered
            ? AppColors.accentWarm
            : AppColors.textSecondary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: widget.isActive ? AppColors.primary : AppColors.scrimTransparent,
                width: 2,
              ),
            ),
          ),
          child: Text(widget.label, style: theme.textTheme.titleMedium?.copyWith(color: color)),
        ),
      ),
    );
  }
}

