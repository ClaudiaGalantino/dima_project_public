import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/upgrade/upgrade_choices/upgrade_choices_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

//Generate mocks
@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<CollectionReference>(),
  MockSpec<QuerySnapshot>(),
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(),
])
import 'upgrade_choice_provider_test.mocks.dart';

void main() {
  late UpgradeChoicesProvider upgradeChoicesProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockQuerySnapshot<Map<String, dynamic>> mockQuerySnapshot;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockCollectionReference = MockCollectionReference<Map<String, dynamic>>();
    mockQuerySnapshot = MockQuerySnapshot<Map<String, dynamic>>();

    upgradeChoicesProvider = UpgradeChoicesProvider(firestore: mockFirestore);

    when(mockFirestore.collection('plans')).thenReturn(mockCollectionReference);
  });

  test('fetchPlans should fetch plans and exclude user plan', () async {
    const userPlanId = 'user_plan_id';
    const planIdToExclude = 'plan_to_exclude';

    when(mockCollectionReference.get())
        .thenAnswer((_) async => mockQuerySnapshot);

    final mockQueryDoc = MockQueryDocumentSnapshot();

    when(mockQuerySnapshot.docs).thenReturn([mockQueryDoc]);

    await upgradeChoicesProvider.fetchPlans(userPlanId);

    expect(upgradeChoicesProvider.plans.length, 1);
    expect(upgradeChoicesProvider.plans[0].planId, isNot(planIdToExclude));
  });

  test('fetchPlans should handle exceptions', () async {
    const userPlanId = 'user_plan_id';

    when(mockCollectionReference.get())
        .thenThrow(Exception('An error occurred'));

    when(mockQuerySnapshot.docs).thenReturn([]);

    await upgradeChoicesProvider.fetchPlans(userPlanId);

    expect(upgradeChoicesProvider.plans.length, 0);
  });
}
