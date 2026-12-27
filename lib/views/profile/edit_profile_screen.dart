import 'package:flutter/material.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/viewmodels/profile_viewmodel.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileViewModel>().profile;
    _nameController = TextEditingController(text: profile?.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final viewModel = context.read<ProfileViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final success = await viewModel.updateName(_nameController.text.trim());

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(viewModel.errorMessage ?? 'Could not save changes.'),
        ),
      );
    }
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: _border(Colors.black12),
      enabledBorder: _border(Colors.black12),
      focusedBorder: _border(AppColors.primary),
      errorBorder: _border(Colors.red.shade300),
      focusedErrorBorder: _border(Colors.red.shade400),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProfileViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit personal information'),
        backgroundColor: AppColors.background,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration('Full name'),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Please enter your name';
                  if (text.length < 2) return 'The name is too short';
                  if (text.length > 50) return 'The name is too long';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              
              
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: viewModel.isSaving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: const StadiumBorder(),
                  ),
                  child: viewModel.isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}