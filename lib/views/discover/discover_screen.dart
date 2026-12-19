import 'package:flutter/material.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/viewmodels/discover_viewmodel.dart';
import 'package:itinera/views/discover/widgets/hotel_card.dart';
import 'package:provider/provider.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Text(
              'Discover',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Hotels, activities, and flights for your trip.',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            SizedBox(height: 24),
            _SectionHeader(title: 'Hotels', trailing: 'Seafront stays'),
            SizedBox(height: 12),
            _HotelsSection(),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});
  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(fontSize: 12, color: AppColors.primary),
        ),
      ],
    );
  }
}

class _HotelsSection extends StatelessWidget {
  const _HotelsSection();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DiscoverViewModel>();

    switch (vm.hotelsStatus) {
      case LoadStatus.idle:
      case LoadStatus.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: CircularProgressIndicator()),
        );

      case LoadStatus.error:
        return Column(
          children: [
            const Text('Could not load hotels.'),
            TextButton(
              onPressed: () => context.read<DiscoverViewModel>().loadHotels(),
              child: const Text('Try again'),
            ),
          ],
        );

      case LoadStatus.success:
        if (vm.hotels.isEmpty) {
          return const Text('No hotels found for this destination.');
        }
        return Column(
          children: [
            for (final hotel in vm.hotels)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: HotelCard(
                  hotel: hotel,
                  isSaved: vm.isHotelSaved(hotel),
                  onSave: () =>
                      context.read<DiscoverViewModel>().toggleSaveHotel(hotel),
                ),
              ),
          ],
        );
    }
  }
}