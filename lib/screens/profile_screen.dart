import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../controllers/profile_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/post_card.dart';
import '../widgets/custom_button.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId;
  final bool isOwnProfile;

  const ProfileScreen({
    super.key,
    this.userId,
    this.isOwnProfile = true,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileController>().loadProfile(
            widget.userId,
            widget.isOwnProfile,
          );
    });
  }

  void _showEditProfileModal() {
    final profileController = context.read<ProfileController>();
    final nameController = TextEditingController(
      text: profileController.user?.name ?? '',
    );
    final bioController = TextEditingController(
      text: profileController.user?.bio ?? '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Edit Profile',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'Enter your name',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: bioController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  hintText: 'Tell us about yourself',
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Save Changes',
                onPressed: () async {
                  await profileController.updateProfile(
                    nameController.text,
                    bioController.text,
                  );
                  if (mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Profile'),
        actions: [
          if (widget.isOwnProfile)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: _showEditProfileModal,
            ),
        ],
      ),
      body: Consumer<ProfileController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final user = controller.user;
          if (user == null) {
            return const Center(
              child: Text('User not found'),
            );
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _buildProfileHeader(controller),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Posts',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              if (controller.userPosts.isEmpty)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'No posts yet',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final post = controller.userPosts[index];
                      return PostCard(
                        post: post,
                        onLike: () {
                          context.read<DashboardController>().toggleLike(post.id);
                        },
                        onComment: () {},
                        onShare: () {},
                        onProfileTap: () {},
                      );
                    },
                    childCount: controller.userPosts.length,
                  ),
                ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(ProfileController controller) {
    final user = controller.user!;
    final size = MediaQuery.of(context).size;
    final isWeb = size.width > 600;

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: isWeb ? 120 : 80,
                height: isWeb ? 120 : 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primaryColor,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: user.profileImageUrl != null
                      ? Image.network(
                          user.profileImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: AppTheme.primaryColor.withOpacity(0.1),
                              child: Icon(
                                Icons.person,
                                size: isWeb ? 60 : 40,
                                color: AppTheme.primaryColor,
                              ),
                            );
                          },
                        )
                      : Container(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.person,
                            size: isWeb ? 60 : 40,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (user.bio != null) ...
                      [
                        const SizedBox(height: 8),
                        Text(
                          user.bio!,
                          style: Theme.of(context).textTheme.bodyLarge,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('Posts', user.postsCount.toString()),
              Container(
                height: 40,
                width: 1,
                color: AppTheme.dividerColor,
              ),
              _buildStatItem('Followers', _formatCount(user.followersCount)),
              Container(
                height: 40,
                width: 1,
                color: AppTheme.dividerColor,
              ),
              _buildStatItem('Following', _formatCount(user.followingCount)),
            ],
          ),
          if (!widget.isOwnProfile) ...
            [
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: user.isFollowing
                    ? OutlinedButton(
                        onPressed: () => controller.toggleFollow(),
                        child: const Text('Following'),
                      )
                    : ElevatedButton(
                        onPressed: () => controller.toggleFollow(),
                        child: const Text('Follow'),
                      ),
              ),
            ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}