// ignore_for_file: non_const_argument_for_const_parameter

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_iconpicker/flutter_iconpicker.dart';
import 'package:flutter_iconpicker/Models/configuration.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'material_icons_pack.dart' as material_icons_pack;

const String _layoutStorageKey = 'cashier.layout.v2';
const String _legacyActionsStorageKey = 'cashier.quick_actions.v1';
const String _projectsStorageKey = 'cashier.projects.v1';
const String _activeProjectStorageKey = 'cashier.active_project.v1';
const String _aggregateEntriesStorageKey = 'cashier.aggregate_entries.v1';
const String _exportRootKey = 'cashier.layout.export';
const int _exportVersion = 3;
const String _appVersion = '1.0';
const String _fsvWebsite = 'https://www.fsv-mohlsdorf.de/';

enum _HeaderMenuAction {
  selectProject,
  createProject,
  showAnalysis,
  showBookingLog,
  showAbout,
  showSettings,
  showPresets,
  exportActions,
  importActions,
  resetApp,
}

class _ButtonColorPreset {
  const _ButtonColorPreset({
    required this.id,
    required this.label,
    required this.color,
  });

  final String id;
  final String label;
  final Color color;
}

class QuickActionTab {
  const QuickActionTab({required this.id, required this.label});

  final String id;
  final String label;

  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'label': label};

  factory QuickActionTab.fromJson(Map<String, dynamic> json) {
    return QuickActionTab(
      id: json['id'] as String,
      label: json['label'] as String,
    );
  }
}

const List<_ButtonColorPreset> _buttonColorPresets = <_ButtonColorPreset>[
  _ButtonColorPreset(id: 'teal', label: 'Türkis', color: Color(0xFF0F766E)),
  _ButtonColorPreset(id: 'blue', label: 'Blau', color: Color(0xFF2563EB)),
  _ButtonColorPreset(id: 'violet', label: 'Violett', color: Color(0xFF7C3AED)),
  _ButtonColorPreset(id: 'green', label: 'Grün', color: Color(0xFF16A34A)),
  _ButtonColorPreset(id: 'amber', label: 'Bernstein', color: Color(0xFFD97706)),
  _ButtonColorPreset(id: 'rose', label: 'Rot', color: Color(0xFFE11D48)),
  _ButtonColorPreset(id: 'slate', label: 'Schiefer', color: Color(0xFF475569)),
  _ButtonColorPreset(id: 'cyan', label: 'Cyan', color: Color(0xFF0891B2)),
];

final Map<String, IconPickerIcon> _materialIconPack =
    Map<String, IconPickerIcon>.unmodifiable(
      material_icons_pack.allIcons.map(
        (String key, IconPickerIcon value) => MapEntry<String, IconPickerIcon>(
          key,
          value.copyWith(pack: IconPack.custom.name),
        ),
      ),
    );

final Map<String, IconPickerIcon> _emoticonIconPack =
    Map<String, IconPickerIcon>.unmodifiable(<String, IconPickerIcon>{
      'smile': IconPickerIcon(
        name: 'smile',
        data: Icons.emoji_emotions_rounded,
        pack: IconPack.custom.name,
      ),
      'mood': IconPickerIcon(
        name: 'mood',
        data: Icons.mood_rounded,
        pack: IconPack.custom.name,
      ),
      'happy_face': IconPickerIcon(
        name: 'happy_face',
        data: Icons.sentiment_very_satisfied_rounded,
        pack: IconPack.custom.name,
      ),
      'smile_alt': IconPickerIcon(
        name: 'smile_alt',
        data: Icons.sentiment_satisfied_alt_rounded,
        pack: IconPack.custom.name,
      ),
      'face': IconPickerIcon(
        name: 'face',
        data: Icons.face_rounded,
        pack: IconPack.custom.name,
      ),
      'party': IconPickerIcon(
        name: 'party',
        data: Icons.celebration_rounded,
        pack: IconPack.custom.name,
      ),
      'sparkle': IconPickerIcon(
        name: 'sparkle',
        data: Icons.auto_awesome_rounded,
        pack: IconPack.custom.name,
      ),
      'heart': IconPickerIcon(
        name: 'heart',
        data: Icons.favorite_rounded,
        pack: IconPack.custom.name,
      ),
      'star': IconPickerIcon(
        name: 'star',
        data: Icons.star_rounded,
        pack: IconPack.custom.name,
      ),
      'sun': IconPickerIcon(
        name: 'sun',
        data: Icons.wb_sunny_rounded,
        pack: IconPack.custom.name,
      ),
      'coffee': IconPickerIcon(
        name: 'coffee',
        data: Icons.coffee_rounded,
        pack: IconPack.custom.name,
      ),
      'beer': IconPickerIcon(
        name: 'beer',
        data: Icons.sports_bar_rounded,
        pack: IconPack.custom.name,
      ),
      'drink': IconPickerIcon(
        name: 'drink',
        data: Icons.local_drink_rounded,
        pack: IconPack.custom.name,
      ),
      'cafe': IconPickerIcon(
        name: 'cafe',
        data: Icons.local_cafe_rounded,
        pack: IconPack.custom.name,
      ),
      'wine': IconPickerIcon(
        name: 'wine',
        data: Icons.wine_bar_rounded,
        pack: IconPack.custom.name,
      ),
      'food': IconPickerIcon(
        name: 'food',
        data: Icons.fastfood_rounded,
        pack: IconPack.custom.name,
      ),
      'pizza': IconPickerIcon(
        name: 'pizza',
        data: Icons.local_pizza_rounded,
        pack: IconPack.custom.name,
      ),
      'cookie': IconPickerIcon(
        name: 'cookie',
        data: Icons.cookie_rounded,
        pack: IconPack.custom.name,
      ),
      'cake': IconPickerIcon(
        name: 'cake',
        data: Icons.cake_rounded,
        pack: IconPack.custom.name,
      ),
      'icecream': IconPickerIcon(
        name: 'icecream',
        data: Icons.icecream_rounded,
        pack: IconPack.custom.name,
      ),
      'music': IconPickerIcon(
        name: 'music',
        data: Icons.music_note_rounded,
        pack: IconPack.custom.name,
      ),
      'bakery': IconPickerIcon(
        name: 'bakery',
        data: Icons.bakery_dining_rounded,
        pack: IconPack.custom.name,
      ),
      'breakfast': IconPickerIcon(
        name: 'breakfast',
        data: Icons.breakfast_dining_rounded,
        pack: IconPack.custom.name,
      ),
      'brunch': IconPickerIcon(
        name: 'brunch',
        data: Icons.brunch_dining_rounded,
        pack: IconPack.custom.name,
      ),
      'dinner': IconPickerIcon(
        name: 'dinner',
        data: Icons.dinner_dining_rounded,
        pack: IconPack.custom.name,
      ),
      'takeout': IconPickerIcon(
        name: 'takeout',
        data: Icons.takeout_dining_rounded,
        pack: IconPack.custom.name,
      ),
      'ramen': IconPickerIcon(
        name: 'ramen',
        data: Icons.ramen_dining_rounded,
        pack: IconPack.custom.name,
      ),
      'grill': IconPickerIcon(
        name: 'grill',
        data: Icons.outdoor_grill_rounded,
        pack: IconPack.custom.name,
      ),
      'kebab': IconPickerIcon(
        name: 'kebab',
        data: Icons.kebab_dining_rounded,
        pack: IconPack.custom.name,
      ),
      'restaurant': IconPickerIcon(
        name: 'restaurant',
        data: Icons.restaurant_rounded,
        pack: IconPack.custom.name,
      ),
      'menu': IconPickerIcon(
        name: 'menu',
        data: Icons.restaurant_menu_rounded,
        pack: IconPack.custom.name,
      ),
      'rice': IconPickerIcon(
        name: 'rice',
        data: Icons.rice_bowl_rounded,
        pack: IconPack.custom.name,
      ),
      'soup': IconPickerIcon(
        name: 'soup',
        data: Icons.soup_kitchen_rounded,
        pack: IconPack.custom.name,
      ),
      'egg': IconPickerIcon(
        name: 'egg',
        data: Icons.egg_alt_rounded,
        pack: IconPack.custom.name,
      ),
      'nature': IconPickerIcon(
        name: 'nature',
        data: Icons.emoji_nature_rounded,
        pack: IconPack.custom.name,
      ),
      'people': IconPickerIcon(
        name: 'people',
        data: Icons.emoji_people_rounded,
        pack: IconPack.custom.name,
      ),
      'objects': IconPickerIcon(
        name: 'objects',
        data: Icons.emoji_objects_rounded,
        pack: IconPack.custom.name,
      ),
      'beverage': IconPickerIcon(
        name: 'beverage',
        data: Icons.emoji_food_beverage_rounded,
        pack: IconPack.custom.name,
      ),
      'event': IconPickerIcon(
        name: 'event',
        data: Icons.emoji_events_rounded,
        pack: IconPack.custom.name,
      ),
    });

const String _defaultTabId = 'standard';
const double _defaultSessionPanelFraction = 0.34;
const double _minSessionPanelFraction = 0.14;
const double _maxSessionPanelFraction = 0.58;

enum _IconSource { material, emoticons }

QuickActionTab _defaultTab() {
  return const QuickActionTab(id: _defaultTabId, label: 'Standard');
}

double _minSessionPanelExtent(bool isLandscape) {
  return isLandscape ? 180.0 : 96.0;
}

double _maxSessionPanelExtent(bool isLandscape, double mainAxis) {
  final minActionExtent = isLandscape ? 280.0 : 260.0;
  return math.max(
    _minSessionPanelExtent(isLandscape),
    mainAxis - minActionExtent - 10.0,
  );
}

bool _sameIconData(IconData left, IconData right) {
  return left.codePoint == right.codePoint &&
      left.fontFamily == right.fontFamily &&
      left.fontPackage == right.fontPackage &&
      left.matchTextDirection == right.matchTextDirection;
}

bool _iconExistsInPack(IconData iconData, Map<String, IconPickerIcon> pack) {
  return pack.values.any(
    (IconPickerIcon icon) => _sameIconData(icon.data, iconData),
  );
}

Map<String, IconPickerIcon> _iconsForSource(_IconSource source) {
  return source == _IconSource.material ? _materialIconPack : _emoticonIconPack;
}

IconPickerIcon _defaultIconForSource(_IconSource source) {
  return _iconsForSource(source).values.first;
}

_IconSource _sourceForAction(QuickAction? action) {
  if (action == null) {
    return _IconSource.material;
  }

  return _iconExistsInPack(action.iconData, _emoticonIconPack)
      ? _IconSource.emoticons
      : _IconSource.material;
}

class CashierLayoutSnapshot {
  const CashierLayoutSnapshot({
    required this.tabs,
    required this.actions,
    required this.selectedTabId,
    required this.sessionPanelFraction,
    this.presets = const <CashierPreset>[],
  });

  final List<QuickActionTab> tabs;
  final List<QuickAction> actions;
  final String selectedTabId;
  final double sessionPanelFraction;
  final List<CashierPreset> presets;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': _exportRootKey,
    'version': _exportVersion,
    'selectedTabId': selectedTabId,
    'sessionPanelFraction': sessionPanelFraction,
    'tabs': tabs.map((QuickActionTab tab) => tab.toJson()).toList(),
    'actions': actions.map((QuickAction action) => action.toJson()).toList(),
    'presets': presets.map((CashierPreset preset) => preset.toJson()).toList(),
  };

  factory CashierLayoutSnapshot.fromJson(dynamic decoded) {
    if (decoded is List<dynamic>) {
      return CashierLayoutSnapshot(
        tabs: <QuickActionTab>[_defaultTab()],
        actions: decoded
            .map(
              (dynamic item) =>
                  QuickAction.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
        selectedTabId: _defaultTabId,
        sessionPanelFraction: _defaultSessionPanelFraction,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unsupported layout format');
    }

    final rawTabs = decoded['tabs'];
    final rawActions = decoded['actions'];

    final tabs = rawTabs is List
        ? rawTabs
              .map(
                (dynamic item) => QuickActionTab.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList()
        : <QuickActionTab>[_defaultTab()];

    final actions = rawActions is List
        ? rawActions
              .map(
                (dynamic item) => QuickAction.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList()
        : <QuickAction>[];

    final rawPresets = decoded['presets'];
    final presets = rawPresets is List
        ? rawPresets
              .map(
                (dynamic item) => CashierPreset.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList()
        : <CashierPreset>[];

    return CashierLayoutSnapshot(
      tabs: tabs.isEmpty ? <QuickActionTab>[_defaultTab()] : tabs,
      actions: actions,
      selectedTabId: decoded['selectedTabId'] as String? ?? _defaultTabId,
      sessionPanelFraction:
          (decoded['sessionPanelFraction'] as num?)?.toDouble() ??
          _defaultSessionPanelFraction,
      presets: presets,
    );
  }
}

class CashierHomePage extends StatefulWidget {
  const CashierHomePage({super.key});

  @override
  State<CashierHomePage> createState() => _CashierHomePageState();
}

class _CashierHomePageState extends State<CashierHomePage>
    with TickerProviderStateMixin {
  final List<SessionEntry> _session = <SessionEntry>[];
  GlobalKey<AnimatedListState> _sessionListKey = GlobalKey<AnimatedListState>();
  final GlobalKey _sessionPanelKey = GlobalKey();
  final ScrollController _sessionScrollController = ScrollController();
  final List<_EntryFlightController> _activeEntryFlights =
      <_EntryFlightController>[];
  List<QuickAction> _actions = <QuickAction>[];
  List<QuickActionTab> _tabs = <QuickActionTab>[_defaultTab()];
  List<CashierProject> _projects = <CashierProject>[];
  List<CashierPreset> _presets = <CashierPreset>[];
  String? _activeProjectId;
  bool _isEditMode = false;
  bool _isLoading = true;
  int? _draggingActionIndex;
  String _selectedTabId = _defaultTabId;
  double _sessionPanelFraction = _defaultSessionPanelFraction;
  bool _aggregateSessionEntries = true;

  @override
  void initState() {
    super.initState();
    _loadActions();
  }

  @override
  void dispose() {
    for (final flight in _activeEntryFlights) {
      flight.dispose();
    }
    _activeEntryFlights.clear();
    _sessionScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadActions() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_layoutStorageKey);
    final legacyStored = prefs.getString(_legacyActionsStorageKey);
    final projectsStored = prefs.getString(_projectsStorageKey);
    final activeProjectId = prefs.getString(_activeProjectStorageKey);
    _aggregateSessionEntries =
        prefs.getBool(_aggregateEntriesStorageKey) ?? true;

    CashierLayoutSnapshot snapshot;
    if (stored != null && stored.isNotEmpty) {
      snapshot = CashierLayoutSnapshot.fromJson(jsonDecode(stored));
    } else if (legacyStored != null && legacyStored.isNotEmpty) {
      snapshot = CashierLayoutSnapshot(
        tabs: <QuickActionTab>[_defaultTab()],
        actions: jsonDecode(legacyStored)
            .map<QuickAction>(
              (dynamic item) =>
                  QuickAction.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
        selectedTabId: _defaultTabId,
        sessionPanelFraction: _defaultSessionPanelFraction,
      );
    } else {
      snapshot = CashierLayoutSnapshot(
        tabs: <QuickActionTab>[_defaultTab()],
        actions: _defaultActions(),
        selectedTabId: _defaultTabId,
        sessionPanelFraction: _defaultSessionPanelFraction,
      );
    }

    _tabs = snapshot.tabs.isEmpty
        ? <QuickActionTab>[_defaultTab()]
        : snapshot.tabs;
    _selectedTabId =
        _tabs.any((QuickActionTab tab) => tab.id == snapshot.selectedTabId)
        ? snapshot.selectedTabId
        : _tabs.first.id;
    _sessionPanelFraction = snapshot.sessionPanelFraction.clamp(
      _minSessionPanelFraction,
      _maxSessionPanelFraction,
    );
    _actions = snapshot.actions
        .map((QuickAction action) => _normalizeActionTab(action))
        .toList();
    _presets = _withBuiltInPresets(snapshot.presets);

    if (projectsStored != null && projectsStored.isNotEmpty) {
      try {
        final decodedProjects = jsonDecode(projectsStored) as List<dynamic>;
        _projects = decodedProjects
            .map(
              (dynamic item) => CashierProject.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      } on Object {
        _projects = <CashierProject>[];
      }
    }
    _activeProjectId =
        _projects.any((CashierProject project) => project.id == activeProjectId)
        ? activeProjectId
        : _projects.firstOrNull?.id;

    if (stored == null ||
        stored.isEmpty ||
        legacyStored != null && legacyStored.isNotEmpty) {
      await _saveLayout();
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });
  }

  List<QuickAction> _defaultActions() {
    return <QuickAction>[
      QuickAction(
        id: 'bier',
        label: 'Bier',
        priceCents: 300,
        isNegative: false,
        size: 2,
        colorPreset: 'amber',
        tabId: _defaultTabId,
        iconCodePoint: Icons.sports_bar_rounded.codePoint,
        iconFontFamily: Icons.sports_bar_rounded.fontFamily!,
        iconFontPackage: Icons.sports_bar_rounded.fontPackage,
      ),
      QuickAction(
        id: 'cola',
        label: 'Cola',
        priceCents: 250,
        isNegative: false,
        size: 2,
        colorPreset: 'blue',
        tabId: _defaultTabId,
        iconCodePoint: Icons.local_drink_rounded.codePoint,
        iconFontFamily: Icons.local_drink_rounded.fontFamily!,
        iconFontPackage: Icons.local_drink_rounded.fontPackage,
      ),
      QuickAction(
        id: 'wasser',
        label: 'Wasser',
        priceCents: 200,
        isNegative: false,
        size: 1,
        colorPreset: 'cyan',
        tabId: _defaultTabId,
        iconCodePoint: Icons.water_drop_rounded.codePoint,
        iconFontFamily: Icons.water_drop_rounded.fontFamily!,
        iconFontPackage: Icons.water_drop_rounded.fontPackage,
      ),
      QuickAction(
        id: 'snack',
        label: 'Snack',
        priceCents: 150,
        isNegative: false,
        size: 1,
        colorPreset: 'green',
        tabId: _defaultTabId,
        iconCodePoint: Icons.fastfood_rounded.codePoint,
        iconFontFamily: Icons.fastfood_rounded.fontFamily!,
        iconFontPackage: Icons.fastfood_rounded.fontPackage,
      ),
      QuickAction(
        id: 'pfand-plus',
        label: 'Pfand +',
        priceCents: 25,
        isNegative: false,
        size: 1,
        colorPreset: 'teal',
        tabId: _defaultTabId,
        iconCodePoint: Icons.add_circle_rounded.codePoint,
        iconFontFamily: Icons.add_circle_rounded.fontFamily!,
        iconFontPackage: Icons.add_circle_rounded.fontPackage,
      ),
      QuickAction(
        id: 'pfand-minus',
        label: 'Pfand -',
        priceCents: 25,
        isNegative: true,
        size: 1,
        colorPreset: 'rose',
        tabId: _defaultTabId,
        iconCodePoint: Icons.recycling_rounded.codePoint,
        iconFontFamily: Icons.recycling_rounded.fontFamily!,
        iconFontPackage: Icons.recycling_rounded.fontPackage,
      ),
      QuickAction(
        id: 'kaffee',
        label: 'Kaffee',
        priceCents: 200,
        isNegative: false,
        size: 1,
        colorPreset: 'violet',
        tabId: _defaultTabId,
        iconCodePoint: Icons.coffee_rounded.codePoint,
        iconFontFamily: Icons.coffee_rounded.fontFamily!,
        iconFontPackage: Icons.coffee_rounded.fontPackage,
      ),
      QuickAction(
        id: 'rabatt',
        label: 'Rabatt',
        priceCents: 100,
        isNegative: true,
        size: 1,
        colorPreset: 'slate',
        tabId: _defaultTabId,
        iconCodePoint: Icons.local_offer_rounded.codePoint,
        iconFontFamily: Icons.local_offer_rounded.fontFamily!,
        iconFontPackage: Icons.local_offer_rounded.fontPackage,
      ),
    ];
  }

  Future<void> _saveLayout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _layoutStorageKey,
      jsonEncode(
        CashierLayoutSnapshot(
          tabs: _tabs,
          actions: _actions,
          selectedTabId: _selectedTabId,
          sessionPanelFraction: _sessionPanelFraction,
          presets: _presets,
        ).toJson(),
      ),
    );
  }

  List<CashierPreset> _withBuiltInPresets(List<CashierPreset> presets) {
    final merged = <CashierPreset>[...presets];
    for (final builtIn in _builtInPresets()) {
      if (!merged.any((CashierPreset preset) => preset.id == builtIn.id)) {
        merged.add(builtIn);
      }
    }
    return merged;
  }

  CashierProject? get _activeProject {
    final id = _activeProjectId;
    if (id == null) {
      return null;
    }
    for (final project in _projects) {
      if (project.id == id) {
        return project;
      }
    }
    return null;
  }

  Future<void> _saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _projectsStorageKey,
      jsonEncode(
        _projects.map((CashierProject project) => project.toJson()).toList(),
      ),
    );
    if (_activeProjectId == null) {
      await prefs.remove(_activeProjectStorageKey);
    } else {
      await prefs.setString(_activeProjectStorageKey, _activeProjectId!);
    }
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_aggregateEntriesStorageKey, _aggregateSessionEntries);
  }

  List<_SessionDisplayEntry> get _displayEntries {
    if (!_aggregateSessionEntries) {
      return _session
          .map(
            (SessionEntry entry) => _SessionDisplayEntry(
              entry: entry,
              quantity: 1,
              totalCents: entry.signedCents,
            ),
          )
          .toList();
    }

    final grouped = <String, _SessionDisplayEntry>{};
    for (final entry in _session) {
      final current = grouped[entry.actionId];
      grouped[entry.actionId] = _SessionDisplayEntry(
        entry: current?.entry ?? entry,
        quantity: (current?.quantity ?? 0) + 1,
        totalCents: (current?.totalCents ?? 0) + entry.signedCents,
      );
    }
    return grouped.values.toList();
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
      _draggingActionIndex = null;
    });
  }

  Future<void> _createProject() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Veranstaltung anlegen'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'z. B. Sommerfest 2026',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => Navigator.of(context).pop(controller.text),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: const Text('Anlegen'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    final trimmedName = name?.trim();
    if (trimmedName == null || trimmedName.isEmpty) {
      return;
    }

    final project = CashierProject(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmedName,
      createdAt: DateTime.now(),
      bookings: <CashierBooking>[],
    );
    setState(() {
      _projects = <CashierProject>[..._projects, project];
      _activeProjectId = project.id;
    });
    await _saveProjects();
  }

  Future<void> _selectProject() async {
    if (_projects.isEmpty) {
      await _createProject();
      return;
    }

    final selectedId = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Veranstaltung auswählen'),
          children: _projects
              .map(
                (CashierProject project) => SimpleDialogOption(
                  onPressed: () => Navigator.of(context).pop(project.id),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        project.id == _activeProjectId
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(project.name)),
                      Text('${project.bookingCount} Buchungen'),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      },
    );

    if (selectedId == null || selectedId == _activeProjectId) {
      return;
    }
    setState(() {
      _activeProjectId = selectedId;
    });
    await _saveProjects();
  }

  Future<void> _completeBooking() async {
    final project = _activeProject;
    if (_session.isEmpty) {
      return;
    }
    if (project == null) {
      await _createProject();
      if (_activeProject == null) {
        return;
      }
    }

    final booking = CashierBooking.fromEntries(_session);
    final activeId = _activeProjectId!;
    setState(() {
      _projects = _projects
          .map(
            (CashierProject item) => item.id == activeId
                ? CashierProject(
                    id: item.id,
                    name: item.name,
                    createdAt: item.createdAt,
                    bookings: <CashierBooking>[...item.bookings, booking],
                  )
                : item,
          )
          .toList();
    });
    await _saveProjects();
    _clearDraftWithoutConfirmation();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Buchung gespeichert · ${formatMoney(booking.totalCents)}',
        ),
      ),
    );
  }

  Future<void> _showAnalysis() async {
    final project = _activeProject;
    if (project == null) {
      await _createProject();
      return;
    }

    final totals = <String, ({String label, int count, int cents})>{};
    for (final booking in project.bookings) {
      for (final entry in booking.entries) {
        final current = totals[entry.actionId];
        totals[entry.actionId] = (
          label: current?.label ?? entry.label,
          count: (current?.count ?? 0) + 1,
          cents: (current?.cents ?? 0) + entry.signedCents,
        );
      }
    }
    final rows = totals.values.toList()
      ..sort((a, b) => b.cents.compareTo(a.cents));

    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Auswertung · ${project.name}'),
          content: SizedBox(
            width: 560,
            child: rows.isEmpty
                ? const Text('Noch keine abgeschlossenen Buchungen.')
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _AnalysisHeadline(
                          bookingCount: project.bookingCount,
                          totalCents: project.totalCents,
                        ),
                        const SizedBox(height: 16),
                        for (final row in rows)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(row.label),
                            subtitle: Text('${row.count} Stück'),
                            trailing: Text(
                              formatMoney(row.cents),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Schließen'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showBookingLog() async {
    final project = _activeProject;
    if (project == null) {
      return;
    }

    final bookingId = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        final bookings = project.bookings.reversed.toList(growable: false);
        return AlertDialog(
          title: Text('Buchungslog · ${project.name}'),
          content: SizedBox(
            width: 560,
            height: math.min(460, MediaQuery.of(context).size.height * 0.62),
            child: bookings.isEmpty
                ? const Center(child: Text('Noch keine Buchungen.'))
                : ListView.separated(
                    itemCount: bookings.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (BuildContext context, int index) {
                      final booking = bookings[index];
                      final labels = booking.entries
                          .map((SessionEntry entry) => entry.label)
                          .join(' · ');
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${_formatBookingTime(booking.createdAt)} · ${formatMoney(booking.totalCents)}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          labels,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          tooltip: 'Buchung löschen',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () =>
                              Navigator.of(context).pop(booking.id),
                        ),
                      );
                    },
                  ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Schließen'),
            ),
          ],
        );
      },
    );

    if (bookingId == null || !mounted) {
      return;
    }
    final booking = project.bookings.firstWhere(
      (CashierBooking item) => item.id == bookingId,
    );
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Buchung löschen?'),
          content: Text(
            'Die Buchung vom ${_formatBookingTime(booking.createdAt)} mit ${formatMoney(booking.totalCents)} wird vollständig aus der Veranstaltung entfernt.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Löschen'),
            ),
          ],
        );
      },
    );
    if (shouldDelete != true) {
      return;
    }

    setState(() {
      _projects = _projects
          .map(
            (CashierProject item) => item.id == project.id
                ? CashierProject(
                    id: item.id,
                    name: item.name,
                    createdAt: item.createdAt,
                    bookings: item.bookings
                        .where((CashierBooking item) => item.id != bookingId)
                        .toList(),
                  )
                : item,
          )
          .toList();
    });
    await _saveProjects();
  }

  Future<void> _showAbout() async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Über FSV Bierwagen'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Gebaut für den FSV Mohlsdorf e.V.'),
              SizedBox(height: 12),
              Text('Von Joey „Pferdelunge“ Lauterbach'),
              SizedBox(height: 12),
              Text('Version $_appVersion'),
            ],
          ),
          actions: <Widget>[
            TextButton.icon(
              onPressed: () => launchUrl(Uri.parse(_fsvWebsite)),
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('fsv-mohlsdorf.de'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Schließen'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSettings() async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Einstellungen'),
              content: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Positionen aufaddieren'),
                subtitle: Text(
                  _aggregateSessionEntries
                      ? 'Gleiche Positionen werden zusammengefasst.'
                      : 'Jede Position wird einzeln angezeigt.',
                ),
                value: _aggregateSessionEntries,
                onChanged: (bool value) {
                  setState(() {
                    _aggregateSessionEntries = value;
                    _sessionListKey = GlobalKey<AnimatedListState>();
                  });
                  setDialogState(() {});
                  unawaited(_saveSettings());
                },
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Schließen'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  CashierLayoutSnapshot _currentLayoutSnapshot() {
    return CashierLayoutSnapshot(
      tabs: _tabs,
      actions: _actions,
      selectedTabId: _selectedTabId,
      sessionPanelFraction: _sessionPanelFraction,
    );
  }

  Future<void> _showPresets() async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Presets'),
              content: SizedBox(
                width: 460,
                child: _presets.isEmpty
                    ? const Text(
                        'Noch keine Presets vorhanden. Speichere deinen aktuellen Aufbau als Vorlage.',
                      )
                    : ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 360),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: _presets.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (BuildContext context, int index) {
                            final preset = _presets[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(preset.name),
                              subtitle: Text(
                                '${preset.layout.actions.length} Positionen · ${preset.layout.tabs.length} Reiter',
                              ),
                              leading: const Icon(Icons.bookmark_rounded),
                              trailing: Wrap(
                                spacing: 0,
                                children: <Widget>[
                                  IconButton(
                                    tooltip: 'Anwenden',
                                    icon: const Icon(Icons.play_arrow_rounded),
                                    onPressed: () async {
                                      await _applyPreset(preset);
                                      if (context.mounted) {
                                        Navigator.of(context).pop();
                                      }
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Löschen',
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                    ),
                                    onPressed: () async {
                                      setState(() {
                                        _presets = _presets
                                            .where(
                                              (CashierPreset item) =>
                                                  item.id != preset.id,
                                            )
                                            .toList();
                                      });
                                      await _saveLayout();
                                      setDialogState(() {});
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
              ),
              actions: <Widget>[
                TextButton.icon(
                  onPressed: () async {
                    final preset = await _createPreset();
                    if (preset != null) {
                      setDialogState(() {});
                    }
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Aktuellen Aufbau speichern'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Schließen'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showChangeCalculator(int totalCents) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => Dialog.fullscreen(
        child: _ChangeCalculatorPage(totalCents: totalCents),
      ),
    );
  }

  Future<CashierPreset?> _createPreset() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Preset speichern'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'z. B. Sommerfest',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => Navigator.of(context).pop(controller.text),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    controller.dispose();

    final trimmedName = name?.trim();
    if (trimmedName == null || trimmedName.isEmpty) {
      return null;
    }

    final preset = CashierPreset(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmedName,
      layout: _currentLayoutSnapshot(),
    );
    setState(() {
      _presets = <CashierPreset>[..._presets, preset];
    });
    await _saveLayout();
    return preset;
  }

  Future<void> _applyPreset(CashierPreset preset) async {
    final layout = preset.layout;
    setState(() {
      _tabs = layout.tabs.isEmpty
          ? <QuickActionTab>[_defaultTab()]
          : layout.tabs;
      _selectedTabId =
          _tabs.any((QuickActionTab tab) => tab.id == layout.selectedTabId)
          ? layout.selectedTabId
          : _tabs.first.id;
      _sessionPanelFraction = layout.sessionPanelFraction
          .clamp(_minSessionPanelFraction, _maxSessionPanelFraction)
          .toDouble();
      _actions = layout.actions.map(_normalizeActionTab).toList();
      _isEditMode = false;
    });
    await _saveLayout();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preset „${preset.name}“ angewendet')),
      );
    }
  }

  String _formatBookingTime(DateTime time) {
    final local = time.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute Uhr';
  }

  Future<void> _resetApp() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('App zurücksetzen?'),
          content: const Text(
            'Alle Veranstaltungen, Buchungen und Einstellungen werden gelöscht.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    if (shouldReset != true) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _clearDraftWithoutConfirmation();
    setState(() {
      _projects = <CashierProject>[];
      _presets = _builtInPresets();
      _activeProjectId = null;
      _tabs = <QuickActionTab>[_defaultTab()];
      _actions = _defaultActions();
      _selectedTabId = _defaultTabId;
      _sessionPanelFraction = _defaultSessionPanelFraction;
      _aggregateSessionEntries = true;
      _sessionListKey = GlobalKey<AnimatedListState>();
      _isEditMode = false;
    });
  }

  void _clearDraftWithoutConfirmation() {
    if (_session.isEmpty) {
      return;
    }

    setState(() {
      _session.clear();
      _sessionListKey = GlobalKey<AnimatedListState>();
    });
  }

  List<QuickAction> _visibleActions() {
    return _actions
        .where((QuickAction action) => action.tabId == _selectedTabId)
        .toList();
  }

  QuickAction _normalizeActionTab(QuickAction action) {
    final selectedTabExists = _tabs.any(
      (QuickActionTab tab) => tab.id == action.tabId,
    );
    if (selectedTabExists) {
      return action;
    }

    return action.copyWith(tabId: _selectedTabId);
  }

  void _selectTab(String tabId) {
    if (_selectedTabId == tabId) {
      return;
    }

    setState(() {
      _selectedTabId = tabId;
      _draggingActionIndex = null;
    });
    unawaited(_saveLayout());
  }

  Future<void> _addTab() async {
    final controller = TextEditingController();
    final created = await showDialog<QuickActionTab>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Tab anlegen'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () {
                final label = controller.text.trim();
                if (label.isEmpty) {
                  return;
                }
                Navigator.of(context).pop(
                  QuickActionTab(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    label: label,
                  ),
                );
              },
              child: const Text('Anlegen'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (created == null) {
      return;
    }

    setState(() {
      _tabs = <QuickActionTab>[..._tabs, created];
      _selectedTabId = created.id;
      _actions = _actions.map(_normalizeActionTab).toList();
    });
    await _saveLayout();
  }

  Future<void> _deleteTab(String tabId) async {
    final tabIndex = _tabs.indexWhere(
      (QuickActionTab item) => item.id == tabId,
    );
    if (tabIndex == -1) {
      return;
    }
    final tab = _tabs[tabIndex];

    if (_tabs.length <= 1) {
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Tab kann nicht gelöscht werden'),
            content: const Text('Es muss mindestens ein Tab vorhanden sein.'),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
      return;
    }

    final affectedCount = _actions
        .where((QuickAction action) => action.tabId == tabId)
        .length;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Tab "${tab.label}" löschen?'),
          content: Text(
            affectedCount == 0
                ? 'Der Tab enthält keine Buttons.'
                : affectedCount == 1
                ? 'Der Tab und sein 1 Button werden gelöscht.'
                : 'Der Tab und seine $affectedCount Buttons werden gelöscht.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Löschen'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    HapticFeedback.mediumImpact();

    setState(() {
      _tabs = _tabs.where((QuickActionTab item) => item.id != tabId).toList();
      _actions = _actions
          .where((QuickAction action) => action.tabId != tabId)
          .toList();
      if (_selectedTabId == tabId) {
        _selectedTabId = _tabs.first.id;
      }
    });
    await _saveLayout();
  }

  void _updateSessionPanelFraction(double nextFraction) {
    final clamped = nextFraction.clamp(
      _minSessionPanelFraction,
      _maxSessionPanelFraction,
    );

    if (clamped == _sessionPanelFraction) {
      return;
    }

    setState(() {
      _sessionPanelFraction = clamped;
    });
    unawaited(_saveLayout());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_sessionScrollController.hasClients) {
        return;
      }

      _sessionScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Rect? _sessionPanelRect() {
    final context = _sessionPanelKey.currentContext;
    if (context == null) {
      return null;
    }

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }

    return renderObject.localToGlobal(Offset.zero) & renderObject.size;
  }

  void _startDraggingAction(int index) {
    if (_draggingActionIndex == index) {
      return;
    }

    setState(() {
      _draggingActionIndex = index;
    });
  }

  void _stopDraggingAction() {
    if (_draggingActionIndex == null) {
      return;
    }

    setState(() {
      _draggingActionIndex = null;
    });
  }

  Rect _flightTargetRect(Rect panelRect, Rect sourceRect) {
    final availableWidth = math.max(0.0, panelRect.width - 24);
    final targetWidth = math.min(
      availableWidth,
      math.max(96.0, sourceRect.width * 0.92),
    );
    final targetHeight = math.max(
      46.0,
      math.min(sourceRect.height * 0.62, 56.0),
    );
    return Rect.fromLTWH(
      panelRect.left + 12,
      panelRect.top + 12,
      targetWidth,
      targetHeight,
    );
  }

  void _commitEntry(QuickAction action) {
    final entry = SessionEntry.fromAction(action);
    final hadDisplayGroup = _displayEntries.any(
      (_SessionDisplayEntry item) => item.entry.actionId == entry.actionId,
    );

    setState(() {
      _session.insert(0, entry);
    });
    if (_aggregateSessionEntries && hadDisplayGroup) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      _sessionListKey.currentState?.insertItem(
        0,
        duration: const Duration(milliseconds: 240),
      );

      if (_sessionScrollController.hasClients) {
        _sessionScrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _playEntryFlight(QuickAction action, Rect sourceRect) {
    if (!mounted) {
      return;
    }

    final panelRect = _sessionPanelRect();
    if (panelRect == null) {
      HapticFeedback.lightImpact();
      _commitEntry(action);
      return;
    }

    final targetRect = _flightTargetRect(panelRect, sourceRect);
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 820),
    );
    bool committed = false;
    late final OverlayEntry overlayEntry;

    void commitIfNeeded() {
      if (committed || controller.value < 0.72 || !mounted) {
        return;
      }

      committed = true;
      HapticFeedback.selectionClick();
      _commitEntry(action);
    }

    controller.addListener(commitIfNeeded);
    controller.addStatusListener((AnimationStatus status) {
      if (status != AnimationStatus.completed) {
        return;
      }

      commitIfNeeded();
      overlayEntry.remove();
      controller.dispose();
      _activeEntryFlights.removeWhere(
        (_EntryFlightController flight) => flight.controller == controller,
      );
    });

    overlayEntry = OverlayEntry(
      // Positioned must be the direct child of the Overlay's internal Stack
      // (skipping non-RenderObjectWidget wrappers like AnimatedBuilder is
      // fine, but any real RenderObjectWidget in between, e.g. Material,
      // is not — Flutter throws "Incorrect use of ParentDataWidget" because
      // the nearest RenderObjectWidget ancestor of Positioned would then be
      // that Material, not a Stack). So Positioned.fromRect goes outermost
      // here, with IgnorePointer/Material nested inside its child instead.
      builder: (BuildContext context) {
        return AnimatedBuilder(
          animation: controller,
          builder: (BuildContext context, Widget? child) {
            const shrinkPhase = 0.24;
            final shrinkT = (controller.value / shrinkPhase).clamp(0.0, 1.0);
            final travelT =
                ((controller.value - shrinkPhase) / (1.0 - shrinkPhase)).clamp(
                  0.0,
                  1.0,
                );
            // The lift-off phase shrinks the rect slightly in place (a
            // "picking up" cue); the travel phase then continues from
            // that deflated rect straight to the target, accelerating
            // (easeIn) for the "sog" feel. Content is resized purely by
            // the rect, not an extra Transform.scale, so it stays sharp
            // and in sync with the box at every frame.
            final liftOffRect = sourceRect.deflate(
              sourceRect.shortestSide * 0.04,
            );
            final rect = controller.value <= shrinkPhase
                ? Rect.lerp(
                    sourceRect,
                    liftOffRect,
                    Curves.easeOutCubic.transform(shrinkT),
                  )!
                : Rect.lerp(
                    liftOffRect,
                    targetRect,
                    Curves.easeIn.transform(travelT),
                  )!;
            final lift = controller.value <= shrinkPhase
                ? ui.lerpDouble(0, -6, Curves.easeOutCubic.transform(shrinkT))!
                : ui.lerpDouble(
                    -6,
                    -20,
                    Curves.easeOutCubic.transform(travelT),
                  )!;
            final fadeOut = ui
                .lerpDouble(
                  1.0,
                  0.0,
                  Curves.easeIn.transform(controller.value),
                )!
                .clamp(0.0, 1.0);

            return Positioned.fromRect(
              rect: rect,
              child: IgnorePointer(
                child: Transform.translate(
                  offset: Offset(0, lift),
                  child: Opacity(
                    opacity: fadeOut,
                    child: Material(
                      color: Colors.transparent,
                      child: _GhostFlightCard(
                        action: action,
                        morphT: travelT,
                        size: rect.size,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    final overlay = Overlay.of(context, rootOverlay: true);

    _activeEntryFlights.add(
      _EntryFlightController(
        controller: controller,
        overlayEntry: overlayEntry,
      ),
    );
    overlay.insert(overlayEntry);
    HapticFeedback.lightImpact();
    controller.forward();
  }

  void _addEntry(QuickAction action, Rect sourceRect) {
    _playEntryFlight(action, sourceRect);
  }

  void _undoLastEntry() {
    if (_session.isEmpty) {
      return;
    }

    HapticFeedback.selectionClick();
    _removeOneFromDisplayGroup(0, animate: true);
  }

  Future<void> _clearSession() async {
    if (_session.isEmpty) {
      return;
    }

    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Buchungsentwurf verwerfen?'),
          content: const Text(
            'Alle Positionen des aktuellen Buchungsentwurfs werden entfernt.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Leeren'),
            ),
          ],
        );
      },
    );

    if (shouldClear != true) {
      return;
    }

    HapticFeedback.mediumImpact();
    _clearDraftWithoutConfirmation();
  }

  void _removeOneFromDisplayGroup(int displayIndex, {required bool animate}) {
    final displayed = _displayEntries;
    if (displayIndex < 0 || displayIndex >= displayed.length) {
      return;
    }

    final targetActionId = displayed[displayIndex].entry.actionId;
    final sessionIndex = _session.indexWhere(
      (SessionEntry entry) => entry.actionId == targetActionId,
    );
    if (sessionIndex == -1) {
      return;
    }

    _removeSessionEntryAtWithDisplayIndex(
      sessionIndex,
      displayIndex: displayIndex,
      animate: animate,
      removeDisplayed: displayed[displayIndex].quantity == 1,
    );
  }

  void _removeSessionEntryAtWithDisplayIndex(
    int index, {
    required int displayIndex,
    required bool animate,
    bool removeDisplayed = true,
  }) {
    if (index < 0 || index >= _session.length) {
      return;
    }

    final removed = _session[index];

    setState(() {
      _session.removeAt(index);
    });

    if (!removeDisplayed) {
      return;
    }

    if (!animate) {
      _sessionListKey.currentState?.removeItem(displayIndex, (
        BuildContext context,
        Animation<double> animation,
      ) {
        return _buildRemovedSessionRow(removed, animation);
      }, duration: const Duration(milliseconds: 1));
      return;
    }

    _sessionListKey.currentState?.removeItem(displayIndex, (
      BuildContext context,
      Animation<double> animation,
    ) {
      return _buildRemovedSessionRow(removed, animation);
    }, duration: const Duration(milliseconds: 220));
  }

  Widget _buildRemovedSessionRow(
    SessionEntry entry,
    Animation<double> animation,
  ) {
    final accent = accentForSessionEntry(entry);
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );

    return FadeTransition(
      opacity: curved,
      child: SizeTransition(
        sizeFactor: curved,
        alignment: Alignment.topCenter,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.15),
            end: Offset.zero,
          ).animate(curved),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _SessionRow(
              entry: entry,
              quantity: 1,
              totalCents: entry.signedCents,
              accent: accent,
              onRemove: () {},
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openActionEditor(
    QuickAction? action, [
    String? initialTabId,
  ]) async {
    final result = await showModalBottomSheet<ActionEditorResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return ActionEditorSheet(
          initialAction: action,
          availableTabs: _tabs,
          initialTabId: initialTabId ?? _selectedTabId,
        );
      },
    );

    if (result == null) {
      return;
    }

    if (result.isDelete) {
      if (action == null) {
        return;
      }

      setState(() {
        _actions.removeWhere((QuickAction item) => item.id == action.id);
      });
      await _saveLayout();
      return;
    }

    if (result.action == null) {
      return;
    }

    setState(() {
      final updated = result.action!;
      final existingIndex = _actions.indexWhere(
        (QuickAction item) => item.id == updated.id,
      );

      if (existingIndex == -1) {
        _actions.add(updated);
      } else {
        _actions[existingIndex] = updated;
      }
    });

    await _saveLayout();
  }

  void _moveAction(int fromIndex, int toIndex) {
    if (fromIndex == toIndex) {
      return;
    }

    setState(() {
      final visible = _visibleActions();
      final item = visible.removeAt(fromIndex);
      final targetIndex = fromIndex < toIndex ? toIndex - 1 : toIndex;
      visible.insert(targetIndex, item);

      final iterator = visible.iterator;
      _actions = _actions.map((QuickAction action) {
        if (action.tabId != _selectedTabId) {
          return action;
        }
        iterator.moveNext();
        return iterator.current;
      }).toList();
    });
    unawaited(_saveLayout());
  }

  Future<void> _addNewAction() async {
    await _openActionEditor(null, _selectedTabId);
  }

  Future<void> _showExportDialog() async {
    final exportJson = exportQuickActionsJson(
      tabs: _tabs,
      actions: _actions,
      selectedTabId: _selectedTabId,
      sessionPanelFraction: _sessionPanelFraction,
      presets: _presets,
    );
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Layout exportieren'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: SelectableText(
                exportJson,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: exportJson));
                if (!context.mounted) {
                  return;
                }
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('JSON kopiert')));
              },
              child: const Text('Kopieren'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Schließen'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showImportDialog() async {
    final controller = TextEditingController();
    String? errorText;

    final imported = await showDialog<CashierLayoutSnapshot>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Layout importieren'),
              content: SizedBox(
                width: 560,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Füge den exportierten JSON-Text ein. Der Import ersetzt Tabs, Buttons und die Split-Position.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      minLines: 10,
                      maxLines: 18,
                      decoration: InputDecoration(
                        labelText: 'JSON',
                        alignLabelWithHint: true,
                        border: const OutlineInputBorder(),
                        errorText: errorText,
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Abbrechen'),
                ),
                FilledButton(
                  onPressed: () {
                    try {
                      final snapshot = importQuickActionsJson(controller.text);
                      Navigator.of(context).pop(snapshot);
                    } catch (_) {
                      setDialogState(() {
                        errorText = 'Ungültiges JSON oder unbekanntes Format.';
                      });
                    }
                  },
                  child: const Text('Importieren'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();

    if (imported == null) {
      return;
    }

    setState(() {
      _tabs = imported.tabs.isEmpty
          ? <QuickActionTab>[_defaultTab()]
          : imported.tabs;
      _selectedTabId =
          _tabs.any((QuickActionTab tab) => tab.id == imported.selectedTabId)
          ? imported.selectedTabId
          : _tabs.first.id;
      _sessionPanelFraction = imported.sessionPanelFraction.clamp(
        _minSessionPanelFraction,
        _maxSessionPanelFraction,
      );
      _actions = imported.actions
          .map((QuickAction action) => _normalizeActionTab(action))
          .toList();
      _presets = _withBuiltInPresets(imported.presets);
    });
    await _saveLayout();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Layout importiert')));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    final total = _session.fold<int>(
      0,
      (int sum, SessionEntry entry) => sum + entry.signedCents,
    );
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        centerTitle: true,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              'assets/branding/logo.png',
              height: _activeProject == null ? 24 : 19,
              fit: BoxFit.contain,
              semanticLabel: 'FSV Bierwagenkasse',
            ),
            if (_activeProject != null)
              SizedBox(
                width: 180,
                child: Text(
                  _activeProject!.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 9,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
        actions: <Widget>[
          if (isLandscape) ...<Widget>[
            _CompactSummary(totalCents: total),
            IconButton(
              tooltip: 'Wechselgeld berechnen',
              icon: const Icon(Icons.help_outline_rounded),
              onPressed: () => _showChangeCalculator(total),
            ),
          ],
          PopupMenuButton<_HeaderMenuAction>(
            tooltip: 'Mehr',
            onSelected: (value) {
              switch (value) {
                case _HeaderMenuAction.selectProject:
                  _selectProject();
                  break;
                case _HeaderMenuAction.createProject:
                  _createProject();
                  break;
                case _HeaderMenuAction.showAnalysis:
                  _showAnalysis();
                  break;
                case _HeaderMenuAction.showBookingLog:
                  _showBookingLog();
                  break;
                case _HeaderMenuAction.showAbout:
                  _showAbout();
                  break;
                case _HeaderMenuAction.showSettings:
                  _showSettings();
                  break;
                case _HeaderMenuAction.showPresets:
                  _showPresets();
                  break;
                case _HeaderMenuAction.exportActions:
                  _showExportDialog();
                  break;
                case _HeaderMenuAction.importActions:
                  _showImportDialog();
                  break;
                case _HeaderMenuAction.resetApp:
                  _resetApp();
                  break;
              }
            },
            itemBuilder: (BuildContext context) =>
                const <PopupMenuEntry<_HeaderMenuAction>>[
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.selectProject,
                    child: Text('Veranstaltung wechseln'),
                  ),
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.createProject,
                    child: Text('Veranstaltung anlegen'),
                  ),
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.showAnalysis,
                    child: Text('Auswertung'),
                  ),
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.showBookingLog,
                    child: Text('Buchungslog'),
                  ),
                  PopupMenuDivider(),
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.exportActions,
                    child: Text('Exportieren'),
                  ),
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.importActions,
                    child: Text('Importieren'),
                  ),
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.showPresets,
                    child: Text('Presets'),
                  ),
                  PopupMenuDivider(),
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.resetApp,
                    child: Text('App zurücksetzen'),
                  ),
                  PopupMenuDivider(),
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.showAbout,
                    child: Text('Über'),
                  ),
                  PopupMenuItem<_HeaderMenuAction>(
                    value: _HeaderMenuAction.showSettings,
                    child: Text('Einstellungen'),
                  ),
                ],
          ),
          IconButton(
            tooltip: _isEditMode ? 'Fertig' : 'Bearbeiten',
            icon: Icon(_isEditMode ? Icons.done_rounded : Icons.edit_outlined),
            visualDensity: VisualDensity.compact,
            onPressed: _toggleEditMode,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFFF7F4EF),
              Color(0xFFF1EEE7),
              Color(0xFFEDEAE2),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isLandscape ? 8 : 10,
              isLandscape ? 3 : 4,
              isLandscape ? 8 : 10,
              isLandscape ? 6 : 8,
            ),
            child: Column(
              children: <Widget>[
                if (!isLandscape) ...<Widget>[
                  _SummaryCard(
                    totalCents: total,
                    onChangeCalculator: () => _showChangeCalculator(total),
                  ),
                  const SizedBox(height: 8),
                ],
                Expanded(
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final mainAxis = isLandscape
                              ? constraints.maxWidth
                              : constraints.maxHeight;
                          final sessionExtent =
                              (_sessionPanelFraction * mainAxis)
                                  .clamp(
                                    _minSessionPanelExtent(isLandscape),
                                    _maxSessionPanelExtent(
                                      isLandscape,
                                      mainAxis,
                                    ),
                                  )
                                  .toDouble();
                          // Keep a generous invisible grab area around the
                          // divider. The visible handle remains compact,
                          // but touch users should not need pixel precision.
                          const gap = 24.0;
                          final actionExtent = math.max(
                            0.0,
                            mainAxis - sessionExtent - gap,
                          );

                          if (isLandscape) {
                            return Row(
                              children: <Widget>[
                                SizedBox(
                                  width: sessionExtent,
                                  child: _SessionPanel(
                                    entries: _displayEntries,
                                    panelKey: _sessionPanelKey,
                                    listKey: _sessionListKey,
                                    scrollController: _sessionScrollController,
                                    onRemove: (int index) =>
                                        _removeOneFromDisplayGroup(
                                          index,
                                          animate: true,
                                        ),
                                  ),
                                ),
                                SizedBox(
                                  width: gap,
                                  child: _SplitHandle(
                                    axis: Axis.horizontal,
                                    onPanUpdate: (DragUpdateDetails details) {
                                      _updateSessionPanelFraction(
                                        _sessionPanelFraction +
                                            (details.delta.dx / mainAxis),
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(
                                  width: actionExtent,
                                  child: _ActionPanel(
                                    tabs: _tabs,
                                    selectedTabId: _selectedTabId,
                                    actions: _visibleActions(),
                                    isEditMode: _isEditMode,
                                    draggingActionIndex: _draggingActionIndex,
                                    onTapAction: _addEntry,
                                    onSelectTab: _selectTab,
                                    onAddTab: _addTab,
                                    onDeleteTab: _deleteTab,
                                    onEditAction: _openActionEditor,
                                    onAddAction: _addNewAction,
                                    onMoveAction: _moveAction,
                                    onDragStarted: _startDraggingAction,
                                    onDragEnded: _stopDraggingAction,
                                    compact: true,
                                  ),
                                ),
                              ],
                            );
                          }

                          return Column(
                            children: <Widget>[
                              SizedBox(
                                height: sessionExtent,
                                child: _SessionPanel(
                                  entries: _displayEntries,
                                  panelKey: _sessionPanelKey,
                                  listKey: _sessionListKey,
                                  scrollController: _sessionScrollController,
                                  onRemove: (int index) =>
                                      _removeOneFromDisplayGroup(
                                        index,
                                        animate: true,
                                      ),
                                ),
                              ),
                              SizedBox(
                                height: gap,
                                child: _SplitHandle(
                                  axis: Axis.vertical,
                                  onPanUpdate: (DragUpdateDetails details) {
                                    _updateSessionPanelFraction(
                                      _sessionPanelFraction +
                                          (details.delta.dy / mainAxis),
                                    );
                                  },
                                ),
                              ),
                              SizedBox(
                                height: actionExtent,
                                child: _ActionPanel(
                                  tabs: _tabs,
                                  selectedTabId: _selectedTabId,
                                  actions: _visibleActions(),
                                  isEditMode: _isEditMode,
                                  draggingActionIndex: _draggingActionIndex,
                                  onTapAction: _addEntry,
                                  onSelectTab: _selectTab,
                                  onAddTab: _addTab,
                                  onDeleteTab: _deleteTab,
                                  onEditAction: _openActionEditor,
                                  onAddAction: _addNewAction,
                                  onMoveAction: _moveAction,
                                  onDragStarted: _startDraggingAction,
                                  onDragEnded: _stopDraggingAction,
                                  compact: true,
                                ),
                              ),
                            ],
                          );
                        },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _BottomActions(
        hasSessionEntries: _session.isNotEmpty,
        onUndo: _undoLastEntry,
        onClearSession: _clearSession,
        onCompleteBooking: _completeBooking,
      ),
    );
  }
}

class _ChangeCalculatorPage extends StatefulWidget {
  const _ChangeCalculatorPage({required this.totalCents});

  final int totalCents;

  @override
  State<_ChangeCalculatorPage> createState() => _ChangeCalculatorPageState();
}

class _ChangeCalculatorPageState extends State<_ChangeCalculatorPage> {
  int _givenCents = 0;
  String _keypadDigits = '';

  void _addDenomination(int cents) {
    setState(() {
      _givenCents += cents;
      _keypadDigits = '';
    });
  }

  void _pressDigit(String digit) {
    if (_keypadDigits.length >= 8) {
      return;
    }
    setState(() {
      _keypadDigits += digit;
    });
  }

  void _backspace() {
    if (_keypadDigits.isEmpty) {
      return;
    }
    setState(() {
      _keypadDigits = _keypadDigits.substring(0, _keypadDigits.length - 1);
    });
  }

  void _clear() {
    setState(() {
      _givenCents = 0;
      _keypadDigits = '';
    });
  }

  int get _keypadCents => int.tryParse(_keypadDigits) ?? 0;

  String _formatKeypadAmount() {
    final euros = _keypadCents ~/ 100;
    final cents = (_keypadCents % 100).toString().padLeft(2, '0');
    return '$euros,$cents €';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final difference = _givenCents - widget.totalCents;
    final isMissing = difference < 0;
    final isExact = difference == 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wechselgeld'),
        leading: IconButton(
          tooltip: 'Schließen',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Alles löschen',
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: _clear,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: <Widget>[
                          Text(
                            'Zu bezahlen',
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formatMoney(widget.totalCents),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text('Gegeben', style: theme.textTheme.labelLarge),
                          Text(
                            formatMoney(_givenCents),
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: isMissing
                                  ? theme.colorScheme.error
                                  : theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isMissing
                                ? 'Noch ${formatMoney(-difference)} fehlen'
                                : isExact
                                ? 'Passt genau'
                                : 'Wechselgeld: ${formatMoney(difference)}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isMissing
                                  ? theme.colorScheme.error
                                  : theme.colorScheme.primary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Scheine und Münzen',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <int>[5, 10, 20, 50, 1, 2, 50, 20, 10, 5]
                        .asMap()
                        .entries
                        .map((entry) {
                          final cents = entry.key < 4
                              ? entry.value * 100
                              : entry.value * 10;
                          return OutlinedButton(
                            onPressed: () => _addDenomination(cents),
                            child: Text(formatMoney(cents)),
                          );
                        })
                        .toList(),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Betrag exakt eingeben',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        _formatKeypadAmount(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.1,
                    children: <Widget>[
                      for (final digit in <String>[
                        '1',
                        '2',
                        '3',
                        '4',
                        '5',
                        '6',
                        '7',
                        '8',
                        '9',
                      ])
                        _keyButton(digit, () => _pressDigit(digit)),
                      _keyButton('00', () {
                        _pressDigit('0');
                        _pressDigit('0');
                      }),
                      _keyButton('0', () => _pressDigit('0')),
                      _keyButton('⌫', _backspace),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _keypadDigits.isEmpty
                        ? null
                        : () {
                            setState(() {
                              _givenCents = _keypadCents;
                              _keypadDigits = '';
                            });
                          },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Betrag übernehmen'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _keyButton(String label, VoidCallback onPressed) {
    return FilledButton.tonal(
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.totalCents,
    required this.onChangeCalculator,
  });

  final int totalCents;
  final VoidCallback onChangeCalculator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNegative = totalCents < 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Center(
                child: Text(
                  formatMoney(totalCents),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isNegative
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Wechselgeld berechnen',
              onPressed: onChangeCalculator,
              icon: const Icon(Icons.help_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactSummary extends StatelessWidget {
  const _CompactSummary({required this.totalCents});

  final int totalCents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNegative = totalCents < 0;

    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                'GESAMT',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 9,
                  letterSpacing: 0.8,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onPrimaryContainer.withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
              Text(
                formatMoney(totalCents),
                style: theme.textTheme.titleMedium?.copyWith(
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  color: isNegative
                      ? theme.colorScheme.error
                      : theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalysisHeadline extends StatelessWidget {
  const _AnalysisHeadline({
    required this.bookingCount,
    required this.totalCents,
  });

  final int bookingCount;
  final int totalCents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            '$bookingCount Buchungen',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Text(
          formatMoney(totalCents),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _SessionPanel extends StatelessWidget {
  const _SessionPanel({
    required this.entries,
    required this.panelKey,
    required this.listKey,
    required this.scrollController,
    required this.onRemove,
  });

  final List<_SessionDisplayEntry> entries;
  final GlobalKey panelKey;
  final GlobalKey<AnimatedListState> listKey;
  final ScrollController scrollController;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      key: panelKey,
      child: Padding(
        padding: const EdgeInsets.all(8),
        // AnimatedList stays mounted even while `entries` is empty. Its
        // internal item count is only ever seeded from `initialItemCount`
        // once, at first build; every change after that must go through
        // insertItem/removeItem exclusively. Swapping it out for
        // `_EmptyState` and back (keyed off entries.isEmpty) would recreate
        // it with the new entry already counted via initialItemCount, and
        // then double-count it again when _commitEntry also calls
        // insertItem — that mismatch is what caused the AnimatedList
        // RangeError. _EmptyState is layered on top instead, purely visual.
        child: Stack(
          children: <Widget>[
            AnimatedList(
              key: listKey,
              controller: scrollController,
              initialItemCount: entries.length,
              padding: EdgeInsets.zero,
              itemBuilder:
                  (
                    BuildContext context,
                    int index,
                    Animation<double> animation,
                  ) {
                    final displayed = entries[index];
                    final entry = displayed.entry;
                    final accent = accentForSessionEntry(entry);
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    );

                    return FadeTransition(
                      opacity: curved,
                      child: SizeTransition(
                        sizeFactor: curved,
                        alignment: Alignment.topCenter,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.12),
                            end: Offset.zero,
                          ).animate(curved),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Dismissible(
                              key: ValueKey<String>(entry.id),
                              background: Container(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.errorContainer,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Icon(
                                  Icons.delete_rounded,
                                  color: theme.colorScheme.onErrorContainer,
                                ),
                              ),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => onRemove(index),
                              child: _SessionRow(
                                entry: entry,
                                quantity: displayed.quantity,
                                totalCents: displayed.totalCents,
                                accent: accent,
                                onRemove: () => onRemove(index),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
            ),
            if (entries.isEmpty)
              IgnorePointer(
                child: _EmptyState(
                  icon: Icons.playlist_add_rounded,
                  title: 'Noch keine Positionen',
                  subtitle: 'Tippe unten auf einen Button.',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.entry,
    required this.quantity,
    required this.totalCents,
    required this.accent,
    required this.onRemove,
  });

  final SessionEntry entry;
  final int quantity;
  final int totalCents;
  final Color accent;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fade(accent, 0.12)),
      ),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 12,
            backgroundColor: fade(accent, 0.12),
            foregroundColor: accent,
            child: Icon(entry.iconData, size: 13),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              quantity > 1 ? '$quantity × ${entry.label}' : entry.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatMoney(totalCents),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Entfernen',
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
            iconSize: 16,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 42, color: theme.colorScheme.outline),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              softWrap: true,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 2,
              softWrap: true,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplitHandle extends StatelessWidget {
  const _SplitHandle({required this.axis, required this.onPanUpdate});

  final Axis axis;
  final GestureDragUpdateCallback onPanUpdate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MouseRegion(
      cursor: axis == Axis.vertical
          ? SystemMouseCursors.resizeRow
          : SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: onPanUpdate,
        child: Center(
          child: Container(
            width: axis == Axis.vertical ? 72 : 10,
            height: axis == Axis.vertical ? 10 : 72,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Icon(
              Icons.drag_handle_rounded,
              size: 18,
              color: theme.colorScheme.outline,
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.hasSessionEntries,
    required this.onUndo,
    required this.onClearSession,
    required this.onCompleteBooking,
  });

  final bool hasSessionEntries;
  final VoidCallback onUndo;
  final VoidCallback onClearSession;
  final VoidCallback onCompleteBooking;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        if (hasSessionEntries)
          FloatingActionButton.extended(
            heroTag: 'complete-booking',
            tooltip: 'Buchung abschließen',
            onPressed: onCompleteBooking,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Buchung abschließen'),
          ),
        if (hasSessionEntries) const SizedBox(height: 10),
        if (hasSessionEntries)
          FloatingActionButton.small(
            heroTag: 'clear-session',
            tooltip: 'Buchungsentwurf verwerfen',
            onPressed: onClearSession,
            child: const Icon(Icons.delete_outline_rounded),
          ),
        if (hasSessionEntries) const SizedBox(height: 12),
        FloatingActionButton.extended(
          heroTag: 'undo-last-entry',
          tooltip: 'Undo',
          onPressed: hasSessionEntries ? onUndo : null,
          icon: const Icon(Icons.undo_rounded),
          label: const Text('Undo'),
        ),
      ],
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.tabs,
    required this.selectedTabId,
    required this.actions,
    required this.isEditMode,
    required this.draggingActionIndex,
    required this.onTapAction,
    required this.onSelectTab,
    required this.onAddTab,
    required this.onDeleteTab,
    required this.onEditAction,
    required this.onAddAction,
    required this.onMoveAction,
    required this.onDragStarted,
    required this.onDragEnded,
    required this.compact,
  });

  final List<QuickActionTab> tabs;
  final String selectedTabId;
  final List<QuickAction> actions;
  final bool isEditMode;
  final int? draggingActionIndex;
  final void Function(QuickAction action, Rect sourceRect) onTapAction;
  final ValueChanged<String> onSelectTab;
  final VoidCallback onAddTab;
  final ValueChanged<String> onDeleteTab;
  final Future<void> Function(QuickAction? action) onEditAction;
  final VoidCallback onAddAction;
  final void Function(int fromIndex, int toIndex) onMoveAction;
  final ValueChanged<int> onDragStarted;
  final VoidCallback onDragEnded;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDragging = draggingActionIndex != null;

    return Card(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 8 : 12,
          compact ? 8 : 12,
          compact ? 8 : 12,
          compact ? 6 : 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        for (final tab in tabs) ...<Widget>[
                          Padding(
                            padding: EdgeInsets.only(right: compact ? 6 : 8),
                            child: GestureDetector(
                              onLongPress: () => onDeleteTab(tab.id),
                              child: ChoiceChip(
                                label: Text(
                                  tab.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                selected: selectedTabId == tab.id,
                                onSelected: (_) => onSelectTab(tab.id),
                                labelPadding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tab anlegen',
                  onPressed: onAddTab,
                  icon: const Icon(Icons.add_rounded),
                ),
                if (isEditMode)
                  TextButton.icon(
                    onPressed: onAddAction,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Neu'),
                  ),
              ],
            ),
            SizedBox(height: compact ? 4 : 8),
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final columns = _columnsForWidth(constraints.maxWidth);
                  final cellWidth =
                      (constraints.maxWidth - (12 * (columns - 1))) / columns;
                  final tileBuilder = _ActionBoardTileBuilder(
                    actions: actions,
                    columns: columns,
                    cellWidth: cellWidth,
                    gap: compact ? 8 : 12,
                    isEditMode: isEditMode,
                    draggingActionIndex: draggingActionIndex,
                    onTapAction: onTapAction,
                    onEditAction: onEditAction,
                    onMoveAction: onMoveAction,
                    onDragStarted: onDragStarted,
                    onDragEnded: onDragEnded,
                  );

                  return Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 180),
                            opacity: isEditMode
                                ? (isDragging ? 0.7 : 0.38)
                                : 0.22,
                            child: CustomPaint(
                              painter: GridBackdropPainter(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: actions.isEmpty
                            ? _EmptyState(
                                icon: Icons.grid_view_rounded,
                                title: 'Noch keine Buttons',
                                subtitle:
                                    'Lege im Bearbeitungsmodus Positionen an.',
                              )
                            : SingleChildScrollView(
                                padding: EdgeInsets.only(
                                  bottom: compact ? 4 : 8,
                                ),
                                child: Wrap(
                                  spacing: compact ? 8 : 10,
                                  runSpacing: compact ? 8 : 10,
                                  children: tileBuilder.buildChildren(),
                                ),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBoardTileBuilder {
  _ActionBoardTileBuilder({
    required this.actions,
    required this.columns,
    required this.cellWidth,
    required this.gap,
    required this.isEditMode,
    required this.draggingActionIndex,
    required this.onTapAction,
    required this.onEditAction,
    required this.onMoveAction,
    required this.onDragStarted,
    required this.onDragEnded,
  });

  final List<QuickAction> actions;
  final int columns;
  final double cellWidth;
  final double gap;
  final bool isEditMode;
  final int? draggingActionIndex;
  final void Function(QuickAction action, Rect sourceRect) onTapAction;
  final Future<void> Function(QuickAction? action) onEditAction;
  final void Function(int fromIndex, int toIndex) onMoveAction;
  final ValueChanged<int> onDragStarted;
  final VoidCallback onDragEnded;

  List<Widget> buildChildren() {
    return <Widget>[
      for (var index = 0; index < actions.length; index++)
        _buildChild(actions[index], index),
    ];
  }

  Widget _buildChild(QuickAction action, int index) {
    final span = math.min(_spanForSize(action.size), columns).toInt();
    final unitExtent = math.max(cellWidth, 86.0);
    final width = (cellWidth * span) + (gap * (span - 1));
    final height = action.size == 3 ? (unitExtent * 2) + gap : unitExtent;
    final isDragging = draggingActionIndex == index;

    return SizedBox(
      key: ValueKey<String>(action.id),
      width: width,
      child: isEditMode
          ? _DraggableActionTile(
              action: action,
              index: index,
              width: width,
              height: height,
              isDragging: isDragging,
              onTap: () => onEditAction(action),
              onEdit: () => onEditAction(action),
              onDragStarted: () => onDragStarted(index),
              onDragEnded: onDragEnded,
              onMoveAction: (int draggedIndex) =>
                  onMoveAction(draggedIndex, index),
            )
          : _ActionTile(
              action: action,
              width: width,
              height: height,
              isEditMode: isEditMode,
              isDraggingTarget: false,
              onTap: () {},
              onTapWithRect: (Rect sourceRect) =>
                  onTapAction(action, sourceRect),
              onEdit: () => onEditAction(action),
            ),
    );
  }
}

class _DraggableActionTile extends StatelessWidget {
  const _DraggableActionTile({
    required this.action,
    required this.index,
    required this.width,
    required this.height,
    required this.isDragging,
    required this.onTap,
    required this.onEdit,
    required this.onDragStarted,
    required this.onDragEnded,
    required this.onMoveAction,
  });

  final QuickAction action;
  final int index;
  final double width;
  final double height;
  final bool isDragging;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDragStarted;
  final VoidCallback onDragEnded;
  final ValueChanged<int> onMoveAction;

  @override
  Widget build(BuildContext context) {
    return DragTarget<int>(
      onWillAcceptWithDetails: (DragTargetDetails<int> details) =>
          details.data != index,
      onAcceptWithDetails: (DragTargetDetails<int> details) {
        onMoveAction(details.data);
      },
      builder:
          (
            BuildContext context,
            List<int?> candidateData,
            List<dynamic> rejectedData,
          ) {
            final isTargeted = candidateData.isNotEmpty;

            return LongPressDraggable<int>(
              data: index,
              dragAnchorStrategy: pointerDragAnchorStrategy,
              onDragStarted: onDragStarted,
              onDragEnd: (_) => onDragEnded(),
              onDraggableCanceled: (_, offset) => onDragEnded(),
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: width,
                  height: height,
                  child: _ActionTile(
                    action: action,
                    width: width,
                    height: height,
                    isEditMode: true,
                    isDraggingTarget: true,
                    onTap: onTap,
                    onEdit: onEdit,
                  ),
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.25,
                child: _ActionTile(
                  action: action,
                  width: width,
                  height: height,
                  isEditMode: true,
                  isDraggingTarget: isTargeted,
                  onTap: onTap,
                  onEdit: onEdit,
                ),
              ),
              child: _ActionTile(
                action: action,
                width: width,
                height: height,
                isEditMode: true,
                isDraggingTarget: isTargeted || isDragging,
                onTap: onTap,
                onEdit: onEdit,
              ),
            );
          },
    );
  }
}

class _ActionTile extends StatefulWidget {
  const _ActionTile({
    required this.action,
    required this.width,
    required this.height,
    required this.isEditMode,
    required this.isDraggingTarget,
    required this.onTap,
    this.onTapWithRect,
    required this.onEdit,
  });

  final QuickAction action;
  final double width;
  final double height;
  final bool isEditMode;
  final bool isDraggingTarget;
  final VoidCallback onTap;
  final ValueChanged<Rect>? onTapWithRect;
  final VoidCallback onEdit;

  @override
  State<_ActionTile> createState() => _ActionTileState();
}

class _ActionTileState extends State<_ActionTile> {
  TapDownDetails? _lastTapDown;

  void _handleTapDown(TapDownDetails details) {
    _lastTapDown = details;
  }

  void _handleTap() {
    final callback = widget.onTapWithRect;
    final tapDown = _lastTapDown;
    _lastTapDown = null;
    if (callback != null && tapDown != null) {
      final topLeft = tapDown.globalPosition - tapDown.localPosition;
      callback(
        Rect.fromLTWH(topLeft.dx, topLeft.dy, widget.width, widget.height),
      );
      return;
    }

    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final action = widget.action;
    final accent = accentForAction(action);
    final baseSurface = theme.colorScheme.surface;
    final borderColor = widget.isDraggingTarget
        ? accent
        : Color.alphaBlend(fade(accent, 0.15), baseSurface);
    final iconSize = math
        .min(widget.width, widget.height)
        .clamp(32.0, 72.0)
        .toDouble();
    final labelStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.0,
      fontSize: math.max(11.0, math.min(widget.width, widget.height) / 7),
    );
    final priceStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: accent,
      fontSize: math.max(10.5, math.min(widget.width, widget.height) / 8),
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.alphaBlend(fade(accent, 0.13), baseSurface),
            Color.alphaBlend(fade(accent, 0.05), baseSurface),
          ],
        ),
        border: Border.all(color: borderColor),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTapDown: _handleTapDown,
          onTapCancel: () => _lastTapDown = null,
          onTap: _handleTap,
          // The Sog-Flug ghost is the sole tap feedback for the normal
          // add-entry flow; the ripple would double up with it. Edit-mode
          // taps (no onTapWithRect, no ghost) keep the ripple.
          splashFactory: widget.onTapWithRect != null
              ? NoSplash.splashFactory
              : null,
          splashColor: widget.onTapWithRect != null ? Colors.transparent : null,
          highlightColor: widget.onTapWithRect != null
              ? Colors.transparent
              : null,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Opacity(
                        opacity: widget.isDraggingTarget ? 0.16 : 0.09,
                        child: Icon(
                          action.iconData,
                          size: iconSize,
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.isEditMode)
                  Positioned(
                    left: 0,
                    top: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(
                          alpha: 0.82,
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.drag_indicator_rounded, size: 14),
                      ),
                    ),
                  ),
                if (widget.isEditMode)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(
                          alpha: 0.82,
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: _SizeGridGlyph(size: action.size),
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            action.label,
                            maxLines: 1,
                            softWrap: false,
                            style: labelStyle,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                formatMoney(action.signedPriceCents),
                                style: priceStyle,
                              ),
                            ),
                          ),
                          if (widget.isEditMode)
                            IconButton(
                              tooltip: 'Bearbeiten',
                              onPressed: widget.onEdit,
                              iconSize: 18,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minHeight: 30,
                                minWidth: 30,
                              ),
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                Icons.edit_rounded,
                                color: theme.colorScheme.outline,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders the Sog-Flug ghost. At `morphT == 0` it looks like the tapped
/// button (centered icon, label/price stacked at the bottom); at
/// `morphT == 1` it looks like a Positionsliste row (icon left, label and
/// price inline). Both looks are cross-faded around the midpoint while the
/// shared decoration (gradient, border, shadow, padding) interpolates
/// continuously, so the shape change reads as one continuous transformation
/// rather than a swap. See ADR 0005.
class _GhostFlightCard extends StatelessWidget {
  const _GhostFlightCard({
    required this.action,
    required this.morphT,
    required this.size,
  });

  final QuickAction action;
  final double morphT;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentForAction(action);
    final baseSurface = theme.colorScheme.surface;

    final gradientColors = <Color>[
      Color.lerp(
        Color.alphaBlend(fade(accent, 0.13), baseSurface),
        Color.alphaBlend(fade(accent, 0.14), baseSurface),
        morphT,
      )!,
      Color.alphaBlend(fade(accent, 0.05), baseSurface),
    ];
    final borderColor = Color.lerp(
      Color.alphaBlend(fade(accent, 0.15), baseSurface),
      fade(accent, 0.2),
      morphT,
    )!;
    final padding = EdgeInsets.lerp(
      const EdgeInsets.all(12),
      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      morphT,
    )!;

    final buttonOpacity = (1.0 - morphT * 2).clamp(0.0, 1.0);
    final rowOpacity = (morphT * 2 - 1.0).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        border: Border.all(color: borderColor),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(
              alpha: ui.lerpDouble(0.05, 0.1, morphT)!,
            ),
            blurRadius: ui.lerpDouble(18, 24, morphT)!,
            offset: Offset(0, ui.lerpDouble(8, 10, morphT)!),
          ),
        ],
      ),
      padding: padding,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (buttonOpacity > 0)
            Opacity(
              opacity: buttonOpacity,
              child: _GhostButtonContent(
                action: action,
                accent: accent,
                size: size,
              ),
            ),
          if (rowOpacity > 0)
            Opacity(
              opacity: rowOpacity,
              child: _GhostRowContent(action: action, accent: accent),
            ),
        ],
      ),
    );
  }
}

/// The button-styled face of the ghost: a large faint centered icon with
/// the label/price stacked bottom-left, mirroring `_ActionTile`.
class _GhostButtonContent extends StatelessWidget {
  const _GhostButtonContent({
    required this.action,
    required this.accent,
    required this.size,
  });

  final QuickAction action;
  final Color accent;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shortestSide = math.min(size.width, size.height);
    final iconSize = shortestSide.clamp(32.0, 72.0).toDouble();
    final labelStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.0,
      fontSize: math.max(11.0, shortestSide / 7),
    );
    final priceStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: accent,
      fontSize: math.max(10.5, shortestSide / 8),
    );

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Center(
          child: Opacity(
            opacity: 0.09,
            child: Icon(action.iconData, size: iconSize, color: accent),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    action.label,
                    maxLines: 1,
                    softWrap: false,
                    style: labelStyle,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatMoney(action.signedPriceCents),
                  style: priceStyle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The Positionsliste-row face of the ghost, mirroring `_SessionRow`.
class _GhostRowContent extends StatelessWidget {
  const _GhostRowContent({required this.action, required this.accent});

  final QuickAction action;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: <Widget>[
        CircleAvatar(
          radius: 14,
          backgroundColor: fade(accent, 0.12),
          foregroundColor: accent,
          child: Icon(action.iconData, size: 14),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            action.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatMoney(action.signedPriceCents),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _EntryFlightController {
  _EntryFlightController({
    required this.controller,
    required this.overlayEntry,
  });

  final AnimationController controller;
  final OverlayEntry overlayEntry;

  void dispose() {
    if (overlayEntry.mounted) {
      overlayEntry.remove();
    }
    controller.dispose();
  }
}

class GridBackdropPainter extends CustomPainter {
  GridBackdropPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..strokeWidth = 1;

    const spacing = 56.0;

    for (double x = 0; x <= size.width; x += spacing) {
      for (double y = 0; y <= size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.6, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant GridBackdropPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _SizeGridGlyph extends StatelessWidget {
  const _SizeGridGlyph({required this.size});

  final int size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.outline;

    switch (size) {
      case 1:
        return _dot(color);
      case 2:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _dot(color),
            const SizedBox(width: 3),
            _dot(color),
          ],
        );
      case 3:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _dot(color),
                const SizedBox(width: 3),
                _dot(color),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _dot(color),
                const SizedBox(width: 3),
                _dot(color),
              ],
            ),
          ],
        );
      default:
        return _dot(color);
    }
  }

  Widget _dot(Color color) {
    return Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class ActionEditorSheet extends StatefulWidget {
  const ActionEditorSheet({
    super.key,
    required this.availableTabs,
    required this.initialTabId,
    this.initialAction,
  });

  final List<QuickActionTab> availableTabs;
  final String initialTabId;
  final QuickAction? initialAction;

  @override
  State<ActionEditorSheet> createState() => _ActionEditorSheetState();
}

class _ActionEditorSheetState extends State<ActionEditorSheet> {
  late final TextEditingController _labelController;
  late final TextEditingController _priceController;
  late bool _isNegative;
  late int _size;
  String? _colorPreset;
  late _IconSource _iconSource;
  late String _tabId;
  late IconPickerIcon _selectedIcon;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAction;
    _labelController = TextEditingController(text: initial?.label ?? '');
    _priceController = TextEditingController(
      text: initial == null
          ? ''
          : (initial.priceCents / 100)
                .toStringAsFixed(2)
                .replaceFirst('.', ','),
    );
    _isNegative = initial?.isNegative ?? false;
    _size = initial?.size ?? 1;
    _colorPreset = initial?.colorPreset;
    _iconSource = _sourceForAction(initial);
    _tabId =
        widget.availableTabs.any(
          (QuickActionTab tab) =>
              tab.id == (initial?.tabId ?? widget.initialTabId),
        )
        ? (initial?.tabId ?? widget.initialTabId)
        : widget.availableTabs.first.id;
    _selectedIcon = _pickerIconFromAction(initial, _iconSource);
  }

  @override
  void dispose() {
    _labelController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  IconPickerIcon _pickerIconFromAction(
    QuickAction? action,
    _IconSource source,
  ) {
    final activePack = _iconsForSource(source);
    if (action == null) {
      return _defaultIconForSource(source);
    }

    final iconData = IconData(
      action.iconCodePoint,
      fontFamily: action.iconFontFamily,
      fontPackage: action.iconFontPackage,
    );

    for (final entry in activePack.entries) {
      final candidate = entry.value.data;
      if (candidate.codePoint == iconData.codePoint &&
          candidate.fontFamily == iconData.fontFamily &&
          candidate.fontPackage == iconData.fontPackage &&
          candidate.matchTextDirection == iconData.matchTextDirection) {
        return entry.value;
      }
    }

    return IconPickerIcon(
      name: action.label.toLowerCase().replaceAll(' ', '_'),
      data: iconData,
      pack: IconPack.custom.name,
    );
  }

  Future<void> _pickIcon() async {
    final picked = await showIconPicker(
      context,
      configuration: SinglePickerConfiguration(
        preSelected: _selectedIcon,
        customIconPack: _iconsForSource(_iconSource),
        iconPackModes: const <IconPack>[],
        showSearchBar: true,
        showTooltips: false,
        adaptiveDialog: true,
        searchHintText: 'Icon suchen',
        searchComparator: (String search, IconPickerIcon icon) {
          final normalizedSearch = search.toLowerCase().trim().replaceAll(
            RegExp(r'[_\s]+'),
            ' ',
          );
          final normalizedName = icon.name.toLowerCase().replaceAll(
            RegExp(r'[_\s]+'),
            ' ',
          );
          return normalizedName.contains(normalizedSearch);
        },
        iconPickerShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );

    if (picked == null || !mounted) {
      return;
    }

    setState(() {
      _selectedIcon = picked;
    });
  }

  void _selectIconSource(_IconSource source) {
    if (_iconSource == source) {
      return;
    }

    setState(() {
      _iconSource = source;
      if (!_iconExistsInPack(_selectedIcon.data, _iconsForSource(source))) {
        _selectedIcon = _defaultIconForSource(source);
      }
    });
  }

  Future<void> _save() async {
    final label = _labelController.text.trim();
    final normalized = _priceController.text.trim().replaceAll('.', ',');
    final parsed = double.tryParse(normalized.replaceAll(',', '.'));

    if (label.isEmpty || parsed == null || parsed <= 0) {
      return;
    }

    final cents = (parsed * 100).round();
    final action = QuickAction(
      id:
          widget.initialAction?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      label: label,
      priceCents: cents,
      isNegative: _isNegative,
      size: _size,
      colorPreset: _colorPreset,
      tabId: _tabId,
      iconCodePoint: _selectedIcon.data.codePoint,
      iconFontFamily: _selectedIcon.data.fontFamily!,
      iconFontPackage: _selectedIcon.data.fontPackage,
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop(ActionEditorResult.saved(action));
  }

  void _delete() {
    Navigator.of(context).pop(const ActionEditorResult.deleted());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final previewAction = QuickAction(
      id: widget.initialAction?.id ?? 'preview',
      label: _labelController.text.trim().isEmpty
          ? 'Position'
          : _labelController.text.trim(),
      priceCents: math.max(1, _parsePriceAsCents()),
      isNegative: _isNegative,
      size: _size,
      colorPreset: _colorPreset,
      tabId: _tabId,
      iconCodePoint: _selectedIcon.data.codePoint,
      iconFontFamily: _selectedIcon.data.fontFamily!,
      iconFontPackage: _selectedIcon.data.fontPackage,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.initialAction == null
                        ? 'Neue Position'
                        : 'Position bearbeiten',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    action: previewAction,
                    width: double.infinity,
                    height: _previewTileHeight(),
                    isEditMode: false,
                    isDraggingTarget: false,
                    onTap: () {},
                    onEdit: () {},
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _labelController,
                    decoration: const InputDecoration(
                      labelText: 'Bezeichnung',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Preis',
                      hintText: 'z. B. 2,50',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Typ',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ToggleButtons(
                    isSelected: <bool>[!_isNegative, _isNegative],
                    onPressed: (int index) {
                      setState(() {
                        _isNegative = index == 1;
                      });
                    },
                    borderRadius: BorderRadius.circular(18),
                    constraints: const BoxConstraints(
                      minHeight: 48,
                      minWidth: 120,
                    ),
                    children: const <Widget>[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('Addieren'),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('Subtrahieren'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Tab',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _tabId,
                    items: widget.availableTabs
                        .map(
                          (QuickActionTab tab) => DropdownMenuItem<String>(
                            value: tab.id,
                            child: Text(tab.label),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        _tabId = value;
                      });
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Größe',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final choice in const <({int size, String label})>[
                        (size: 1, label: 'Klein'),
                        (size: 2, label: 'Mittel'),
                        (size: 3, label: 'Groß'),
                      ])
                        ChoiceChip(
                          label: Text(choice.label),
                          selected: _size == choice.size,
                          onSelected: (bool selected) {
                            if (!selected) {
                              return;
                            }
                            setState(() {
                              _size = choice.size;
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Farbe',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('Auto'),
                        selected: _colorPreset == null,
                        onSelected: (bool selected) {
                          if (!selected) {
                            return;
                          }
                          setState(() {
                            _colorPreset = null;
                          });
                        },
                      ),
                      for (final preset in _buttonColorPresets)
                        ChoiceChip(
                          selected: _colorPreset == preset.id,
                          onSelected: (bool selected) {
                            if (!selected) {
                              return;
                            }
                            setState(() {
                              _colorPreset = preset.id;
                            });
                          },
                          avatar: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: preset.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          label: Text(preset.label),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Icon',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('Material'),
                        selected: _iconSource == _IconSource.material,
                        onSelected: (bool selected) {
                          if (!selected) {
                            return;
                          }
                          _selectIconSource(_IconSource.material);
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Food / Emojis'),
                        selected: _iconSource == _IconSource.emoticons,
                        onSelected: (bool selected) {
                          if (!selected) {
                            return;
                          }
                          _selectIconSource(_IconSource.emoticons);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          _selectedIcon.data,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${_selectedIcon.name} · ${_iconSource == _IconSource.material ? 'Material' : 'Emoticons'}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _iconSource == _IconSource.material
                                  ? 'Komplette Material-Sammlung'
                                  : 'Food- und Emoji-ähnliche Icons für schnelle Auswahl',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _pickIcon,
                        icon: const Icon(Icons.search_rounded),
                        label: const Text('Icon suchen'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      if (widget.initialAction != null)
                        TextButton.icon(
                          onPressed: _delete,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Löschen'),
                        ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Abbrechen'),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Speichern'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  int _parsePriceAsCents() {
    final normalized = _priceController.text.trim().replaceAll('.', ',');
    final parsed = double.tryParse(normalized.replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      return 1;
    }
    return (parsed * 100).round();
  }

  double _previewTileHeight() {
    switch (_size) {
      case 1:
      case 2:
        return 132;
      case 3:
        return 188;
      default:
        return 132;
    }
  }
}

class ActionEditorResult {
  const ActionEditorResult._(this.action, this.isDelete);

  const ActionEditorResult.saved(QuickAction action) : this._(action, false);

  const ActionEditorResult.deleted() : this._(null, true);

  final QuickAction? action;
  final bool isDelete;
}

String exportQuickActionsJson({
  required List<QuickActionTab> tabs,
  required List<QuickAction> actions,
  required String selectedTabId,
  required double sessionPanelFraction,
  List<CashierPreset> presets = const <CashierPreset>[],
}) {
  return const JsonEncoder.withIndent('  ').convert(<String, dynamic>{
    'type': _exportRootKey,
    'version': _exportVersion,
    'selectedTabId': selectedTabId,
    'sessionPanelFraction': sessionPanelFraction,
    'tabs': tabs.map((QuickActionTab tab) => tab.toJson()).toList(),
    'actions': actions.map((QuickAction action) => action.toJson()).toList(),
    'presets': presets.map((CashierPreset preset) => preset.toJson()).toList(),
  });
}

CashierLayoutSnapshot importQuickActionsJson(String source) {
  final decoded = jsonDecode(source);
  if (decoded is List<dynamic>) {
    return CashierLayoutSnapshot.fromJson(decoded);
  }

  return CashierLayoutSnapshot.fromJson(decoded);
}

class QuickAction {
  const QuickAction({
    required this.id,
    required this.label,
    required this.priceCents,
    required this.isNegative,
    required this.size,
    required this.colorPreset,
    required this.tabId,
    required this.iconCodePoint,
    required this.iconFontFamily,
    required this.iconFontPackage,
  });

  final String id;
  final String label;
  final int priceCents;
  final bool isNegative;
  final int size;
  final String? colorPreset;
  final String tabId;
  final int iconCodePoint;
  final String iconFontFamily;
  final String? iconFontPackage;

  IconData get iconData => IconData(
    iconCodePoint,
    fontFamily: iconFontFamily,
    fontPackage: iconFontPackage,
  );

  int get signedPriceCents => isNegative ? -priceCents : priceCents;

  QuickAction copyWith({
    String? id,
    String? label,
    int? priceCents,
    bool? isNegative,
    int? size,
    String? colorPreset,
    String? tabId,
    int? iconCodePoint,
    String? iconFontFamily,
    String? iconFontPackage,
  }) {
    return QuickAction(
      id: id ?? this.id,
      label: label ?? this.label,
      priceCents: priceCents ?? this.priceCents,
      isNegative: isNegative ?? this.isNegative,
      size: size ?? this.size,
      colorPreset: colorPreset ?? this.colorPreset,
      tabId: tabId ?? this.tabId,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFontFamily: iconFontFamily ?? this.iconFontFamily,
      iconFontPackage: iconFontPackage ?? this.iconFontPackage,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'label': label,
    'priceCents': priceCents,
    'isNegative': isNegative,
    'size': size,
    'colorPreset': colorPreset,
    'tabId': tabId,
    'iconCodePoint': iconCodePoint,
    'iconFontFamily': iconFontFamily,
    'iconFontPackage': iconFontPackage,
  };

  factory QuickAction.fromJson(Map<String, dynamic> json) {
    return QuickAction(
      id: json['id'] as String,
      label: json['label'] as String,
      priceCents: json['priceCents'] as int,
      isNegative: json['isNegative'] as bool,
      size: (json['size'] as int?) ?? 1,
      colorPreset: json['colorPreset'] as String?,
      tabId: json['tabId'] as String? ?? _defaultTabId,
      iconCodePoint: json['iconCodePoint'] as int,
      iconFontFamily: json['iconFontFamily'] as String,
      iconFontPackage: json['iconFontPackage'] as String?,
    );
  }
}

class SessionEntry {
  const SessionEntry({
    required this.id,
    required this.actionId,
    required this.label,
    required this.signedCents,
    required this.colorPreset,
    required this.iconCodePoint,
    required this.iconFontFamily,
    required this.iconFontPackage,
  });

  final String id;
  final String actionId;
  final String label;
  final int signedCents;
  final String? colorPreset;
  final int iconCodePoint;
  final String iconFontFamily;
  final String? iconFontPackage;

  IconData get iconData => IconData(
    iconCodePoint,
    fontFamily: iconFontFamily,
    fontPackage: iconFontPackage,
  );

  factory SessionEntry.fromAction(QuickAction action) {
    return SessionEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      actionId: action.id,
      label: action.label,
      signedCents: action.signedPriceCents,
      colorPreset: action.colorPreset,
      iconCodePoint: action.iconCodePoint,
      iconFontFamily: action.iconFontFamily,
      iconFontPackage: action.iconFontPackage,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'actionId': actionId,
    'label': label,
    'signedCents': signedCents,
    'colorPreset': colorPreset,
    'iconCodePoint': iconCodePoint,
    'iconFontFamily': iconFontFamily,
    'iconFontPackage': iconFontPackage,
  };

  factory SessionEntry.fromJson(Map<String, dynamic> json) {
    return SessionEntry(
      id: json['id'] as String,
      actionId: json['actionId'] as String,
      label: json['label'] as String,
      signedCents: json['signedCents'] as int,
      colorPreset: json['colorPreset'] as String?,
      iconCodePoint: json['iconCodePoint'] as int,
      iconFontFamily: json['iconFontFamily'] as String,
      iconFontPackage: json['iconFontPackage'] as String?,
    );
  }
}

class CashierPreset {
  const CashierPreset({
    required this.id,
    required this.name,
    required this.layout,
  });

  final String id;
  final String name;
  final CashierLayoutSnapshot layout;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'layout': <String, dynamic>{
      'selectedTabId': layout.selectedTabId,
      'sessionPanelFraction': layout.sessionPanelFraction,
      'tabs': layout.tabs.map((QuickActionTab tab) => tab.toJson()).toList(),
      'actions': layout.actions
          .map((QuickAction action) => action.toJson())
          .toList(),
    },
  };

  factory CashierPreset.fromJson(Map<String, dynamic> json) {
    return CashierPreset(
      id: json['id'] as String,
      name: json['name'] as String,
      layout: CashierLayoutSnapshot.fromJson(
        Map<String, dynamic>.from(json['layout'] as Map),
      ),
    );
  }
}

List<CashierPreset> _builtInPresets() {
  const tab = QuickActionTab(id: 'getraenke', label: 'Getränke');
  final actions = <QuickAction>[
    _builtInAction(
      'koestritzer_pilsener',
      'Köstritzer Pilsener (0,4l)',
      400,
      'amber',
      983480,
    ),
    _builtInAction('radler', 'Radler (0,4l)', 400, 'amber', 983480),
    _builtInAction(
      'alkoholfreies_bier',
      'Alkoholfreies Bier (Fl.)',
      300,
      'amber',
      983480,
    ),
    _builtInAction(
      'koestritzer_schwarzbier',
      'Köstritzer Schwarzbier (Fl.)',
      300,
      'amber',
      983480,
    ),
    _builtInAction('weissbier', 'Weißbier (Fl.)', 300, 'amber', 983480),
    _builtInAction(
      'softdrinks_04',
      'Cola / Fanta / Sprite / Apfelschorle (0,4l)',
      200,
      'orange',
      63594,
    ),
    _builtInAction(
      'softdrinks_02',
      'Cola / Fanta / Sprite / Apfelschorle (0,2l)',
      100,
      'orange',
      63594,
    ),
    _builtInAction(
      'mineralwasser_05',
      'Mineralwasser (0,5l)',
      100,
      'cyan',
      983988,
    ),
    _builtInAction(
      'mineralwasser_02',
      'Mineralwasser (0,2l)',
      50,
      'cyan',
      983988,
    ),
    _builtInAction(
      'wein_sekt_glas',
      'Wein / Sekt (Glas)',
      250,
      'purple',
      61928,
    ),
    _builtInAction(
      'wein_sekt_flasche',
      'Wein / Sekt (Flasche)',
      1200,
      'purple',
      61928,
    ),
    _builtInAction(
      'sekt_alkoholfrei',
      'Sekt Alkoholfrei',
      1200,
      'purple',
      61928,
    ),
    _builtInAction(
      'gottesgruener_loeschwasser',
      'Gottesgrüner Löschwasser (Fl.)',
      150,
      'rose',
      61253,
    ),
  ];

  return <CashierPreset>[
    CashierPreset(
      id: 'gottesgruener_dorffest_2026',
      name: 'Gottesgrüner Dorffest 2026',
      layout: CashierLayoutSnapshot(
        tabs: <QuickActionTab>[tab],
        actions: actions,
        selectedTabId: tab.id,
        sessionPanelFraction: 0.34,
      ),
    ),
  ];
}

QuickAction _builtInAction(
  String id,
  String label,
  int priceCents,
  String colorPreset,
  int iconCodePoint,
) {
  return QuickAction(
    id: id,
    label: label,
    priceCents: priceCents,
    isNegative: false,
    size: 1,
    colorPreset: colorPreset,
    tabId: 'getraenke',
    iconCodePoint: iconCodePoint,
    iconFontFamily: 'MaterialIcons',
    iconFontPackage: null,
  );
}

class _SessionDisplayEntry {
  const _SessionDisplayEntry({
    required this.entry,
    required this.quantity,
    required this.totalCents,
  });

  final SessionEntry entry;
  final int quantity;
  final int totalCents;
}

class CashierBooking {
  const CashierBooking({
    required this.id,
    required this.createdAt,
    required this.entries,
  });

  final String id;
  final DateTime createdAt;
  final List<SessionEntry> entries;

  int get totalCents => entries.fold<int>(
    0,
    (int sum, SessionEntry entry) => sum + entry.signedCents,
  );

  factory CashierBooking.fromEntries(List<SessionEntry> entries) {
    return CashierBooking(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      entries: List<SessionEntry>.unmodifiable(entries),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'entries': entries.map((SessionEntry entry) => entry.toJson()).toList(),
  };

  factory CashierBooking.fromJson(Map<String, dynamic> json) {
    return CashierBooking(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      entries: (json['entries'] as List<dynamic>)
          .map(
            (dynamic item) =>
                SessionEntry.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false),
    );
  }
}

class CashierProject {
  const CashierProject({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.bookings,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final List<CashierBooking> bookings;

  int get totalCents => bookings.fold<int>(
    0,
    (int sum, CashierBooking booking) => sum + booking.totalCents,
  );

  int get bookingCount => bookings.length;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'createdAt': createdAt.toIso8601String(),
    'bookings': bookings
        .map((CashierBooking booking) => booking.toJson())
        .toList(),
  };

  factory CashierProject.fromJson(Map<String, dynamic> json) {
    return CashierProject(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      bookings: (json['bookings'] as List<dynamic>? ?? <dynamic>[])
          .map(
            (dynamic item) =>
                CashierBooking.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: true),
    );
  }
}

int _columnsForWidth(double width) {
  final base = (width / 140).floor();
  return base.clamp(4, 8);
}

Color fade(Color color, double opacity) => color.withValues(alpha: opacity);

Color accentForAction(QuickAction action) {
  final preset = _buttonColorPresetForId(action.colorPreset);
  if (preset != null) {
    return preset.color;
  }

  return accentForKey(action.id, action.isNegative);
}

Color accentForSessionEntry(SessionEntry entry) {
  final preset = _buttonColorPresetForId(entry.colorPreset);
  if (preset != null) {
    return preset.color;
  }

  return accentForKey(entry.actionId, entry.signedCents < 0);
}

_ButtonColorPreset? _buttonColorPresetForId(String? id) {
  if (id == null) {
    return null;
  }

  for (final preset in _buttonColorPresets) {
    if (preset.id == id) {
      return preset;
    }
  }

  return null;
}

Color accentForKey(String key, bool isNegative) {
  final palette = isNegative
      ? <Color>[
          const Color(0xFFE11D48),
          const Color(0xFFDC2626),
          const Color(0xFFBE123C),
          const Color(0xFFF43F5E),
        ]
      : <Color>[
          const Color(0xFF0F766E),
          const Color(0xFF2563EB),
          const Color(0xFF7C3AED),
          const Color(0xFF0891B2),
          const Color(0xFF16A34A),
          const Color(0xFFD97706),
        ];

  final index = key.hashCode.abs() % palette.length;
  return palette[index];
}

String formatMoney(int cents) {
  final isNegative = cents < 0;
  final absolute = cents.abs();
  final euros = absolute ~/ 100;
  final remainder = absolute % 100;
  final sign = isNegative ? '-' : '';

  return '$sign€ $euros,${remainder.toString().padLeft(2, '0')}';
}

int _spanForSize(int size) {
  switch (size) {
    case 1:
      return 1;
    case 2:
      return 2;
    case 3:
      return 2;
    default:
      return 1;
  }
}
