import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/data/models/trip.dart';
import 'package:itinera/data/services/image_upload_service.dart';
import 'package:itinera/viewmodels/trip_viewmodel.dart';
import 'package:provider/provider.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.trip});

  final Trip? trip; // null = new trip, non-null = edit existing

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  static const _allPreferences = [
    'Nature',
    'Culture',
    'Food',
    'Adventure',
    'Relaxation',
  ];
  static const _currencies = {
    'USD': r'USD ($)',
    'EUR': 'EUR (€)',
    'GBP': 'GBP (£)',
    'TND': 'TND (DT)',
  };

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _destinationController = TextEditingController();
  final _startController = TextEditingController();
  final _budgetController = TextEditingController();
  final _departureController = TextEditingController();
  final _returnController = TextEditingController();

  DateTime? _departureDate; // the real dates; the controllers only show text
  DateTime? _returnDate;
  int _travelers = 1;
  String _currency = 'USD';
  final Set<String> _preferences = {}; // a Set: no duplicates
  String? _preferencesError;
  bool _saving = false;

  XFile? _image; // newly picked image
  Uint8List? _preview;

  bool get _isEditing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    if (trip == null) return;

    // Edit mode: pre-fill the form
    _nameController.text = trip.name;
    _destinationController.text = trip.destination;
    _startController.text = trip.startLocation;
    _budgetController.text = trip.budget.toString();
    _departureDate = trip.departureDate;
    _returnDate = trip.returnDate;
    _departureController.text = _format(trip.departureDate);
    _returnController.text = _format(trip.returnDate);
    _travelers = trip.travelers;
    _currency = _currencies.containsKey(trip.currency) ? trip.currency : 'USD';
    _preferences.addAll(trip.preferences);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    _startController.dispose();
    _budgetController.dispose();
    _departureController.dispose();
    _returnController.dispose();
    super.dispose();
  }

  String _format(DateTime date) => DateFormat('dd/MM/yyyy').format(date);

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _image = file;
      _preview = bytes;
    });
  }

  Future<void> _pickDate({required bool isDeparture}) async {
    final current = isDeparture ? _departureDate : _returnDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? _departureDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return; // the user cancelled

    setState(() {
      if (isDeparture) {
        _departureDate = picked;
        _departureController.text = _format(picked);
      } else {
        _returnDate = picked;
        _returnController.text = _format(picked);
      }
    });
  }

  Future<void> _save() async {
    final formOk = _formKey.currentState!.validate();
    final preferencesOk = _preferences.isNotEmpty;
    setState(() {
      _preferencesError = preferencesOk ? null : 'Pick at least one preference';
    });
    if (!formOk || !preferencesOk) return; // stop: errors are on screen

    setState(() => _saving = true);
    final viewModel = context.read<TripViewModel>();

    var imageUrl = widget.trip?.imageUrl; // keep the old image by default
    if (_image != null) {
      try {
        imageUrl = await ImageUploadService().upload(_image!);
      } catch (_) {
        if (!mounted) return;
        setState(() => _saving = false);
        _showError('Could not upload the image.');
        return;
      }
    }

    final trip = Trip(
      id: widget.trip?.id ?? '', // empty: Firestore generates the real id
      name: _nameController.text.trim(),
      destination: _destinationController.text.trim(),
      startLocation: _startController.text.trim(),
      departureDate: _departureDate!,
      returnDate: _returnDate!,
      travelers: _travelers,
      budget: double.parse(_budgetController.text.trim().replaceAll(',', '.')),
      currency: _currency,
      preferences: _preferences.toList(),
      imageUrl: imageUrl,
    );

    final success = _isEditing
        ? await viewModel.updateTrip(trip)
        : await viewModel.addTrip(trip);

    if (!mounted) return;
    setState(() => _saving = false);

    if (success) {
      Navigator.pop(context); // back to My Trips
    } else {
      _showError(viewModel.errorMessage ?? 'Could not save the trip.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // One place for the look of every field.
  InputDecoration _decoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null
          ? null
          : Icon(icon, size: 20, color: AppColors.textGrey),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: _border(Colors.black12),
      enabledBorder: _border(Colors.black12),
      focusedBorder: _border(AppColors.primary),
      errorBorder: _border(Colors.red.shade300),
      focusedErrorBorder: _border(Colors.red.shade400),
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color),
    );
  }

  Widget _imageField() {
    const placeholder = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            size: 40, color: AppColors.textGrey),
        SizedBox(height: 6),
        Text('Add a photo', style: TextStyle(color: AppColors.textGrey)),
      ],
    );
    final url = widget.trip?.imageUrl;

    return GestureDetector(
      onTap: _saving ? null : _pickImage,
      child: Container(
        height: 160,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: _preview != null
            ? Image.memory(_preview!, fit: BoxFit.cover)
            : (url != null && url.isNotEmpty)
                ? Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => placeholder,
                  )
                : placeholder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header: back button + title
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, size: 20),
                    color: AppColors.textDark,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit your trip' : 'Plan a new adventure',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Voice agent card (does nothing yet)
            _VoiceAgentCard(
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Voice agent coming soon')),
              ),
            ),
            const SizedBox(height: 16),

            // The form card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.black12),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LabeledField(label: 'Trip photo', child: _imageField()),
                    _LabeledField(
                      label: 'Trip name',
                      child: TextFormField(
                        controller: _nameController,
                        decoration: _decoration('Summer in Santorini'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a trip name';
                          }
                          return null;
                        },
                      ),
                    ),
                    _LabeledField(
                      label: 'Destination',
                      child: TextFormField(
                        controller: _destinationController,
                        decoration: _decoration(
                          'Santorini, Greece',
                          icon: Icons.location_on_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a destination';
                          }
                          return null;
                        },
                      ),
                    ),
                    _LabeledField(
                      label: 'Starting location',
                      child: TextFormField(
                        controller: _startController,
                        decoration: _decoration(
                          'London, UK',
                          icon: Icons.flight_takeoff,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your starting location';
                          }
                          return null;
                        },
                      ),
                    ),

                    // Dates, side by side
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _LabeledField(
                            label: 'Departure date',
                            child: TextFormField(
                              controller: _departureController,
                              readOnly: true, // the picker fills it, no typing
                              onTap: () => _pickDate(isDeparture: true),
                              decoration: _decoration('dd/mm/yyyy').copyWith(
                                suffixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                ),
                              ),
                              validator: (_) => _departureDate == null
                                  ? 'Choose a date'
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _LabeledField(
                            label: 'Return date',
                            child: TextFormField(
                              controller: _returnController,
                              readOnly: true,
                              onTap: () => _pickDate(isDeparture: false),
                              decoration: _decoration('dd/mm/yyyy').copyWith(
                                suffixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                ),
                              ),
                              validator: (_) {
                                if (_returnDate == null) return 'Choose a date';
                                if (_departureDate != null &&
                                    _returnDate!.isBefore(_departureDate!)) {
                                  return 'Must be after departure';
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Number of travelers
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Number of travelers',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                Text(
                                  'Adults & companions',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton.outlined(
                            icon: const Icon(Icons.remove, size: 18),
                            onPressed: _travelers > 1
                                ? () => setState(() => _travelers--)
                                : null, // null = disabled at 1
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '$_travelers',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton.outlined(
                            icon: const Icon(Icons.add, size: 18),
                            onPressed: _travelers < 20
                                ? () => setState(() => _travelers++)
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Budget + currency
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _LabeledField(
                            label: 'Total budget',
                            child: TextFormField(
                              controller: _budgetController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: _decoration('2400'),
                              validator: (value) {
                                final amount = double.tryParse(
                                  (value ?? '').trim().replaceAll(',', '.'),
                                );
                                if (amount == null) return 'Enter a number';
                                if (amount <= 0) return 'Must be above 0';
                                return null;
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: _LabeledField(
                            label: 'Currency',
                            child: DropdownButtonFormField<String>(
                              value: _currency,
                              isExpanded: true,
                              decoration: _decoration(''),
                              items: [
                                for (final entry in _currencies.entries)
                                  DropdownMenuItem(
                                    value: entry.key,
                                    child: Text(
                                      entry.value,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _currency = value ?? 'USD'),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Travel preferences
                    const Text(
                      'Travel preferences',
                      style: TextStyle(fontSize: 13, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final pref in _allPreferences)
                          FilterChip(
                            label: Text(pref),
                            selected: _preferences.contains(pref),
                            showCheckmark: false,
                            selectedColor: AppColors.primary,
                            backgroundColor: Colors.white,
                            shape: const StadiumBorder(
                              side: BorderSide(color: Colors.black12),
                            ),
                            labelStyle: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _preferences.contains(pref)
                                  ? Colors.white
                                  : AppColors.textDark,
                            ),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _preferences.add(pref);
                                } else {
                                  _preferences.remove(pref);
                                }
                                _preferencesError = null;
                              });
                            },
                          ),
                      ],
                    ),
                    if (_preferencesError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 4),
                        child: Text(
                          _preferencesError!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isEditing ? 'Update Trip' : 'Save Trip',
                                style: const TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// A label on top of a field.
class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textDark),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

// The "Plan with Voice Agent" card.
class _VoiceAgentCard extends StatelessWidget {
  const _VoiceAgentCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: const Icon(Icons.mic, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Plan with Voice Agent',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      'Describe your dream trip out loud',
                      style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}