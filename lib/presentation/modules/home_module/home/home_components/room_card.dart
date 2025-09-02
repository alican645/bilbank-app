import 'package:bilbank/data/models/models/room_model.dart';
import 'package:flutter/material.dart';

class RoomCard extends StatelessWidget {
  const RoomCard({super.key, 
  required this.room,
  required this.onPressed
  });

  final RoomModel room;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 220,
      height: 220,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık + tür badge
          Row(
            children: [
              Expanded(
                child: Text(
                  room.title ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  decoration: BoxDecoration(
    color: Colors.blueAccent.withOpacity(0.2),
    borderRadius: BorderRadius.circular(999),
  ),
  child: Text(
    room.roomType?.label ?? "-",
    style: theme.textTheme.labelSmall?.copyWith(color: Colors.white),
  ),
)
            ],
          ),
          const SizedBox(height: 10),
          _line(theme, 'Ödül', '${room.reward ?? 0} 💎'),
          const SizedBox(height: 6),
          _line(theme, 'Giriş Ücreti', '${room.entryFee ?? 0} 💎'),
          const SizedBox(height: 6),
          _line(theme, 'Kullanıcı', '${room.activeReservationCount ?? 0}/${room.maxUsers ?? 0}'),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              child: const Text('Katıl'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(ThemeData theme, String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
