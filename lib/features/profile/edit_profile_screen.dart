import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:couples_social_app/models/couple_profile.dart';
import 'package:couples_social_app/services/profile_service.dart';
import 'package:couples_social_app/theme/app_colors.dart';
import 'package:couples_social_app/widgets/custom_button.dart';
import 'package:couples_social_app/widgets/custom_text_field.dart';
import 'package:image_picker/image_picker.dart';
import 'package:confetti/confetti.dart';
import 'package:universal_io/io.dart';

class EditProfileScreen extends StatefulWidget {
  final CoupleProfile? profile;

  const EditProfileScreen({super.key, this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ProfileService _profileService = ProfileService();
  final _formKey = GlobalKey<FormState>();
  final _namesController = TextEditingController();
  final _bioController = TextEditingController();
  
  List<String> _selectedHobbies = [];
  List<String> _selectedLanguages = [];
  List<String> _profilePhotos = [];
  bool _isLoading = false;
  bool _showConfetti = false;
  late ConfettiController _confettiController;
  
  final List<String> _hobbies = [
    'Dining Out', 'Movies', 'Travel', 'Sports', 'Cooking',
    'Reading', 'Gaming', 'Art', 'Music', 'Dancing',
    'Hiking', 'Photography', 'Shopping', 'Fitness', 'Volunteering'
  ];

  final List<String> _languages = [
    'Arabic', 'English', 'French', 'Spanish', 'Hindi',
    'Urdu', 'Turkish', 'Persian', 'Chinese', 'Russian'
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    
    if (widget.profile != null) {
      _namesController.text = widget.profile!.names;
      _bioController.text = widget.profile!.bio;
      _selectedHobbies = List.from(widget.profile!.hobbies);
      _selectedLanguages = List.from(widget.profile!.languages);
      _profilePhotos = List.from(widget.profile!.profilePhotos);
    }
  }

  @override
  void dispose() {
    _namesController.dispose();
    _bioController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        _isLoading = true;
      });
      
      try {
        String fileName;
        dynamic file;
        
        if (kIsWeb) {
          // For web, use XFile directly
          fileName = pickedFile.name;
          file = pickedFile; // Pass XFile directly for web
        } else {
          // For mobile, convert to File
          file = File(pickedFile.path);
          fileName = pickedFile.name;
        }
        
        // Generate a unique file name to avoid conflicts
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileExtension = fileName.split('.').last;
        final uniqueFileName = '${timestamp}_profile.$fileExtension';
        
        final publicUrl = await _profileService.uploadProfilePhoto(
          file,
          uniqueFileName,
        );
        
        if (publicUrl != null) {
          setState(() {
            _profilePhotos.add(publicUrl);
            _isLoading = false;
          });
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Photo uploaded successfully!'),
              backgroundColor: AppColors.primary,
            ),
          );
        } else {
          setState(() {
            _isLoading = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to upload image'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading image: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _toggleHobby(String hobby) {
    setState(() {
      if (_selectedHobbies.contains(hobby)) {
        _selectedHobbies.remove(hobby);
      } else {
        _selectedHobbies.add(hobby);
      }
    });
  }

  void _toggleLanguage(String language) {
    setState(() {
      if (_selectedLanguages.contains(language)) {
        _selectedLanguages.remove(language);
      } else {
        _selectedLanguages.add(language);
      }
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _profileService.updateProfile(
        profileId: widget.profile!.id,
        names: _namesController.text,
        bio: _bioController.text,
        hobbies: _selectedHobbies,
        languages: _selectedLanguages,
      );
      
      if (success) {
        // Update profile photos if changed
        if (_profilePhotos.isNotEmpty) {
          await _profileService.updateProfilePhotos(
            widget.profile!.id,
            _profilePhotos,
          );
        }
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppColors.primary,
          ),
        );
        
        // Show confetti
        setState(() {
          _showConfetti = true;
        });
        _confettiController.play();
        
        // Navigate back
        Navigator.pop(context, true);
      } else {
        throw Exception('Failed to update profile');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating profile: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile photos section
                    Text(
                      'Profile Photos',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _profilePhotos.length + 1,
                        itemBuilder: (context, index) {
                          if (index == _profilePhotos.length) {
                            // Add photo button
                            return GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                width: 100,
                                height: 100,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.deepSand,
                                    width: 2,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.add_a_photo,
                                  color: AppColors.primary,
                                  size: 40,
                                ),
                              ),
                            );
                          }
                          
                          // Existing photo
                          return Stack(
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: AppColors.surface,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    _profilePhotos[index],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.broken_image,
                                          color: AppColors.deepSand,
                                          size: 40,
                                        ),
                                      );
                                    },
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                              : null,
                                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 12,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _profilePhotos.removeAt(index);
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Names section
                    CustomTextField(
                      controller: _namesController,
                      labelText: 'Your Names',
                      hintText: 'Enter both partners names',
                      prefixIcon: Icons.people,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your names';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    
                    // Bio section
                    CustomTextField(
                      controller: _bioController,
                      labelText: 'Bio',
                      hintText: 'Tell us about yourselves',
                      prefixIcon: Icons.description,
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a bio';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    
                    // Hobbies section
                    Text(
                      'Hobbies & Interests',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _hobbies.map((hobby) {
                        final isSelected = _selectedHobbies.contains(hobby);
                        return GestureDetector(
                          onTap: () => _toggleHobby(hobby),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? AppColors.primary 
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected 
                                    ? AppColors.primary 
                                    : AppColors.deepSand,
                              ),
                            ),
                            child: Text(
                              hobby,
                              style: TextStyle(
                                color: isSelected 
                                    ? AppColors.onPrimary 
                                    : AppColors.onBackground,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    
                    // Languages section
                    Text(
                      'Languages',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _languages.map((language) {
                        final isSelected = _selectedLanguages.contains(language);
                        return GestureDetector(
                          onTap: () => _toggleLanguage(language),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? AppColors.primary 
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected 
                                    ? AppColors.primary 
                                    : AppColors.deepSand,
                              ),
                            ),
                            child: Text(
                              language,
                              style: TextStyle(
                                color: isSelected 
                                    ? AppColors.onPrimary 
                                    : AppColors.onBackground,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
                    
                    // Save button
                    CustomButton(
                      text: 'Save Profile',
                      onPressed: _saveProfile,
                      isLoading: _isLoading,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
} 