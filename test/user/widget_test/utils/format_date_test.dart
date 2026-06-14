import 'package:dima_project/util/date_formatter.dart';
import 'package:test/test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  test('formatDate returns the correct date string TAW', () {
    final timestamp = Timestamp.fromDate(DateTime(2023, 12, 25));
    final formatted = DateFormatter.formatDate(timestamp);

    expect(formatted, '25/12/2023');
  });
}
