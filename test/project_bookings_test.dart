import 'package:flutter_test/flutter_test.dart';

import 'package:fsv_cashier/src/cashier_app.dart';

void main() {
  test('round-trips a project with completed bookings', () {
    const entries = <SessionEntry>[
      SessionEntry(
        id: 'entry-1',
        actionId: 'beer',
        label: 'Bier',
        signedCents: 300,
        colorPreset: 'amber',
        iconCodePoint: 0,
        iconFontFamily: 'MaterialIcons',
        iconFontPackage: null,
      ),
      SessionEntry(
        id: 'entry-2',
        actionId: 'deposit',
        label: 'Pfand',
        signedCents: -25,
        colorPreset: 'rose',
        iconCodePoint: 1,
        iconFontFamily: 'MaterialIcons',
        iconFontPackage: null,
      ),
    ];
    final booking = CashierBooking(
      id: 'booking-1',
      createdAt: DateTime.utc(2026, 8, 20, 18, 30),
      entries: entries,
    );
    final project = CashierProject(
      id: 'project-1',
      name: 'Sommerfest 2026',
      createdAt: DateTime.utc(2026, 8, 20),
      bookings: <CashierBooking>[booking],
    );

    final restored = CashierProject.fromJson(project.toJson());

    expect(restored.name, 'Sommerfest 2026');
    expect(restored.bookingCount, 1);
    expect(restored.totalCents, 275);
    expect(restored.bookings.single.entries, hasLength(2));
    expect(restored.bookings.single.entries.first.label, 'Bier');
  });
}
