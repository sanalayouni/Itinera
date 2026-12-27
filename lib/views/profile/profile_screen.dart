import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/data/models/user_profile.dart';
import 'package:itinera/viewmodels/profile_viewmodel.dart';
import 'package:itinera/viewmodels/trip_viewmodel.dart';
import 'package:itinera/views/profile/edit_profile_screen.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon')),
    );
  }

  Future<void> _changePicture(BuildContext context) async {
    final viewModel = context.read<ProfileViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 80,
    );
    if (picked == null) return; // the user cancelled

    final success = await viewModel.updatePhoto(picked);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Profile picture updated'
              : viewModel.errorMessage ?? 'Could not update your picture.',
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final viewModel = context.read<ProfileViewModel>();
    final success = await viewModel.signOut();

    // On success the app goes back to the sign-up page by itself.
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage ?? 'Could not log out.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProfileViewModel>();
    final profile = viewModel.profile;
    final tripCount = context.watch<TripViewModel>().trips.length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Profile',
            style: GoogleFonts.playfairDisplay(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),

          if (profile != null)
            _ProfileCard(
              profile: profile,
              isUploading: viewModel.isSavingPhoto,
              onCameraTap: () => _changePicture(context),
            ),
          const SizedBox(height: 16),

          // Menu
          Material(
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: Colors.black12),
            ),
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.manage_accounts_outlined,
                  title: 'Edit personal information',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                _MenuTile(
                  icon: Icons.add_a_photo_outlined,
                  title: 'Change profile picture',
                  onTap: () => _changePicture(context),
                ),
                const Divider(height: 1),
                _MenuTile(
                  icon: Icons.public,
                  title: 'My travel statistics',
                  trailingText: tripCount == 1 ? '1 trip' : '$tripCount trips',
                  onTap: () => _comingSoon(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Log out
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: viewModel.isSigningOut ? null : () => _logout(context),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFFDAD6),
                foregroundColor: const Color(0xFFB3261E),
                shape: const StadiumBorder(),
              ),
              icon: viewModel.isSigningOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout, size: 20),
              label: const Text('Log out'),
            ),
          ),
        ],
      ),
    );
  }
}

// The card with the photo, the name and the email.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.isUploading,
    required this.onCameraTap,
  });

  final UserProfile profile;
  final bool isUploading;
  final VoidCallback onCameraTap;

  @override
  Widget build(BuildContext context) {
    final photoUrl = profile.photoUrl;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                backgroundImage:
                    photoUrl == null ? null : NetworkImage(photoUrl),
                child: photoUrl == null
                    ? Text(
                        profile.name.isEmpty
                            ? '?'
                            : profile.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: isUploading ? null : onCameraTap,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.primary,
                    child: isUploading
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.photo_camera,
                            size: 13,
                            color: Colors.white,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  profile.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// One row of the menu: icon, title, and a text or an arrow on the right.
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: trailingText != null
          ? Text(
              trailingText!,
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            )
          : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}