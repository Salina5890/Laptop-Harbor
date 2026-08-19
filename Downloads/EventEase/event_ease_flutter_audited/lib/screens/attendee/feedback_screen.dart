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
import '../../state/toast_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_field.dart';
import '../../widgets/guest_gate.dart';
import '../../widgets/rating_stars.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  models.EventItem? _event;
  models.Feedback? _existing;
  int _rating = 5;
  final _commentCtrl = TextEditingController();
  bool _loading = true;
  bool _submitting = false;
  bool _submitted = false;

  String? get _eventId => Get.find<NavigationController>().screenParams['eventId'];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final id = _eventId;
    final user = Get.find<AuthController>().currentUser.value;
    if (id == null || user == null) return;
    setState(() => _loading = true);
    final evt = await DataService.instance.getEventById(id);
    final userFeedbacks = await DataService.instance.getFeedbackByUser(user.id);
    models.Feedback? found;
    try {
      found = userFeedbacks.firstWhere((f) => f.eventId == id);
    } catch (_) {
      found = null;
    }
    if (!mounted) return;
    setState(() {
      _event = evt;
      _existing = found;
      if (found != null) {
        _rating = found.rating;
        _commentCtrl.text = found.comment;
      }
      _loading = false;
    });
  }

  Future<void> _submit() async {
    final user = Get.find<AuthController>().currentUser.value;
    final evt = _event;
    if (user == null || evt == null) return;
    if (GuestGate.block(context, action: 'leave feedback')) return;
    if (_commentCtrl.text.trim().isEmpty) {
      Get.find<ToastController>().error('Review Required', 'Please share a brief comment regarding your experience.');
      return;
    }
    setState(() => _submitting = true);
    try {
      await DataService.instance.submitFeedback(user.id, evt.id, _rating, _commentCtrl.text.trim());
      setState(() => _submitted = true);
      Get.find<ToastController>().success('Review Submitted', 'Thank you for your valuable feedback!');
    } catch (err) {
      Get.find<ToastController>().error('Submission Error', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    if (_loading) {
      return Container(color: AppColors.screenBg, alignment: Alignment.center, child: const CircularProgressIndicator(color: AppColors.forest));
    }

    final event = _event;
    if (event == null) {
      return Container(
        color: AppColors.screenBg,
        alignment: Alignment.center,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Event not found.', style: AppText.body(size: 13, weight: FontWeight.w700, color: AppColors.stone800)),
          const SizedBox(height: 12),
          AppButton.primary(label: 'Go Back', onPressed: nav.goBack),
        ]),
      );
    }

    return Container(
      color: AppColors.screenBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            color: AppColors.creamCard.withValues(alpha: 0.97),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              InkWell(onTap: nav.goBack, child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.arrowLeft, size: 15, color: AppColors.stone600), const SizedBox(width: 5), Text('Back', style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.stone600))])),
              Text('Event Feedback', style: AppText.display(size: 13.5, weight: FontWeight.w700, color: AppColors.stone900)),
              const SizedBox(width: 48),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                    child: Row(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(event.imageUrl, width: 56, height: 56, fit: BoxFit.cover)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(6)), child: Text(event.category.toUpperCase(), style: AppText.body(size: 8.5, weight: FontWeight.w800, color: AppColors.emerald800))),
                          const SizedBox(height: 4),
                          Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(size: 12.5, weight: FontWeight.w700, color: AppColors.stone900)),
                          Text('${event.date} · ${event.venueName}', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                        ]),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  if (_existing != null || _submitted)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                      child: Column(
                        children: [
                          Container(width: 48, height: 48, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald100), alignment: Alignment.center, child: const Icon(LucideIcons.checkCircle2, size: 26, color: AppColors.emerald700)),
                          const SizedBox(height: 10),
                          Text('Review Submitted', style: AppText.display(size: 15.5, weight: FontWeight.w700, color: AppColors.stone900)),
                          const SizedBox(height: 6),
                          Text('Thank you for reviewing ${event.title}. Your feedback helps organizers improve future experiences.', textAlign: TextAlign.center, style: AppText.body(size: 11.5, color: AppColors.stone600, height: 1.4)),
                          const SizedBox(height: 14),
                          RatingStars(value: _rating.toDouble(), size: RatingSize.lg),
                          const SizedBox(height: 10),
                          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.stone50, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.stone100)), child: Text('"${_commentCtrl.text}"', style: AppText.body(size: 12, color: AppColors.stone700, height: 1.4).copyWith(fontStyle: FontStyle.italic))),
                          const SizedBox(height: 16),
                          AppButton.secondary(label: 'Return to Events', fullWidth: true, onPressed: nav.goBack),
                        ],
                      ),
                    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1))
                  else
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                      child: Column(
                        children: [
                          Text('How was your experience?', style: AppText.display(size: 15.5, weight: FontWeight.w700, color: AppColors.stone900), textAlign: TextAlign.center),
                          const SizedBox(height: 4),
                          Text('Rate your overall engagement with this gathering.', style: AppText.body(size: 11.5, color: AppColors.stone500), textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          RatingStars(value: _rating.toDouble(), size: RatingSize.lg, onChanged: (v) => setState(() => _rating = v)),
                          const SizedBox(height: 20),
                          AppFormField(
                            label: 'Your Honest Thoughts',
                            helper: 'What stood out? What could be improved for next time?',
                            required: true,
                            child: AppTextarea(controller: _commentCtrl, minLines: 4, placeholder: 'Share your thoughts about speakers, venue atmosphere, scheduling, or content...', enabled: !_submitting),
                          ),
                          const SizedBox(height: 16),
                          AppButton.primary(label: 'Submit Feedback', icon: LucideIcons.send, size: AppButtonSize.lg, fullWidth: true, loading: _submitting, onPressed: _submit),
                        ],
                      ),
                    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.08, end: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
