import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_field.dart';

const _kSampleImages = [
  'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800&auto=format&fit=crop&q=80',
  'https://images.unsplash.com/photo-1511578314322-379afb476865?w=800&auto=format&fit=crop&q=80',
  'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=800&auto=format&fit=crop&q=80',
  'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=800&auto=format&fit=crop&q=80',
  'https://images.unsplash.com/photo-1517457373958-b7bdd4587205?w=800&auto=format&fit=crop&q=80',
];

class CreateEditEventScreen extends StatefulWidget {
  const CreateEditEventScreen({super.key});

  @override
  State<CreateEditEventScreen> createState() => _CreateEditEventScreenState();
}

class _CreateEditEventScreenState extends State<CreateEditEventScreen> {
  String? _editingEventId;
  bool get _isEditing => _editingEventId != null;

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _category = eventCategories.first;
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController(text: '06:00 PM');
  final _endTimeCtrl = TextEditingController(text: '09:00 PM');
  final _locationCtrl = TextEditingController(text: 'San Francisco, CA');
  final _venueCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController(text: '50');
  final _priceCtrl = TextEditingController(text: '0');
  String _imageUrl = _kSampleImages[0];
  late TextEditingController _imageUrlCtrl;
  final _rulesCtrl = TextEditingController();
  late TextEditingController _contactEmailCtrl;
  late TextEditingController _contactPhoneCtrl;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final user = Get.find<AuthController>().currentUser.value;
    _contactEmailCtrl = TextEditingController(text: user?.email ?? '');
    _contactPhoneCtrl = TextEditingController(text: user?.phone ?? '');
    _imageUrlCtrl = TextEditingController(text: _imageUrl);

    final id = Get.find<NavigationController>().screenParams['eventId'];
    if (id != null) {
      _editingEventId = id;
      DataService.instance.getEventById(id).then((evt) {
        if (evt == null || !mounted) return;
        setState(() {
          _titleCtrl.text = evt.title;
          _descCtrl.text = evt.description;
          _category = evt.category;
          _dateCtrl.text = evt.date;
          _timeCtrl.text = evt.time;
          _endTimeCtrl.text = evt.endTime ?? '';
          _locationCtrl.text = evt.location;
          _venueCtrl.text = evt.venueName;
          _capacityCtrl.text = '${evt.capacity}';
          _priceCtrl.text = '${evt.price}';
          _imageUrl = evt.imageUrl;
          _imageUrlCtrl.text = evt.imageUrl;
          _rulesCtrl.text = evt.rules ?? '';
          _contactEmailCtrl.text = evt.contactEmail;
          _contactPhoneCtrl.text = evt.contactPhone ?? '';
        });
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _endTimeCtrl.dispose();
    _locationCtrl.dispose();
    _venueCtrl.dispose();
    _capacityCtrl.dispose();
    _priceCtrl.dispose();
    _rulesCtrl.dispose();
    _contactEmailCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final base64Str = base64Encode(bytes);
        final mime = pickedFile.name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
        final dataUrl = 'data:$mime;base64,$base64Str';
        setState(() {
          _imageUrl = dataUrl;
          _imageUrlCtrl.text = dataUrl;
        });
        Get.find<ToastController>().success('Image Selected', 'Banner loaded from device gallery!');
      }
    } catch (e) {
      Get.find<ToastController>().error('Gallery Error', 'Could not select image from gallery.');
    }
  }

  Future<void> _submit() async {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    final nav = Get.find<NavigationController>();
    if (user == null) return;

    if (_titleCtrl.text.trim().isEmpty || _descCtrl.text.trim().isEmpty || _dateCtrl.text.trim().isEmpty || _venueCtrl.text.trim().isEmpty) {
      Get.find<ToastController>().error('Required Fields', 'Please complete all required event details.');
      return;
    }

    setState(() => _submitting = true);
    try {
      if (_isEditing) {
        await DataService.instance.updateEvent(_editingEventId!, (current) => current.copyWith(
              title: _titleCtrl.text.trim(),
              description: _descCtrl.text.trim(),
              category: _category,
              date: _dateCtrl.text.trim(),
              time: _timeCtrl.text.trim(),
              endTime: _endTimeCtrl.text.trim(),
              location: _locationCtrl.text.trim(),
              venueName: _venueCtrl.text.trim(),
              capacity: int.tryParse(_capacityCtrl.text) ?? 50,
              price: double.tryParse(_priceCtrl.text) ?? 0,
              imageUrl: _imageUrl,
              rules: _rulesCtrl.text.trim(),
              contactEmail: _contactEmailCtrl.text.trim(),
              contactPhone: _contactPhoneCtrl.text.trim(),
            ));
        Get.find<ToastController>().success('Event Updated', 'Changes saved successfully.');
      } else {
        await DataService.instance.createEvent(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          category: _category,
          date: _dateCtrl.text.trim(),
          time: _timeCtrl.text.trim(),
          endTime: _endTimeCtrl.text.trim(),
          location: _locationCtrl.text.trim(),
          venueName: _venueCtrl.text.trim(),
          capacity: int.tryParse(_capacityCtrl.text) ?? 50,
          price: double.tryParse(_priceCtrl.text) ?? 0,
          imageUrl: _imageUrl,
          rules: _rulesCtrl.text.trim(),
          contactEmail: _contactEmailCtrl.text.trim(),
          contactPhone: _contactPhoneCtrl.text.trim(),
          organizerId: user.id,
          organizerName: user.name,
        );
        Get.find<ToastController>().success('Submission Received', 'Your event is submitted for approval!');
      }
      nav.setActiveTab('my-events');
    } catch (err) {
      Get.find<ToastController>().error('Submission Failed', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    return Container(
      color: AppColors.screenBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.forestDark, AppColors.forest],
                ),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                InkWell(onTap: nav.goBack, borderRadius: BorderRadius.circular(12), child: const Padding(padding: EdgeInsets.all(6), child: Icon(LucideIcons.arrowLeft, size: 19, color: AppColors.emerald200))),
                Text(_isEditing ? 'Edit Event' : 'Create New Event', style: AppText.display(size: 16.5, weight: FontWeight.w700, color: AppColors.cream)),
                const SizedBox(width: 26),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _sectionCard('1. Event Overview', [
                    AppFormField(label: 'Event Title', required: true, child: AppInput(controller: _titleCtrl, placeholder: 'e.g. Sustainable Architecture Symposium')),
                    AppFormField(label: 'Category', required: true, child: AppSelect<String>(value: _category, items: eventCategories, labelBuilder: (e) => e, onChanged: (v) => setState(() => _category = v ?? _category))),
                    AppFormField(label: 'Description', required: true, child: AppTextarea(controller: _descCtrl, minLines: 4, placeholder: 'Describe the experience, agenda, speakers...')),
                  ]),
                  const SizedBox(height: 14),
                  _sectionCard('2. Date, Time & Venue', [
                    AppFormField(label: 'Date (YYYY-MM-DD)', required: true, child: AppInput(controller: _dateCtrl, placeholder: '2026-09-18', icon: LucideIcons.calendar)),
                    Row(children: [
                      Expanded(child: AppFormField(label: 'Start Time', required: true, child: AppInput(controller: _timeCtrl, placeholder: '06:00 PM'))),
                      const SizedBox(width: 10),
                      Expanded(child: AppFormField(label: 'End Time', child: AppInput(controller: _endTimeCtrl, placeholder: '09:00 PM'))),
                    ]),
                    AppFormField(label: 'Venue Name', required: true, child: AppInput(controller: _venueCtrl, placeholder: 'e.g. The Presidio Cultural Pavilion')),
                    AppFormField(label: 'City / Address', required: true, child: AppInput(controller: _locationCtrl, placeholder: 'e.g. San Francisco, CA')),
                  ]),
                  const SizedBox(height: 14),
                  _sectionCard('3. Capacity & Banner Image', [
                    Row(children: [
                      Expanded(child: AppFormField(label: 'Attendee Capacity', required: true, child: AppInput(controller: _capacityCtrl, keyboardType: TextInputType.number))),
                      const SizedBox(width: 10),
                      Expanded(child: AppFormField(label: 'Ticket Price (\$)', child: AppInput(controller: _priceCtrl, placeholder: '0 for Free', keyboardType: TextInputType.number))),
                    ]),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('EVENT BANNER IMAGE', style: AppText.body(size: 10, weight: FontWeight.w800, color: AppColors.stone500, letterSpacing: 0.5)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton.secondary(
                                label: 'Pick from Gallery 🖼️',
                                icon: LucideIcons.image,
                                onPressed: _pickImageFromGallery,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_imageUrl.isNotEmpty)
                          Container(
                            height: 110,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.stone300),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                _imageUrl.startsWith('data:')
                                    ? Image.memory(
                                        base64Decode(_imageUrl.split(',').last),
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => Container(color: AppColors.forest),
                                      )
                                    : Image.network(
                                        _imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => Container(color: AppColors.forest),
                                      ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(8)),
                                    child: Text('Selected Cover', style: AppText.body(size: 9.5, weight: FontWeight.w700, color: Colors.white)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 12),
                        Text('Or select a preset cover:', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 56,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _kSampleImages.length,
                            separatorBuilder: (ctx, i) => const SizedBox(width: 8),
                            itemBuilder: (ctx, i) {
                              final img = _kSampleImages[i];
                              final selected = _imageUrl == img;
                              return InkWell(
                                onTap: () => setState(() {
                                  _imageUrl = img;
                                  _imageUrlCtrl.text = img;
                                }),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 72,
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? AppColors.forest : Colors.transparent, width: 2)),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Opacity(
                                      opacity: selected ? 1 : 0.7,
                                      child: Image.network(
                                        img,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => Container(color: AppColors.forest),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ]),
                  const SizedBox(height: 14),
                  _sectionCard('4. Contact & Guidelines', [
                    AppFormField(label: 'Contact Email', child: AppInput(controller: _contactEmailCtrl, icon: LucideIcons.mail, keyboardType: TextInputType.emailAddress)),
                    AppFormField(label: 'Contact Phone', child: AppInput(controller: _contactPhoneCtrl, icon: LucideIcons.phone, keyboardType: TextInputType.phone)),
                    AppFormField(label: 'Rules & Guidelines', child: AppTextarea(controller: _rulesCtrl, minLines: 2, placeholder: 'Dress code, entry requirements, etc.')),
                  ]),
                  const SizedBox(height: 18),
                  Row(children: [
                    Expanded(child: AppButton.secondary(label: 'Cancel', onPressed: _submitting ? null : nav.goBack)),
                    const SizedBox(width: 10),
                    Expanded(child: AppButton.primary(label: _isEditing ? 'Save Changes' : 'Submit Event', icon: LucideIcons.check, loading: _submitting, onPressed: _submit)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: AppText.display(size: 11, weight: FontWeight.w700, color: AppColors.stone900, letterSpacing: 0.4)),
          for (final c in children) Padding(padding: const EdgeInsets.only(top: 13), child: c),
        ],
      ),
    );
  }
}
