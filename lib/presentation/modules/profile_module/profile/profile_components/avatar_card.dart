import 'package:flutter/material.dart';

class AvatarCard extends StatelessWidget {
  final VoidCallback onSettingsTap;
  final VoidCallback onEditAvatarTap;
  const AvatarCard({
    super.key,
    required this.onSettingsTap,
    required this.onEditAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140, // avatar yüksekliği + biraz boşluk
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(width: MediaQuery.sizeOf(context).width, height: 140),
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.grey.shade300,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.edit, size: 18),
                    onPressed: onEditAvatarTap,
                  ),
                ),
              ),
            ],
          ),
          // Sağ üstteki settings ikonu
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              icon: const Icon(
                Icons.settings,
                color: Colors.white,
                size: 30,
              ),
              onPressed: onSettingsTap,
            ),
          ),
        ],
      ),
    );
  }
}
