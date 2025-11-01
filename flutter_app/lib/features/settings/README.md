# Settings Feature

This feature provides a comprehensive settings screen for the Oratore app, allowing users to configure their preferences across multiple categories.

## Structure

```
settings/
├── presentation/
│   ├── screens/
│   │   └── settings_screen.dart          # Main settings screen
│   └── widgets/
│       ├── settings_section.dart         # Section grouping widget
│       ├── settings_tile.dart            # Versatile settings tile
│       ├── theme_selector.dart           # Theme selection widget
│       ├── language_selector.dart        # Language selection widget
│       ├── data_management_dialog.dart   # Data management dialog
│       ├── about_dialog.dart             # About app dialog
│       └── widgets.dart                  # Widget exports
└── README.md                             # This file
```

## Features

### Practice Configuration
- Default practice mode selection
- Default session duration
- Default difficulty level

### Appearance
- Light/Dark theme toggle
- Language selection (Spanish, English, French, Portuguese)
- Animation preferences

### Audio & Feedback
- Recording volume slider
- Audio feedback toggle
- Vibration settings
- Haptic feedback preferences

### Notifications
- General notification toggle
- Daily reminder settings
- Reminder time picker

### Privacy & Data
- Analytics preferences
- Crash reporting settings
- Session history management
- Data retention policies
- Data export/import functionality

### Performance
- Cache size configuration

### About & Support
- App information and version
- Privacy policy access
- Terms of service
- Technical support links
- Open source licenses

### Reset Options
- Reset all settings to defaults

## Key Components

### SettingsScreen
The main screen that displays all settings organized in sections. Uses Riverpod for state management and integrates with the preferences service.

### SettingsSection
A reusable widget that groups related settings under a titled section with an icon.

### SettingsTile
A versatile tile widget that supports different types of controls:
- Switch tiles for boolean preferences
- Dropdown tiles for selection from options
- Slider tiles for numeric ranges
- Action tiles for navigation or dialogs
- Time picker tiles for time selection

### Theme & Language Selectors
Specialized widgets for theme and language selection with appropriate UI controls.

### Data Management
Comprehensive data management functionality including:
- Export user data
- Import backup data
- Clear cache
- Delete all data (with confirmation)

## Integration

The settings feature integrates with:
- **PreferencesService**: For reading and writing user preferences
- **DatabaseService**: For data storage and management
- **Riverpod**: For state management and dependency injection
- **Go Router**: For navigation (future deep linking support)

## Usage

The settings screen is accessible from the main navigation and provides a complete interface for all app configuration needs. All changes are automatically saved and applied immediately.

## Testing

The feature includes comprehensive widget tests that verify:
- Loading states
- Error handling
- UI rendering
- User interactions
- State management

## Future Enhancements

- Cloud sync for settings
- Import/export functionality implementation
- Advanced notification scheduling
- Accessibility improvements
- Settings search functionality