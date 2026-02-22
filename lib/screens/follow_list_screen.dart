import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/providers/follows/follow_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class FollowListScreen extends StatefulWidget {
  const FollowListScreen({super.key, required this.userId, this.initialTab = 0});

  final int userId;
  final int initialTab;

  @override
  State<FollowListScreen> createState() => _FollowListScreenState();
}

class _FollowListScreenState extends State<FollowListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Jaringan Anda"),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.secondary,
          indicatorColor: AppColors.secondary,
          tabs: const [
            Tab(text: "Pengikut"),
            Tab(text: "Mengikuti"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _UserList(userId: widget.userId, type: 'followers'),
          _UserList(userId: widget.userId, type: 'following'),
        ],
      ),
    );
  }
}

class _UserList extends ConsumerWidget {
  const _UserList({required this.userId, required this.type});
  final int userId;
  final String type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = type == 'followers'
        ? followersListProvider(userId)
        : followingListProvider(userId);

    final asyncList = ref.watch(provider);

    return asyncList.when(
      data: (users) {
        if (users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(PhosphorIconsRegular.users, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                Text(type == 'followers' ? "Belum ada pengikut" : "Belum mengikuti siapapun"),
              ],
            ),
          );
        }
        return ListView.separated(
          itemCount: users.length,
          padding: const EdgeInsets.all(16),
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final user = users[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary10,
                backgroundImage: user.profilePhotoPath != null
                    ? NetworkImage(user.profilePhotoPath!)
                    : null,
                child: user.profilePhotoPath == null
                    ? Text(
                        (user.fullName ?? "U")[0].toUpperCase(),
                        style: const TextStyle(color: AppColors.primary),
                      )
                    : null,
              ),
              title: Text(user.fullName ?? "User"),
              subtitle: Text("@${user.username ?? 'user'}"),
              trailing:
                  type == 'following' ||
                      type ==
                          'followers' // Logic tombol follow check
                  ? _FollowActionButton(targetUserId: user.idUsers!)
                  : null,
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text("Gagal memuat data: ${e.toString()}")),
    );
  }
}

class _FollowActionButton extends ConsumerWidget {
  const _FollowActionButton({required this.targetUserId});

  final int targetUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check status follow user ini
    final asyncIsFollowing = ref.watch(isFollowingProvider(targetUserId));
    final followController = ref.watch(followControllerProvider);

    return asyncIsFollowing.when(
      data: (isFollowing) {
        final isPending = followController.isLoading;

        return SizedBox(
          height: 28,
          child: isFollowing || isPending
              ? OutlinedButton(
                  onPressed: isPending
                      ? null
                      : () async {
                          // Show confirmation dialog before unfollowing
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Berhenti Mengikuti"),
                              content: const Text(
                                "Apakah Anda yakin ingin berhenti mengikuti pengguna ini?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text("Batal"),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text("Ya, Berhenti"),
                                ),
                              ],
                            ),
                          );

                          if (confirmed == true) {
                            await ref
                                .read(followControllerProvider.notifier)
                                .toggleFollow(targetUserId, true);
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text("Berhenti Mengikuti", style: TextStyle(fontSize: 12)),
                )
              : FilledButton(
                  onPressed: () =>
                      ref.read(followControllerProvider.notifier).toggleFollow(targetUserId, false),
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                  child: const Text("Ikuti Saya", style: TextStyle(fontSize: 12)),
                ),
        );
      },
      loading: () =>
          const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
