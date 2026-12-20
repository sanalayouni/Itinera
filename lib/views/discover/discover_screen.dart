import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/viewmodels/discover_viewmodel.dart';
import 'package:itinera/views/discover/widgets/hotel_card.dart';
import 'package:provider/provider.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  static const _tabs = ['All', 'Hotels', 'Activities', 'Flights'];
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final showHotels = _tab == 0 || _tab == 1;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Title + search button
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Discover',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Text(
                      'Hotels, activities, and flights for your trip.',
                      style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              const CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child: Icon(Icons.search, color: AppColors.textDark),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Tabs
          _TabBar(
            tabs: _tabs,
            selected: _tab,
            onSelected: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 24),

          if (showHotels) ...[
            const _SectionHeader(title: 'Hotels', trailing: 'Seafront stays'),
            const SizedBox(height: 14),
            const _HotelsSection(),
          ] else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Text('Coming soon')),
            ),
        ],
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });
  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelected(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: i == selected
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    tabs[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          i == selected ? FontWeight.w600 : FontWeight.w500,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ),
        ],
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
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: GoogleFonts.playfairDisplay(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(fontSize: 13, color: AppColors.primary),
        ),
      ],
    );
  }
}

// _HotelsSection: keep exactly as you have it.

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