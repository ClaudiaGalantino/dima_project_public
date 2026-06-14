import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';

class EditProfilePage extends StatefulWidget {
  final VoidCallback? onClose;

  const EditProfilePage({super.key, this.onClose});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController numberController = TextEditingController();

  @override
  void initState() {
    super.initState();

    HomeProvider homeProvider =
        Provider.of<HomeProvider>(context, listen: false);

    UserModel? user = homeProvider.user;

    nameController.text = user!.name;
    surnameController.text = user.surname;
    numberController.text = user.number;
  }

  @override
  void dispose() {
    nameController.dispose();
    surnameController.dispose();
    numberController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final homeProvider = Provider.of<HomeProvider>(context, listen: false);
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      final String userId = homeProvider.user!.id;

      userProvider.updateUserProfile(
        userId,
        nameController.text.trim(),
        surnameController.text.trim(),
        numberController.text.trim(),
      );

      await homeProvider.fetchUserData(userId);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Row(
            children: const [
              Icon(
                Icons.check_circle_outline,
                color: Colors.white,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Profile updated successfully!',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      );

      widget.onClose?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) => null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: surnameController,
              decoration: const InputDecoration(labelText: 'Surname'),
              validator: (value) => null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: numberController,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) return null;
                final phoneRegExp = RegExp(r'^\+39 \d{10}$');
                if (!phoneRegExp.hasMatch(value)) {
                  return 'Enter a valid phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _saveProfile,
              child: Text('Save Changes',
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary)),
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: widget.onClose,
              child: const Text("Cancel"),
            ),
          ],
        ),
      ),
    );
  }
}
