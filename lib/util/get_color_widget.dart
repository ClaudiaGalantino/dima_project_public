import 'package:flutter/material.dart';

class GetColorWidget {
  //method to get a color for a given string
  static Color getStatusColor(
    String status,
    String a,
    String b,
    String c,
  ) {
    if (status.toLowerCase() == a) {
      return Colors.green;
    } else if (status.toLowerCase() == b) {
      return const Color.fromARGB(255, 231, 214, 65);
    } else if (status.toLowerCase() == c) {
      return Colors.red;
    } else {
      return Colors.grey;
    }
  }

  static Color getStatusColorTransparent(
    String status,
    String a,
    String b,
    String c,
  ) {
    if (status.toLowerCase() == a) {
      return Colors.green.withAlpha(178);
    } else if (status.toLowerCase() == b) {
      return const Color.fromARGB(255, 231, 214, 65).withAlpha(178);
    } else if (status.toLowerCase() == c) {
      return Colors.red.withAlpha(178);
    } else {
      return Colors.grey.withAlpha(178);
    }
  }
}
