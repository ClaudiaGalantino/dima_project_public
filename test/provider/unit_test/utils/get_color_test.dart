import 'package:dima_project/util/get_color_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GetColorWidget.getStatusColor', () {
    test('returns green for status matching a', () {
      expect(
        GetColorWidget.getStatusColor(
            'pending', 'pending', 'processing', 'failed'),
        Colors.green,
      );
    });

    test('returns yellow for status matching b', () {
      expect(
        GetColorWidget.getStatusColor(
            'processing', 'pending', 'processing', 'failed'),
        const Color.fromARGB(255, 231, 214, 65),
      );
    });

    test('returns red for status matching c', () {
      expect(
        GetColorWidget.getStatusColor(
            'failed', 'pending', 'processing', 'failed'),
        Colors.red,
      );
    });

    test('returns grey for unknown status', () {
      expect(
        GetColorWidget.getStatusColor(
            'unknown', 'pending', 'processing', 'failed'),
        Colors.grey,
      );
    });
  });

  group('GetColorWidget.getStatusColorTransparent', () {
    test('returns green with alpha for status matching a', () {
      expect(
        GetColorWidget.getStatusColorTransparent(
            'pending', 'pending', 'processing', 'failed'),
        Colors.green.withAlpha(178),
      );
    });

    test('returns yellow with alpha for status matching b', () {
      expect(
        GetColorWidget.getStatusColorTransparent(
            'processing', 'pending', 'processing', 'failed'),
        const Color.fromARGB(255, 231, 214, 65).withAlpha(178),
      );
    });

    test('returns red with alpha for status matching c', () {
      expect(
        GetColorWidget.getStatusColorTransparent(
            'failed', 'pending', 'processing', 'failed'),
        Colors.red.withAlpha(178),
      );
    });

    test('returns grey with alpha for unknown status', () {
      expect(
        GetColorWidget.getStatusColorTransparent(
            'unknown', 'pending', 'processing', 'failed'),
        Colors.grey.withAlpha(178),
      );
    });
  });
}
