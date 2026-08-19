import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart' as models;
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../widgets/rating_stars.dart';

class OrganizerFeedbackScreen extends StatefulWidget {
  const OrganizerFeedbackScreen({super.key});

  @override
  State<OrganizerFeedbackScreen> createState() => _OrganizerFeedbackScreenState();
}

class _OrganizerFeedbackScreenState extends State<OrganizerFeedbackScreen> {
  List<models.Feedback> _feedbacks = [];
  List<models.EventItem> _events = [];
  String _selectedEventId = 'all';
  dynamic _ratingFilter = 'all';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final param = Get.find<NavigationController>().screenParams['eventId'];
    if (param != null) _selectedEventId = param;
    _load();
  }

  Future<void> _load() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    setState(() => _loading = true);
    final evts = await DataService.instance.getEventsByOrganizer(user.id);
    final ids = evts.map((e) => e.id).toSet();
    final allFbs = await DataService.instance.getAllFeedback();
    if (!mounted) return;
    setState(() {
      _events = evts;
      _feedbacks = allFbs.where((f) => ids.contains(f.eventId)).toList();
      _loading = false;
    });
  }

  List<models.Feedback> get _filtered => _feedbacks.where((f) {
        final matchEvent = _selectedEventId == 'all' || f.eventId == _selectedEventId;
        final matchRating = _ratingFilter == 'all' || f.rating == _ratingFilter;
        return matchEvent && matchRating;
      }).toList();

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final avgRating = _feedbacks.isEmpty ? '5.0' : (_feedbacks.map((f) => f.rating).reduce((a, b) => a + b) / _feedbacks.length).toStringAsFixed(1);
    final filtered = _filtered;

    return Container(
      color: AppColors.screenBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.forestDark, AppColors.forest],
                ),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    InkWell(onTap: nav.goBack, borderRadius: BorderRadius.circular(12), child: const Padding(padding: EdgeInsets.all(6), child: Icon(LucideIcons.arrowLeft, size: 19, color: AppColors.emerald200))),
                    Text('Reviews & Feedback', style: AppText.display(size: 16.5, weight: FontWeight.w700, color: AppColors.cream)),
                    const SizedBox(width: 26),
                  ]),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(color: AppColors.emerald950.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.emerald800.withValues(alpha: 0.6))),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('OVERALL HOST RATING', style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.emerald300, letterSpacing: 0.4)),
                        const SizedBox(height: 4),
                        Row(children: [Text(avgRating, style: AppText.display(size: 22, weight: FontWeight.w700, color: Colors.white)), const SizedBox(width: 8), RatingStars(value: double.tryParse(avgRating) ?? 5, size: RatingSize.sm)]),
                      ]),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Text('${_feedbacks.length} Total Reviews', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.emerald200))),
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
                  const SizedBox(height: 16),
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.stone200)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedEventId,
                        isExpanded: true,
                        icon: const Icon(LucideIcons.chevronDown, size: 14, color: AppColors.stone400),
                        style: AppText.body(size: 11.5, weight: FontWeight.w600, color: AppColors.stone800),
                        items: [
                          DropdownMenuItem(value: 'all', child: Text('All Events Feedback (${_feedbacks.length})')),
                          for (final e in _events) DropdownMenuItem(value: e.id, child: Text(e.title, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (v) => setState(() => _selectedEventId = v ?? 'all'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 6,
                      separatorBuilder: (ctx, i) => const SizedBox(width: 6),
                      itemBuilder: (ctx, i) {
                        final val = i == 0 ? 'all' : 6 - i;
                        final selected = _ratingFilter == val;
                        return InkWell(
                          onTap: () => setState(() => _ratingFilter = val),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(color: selected ? AppColors.forest : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? AppColors.forest : AppColors.stone200)),
                            alignment: Alignment.center,
                            child: Text(val == 'all' ? 'All Ratings' : '$val ★', style: AppText.body(size: 11, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.stone700)),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_loading && filtered.isEmpty)
                    Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)), alignment: Alignment.center, child: Text('No feedback found for this selection.', style: AppText.body(size: 11.5, color: AppColors.stone500)))
                  else
                    Column(
                      children: [
                        for (int i = 0; i < filtered.length; i++)
                          Padding(padding: const EdgeInsets.only(bottom: 10), child: _fbCard(filtered[i]).animate(delay: (i * 30).ms).fadeIn(duration: 250.ms)),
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

  Widget _fbCard(models.Feedback fb) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 32, height: 32, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald100), alignment: Alignment.center, child: Text(fb.userName.isNotEmpty ? fb.userName[0] : '?', style: AppText.display(size: 12, weight: FontWeight.w700, color: AppColors.forest))),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(fb.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone900)),
                Text(fb.eventTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 9.5, color: AppColors.stone400)),
              ]),
            ),
            const SizedBox(width: 8),
            RatingStars(value: fb.rating.toDouble(), size: RatingSize.sm),
          ]),
          const SizedBox(height: 10),
          Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.stone100)), width: double.infinity, child: Text('"${fb.comment}"', style: AppText.body(size: 11.5, color: AppColors.stone700, height: 1.4))),
          const SizedBox(height: 6),
          Align(alignment: Alignment.centerRight, child: Text(fb.createdAt.length >= 10 ? fb.createdAt.substring(0, 10) : fb.createdAt, style: AppText.body(size: 9.5, color: AppColors.stone400))),
        ],
      ),
    );
  }
}
