import 'package:flutter/material.dart';
import 'package:couples_social_app/models/couple_profile.dart';
import 'package:couples_social_app/services/discovery_service.dart';
import 'package:couples_social_app/theme/app_colors.dart';
import 'package:couples_social_app/widgets/custom_button.dart';
import 'package:couples_social_app/widgets/confetti_wrapper.dart';
import 'package:swipe_cards/swipe_cards.dart';
import 'package:confetti/confetti.dart';
import 'package:couples_social_app/features/discovery/discovery_preferences_screen.dart';
import 'package:couples_social_app/services/chat_service.dart';
import 'package:couples_social_app/features/chat/chat_screen.dart';
import 'package:couples_social_app/features/profile/view_profile_screen.dart';


class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final DiscoveryService _discoveryService = DiscoveryService();
  
  List<CoupleProfile> _profiles = [];
  List<SwipeItem> _swipeItems = [];
  bool _isLoading = true;
  bool _showMatchConfetti = false;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _fetchProfiles();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfiles() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get user preferences
      final preferences = await _discoveryService.getDiscoveryPreferences();
      
      // Fetch profiles based on preferences
      final profiles = await _discoveryService.fetchCouplesForDiscovery(
        userLatitude: 24.7136, // Default to Dubai coordinates
        userLongitude: 46.6753,
        radiusInKm: 50,
        preferredHobbies: preferences['hobbies']?.cast<String>(),
        preferredLanguages: preferences['languages']?.cast<String>(),
      );
      
      setState(() {
        _profiles = profiles;
        _swipeItems = profiles.map((profile) {
          return SwipeItem(
            content: ProfileCard(profile: profile),
            likeAction: () {
              _handleSwipe(profile, true);
            },
            nopeAction: () {
              _handleSwipe(profile, false);
            },
          );
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading profiles: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleSwipe(CoupleProfile profile, bool isLike) async {
    final isMatch = await _discoveryService.recordSwipe(
      swipedProfileId: profile.id,
      isLike: isLike,
    );
    
    if (isMatch) {
      setState(() {
        _showMatchConfetti = true;
      });
      
      _confettiController.play();
      
      // Show match dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => MatchDialog(profile: profile),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConfettiWrapper(
      showConfetti: _showMatchConfetti,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Discover Couples'),
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DiscoveryPreferencesScreen(),
                  ),
                ).then((_) {
                  _fetchProfiles();
                });
              },
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _swipeItems.isEmpty
                ? _buildEmptyState()
                : Column(
                    children: [
                      Expanded(
                        child: SwipeCards(
                          matchEngine: MatchEngine(swipeItems: _swipeItems),
                          onStackFinished: () {
                            setState(() {
                              _swipeItems = [];
                            });
                          },
                          itemBuilder: (context, index) {
                            return _swipeItems[index].content;
                          },
                          itemChanged: (index, reason) {
                            // Handle item change if needed
                          },
                          upSwipeAllowed: true,
                          fillSpace: true,
                        ),
                      ),
                      _buildActionButtons(),
                    ],
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.people_outline,
            size: 80,
            color: AppColors.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'No more profiles',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for new couples',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Refresh',
            onPressed: _fetchProfiles,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Dislike button
          FloatingActionButton(
            heroTag: 'dislike',
            onPressed: () {
              // _controller.triggerLeft(); // Functionality removed due to API limitations
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Dislike functionality not available via button.'),
                ),
              );
            },
            backgroundColor: AppColors.error,
            child: const Icon(Icons.close, size: 30),
          ),
          // Super like button
          FloatingActionButton(
            heroTag: 'superlike',
            onPressed: () {
              // Super like functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Super like feature coming soon!'),
                ),
              );
            },
            backgroundColor: AppColors.oasisBlue,
            child: const Icon(Icons.star, size: 30),
          ),
          // Like button
          FloatingActionButton(
            heroTag: 'like',
            onPressed: () {
              // _controller.triggerRight(); // Functionality removed due to API limitations
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Like functionality not available via button.'),
                ),
              );
            },
            backgroundColor: AppColors.datePalmGreen,
            child: const Icon(Icons.favorite, size: 30),
          ),
        ],
      ),
    );
  }
}


// Update the ProfileCard widget to be tappable
class ProfileCard extends StatelessWidget {
  final CoupleProfile profile;
  final VoidCallback? onLike;
  final VoidCallback? onNope;

  const ProfileCard({
    super.key,
    required this.profile,
    this.onLike,
    this.onNope,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ViewProfileScreen(profile: profile),
          ),
        );
      },
      child: Container(
        // Rest of the ProfileCard widget remains the same
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Profile images
              SizedBox(
                height: double.infinity,
                child: profile.profilePhotos.isNotEmpty
                    ? PageView.builder(
                        itemCount: profile.profilePhotos.length,
                        itemBuilder: (context, index) {
                          return Image.network(
                            profile.profilePhotos[index],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppColors.surface,
                                child: const Icon(
                                  Icons.person,
                                  size: 100,
                                  color: AppColors.primary,
                                ),
                              );
                            },
                          );
                        },
                      )
                    : Container(
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.person,
                          size: 100,
                          color: AppColors.primary,
                        ),
                      ),
              ),
              // Gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                      stops: const [0.4, 0.6, 1.0],
                    ),
                  ),
                ),
              ),
              // Profile info
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            profile.names,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (profile.verified)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.datePalmGreen,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Verified',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${profile.displayName}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      profile.bio,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    if (profile.hobbies.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: profile.hobbies.take(3).map((hobby) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              hobby,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }).toList(),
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

class MatchDialog extends StatelessWidget {
  final CoupleProfile profile;

  const MatchDialog({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'It\'s a Match! 🎉',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Current user profile placeholder
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
                const SizedBox(width: 20),
                // Matched profile
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: profile.profilePhotos.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(profile.profilePhotos.first),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: profile.profilePhotos.isEmpty
                      ? const Icon(
                          Icons.person,
                          color: AppColors.primary,
                          size: 60,
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'You and ${profile.names} liked each other!',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Keep Swiping',
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    backgroundColor: AppColors.deepSand,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Send Message',
                    onPressed: () async {
                      Navigator.of(context).pop();
                      
                      // Create chat room
                      final chatService = ChatService();
                      final user = profile.id;
                      
                      if (user != null) {
                        final chatRoom = await chatService.createMatchChatRoom(
                          coupleAId: user,
                          coupleBId: profile.id,
                        );
                        
                        if (chatRoom != null) {
                          // Navigate to chat screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                chatRoom: chatRoom,
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Failed to create chat room'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}