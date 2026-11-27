import 'package:flutter/material.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/features/common/auth/presentation/widgets/profile_content_body.dart';

class OfficerProfileScreen extends StatelessWidget {
  final bool isEmbedded;

  const OfficerProfileScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isEmbedded ? null : const CustomAppBar(title: 'Officer Profile'),
      body: const SafeArea(
        child: ProfileContentBody(),
      ),
    );
  }
}
