import 'package:flutter/material.dart';
import 'package:couples_social_app/theme/app_colors.dart';
import 'package:couples_social_app/widgets/custom_button.dart';

class CommunityGuidelinesScreen extends StatelessWidget {
  const CommunityGuidelinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Guidelines'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.gavel,
                    color: Colors.white,
                    size: 60,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Community Guidelines',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Help us keep Couples Social a safe and respectful community',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Guidelines sections
            _buildGuidelineSection(
              icon: Icons.family_restroom,
              title: 'Be Respectful',
              description: 'Treat all members with respect and kindness. Harassment, hate speech, and discriminatory content will not be tolerated.',
            ),
            
            const SizedBox(height: 24),
            
            _buildGuidelineSection(
              icon: Icons.verified_user,
              title: 'Be Authentic',
              description: 'Be yourself! Fake profiles, impersonation, and misleading information are not allowed.',
            ),
            
            const SizedBox(height: 24),
            
            _buildGuidelineSection(
              icon: Icons.security,
              title: 'Stay Safe',
              description: 'Protect your personal information. Be cautious when sharing personal details and meeting in person.',
            ),
            
            const SizedBox(height: 24),
            
            _buildGuidelineSection(
              icon: Icons.photo_camera,
              title: 'Appropriate Content',
              description: 'All photos and content must be appropriate. Nudity, sexually explicit content, and graphic violence are prohibited.',
            ),
            
            const SizedBox(height: 24),
            
            _buildGuidelineSection(
              icon: Icons.no_adult_content,
              title: 'No Illegal Activities',
              description: 'Promotion of illegal activities, drugs, or any content that violates UAE laws is strictly prohibited.',
            ),
            
            const SizedBox(height: 24),
            
            _buildGuidelineSection(
              icon: Icons.block,
              title: 'No Spam or Scams',
              description: 'Spam, scams, and commercial solicitations are not allowed on Couples Social.',
            ),
            
            const SizedBox(height: 32),
            
            // Consequences section
            Text(
              'Consequences',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.error.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildConsequenceItem(
                    'First offense',
                    'Warning and content removal',
                  ),
                  const SizedBox(height: 12),
                  _buildConsequenceItem(
                    'Second offense',
                    'Temporary suspension (7 days)',
                  ),
                  const SizedBox(height: 12),
                  _buildConsequenceItem(
                    'Third offense',
                    'Permanent account suspension',
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Reporting section
            Text(
              'Reporting Violations',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'If you encounter content or behavior that violates our guidelines, please report it immediately. You can report users and events directly from their profiles.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            
            const SizedBox(height: 32),
            
            // Contact section
            Text(
              'Questions?',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'If you have questions about our Community Guidelines, please contact our support team.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            
            const SizedBox(height: 32),
            
            // Acknowledge button
            CustomButton(
              text: 'I Understand',
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidelineSection({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style:  const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConsequenceItem(String offense, String consequence) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.warning,
            color: AppColors.error,
            size: 16,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              Text(
                offense,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(' - '),
              Expanded(
                child: Text(consequence),
              ),
            ],
          ),
        ),
      ],
    );
  }
}