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
import '../../widgets/event_card.dart';
import '../../widgets/loading_skeletons.dart';
import '../../widgets/user_avatar.dart';

const _kCategories = ['All', ...eventCategories];

class AttendeeHomeScreen extends StatefulWidget {
  const AttendeeHomeScreen({super.key});

  @override
  State<AttendeeHomeScreen> createState() => _AttendeeHomeScreenState();
}

class _AttendeeHomeScreenState extends State<AttendeeHomeScreen> {
  List<EventItem> _events = [];
  List<Registration> _myRegistrations = [];
  List<EventItem> _favoriteEvents = [];
  String _selectedCategory = 'All';
  final _searchCtrl = TextEditingController();
  String _search = '';
  bool _loading = true;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    setState(() => _loading = true);
    final approved = await DataService.instance.getApprovedEvents();
    final regs = user != null ? await DataService.instance.getRegistrationsByUser(user.id) : <Registration>[];
    final favs = user != null ? await DataService.instance.getFavoritesByUser(user.id) : <EventItem>[];
    if (!mounted) return;
    setState(() {
      _events = approved;
      _myRegistrations = regs.where((r) => r.status == RegistrationStatus.confirmed).toList();
      _favoriteEvents = favs;
      _loading = false;
      _refreshing = false;
    });
  }

  void _refresh() {
    setState(() => _refreshing = true);
    _load();
  }

  (List<EventItem>, String) _recommendations() {
    final affinity = <String>{};
    for (final r in _myRegistrations) {
      affinity.add(r.eventCategory);
    }
    for (final f in _favoriteEvents) {
      affinity.add(f.category);
    }

    if (affinity.isEmpty) {
      return (_events.where((e) => e.isFeatured).take(3).toList(), 'Trending & Featured this Month');
    }

    final first = affinity.first;
    final registeredIds = _myRegistrations.map((r) => r.eventId).toSet();
    final matched = _events.where((e) => affinity.contains(e.category) && !registeredIds.contains(e.id)).toList();
    final list = (matched.isNotEmpty ? matched : _events).take(3).toList();
    return (list, 'Because you enjoy $first experiences');
  }

  List<EventItem> get _filtered {
    return _events.where((e) {
      final matchCat = _selectedCategory == 'All' || e.category == _selectedCategory;
      final q = _search.toLowerCase();
      final matchQuery = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.location.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q);
      return matchCat && matchQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final nav = Get.find<NavigationController>();
    final user = auth.currentUser.value;
    final (recommended, recReason) = _recommendations();
    final filtered = _filtered;

    return Container(
      color: AppColors.screenBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.forest, Color(0xFF122B20), Color(0xFF0C1F17)]),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => nav.setActiveTab('profile'),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Stack(clipBehavior: Clip.none, children: [
                            UserAvatar(url: user?.avatarUrl, size: 36, background: AppColors.forestLight, iconColor: AppColors.stone300),
                            Positioned(bottom: 0, right: 0, child: Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald400, border: Border.all(color: AppColors.forest, width: 2)))),
                          ]),
                          const SizedBox(width: 10),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('WELCOME BACK', style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.emerald300.withValues(alpha: 0.9), letterSpacing: 0.5)),
                            Text('Hello, ${user?.name.split(' ').first ?? 'Explorer'} 👋', style: AppText.body(size: 12.5, weight: FontWeight.w700, color: AppColors.emerald100)),
                          ]),
                        ]),
                      ),
                      InkWell(
                        onTap: () => nav.navigate(AppScreen.notifications),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
                          child: Obx(() => Stack(clipBehavior: Clip.none, children: [
                            const Icon(LucideIcons.bell, size: 16, color: Colors.white),
                            if (auth.unreadCount.value > 0)
                              Positioned(top: -2, right: -2, child: Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.amber500))),
                          ])),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('Find your next great experience.', style: AppText.display(size: 22, weight: FontWeight.w700, color: AppColors.cream, height: 1.2)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.only(top: 8),
                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x66234D3B)))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(children: [
                            Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.amber400)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _events.isNotEmpty ? '${_events.length} curated events near you this week' : 'Discovering live events near you...',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(size: 10.5, weight: FontWeight.w600, color: AppColors.emerald200.withValues(alpha: 0.9)),
                              ),
                            ),
                          ]),
                        ),
                        InkWell(
                          onTap: _refresh,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(LucideIcons.refreshCw, size: 11, color: AppColors.emerald200.withValues(alpha: 0.8)),
                            const SizedBox(width: 4),
                            Text(_refreshing ? 'Updating…' : 'Refresh', style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.emerald200.withValues(alpha: 0.8))),
                          ]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      const SizedBox(width: 8),
                      const Icon(LucideIcons.search, size: 16, color: AppColors.stone400),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _search = v),
                          style: AppText.body(size: 12.5, color: AppColors.stone900),
                          decoration: InputDecoration(border: InputBorder.none, isDense: true, hintText: 'Search architecture, workshops, concerts...', hintStyle: AppText.body(size: 12.5, color: AppColors.stone400)),
                        ),
                      ),
                      if (_search.isNotEmpty)
                        InkWell(
                          onTap: () {
                            _searchCtrl.clear();
                            setState(() => _search = '');
                          },
                          child: const Padding(padding: EdgeInsets.all(6), child: Icon(LucideIcons.x, size: 15, color: AppColors.stone400)),
                        )
                      else
                        InkWell(
                          onTap: () => nav.setActiveTab('discover'),
                          child: Container(
                            margin: const EdgeInsets.only(right: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(color: AppColors.emerald100.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(10)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(LucideIcons.slidersHorizontal, size: 11, color: AppColors.emerald800),
                              const SizedBox(width: 3),
                              Text('Filter', style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.emerald800)),
                            ]),
                          ),
                        ),
                    ]),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  if (_myRegistrations.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          const Icon(LucideIcons.calendar, size: 16, color: AppColors.forest),
                          const SizedBox(width: 6),
                          Text('Up Next · Your Passes', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                        ]),
                        InkWell(
                          onTap: () => nav.setActiveTab('my-events'),
                          child: Text('View all (${_myRegistrations.length})', style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.forest)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 108,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _myRegistrations.length,
                        separatorBuilder: (ctx, i) => const SizedBox(width: 10),
                        itemBuilder: (ctx, i) {
                          final reg = _myRegistrations[i];
                          return InkWell(
                            onTap: () => nav.navigate(AppScreen.qrPass, {'registrationId': reg.id}),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: 280,
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(reg.eventImageUrl, width: 52, height: 52, fit: BoxFit.cover)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(6)),
                                          child: Text(reg.eventCategory.toUpperCase(), style: AppText.body(size: 8.5, weight: FontWeight.w800, color: AppColors.emerald800)),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(reg.eventTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(size: 12, weight: FontWeight.w700, color: AppColors.stone900)),
                                        const SizedBox(height: 2),
                                        Text('${reg.eventDate} · ${reg.eventTime}', style: AppText.body(size: 10, color: AppColors.stone500)),
                                      ]),
                                    ),
                                  ]),
                                  Container(
                                    padding: const EdgeInsets.only(top: 8),
                                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.stone100))),
                                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                      Text(reg.ticketCode, style: AppText.body(size: 10, weight: FontWeight.w800, color: AppColors.forest)),
                                      Text('View QR Pass →', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.emerald800)),
                                    ]),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],
                  if (recommended.isNotEmpty && _search.isEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            const Icon(LucideIcons.compass, size: 16, color: AppColors.amber600),
                            const SizedBox(width: 6),
                            Text('Curated For You', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                          ]),
                          Text(recReason, style: AppText.body(size: 10.5, weight: FontWeight.w600, color: AppColors.stone500)),
                        ]),
                        InkWell(onTap: () => nav.setActiveTab('discover'), child: Text('More', style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.forest))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 300,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: recommended.length,
                        separatorBuilder: (ctx, i) => const SizedBox(width: 12),
                        itemBuilder: (ctx, i) => EventCard(
                          event: recommended[i],
                          compact: true,
                          onTap: () => nav.navigate(AppScreen.eventDetails, {'eventId': recommended[i].id}),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        const Icon(LucideIcons.compass, size: 16, color: AppColors.forest),
                        const SizedBox(width: 6),
                        Text('Explore Gatherings', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                      ]),
                      Text('${filtered.length} events', style: AppText.body(size: 11.5, weight: FontWeight.w600, color: AppColors.stone500)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _kCategories.length,
                      separatorBuilder: (ctx, i) => const SizedBox(width: 8),
                      itemBuilder: (ctx, i) {
                        final cat = _kCategories[i];
                        final selected = _selectedCategory == cat;
                        return InkWell(
                          onTap: () => setState(() => _selectedCategory = cat),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.forest : Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: selected ? AppColors.forest : AppColors.stone200),
                            ),
                            alignment: Alignment.center,
                            child: Text(cat, style: AppText.body(size: 11.5, weight: FontWeight.w700, color: selected ? AppColors.cream : AppColors.stone700)),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const Column(children: [EventCardSkeleton(), SizedBox(height: 14), EventCardSkeleton()])
                  else if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                      child: Column(children: [
                        const Icon(LucideIcons.compass, size: 36, color: AppColors.stone400),
                        const SizedBox(height: 8),
                        Text('No events found', style: AppText.display(size: 14, weight: FontWeight.w700, color: AppColors.stone800)),
                        const SizedBox(height: 4),
                        Text('Try adjusting your search or category filter.', style: AppText.body(size: 11.5, color: AppColors.stone500)),
                      ]),
                    )
                  else
                    Column(
                      children: [
                        for (int i = 0; i < filtered.length; i++)
                          Padding(
                            padding: EdgeInsets.only(bottom: i == filtered.length - 1 ? 0 : 14),
                            child: EventCard(event: filtered[i], onTap: () => nav.navigate(AppScreen.eventDetails, {'eventId': filtered[i].id}))
                                .animate(delay: (i * 40).ms)
                                .fadeIn(duration: 300.ms)
                                .slideY(begin: 0.06, end: 0),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
