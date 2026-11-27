import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import '../bloc/auth_bloc.dart';

/// Displays the logged-in user's initials (or profile photo) reactively from [AuthBloc].
class UserAvatarBadge extends StatelessWidget {
  final double radius;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;
  final VoidCallback? onTap;

  const UserAvatarBadge({
    super.key,
    this.radius = 16,
    this.backgroundColor = AppColors.secondaryContainer,
    this.textColor = AppColors.primary,
    this.fontSize = 12,
    this.onTap,
  });

  static String initialsFor(String? name) {
    final parts = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'AE';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticatedState
            ? state.user
            : context.read<AuthBloc>().currentUser;
        final initials = initialsFor(user?.name);
        final avatarUrl = user?.avatarUrl;

        final avatar = CircleAvatar(
          radius: radius,
          backgroundColor: backgroundColor,
          backgroundImage:
              avatarUrl != null && avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
          child: avatarUrl == null || avatarUrl.isEmpty
              ? Text(
                  initials,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                )
              : null,
        );

        if (onTap == null) return avatar;
        return InkWell(onTap: onTap, child: avatar);
      },
    );
  }
}
