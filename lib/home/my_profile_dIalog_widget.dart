import 'package:dima_project/home/edit_profile.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';

void showMyProfileDialog(BuildContext context) {
  HomeProvider homeProvider = Provider.of<HomeProvider>(context, listen: false);
  UserModel? user = homeProvider.user;

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: const Text("My Profile"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: user?.gender == false || user?.gender == null
                      ? AssetImage('assets/avatar.png')
                      : AssetImage('assets/femaleavatar.png'),
                ),
                const SizedBox(height: 10),
                Text("${user!.name} ${user.surname}",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(user.email, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 5),
                Text(user.number, style: const TextStyle(fontSize: 16)),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.credit_card),
                  title: const Text("Payment method"),
                  subtitle: const Text("Visa: **** **** **** 1234"),
                ),
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text("Edit Info"),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.of(context).pop();

                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          title: const Text("Edit Profile"),
                          content: EditProfilePage(
                            onClose: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text("Close"),
              ),
            ],
          );
        },
      );
    },
  );
}
