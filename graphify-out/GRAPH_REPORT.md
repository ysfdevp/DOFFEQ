# Graph Report - .  (2026-07-28)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 351 nodes · 435 edges · 24 communities (22 shown, 2 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 18 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Win32Window
- form_screen.dart
- glass_button.dart
- GeneratedPluginRegistrant.swift
- my_application.cc
- ocr_service.dart
- discharge_form.dart
- glass_card.dart
- search_service.dart
- AppDelegate
- wWinMain
- manifest.json
- glass_theme.dart
- RegisterPlugins
- MainActivity

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 22 edges
2. `MessageHandler` - 12 edges
3. `FlutterWindow` - 10 edges
4. `Create` - 10 edges
5. `WndProc` - 10 edges
6. `MessageHandler` - 9 edges
7. `_MyApplication` - 7 edges
8. `OnCreate` - 7 edges
9. `WindowClassRegistrar` - 7 edges
10. `Destroy` - 7 edges

## Surprising Connections (you probably didn't know these)
- `OnCreate` --calls--> `RegisterPlugins()`  [INFERRED]
  windows/runner/flutter_window.h → windows/flutter/generated_plugin_registrant.cc
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `Win32Window::Win32Window()` --calls--> `Destroy`  [INFERRED]
  windows/runner/win32_window.cpp → windows/runner/win32_window.h
- `my_application_activate()` --calls--> `fl_register_plugins()`  [INFERRED]
  linux/runner/my_application.cc → linux/flutter/generated_plugin_registrant.cc
- `main()` --calls--> `my_application_new()`  [INFERRED]
  linux/runner/main.cc → linux/runner/my_application.cc

## Import Cycles
- None detected.

## Communities (24 total, 2 thin omitted)

### Community 0 - "Win32Window"
Cohesion: 0.07
Nodes (51): Point, RECT, Size, unique_ptr, DartProject, HWND, LPARAM, LRESULT (+43 more)

### Community 1 - "form_screen.dart"
Cohesion: 0.05
Nodes (40): ConsumerState, ConsumerStatefulWidget, ../../core/services/ocr_service.dart, ../../core/services/pdf_service.dart, ../../core/services/search_service.dart, ../../core/widgets/glass_button.dart, ../../core/widgets/glass_card.dart, File (+32 more)

### Community 2 - "glass_button.dart"
Cohesion: 0.06
Nodes (37): Animation, AnimationController, dart:math, IconData?, accentColor, build, createState, dispose (+29 more)

### Community 3 - "GeneratedPluginRegistrant.swift"
Cohesion: 0.08
Nodes (19): Cocoa, file_selector_macos, Flutter, FlutterMacOS, FlutterPluginRegistry, FlutterSceneDelegate, FlutterViewController, Foundation (+11 more)

### Community 4 - "my_application.cc"
Cohesion: 0.09
Nodes (22): FlPluginRegistry, FlView, GApplication, gboolean, gchar, GObject, GtkApplication, fl_register_plugins() (+14 more)

### Community 5 - "ocr_service.dart"
Cohesion: 0.08
Nodes (24): dart:io, blocks, confidence, detectedFields, dispose, extractText, needsReview, OcrResult (+16 more)

### Community 6 - "discharge_form.dart"
Cohesion: 0.08
Nodes (25): any, brand, brandLabel, colon, dash, extractValue, form, fromOcrText (+17 more)

### Community 7 - "glass_card.dart"
Cohesion: 0.08
Nodes (22): Color, core/theme/glass_theme.dart, dart:ui, EdgeInsets, features/scanner/scanner_screen.dart, blurStrength, borderRadius, build (+14 more)

### Community 8 - "search_service.dart"
Cohesion: 0.12
Nodes (15): dart:async, dart:convert, _buildQuery, _checkConnectivity, fillMissingFields, _parseSearchResult, _runWithTimeout, _searchAndFill (+7 more)

### Community 9 - "AppDelegate"
Cohesion: 0.16
Nodes (10): Any, FlutterAppDelegate, FlutterImplicitEngineBridge, FlutterImplicitEngineDelegate, AppDelegate, Bool, AppDelegate, Bool (+2 more)

### Community 10 - "wWinMain"
Cohesion: 0.26
Nodes (9): _In_, _In_opt_, string, vector, wWinMain(), wchar_t, CreateAndAttachConsole(), GetCommandLineArguments() (+1 more)

### Community 11 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 12 - "glass_theme.dart"
Cohesion: 0.20
Nodes (9): accentBlue, accentGreen, background, glassBorder, GlassTheme, glassWhite, theme, static const Color (+1 more)

## Knowledge Gaps
- **134 isolated node(s):** `OcrService`, `OcrResult`, `TextBlock`, `_recognizer`, `rawText` (+129 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **2 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DischargeForm` connect `search_service.dart` to `form_screen.dart`, `discharge_form.dart`?**
  _High betweenness centrality (0.081) - this node is a cross-community bridge._
- **Why does `FlutterWindow` connect `Win32Window` to `GeneratedPluginRegistrant.swift`?**
  _High betweenness centrality (0.058) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `MessageHandler` (e.g. with `Destroy` and `GetClientArea`) actually correct?**
  _`MessageHandler` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Are the 2 inferred relationships involving `Create` (e.g. with `Destroy` and `UpdateTheme`) actually correct?**
  _`Create` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Are the 2 inferred relationships involving `WndProc` (e.g. with `GetThisFromHandle` and `MessageHandler`) actually correct?**
  _`WndProc` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `OcrService`, `OcrResult`, `TextBlock` to the rest of the system?**
  _134 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Win32Window` be split into smaller, more focused modules?**
  _Cohesion score 0.06594071385359952 - nodes in this community are weakly interconnected._