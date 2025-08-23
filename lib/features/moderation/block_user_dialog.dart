import 'package:flutter/material.dart';
import 'package:couples_social_app/services/moderation_service.dart';
import 'package:couples_social_app/theme/app_colors.dart';
import 'package:couples_social_app/widgets/custom_button.dart';

class BlockUserDialog extends StatefulWidget {
  final String blockedUserId;
  final String blockedUserName;

  const BlockUserDialog({
    super.key,
    required this.blockedUserId,
    required this.blockedUserName,
  });

  @override
  State<BlockUserDialog> createState() => _BlockUserDialogState();
}

class _BlockUserDialogState extends State<BlockUserDialog> {
  final ModerationService _moderationService = ModerationService();
  bool _isLoading = false;

  Future<void> _blockUser() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _moderationService.blockUser(widget.blockedUserId);
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.blockedUserName} has been blocked'),
            backgroundColor: AppColors.primary,
          ),
        );
        
        Navigator.pop(context, true);
      } else {
        throw Exception('Failed to block user');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error blocking user: ${e.toString()}'),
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
            const Icon(
              Icons.block,
              color: AppColors.error,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              'Block User',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Are you sure you want to block ${widget.blockedUserName}?',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Blocked users will not be able to see your profile or contact you.',
              style: TextStyle(
                color: AppColors.onBackground.withOpacity(0.7),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Cancel',
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    backgroundColor: AppColors.deepSand,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Block',
                    onPressed: _isLoading ? null : _blockUser,
                    isLoading: _isLoading,
                    backgroundColor: AppColors.error,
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