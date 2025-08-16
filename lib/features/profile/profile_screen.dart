import 'package:flutter/material.dart';
import 'package:couples_social_app/theme/app_colors.dart';
import 'package:couples_social_app/services/supabase_service.dart';
import 'package:couples_social_app/services/profile_service.dart';
import 'package:couples_social_app/models/couple_profile.dart';
import 'package:couples_social_app/widgets/custom_button.dart';
import 'package:couples_social_app/features/profile/edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final ProfileService _profileService = ProfileService();
  
  CoupleProfile? _profile;
  int _completionPercentage = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final profile = await _profileService.getCurrentUserProfile();
      if (profile != null) {
        final completion = await _profileService.getProfileCompletionPercentage(profile.id);
        
        setState(() {
          _profile = profile;
          _completionPercentage = completion;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading profile: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _signOut() async {
    await _supabaseService.signOut();
    Navigator.pushReplacementNamed(context, '/auth');
  }

  Future<void> _navigateToEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(profile: _profile),
      ),
    );
    
    if (result == true) {
      _loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _supabaseService.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Navigate to settings
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings feature coming soon!'),
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 80,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Profile not found',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please create your profile',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        text: 'Create Profile',
                        onPressed: _navigateToEditProfile,
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Profile header
                      Column(
                        children: [
                          // Profile photos
                          if (_profile!.profilePhotos.isNotEmpty)
                            SizedBox(
                              height: 200,
                              child: PageView.builder(
                                itemCount: _profile!.profilePhotos.length,
                                itemBuilder: (context, index) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Image.network(
                                      _profile!.profilePhotos[index],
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
                                    ),
                                  );
                                },
                              ),
                            )
                          else
                            Container(
                              width: 120,
                              height: 120,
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
                          const SizedBox(height: 16),
                          Text(
                            _profile!.names,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '@${_profile!.displayName}',
                            style: TextStyle(
                              color: AppColors.onBackground.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Profile completion indicator
                          Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: _completionPercentage / 100,
                                  backgroundColor: AppColors.surface,
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$_completionPercentage%',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Profile Completion',
                            style: TextStyle(
                              color: AppColors.onBackground.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      // Bio section
                      if (_profile!.bio.isNotEmpty) ...[
                        Text(
                          'Bio',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _profile!.bio,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Hobbies section
                      if (_profile!.hobbies.isNotEmpty) ...[
                        Text(
                          'Hobbies & Interests',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _profile!.hobbies.map((hobby) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                hobby,
                                style: TextStyle(
                                  color: AppColors.primary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Languages section
                      if (_profile!.languages.isNotEmpty) ...[
                        Text(
                          'Languages',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _profile!.languages.map((language) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                language,
                                style: TextStyle(
                                  color: AppColors.primary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Verification status
                      Row(
                        children: [
                          Icon(
                            _profile!.verified
                                ? Icons.verified
                                : Icons.verified_outlined,
                            color: _profile!.verified
                                ? AppColors.datePalmGreen
                                : AppColors.deepSand,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _profile!.verified
                                ? 'Verified Profile'
                                : 'Get Verified',
                            style: TextStyle(
                              color: _profile!.verified
                                  ? AppColors.datePalmGreen
                                  : AppColors.deepSand,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      // Edit profile button
                      CustomButton(
                        text: 'Edit Profile',
                        onPressed: _navigateToEditProfile,
                      ),
                      const SizedBox(height: 16),
                      
                      // Sign out button
                      CustomButton(
                        text: 'Sign Out',
                        onPressed: _signOut,
                        backgroundColor: AppColors.error,
                      ),
                    ],
                  ),
                ),
    );
  }
}