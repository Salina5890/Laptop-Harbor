import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/loading_skeletons.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<EventItem> _favorites = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    setState(() => _loading = true);
    final favs = await DataService.instance.getFavoritesByUser(user.id);
    if (!mounted) return;
    setState(() {
      _favorites = favs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    return Container(
      color: AppColors.screenBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            color: AppColors.creamCard.withValues(alpha: 0.97),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  const Icon(LucideIcons.heart, size: 18, color: AppColors.rose500, fill: 1),
                  const SizedBox(width: 8),
                  Text('Saved Favorites', style: AppText.display(size: 15, weight: FontWeight.w700, color: AppColors.stone900)),
                ]),
                Text('${_favorites.length} ${_favorites.length == 1 ? 'Event' : 'Events'} Saved', style: AppText.body(size: 11.5, weight: FontWeight.w600, color: AppColors.stone500)),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
                child: _loading
                    ? const Column(children: [EventCardSkeleton(), SizedBox(height: 14), EventCardSkeleton()])
                    : _favorites.isEmpty
                        ? EmptyState(
                            icon: LucideIcons.heart,
                            iconColor: AppColors.rose400,
                            title: 'Nothing saved yet',
                            description: 'Tap the heart icon on any gathering to bookmark experiences for later.',
                            actionLabel: 'Discover Experiences',
                            onAction: () => nav.setActiveTab('discover'),
                          )
                        : Column(
                            children: [
                              for (int i = 0; i < _favorites.length; i++)
                                Padding(
                                  padding: EdgeInsets.only(bottom: i == _favorites.length - 1 ? 0 : 14),
                                  child: EventCard(event: _favorites[i], onTap: () => nav.navigate(AppScreen.eventDetails, {'eventId': _favorites[i].id}))
                                      .animate(delay: (i * 40).ms)
                                      .fadeIn(duration: 300.ms),
                                ),
                            ],
                          ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
