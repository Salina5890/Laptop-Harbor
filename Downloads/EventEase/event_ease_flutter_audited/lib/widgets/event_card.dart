import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../data/models/models.dart';
import '../services/data_service.dart';
import '../state/auth_controller.dart';
import '../state/toast_controller.dart';
import 'guest_gate.dart';
import 'status_badge.dart';

class EventCard extends StatefulWidget {
  final EventItem event;
  final VoidCallback onTap;
  final bool showStatus;
  final bool compact;

  const EventCard({super.key, required this.event, required this.onTap, this.showStatus = false, this.compact = false});

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool _isFav = false;

  @override
  void initState() {
    super.initState();
    _loadFav();
  }

  Future<void> _loadFav() async {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    if (user == null) return;
    final fav = await DataService.instance.isFavorite(user.id, widget.event.id);
    if (mounted) setState(() => _isFav = fav);
  }

  Future<void> _toggleFav() async {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    if (user == null) return;
    if (GuestGate.block(context, action: 'save favorites')) return;
    final favorited = await DataService.instance.toggleFavorite(user.id, widget.event.id);
    if (mounted) setState(() => _isFav = favorited);
    final title = widget.event.title.length > 30 ? '${widget.event.title.substring(0, 30)}...' : widget.event.title;
    Get.find<ToastController>().info(favorited ? 'Saved to Favorites' : 'Removed from Favorites', '"$title"');
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final auth = Get.find<AuthController>();
    final availableSpots = (event.capacity - event.registeredCount).clamp(0, event.capacity);
    final capacityPercent = event.capacity > 0 ? ((event.registeredCount / event.capacity) * 100).clamp(0, 100).round() : 0;
    final isFull = availableSpots == 0;

    String dateFormatted = event.date;
    try {
      dateFormatted = DateFormat('MMM d').format(DateTime.parse(event.date));
    } catch (_) {}

    final barColor = capacityPercent >= 90 ? AppColors.rose500 : (capacityPercent >= 70 ? AppColors.amber500 : AppColors.forest);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: widget.onTap,
        child: Container(
          width: widget.compact ? 268 : null,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.stone200),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: widget.compact ? 144 : 176,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      event.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        color: AppColors.forest,
                        alignment: Alignment.center,
                        child: Icon(
                          event.category == 'Technology'
                              ? LucideIcons.laptop
                              : (event.category == 'Music & Nightlife'
                                  ? LucideIcons.music
                                  : LucideIcons.calendar),
                          size: 42,
                          color: AppColors.emerald300.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black.withValues(alpha: 0.8), Colors.black.withValues(alpha: 0.1), Colors.transparent],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      right: 12,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(999)),
                            child: Text(event.category.toUpperCase(), style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.forest, letterSpacing: 0.4)),
                          ),
                          if (auth.currentRole == UserRole.attendee)
                            GestureDetector(
                              onTap: _toggleFav,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _isFav ? AppColors.rose500.withValues(alpha: 0.9) : Colors.black.withValues(alpha: 0.4),
                                ),
                                alignment: Alignment.center,
                                child: Icon(LucideIcons.heart, size: 16, color: Colors.white, fill: _isFav ? 1 : 0),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      left: 12,
                      right: 12,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.emerald950.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.emerald700.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              event.price == 0 ? 'Free Entry' : '\$${event.price.toStringAsFixed(event.price.truncateToDouble() == event.price ? 0 : 2)}',
                              style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.emerald300),
                            ),
                          ),
                          if (widget.showStatus) StatusBadge(status: event.status.label),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(size: widget.compact ? 14 : 15.5, weight: FontWeight.w700, color: AppColors.stone900, height: 1.25),
                    ),
                    const SizedBox(height: 9),
                    Row(children: [
                      const Icon(LucideIcons.calendar, size: 13, color: AppColors.forest),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text('$dateFormatted · ${event.time}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, color: AppColors.stone600)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(LucideIcons.mapPin, size: 13, color: AppColors.stone400),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(event.venueName.isNotEmpty ? event.venueName : event.location,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, color: AppColors.stone600)),
                      ),
                    ]),
                    const SizedBox(height: 11),
                    Container(height: 1, color: AppColors.stone100),
                    const SizedBox(height: 9),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${event.registeredCount} Attending', style: AppText.body(size: 10.5, weight: FontWeight.w600, color: AppColors.stone700)),
                        Text(isFull ? 'Full Capacity' : '$availableSpots Available',
                            style: AppText.body(size: 10.5, weight: FontWeight.w700, color: isFull ? AppColors.rose600 : AppColors.emerald700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: capacityPercent / 100,
                        minHeight: 5,
                        backgroundColor: AppColors.stone100,
                        valueColor: AlwaysStoppedAnimation(barColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
