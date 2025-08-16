import 'package:flutter/material.dart';
import 'package:couples_social_app/services/discovery_service.dart';
import 'package:couples_social_app/theme/app_colors.dart';
import 'package:couples_social_app/widgets/custom_button.dart';

class DiscoveryPreferencesScreen extends StatefulWidget {
  const DiscoveryPreferencesScreen({super.key});

  @override
  State<DiscoveryPreferencesScreen> createState() => _DiscoveryPreferencesScreenState();
}

class _DiscoveryPreferencesScreenState extends State<DiscoveryPreferencesScreen> {
  final DiscoveryService _discoveryService = DiscoveryService();
  
  double _maxDistance = 50;
  int _minAge = 18;
  int _maxAge = 65;
  List<String> _selectedHobbies = [];
  List<String> _selectedLanguages = [];
  bool _isLoading = false;
  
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
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final preferences = await _discoveryService.getDiscoveryPreferences();
      
      setState(() {
        _maxDistance = preferences['max_distance']?.toDouble() ?? 50;
        _minAge = preferences['min_age'] ?? 18;
        _maxAge = preferences['max_age'] ?? 65;
        _selectedHobbies = List<String>.from(preferences['hobbies'] ?? []);
        _selectedLanguages = List<String>.from(preferences['languages'] ?? []);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading preferences: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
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

  Future<void> _savePreferences() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final preferences = {
        'max_distance': _maxDistance,
        'min_age': _minAge,
        'max_age': _maxAge,
        'hobbies': _selectedHobbies,
        'languages': _selectedLanguages,
      };
      
      await _discoveryService.saveDiscoveryPreferences(preferences);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preferences saved successfully!'),
          backgroundColor: AppColors.primary,
        ),
      );
      
      Navigator.of(context).pop();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving preferences: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discovery Preferences'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Distance preference
                  Text(
                    'Maximum Distance',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_maxDistance.round()} km',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Slider(
                    value: _maxDistance,
                    min: 1,
                    max: 100,
                    divisions: 99,
                    activeColor: AppColors.primary,
                    onChanged: (value) {
                      setState(() {
                        _maxDistance = value;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  // Age range preference
                  Text(
                    'Age Range',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Min: $_minAge',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Max: $_maxAge',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Slider(
                          value: _minAge.toDouble(),
                          min: 18,
                          max: 65,
                          divisions: 47,
                          activeColor: AppColors.primary,
                          onChanged: (value) {
                            setState(() {
                              _minAge = value.round();
                              if (_minAge > _maxAge) {
                                _maxAge = _minAge;
                              }
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: _maxAge.toDouble(),
                          min: 18,
                          max: 65,
                          divisions: 47,
                          activeColor: AppColors.primary,
                          onChanged: (value) {
                            setState(() {
                              _maxAge = value.round();
                              if (_maxAge < _minAge) {
                                _minAge = _maxAge;
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Hobbies preference
                  Text(
                    'Preferred Hobbies',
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
                  
                  // Languages preference
                  Text(
                    'Preferred Languages',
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
                    text: 'Save Preferences',
                    onPressed: _savePreferences,
                  ),
                ],
              ),
            ),
    );
  }
}