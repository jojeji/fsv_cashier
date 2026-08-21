import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fsv_cashier/src/cashier_app.dart';

void main() {
  test('exports and imports quick actions as json', () {
    final tabs = <QuickActionTab>[
      const QuickActionTab(id: 'standard', label: 'Standard'),
    ];
    final actions = <QuickAction>[
      QuickAction(
        id: 'bier',
        label: 'Bier',
        priceCents: 300,
        isNegative: false,
        size: 2,
        colorPreset: 'blue',
        tabId: 'standard',
        iconCodePoint: Icons.sports_bar_rounded.codePoint,
        iconFontFamily: Icons.sports_bar_rounded.fontFamily!,
        iconFontPackage: Icons.sports_bar_rounded.fontPackage,
      ),
    ];

    final json = exportQuickActionsJson(
      tabs: tabs,
      actions: actions,
      selectedTabId: 'standard',
      sessionPanelFraction: 0.34,
      presets: <CashierPreset>[
        CashierPreset(
          id: 'sommerfest',
          name: 'Sommerfest',
          layout: CashierLayoutSnapshot(
            tabs: tabs,
            actions: actions,
            selectedTabId: 'standard',
            sessionPanelFraction: 0.34,
          ),
        ),
      ],
    );
    final imported = importQuickActionsJson(json);

    expect(imported.tabs, hasLength(1));
    expect(imported.tabs.first.id, equals('standard'));
    expect(imported.tabs.first.label, equals('Standard'));
    expect(imported.actions, hasLength(1));
    expect(imported.actions.first.id, equals('bier'));
    expect(imported.actions.first.label, equals('Bier'));
    expect(imported.actions.first.priceCents, equals(300));
    expect(imported.actions.first.size, equals(2));
    expect(imported.actions.first.colorPreset, equals('blue'));
    expect(imported.actions.first.tabId, equals('standard'));
    expect(imported.presets, hasLength(1));
    expect(imported.presets.first.name, equals('Sommerfest'));
    expect(imported.presets.first.layout.actions.first.id, equals('bier'));
  });
}
