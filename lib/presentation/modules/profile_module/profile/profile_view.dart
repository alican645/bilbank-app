import 'package:bilbank/presentation/navigation/app_page_keys.dart';
import 'package:bilbank/presentation/modules/profile_module/profile/profile_components/avatar_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          /// Üst Bilgiler (Avatar, Ad, E-posta, Elmas Bilgisi)
          AvatarCard(
            onEditAvatarTap: (){},
            onSettingsTap: () {
              context.go(AppPageKeys.settingsPath);
            }
          ),
          const SizedBox(height: 16),
          const Text(
            'John Doe',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Text(
            'doe@example.com',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Card(
            color: Colors.green.withAlpha(100),
            child: SizedBox(
              height: 50,
              width: 150,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset('assets/svg/ic_diamond.svg', width: 24, height: 24),
                  const SizedBox(width: 8),
                  const Text(
                    '5000 Adet',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),        
        ],
      ),
    );
  }
}


