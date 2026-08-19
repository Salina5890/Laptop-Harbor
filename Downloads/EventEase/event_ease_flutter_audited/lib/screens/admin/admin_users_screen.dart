import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/user_avatar.dart';


class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<AppUser> _users = [];
  bool _loading = true;
  String _roleFilter = 'all';
  final _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final all = await DataService.instance.getAllUsers();
    if (!mounted) return;
    setState(() {
      _users = all;
      _loading = false;
    });
  }

  Map<String, int> get _counts => {
        'all': _users.length,
        'attendee': _users.where((u) => u.role == UserRole.attendee).length,
        'organizer': _users.where((u) => u.role == UserRole.organizer).length,
        'admin': _users.where((u) => u.role == UserRole.admin).length,
        'pending': _users.where((u) => u.isPendingOrganizer).length,
      };

  List<AppUser> get _filtered {
    final q = _search.toLowerCase().trim();
    return _users.where((u) {
      final matchesRole = switch (_roleFilter) {
        'attendee' => u.role == UserRole.attendee,
        'organizer' => u.role == UserRole.organizer,
        'admin' => u.role == UserRole.admin,
        'pending' => u.isPendingOrganizer,
        _ => true,
      };
      final matchesQuery = q.isEmpty || u.name.toLowerCase().contains(q) || u.email.toLowerCase().contains(q);
      return matchesRole && matchesQuery;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _approveOrganizer(AppUser u) async {
    try {
      await DataService.instance.approveOrganizer(u.id);
      Get.find<ToastController>().success('Organizer Approved', '${u.name} now has organizer privileges.');
      await _load();
    } catch (err) {
      Get.find<ToastController>().error('Action Failed', err.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _toggleStatus(AppUser u) async {
    try {
      if (u.status == UserStatus.active) {
        await DataService.instance.deactivateUser(u.id);
        Get.find<ToastController>().success('Account Deactivated', '${u.name} can no longer sign in.');
      } else {
        await DataService.instance.activateUser(u.id);
        Get.find<ToastController>().success('Account Reactivated', '${u.name} can sign in again.');
      }
      await _load();
    } catch (err) {
      Get.find<ToastController>().error('Action Failed', err.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(color: AppColors.screenBg, alignment: Alignment.center, child: const CircularProgressIndicator(color: AppColors.forest));
    }

    final counts = _counts;
    final filtered = _filtered;
    final me = Get.find<AuthController>().currentUser.value;

    return Container(
      color: AppColors.screenBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            color: AppColors.creamCard.withValues(alpha: 0.97),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [const Icon(LucideIcons.users, size: 17, color: AppColors.forest), const SizedBox(width: 7), Text('Community Members', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900))]),
                const SizedBox(height: 3),
                Text('${counts['all']} accounts · ${counts['attendee']} attendees · ${counts['organizer']} organizers', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                const SizedBox(height: 10),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.stone200)),
                  child: Row(children: [
                    const Icon(LucideIcons.search, size: 14, color: AppColors.stone400),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: _searchCtrl, onChanged: (v) => setState(() => _search = v), style: AppText.body(size: 11.5), decoration: InputDecoration(border: InputBorder.none, isDense: true, hintText: 'Search by name or email...', hintStyle: AppText.body(size: 11.5, color: AppColors.stone400)))),
                  ]),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    _roleChip('all', 'All', counts['all']!),
                    const SizedBox(width: 6),
                    _roleChip('attendee', 'Attendees', counts['attendee']!),
                    const SizedBox(width: 6),
                    _roleChip('organizer', 'Organizers', counts['organizer']!),
                    const SizedBox(width: 6),
                    _roleChip('admin', 'Admins', counts['admin']!),
                    const SizedBox(width: 6),
                    _roleChip('pending', 'Pending Host', counts['pending']!),
                  ]),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              color: AppColors.forest,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
                child: filtered.isEmpty
                    ? const EmptyState(icon: LucideIcons.userX, title: 'No Members Found', description: 'No accounts match the current search and filter.')
                    : Column(children: [
                        for (int i = 0; i < filtered.length; i++)
                          Padding(padding: EdgeInsets.only(bottom: i == filtered.length - 1 ? 0 : 10), child: _userCard(filtered[i], isSelf: filtered[i].id == me?.id).animate(delay: (i * 20).ms).fadeIn(duration: 220.ms)),
                      ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleChip(String id, String label, int count) {
    final selected = _roleFilter == id;
    return InkWell(
      onTap: () => setState(() => _roleFilter = id),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: selected ? AppColors.forest : AppColors.surface, borderRadius: BorderRadius.circular(999), border: Border.all(color: selected ? AppColors.forest : AppColors.stone200)),
        child: Text('$label ($count)', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.stone600)),
      ),
    );
  }

  Color _roleColor(UserRole r) => switch (r) {
        UserRole.admin => AppColors.purple600,
        UserRole.organizer => AppColors.amber600,
        UserRole.attendee => AppColors.emerald600,
      };

  IconData _roleIcon(UserRole r) => switch (r) {
        UserRole.admin => LucideIcons.shieldCheck,
        UserRole.organizer => LucideIcons.briefcase,
        UserRole.attendee => LucideIcons.user,
      };

  Widget _userCard(AppUser u, {required bool isSelf}) {
    final roleColor = _roleColor(u.role);
    final active = u.status == UserStatus.active;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.stone200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(clipBehavior: Clip.none, children: [
              UserAvatar(url: u.avatarUrl, size: 42),
              Positioned(bottom: 0, right: 0, child: Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: active ? AppColors.emerald500 : AppColors.stone400, border: Border.all(color: AppColors.surface, width: 2)))),
            ]),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 12.5, weight: FontWeight.w700, color: AppColors.stone900))),
                  if (isSelf) ...[const SizedBox(width: 5), Text('(You)', style: AppText.body(size: 10, weight: FontWeight.w600, color: AppColors.stone400))],
                ]),
                Text(u.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: AppColors.stone500)),
                const SizedBox(height: 5),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: roleColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(999)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(_roleIcon(u.role), size: 10, color: roleColor),
                      const SizedBox(width: 4),
                      Text(u.role.label[0].toUpperCase() + u.role.label.substring(1), style: AppText.body(size: 9.5, weight: FontWeight.w700, color: roleColor)),
                    ]),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: active ? AppColors.emerald50 : AppColors.rose50, borderRadius: BorderRadius.circular(999)),
                    child: Text(active ? 'Active' : 'Inactive', style: AppText.body(size: 9.5, weight: FontWeight.w700, color: active ? AppColors.emerald800 : AppColors.rose700)),
                  ),
                  if (u.isPendingOrganizer) ...[
                    const SizedBox(width: 6),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: AppColors.amber50, borderRadius: BorderRadius.circular(999)), child: Text('Pending Host', style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.amber900))),
                  ],
                ]),
              ]),
            ),
          ]),
          if (!isSelf) ...[
            const SizedBox(height: 10),
            Container(height: 1, color: AppColors.stone100),
            const SizedBox(height: 10),
            Row(children: [
              if (u.isPendingOrganizer)
                Expanded(
                  child: InkWell(
                    onTap: () => _approveOrganizer(u),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(10)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.shieldCheck, size: 13, color: Colors.white), const SizedBox(width: 5), Text('Approve Host', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: Colors.white))]),
                    ),
                  ),
                ),
              if (u.isPendingOrganizer) const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => ConfirmDialog.show(
                    context,
                    variant: active ? ConfirmVariant.danger : ConfirmVariant.primary,
                    title: active ? 'Deactivate Account?' : 'Reactivate Account?',
                    description: active ? '${u.name} will be immediately signed out and blocked from signing back in.' : '${u.name} will be able to sign in again.',
                    confirmText: active ? 'Deactivate' : 'Reactivate',
                    onConfirm: () => _toggleStatus(u),
                  ),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: active ? const Color(0xFFFDA4AF) : AppColors.stone200)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
                      Icon(active ? LucideIcons.userX : LucideIcons.userCheck, size: 13, color: active ? AppColors.rose700 : AppColors.emerald700),
                      const SizedBox(width: 5),
                      Text(active ? 'Deactivate' : 'Reactivate', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: active ? AppColors.rose700 : AppColors.emerald700)),
                    ]),
                  ),
                ),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}
