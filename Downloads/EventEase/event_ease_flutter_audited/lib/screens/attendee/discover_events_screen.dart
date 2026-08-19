import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/navigation_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/event_card.dart';
import '../../widgets/loading_skeletons.dart';

enum _PriceFilter { all, free, paid }

class DiscoverEventsScreen extends StatefulWidget {
  const DiscoverEventsScreen({super.key});

  @override
  State<DiscoverEventsScreen> createState() => _DiscoverEventsScreenState();
}

class _DiscoverEventsScreenState extends State<DiscoverEventsScreen> {
  List<EventItem> _events = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  String _search = '';
  String _selectedCategory = 'All';
  _PriceFilter _priceFilter = _PriceFilter.all;
  bool _onlyAvailable = false;

  @override
  void initState() {
    super.initState();
    DataService.instance.getApprovedEvents().then((items) {
      if (!mounted) return;
      setState(() {
        _events = items;
        _loading = false;
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<EventItem> get _filtered {
    return _events.where((e) {
      final q = _search.toLowerCase();
      final matchSearch = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q) ||
          e.location.toLowerCase().contains(q) ||
          e.venueName.toLowerCase().contains(q);
      final matchCat = _selectedCategory == 'All' || e.category == _selectedCategory;
      final matchPrice = _priceFilter == _PriceFilter.all ? true : (_priceFilter == _PriceFilter.free ? e.price == 0 : e.price > 0);
      final matchAvail = _onlyAvailable ? e.registeredCount < e.capacity : true;
      return matchSearch && matchCat && matchPrice && matchAvail;
    }).toList();
  }

  int get _activeFilterCount => (_selectedCategory != 'All' ? 1 : 0) + (_priceFilter != _PriceFilter.all ? 1 : 0) + (_onlyAvailable ? 1 : 0);

  void _clearAll() {
    setState(() {
      _selectedCategory = 'All';
      _priceFilter = _PriceFilter.all;
      _onlyAvailable = false;
      _search = '';
      _searchCtrl.clear();
    });
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheetState) {
          return Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
            decoration: const BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        const Icon(LucideIcons.slidersHorizontal, size: 18, color: AppColors.forest),
                        const SizedBox(width: 8),
                        Text('Filter Experiences', style: AppText.display(size: 16, weight: FontWeight.w700, color: AppColors.stone900)),
                      ]),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(LucideIcons.x, size: 18, color: AppColors.stone400)),
                    ],
                  ),
                  const Divider(height: 20),
                  Text('CATEGORY', style: AppText.body(size: 11, weight: FontWeight.w800, color: AppColors.stone600, letterSpacing: 0.6)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _pill('All Categories', _selectedCategory == 'All', () => setSheetState(() => _selectedCategory = 'All')),
                    for (final cat in eventCategories) _pill(cat, _selectedCategory == cat, () => setSheetState(() => _selectedCategory = cat)),
                  ]),
                  const Divider(height: 28),
                  Text('ADMISSION PRICE', style: AppText.body(size: 11, weight: FontWeight.w800, color: AppColors.stone600, letterSpacing: 0.6)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _priceBtn('All Prices', _PriceFilter.all, setSheetState)),
                    const SizedBox(width: 8),
                    Expanded(child: _priceBtn('Free Only', _PriceFilter.free, setSheetState)),
                    const SizedBox(width: 8),
                    Expanded(child: _priceBtn('Paid Tickets', _PriceFilter.paid, setSheetState)),
                  ]),
                  const Divider(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Available Spots Only', style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone800)),
                          Text('Hide events that are currently full', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                        ]),
                      ),
                      Switch(
                        value: _onlyAvailable,
                        activeTrackColor: AppColors.forest,
                        onChanged: (v) => setSheetState(() => _onlyAvailable = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: AppButton.secondary(label: 'Reset All', onPressed: () => setSheetState(_clearAll))),
                    const SizedBox(width: 10),
                    Expanded(child: AppButton.primary(label: 'Show (${_filtered.length}) Results', onPressed: () => Navigator.pop(ctx))),
                  ]),
                ],
              ),
            ),
          );
        });
      },
    ).then((_) => setState(() {}));
  }

  Widget _pill(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        onTap();
        setState(() {});
      },
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: selected ? AppColors.forest : Colors.white, borderRadius: BorderRadius.circular(999), border: Border.all(color: selected ? AppColors.forest : AppColors.stone300)),
        child: Text(label, style: AppText.body(size: 11.5, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.stone700)),
      ),
    );
  }

  Widget _priceBtn(String label, _PriceFilter val, void Function(void Function()) setSheetState) {
    final selected = _priceFilter == val;
    return InkWell(
      onTap: () {
        setSheetState(() => _priceFilter = val);
        setState(() {});
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: selected ? AppColors.forest : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: selected ? AppColors.forest : AppColors.stone300)),
        alignment: Alignment.center,
        child: Text(label, textAlign: TextAlign.center, style: AppText.body(size: 11, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.stone700)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final filtered = _filtered;

    return Container(
      color: AppColors.screenBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
            color: AppColors.creamCard.withValues(alpha: 0.97),
            child: Column(
              children: [
                Row(children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.stone300)),
                      child: Row(children: [
                        const Icon(LucideIcons.search, size: 15, color: AppColors.stone400),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => _search = v),
                            style: AppText.body(size: 12, color: AppColors.stone900),
                            decoration: InputDecoration(border: InputBorder.none, isDense: true, hintText: 'Search by topic, speaker, or location...', hintStyle: AppText.body(size: 12, color: AppColors.stone400)),
                          ),
                        ),
                        if (_search.isNotEmpty)
                          InkWell(onTap: () { _searchCtrl.clear(); setState(() => _search = ''); }, child: const Icon(LucideIcons.x, size: 14, color: AppColors.stone400)),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _openFilterSheet,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      decoration: BoxDecoration(
                        color: _activeFilterCount > 0 ? AppColors.forest : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _activeFilterCount > 0 ? AppColors.forest : AppColors.stone300),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(LucideIcons.slidersHorizontal, size: 14, color: _activeFilterCount > 0 ? Colors.white : AppColors.stone700),
                        const SizedBox(width: 6),
                        Text('Filters', style: AppText.body(size: 11.5, weight: FontWeight.w700, color: _activeFilterCount > 0 ? Colors.white : AppColors.stone700)),
                        if (_activeFilterCount > 0) ...[
                          const SizedBox(width: 5),
                          Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.amber400),
                            alignment: Alignment.center,
                            child: Text('$_activeFilterCount', style: AppText.body(size: 9, weight: FontWeight.w800, color: AppColors.stone900)),
                          ),
                        ],
                      ]),
                    ),
                  ),
                ]),
                if (_activeFilterCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        if (_selectedCategory != 'All') _chip(_selectedCategory, () => setState(() => _selectedCategory = 'All')),
                        if (_priceFilter != _PriceFilter.all) _chip(_priceFilter == _PriceFilter.free ? 'Free Events' : 'Paid Events', () => setState(() => _priceFilter = _PriceFilter.all)),
                        if (_onlyAvailable) _chip('Has Spots', () => setState(() => _onlyAvailable = false)),
                        InkWell(onTap: _clearAll, child: Text('Clear All', style: AppText.body(size: 11, weight: FontWeight.w700, color: AppColors.rose700))),
                      ]),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${filtered.length} ${filtered.length == 1 ? 'Experience' : 'Experiences'} Found', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                  const SizedBox(height: 14),
                  if (_loading)
                    const Column(children: [EventCardSkeleton(), SizedBox(height: 14), EventCardSkeleton()])
                  else if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                      child: Column(children: [
                        const Icon(LucideIcons.filter, size: 36, color: AppColors.stone400),
                        const SizedBox(height: 8),
                        Text('No events match your criteria', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                        const SizedBox(height: 4),
                        Text('Try loosening your filters, selecting a different category, or resetting.', textAlign: TextAlign.center, style: AppText.body(size: 11.5, color: AppColors.stone500)),
                        const SizedBox(height: 16),
                        AppButton.primary(label: 'Reset All Filters', onPressed: _clearAll),
                      ]),
                    )
                  else
                    Column(
                      children: [
                        for (int i = 0; i < filtered.length; i++)
                          Padding(
                            padding: EdgeInsets.only(bottom: i == filtered.length - 1 ? 0 : 14),
                            child: EventCard(event: filtered[i], onTap: () => nav.navigate(AppScreen.eventDetails, {'eventId': filtered[i].id}))
                                .animate(delay: (i * 30).ms)
                                .fadeIn(duration: 300.ms),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, VoidCallback onRemove) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: AppText.body(size: 10.5, weight: FontWeight.w700, color: Colors.white)),
          const SizedBox(width: 5),
          InkWell(onTap: onRemove, child: const Icon(LucideIcons.x, size: 11, color: Colors.white)),
        ]),
      ),
    );
  }
}
