import 'package:bilbank/data/models/models/room_state.dart';
import 'package:bilbank/presentation/components/common/decorative_divider.dart';
import 'package:bilbank/presentation/components/main/custom_gradient_scaffold.dart';
import 'package:bilbank/presentation/modules/home_module/home/home_components/ads_widget/free_diamond_widget.dart';
import 'package:bilbank/presentation/modules/home_module/home/home_components/room_card.dart';
import 'package:bilbank/presentation/modules/home_module/home/home_components/room_state_bottom_sheet.dart';
import 'package:bilbank/presentation/navigation/app_page_keys.dart';
import 'package:bilbank/presentation/modules/home_module/home/home_view_mixin.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:marquee/marquee.dart';
import 'package:provider/provider.dart';

import 'package:bilbank/presentation/modules/home_module/home/home_view_model.dart';

import 'home_components/notification_badge.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with HomeViewMixin {
  static const double _cardsHeight = 240; // RoomCard yüksekliği + boşluk payı

  @override
  Widget build(BuildContext context) {
    return CustomGradientScaffold(
      appBar: AppBar(
        toolbarHeight:
            kToolbarHeight + MediaQuery.sizeOf(context).height * 0.01,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            NotificationBadge(
              onNotificationTap: () async {
                context.push(AppPageKeys.notificationsPath).then((_) {
                  context.read<HomeViewModel>().clearNotificationCount();
                }); // Use a lambda with a parameter to match the expected type
              },
              notificationCount: context.watch<HomeViewModel>().notificationCount,
            ),
            Column(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: Icon(FontAwesomeIcons.chartSimple),
                ),
                Text("Başarılar"),
              ],
            ),
            Column(
              children: [
                IconButton(
                  onPressed: () {
                    context.push(AppPageKeys.rulesPath);
                  },
                  icon: Icon(Icons.help),
                ),
                Text("Kurallar"),
              ],
            ),
          ],
        ),
      ),
      body: Consumer<HomeViewModel>(
        builder: (context, vm, _) {
          return RefreshIndicator(
            onRefresh: () async {
              await vm.fetchRoomData();
            },
            child: _buildBody(context, vm),
          );
        },
      ),
    );
  }

  // RefreshIndicator dikey scroll ister; bu yüzden içeride her durumda ListView döndürüyoruz.
  Widget _buildBody(BuildContext context, HomeViewModel vm) {
    // Yükleniyor durumu: AlwaysScrollable ile çek-yenile aktif kalsın.
    if (vm.loading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: const [
          SizedBox(height: 200),
          Center(child: CircularProgressIndicator()),
          SizedBox(height: 200),
        ],
      );
    }

    // Hata durumu
    if (vm.error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        children: [
          const SizedBox(height: 120),
          Center(
            child: Text(
              vm.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: OutlinedButton(
              onPressed: vm.fetchRoomData,
              child: const Text('Tekrar Dene'),
            ),
          ),
          const SizedBox(height: 120),
        ],
      );
    }

    // Boş durum
    if (vm.rooms.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: const [
          SizedBox(height: 160),
          Center(
            child: Text(
              'Henüz oda yok',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          SizedBox(height: 160),
        ],
      );
    }

    // Veri var: yatay kart listesi
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 16),

      children: [
        Center(
          child: Text(
            "TURNUVALAR",
            style: GoogleFonts.headlandOne(fontSize: 22, color: Colors.white),
          ),
        ),
        DecorativeDivider(),
        SizedBox(
          height: _cardsHeight,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: vm.rooms.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (ctx, index) {
              final r = vm.rooms[index];
              return RoomCard(
                room: r,
                onPressed: () async {
                  await vm.showRoomDetails(r.id ?? "");
                  if (!context.mounted) return;
                  if (vm.roomState != null) {
                    await showRoomStateBottomSheet(
                      context: context,
                      room: vm.roomState!,
                      isLoading: vm.loadingRoomState,
                      onPrimary: () async {
                        final ok = await vm.reserveRoom(r.id!);
                        if (!context.mounted) return;
                        Navigator.of(context).maybePop();
                        showResultSnack(context, ok: ok, error: vm.error);
                      },
                      onJoin: () async {
                        bool ok = await vm.joinRoom(r.id ?? "");
                        if (ok) {
                          if (!mounted) return;
                          context.go(AppPageKeys.quizPath, extra: r.id);
                        } else {
                          Navigator.of(context).maybePop();
                          showResultSnack(context, ok: ok, error: vm.error);
                        }
                      },
                    );
                  } else {
                    showResultSnack(
                      context,
                      ok: false,
                      error: vm.error ?? 'Oda bilgisi alınamadı',
                    );
                  }
                },
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SizedBox(
            height: 30,
            child: Marquee(
              text:
                  'Odalar minimum kullanıcı sayısı tamamlandığında açılacaktır. Başvuru yaparak sayı tamamlanmasına katkı sağlayabilirsiniz. Bildirimlerinizi açık tutun; başlamadan önce bildirim alacaksınız…',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
              velocity: 25,
              blankSpace: 100,
              pauseAfterRound: const Duration(seconds: 1),
            ),
          ),
        ),
        const SizedBox(height: 20),
        FreeDiamondsWidget(
          refreshCurrentDiamonds: () {},
          refreshCurrentWhells: () {},
        ),
      ],
    );
  }

  @override
  Future<T?> showRoomStateBottomSheet<T>({
    required BuildContext context,
    required RoomState room,
    required bool isLoading,
    VoidCallback? onPrimary,
    VoidCallback? onJoin,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: false,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RoomStateBottomSheet(
        room: room,
        isLoading: isLoading,
        onReserve: onPrimary,
        onJoin: onJoin,
      ),
    );
  }

  @override
  void showResultSnack(
    BuildContext context, {
    required bool ok,
    String? error,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Rezervasyon başarılı' : (error ?? 'İşlem başarısız'),
        ),
        backgroundColor: ok ? Colors.green : Colors.red,
      ),
    );
  }
}
