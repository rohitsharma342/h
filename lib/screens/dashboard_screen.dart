import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../config/routes.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/auth_controller.dart';
import '../widgets/post_card.dart';
import '../widgets/post_creation_modal.dart';
import '../widgets/friend_request_card.dart';
import '../widgets/notification_card.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/trending_hashtags.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  int _bottomNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  void _loadData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardController>().loadDashboardData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showPostCreationModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const PostCreationModal(),
    );
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _bottomNavIndex = index;
    });

    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.of(context).pushNamed(
          AppRoutes.profile,
          arguments: {'isOwnProfile': true},
        );
        break;
      case 2:
        Navigator.of(context).pushNamed(AppRoutes.settings);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWeb = size.width > 900;

    return Scaffold(
      appBar: _buildAppBar(),
      body: isWeb ? _buildWebLayout() : _buildMobileLayout(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showPostCreationModal,
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _bottomNavIndex,
        onTap: _onBottomNavTap,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'h',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  context.read<DashboardController>().setSearchQuery(value);
                },
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  hintStyle: TextStyle(
                    color: AppTheme.textSecondary.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottom: TabBar(
        controller: _tabController,
        tabs: [
          const Tab(text: 'Feed'),
          Tab(
            child: Consumer<DashboardController>(
              builder: (context, controller, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Friends'),
                    if (controller.pendingFriendRequestsCount > 0) ...
                      [
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${controller.pendingFriendRequestsCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                  ],
                );
              },
            ),
          ),
          Tab(
            child: Consumer<DashboardController>(
              builder: (context, controller, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Notifications'),
                    if (controller.unreadNotificationsCount > 0) ...
                      [
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.errorColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${controller.unreadNotificationsCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildFeedTab(),
        _buildFriendsTab(),
        _buildNotificationsTab(),
      ],
    );
  }

  Widget _buildWebLayout() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildFeedTab(),
              _buildFriendsTab(),
              _buildNotificationsTab(),
            ],
          ),
        ),
        Container(
          width: 300,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            border: Border(
              left: BorderSide(
                color: AppTheme.dividerColor.withOpacity(0.5),
              ),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trending',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                const TrendingHashtags(),
                const SizedBox(height: 24),
                Text(
                  'Friend Requests',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildFriendRequestsPreview(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedTab() {
    return Consumer<DashboardController>(
      builder: (context, controller, child) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadDashboardData(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TrendingHashtags(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final post = controller.filteredPosts[index];
                    return PostCard(
                      post: post,
                      onLike: () => controller.toggleLike(post.id),
                      onComment: () {},
                      onShare: () {},
                      onProfileTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.profile,
                          arguments: {
                            'userId': post.author.id,
                            'isOwnProfile': post.author.id ==
                                context.read<AuthController>().currentUser?.id,
                          },
                        );
                      },
                    );
                  },
                  childCount: controller.filteredPosts.length,
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFriendsTab() {
    return Consumer<DashboardController>(
      builder: (context, controller, child) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final pendingRequests = controller.friendRequests
            .where((r) => r.status == FriendRequestStatus.pending)
            .toList();

        return CustomScrollView(
          slivers: [
            if (pendingRequests.isNotEmpty) ...
              [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Friend Requests',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final request = pendingRequests[index];
                      return FriendRequestCard(
                        request: request,
                        onAccept: () => controller.acceptFriendRequest(request.id),
                        onDecline: () => controller.declineFriendRequest(request.id),
                      );
                    },
                    childCount: pendingRequests.length,
                  ),
                ),
              ],
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Your Friends',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final friend = controller.friends[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(friend.profileImageUrl ?? ''),
                    ),
                    title: Text(friend.name),
                    subtitle: Text(friend.bio ?? ''),
                    trailing: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.profile,
                          arguments: {
                            'userId': friend.id,
                            'isOwnProfile': false,
                          },
                        );
                      },
                      child: const Text('View'),
                    ),
                  );
                },
                childCount: controller.friends.length,
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
          ],
        );
      },
    );
  }

  Widget _buildNotificationsTab() {
    return Consumer<DashboardController>(
      builder: (context, controller, child) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Column(
          children: [
            if (controller.unreadNotificationsCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: AppTheme.primaryColor.withOpacity(0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${controller.unreadNotificationsCount} unread notifications',
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextButton(
                      onPressed: () => controller.markAllNotificationsAsRead(),
                      child: const Text('Mark all as read'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: controller.notifications.length,
                itemBuilder: (context, index) {
                  final notification = controller.notifications[index];
                  return NotificationCard(
                    notification: notification,
                    onTap: () => controller.markNotificationAsRead(notification.id),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFriendRequestsPreview() {
    return Consumer<DashboardController>(
      builder: (context, controller, child) {
        final pendingRequests = controller.friendRequests
            .where((r) => r.status == FriendRequestStatus.pending)
            .take(3)
            .toList();

        if (pendingRequests.isEmpty) {
          return const Text(
            'No pending requests',
            style: TextStyle(color: AppTheme.textSecondary),
          );
        }

        return Column(
          children: pendingRequests.map((request) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FriendRequestCard(
                request: request,
                onAccept: () => controller.acceptFriendRequest(request.id),
                onDecline: () => controller.declineFriendRequest(request.id),
                compact: true,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

enum FriendRequestStatus {
  pending,
  accepted,
  declined,
}