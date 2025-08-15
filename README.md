# Flutter Mobile Playground 🎨

A natural language-powered Flutter application that allows users to modify UI components using simple voice commands. Built with hardcoded pattern matching for instant response without API dependencies.

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Provider](https://img.shields.io/badge/State%20Management-Provider-blue?style=for-the-badge)](https://pub.dev/packages/provider)

## ✨ Features

### 🗣️ Natural Language Processing
- **Background Colors**: "make background red", "blue", "change background to green"
- **Text Sizes**: "make text large", "huge", "change text size to small"
- **Positions**: "move to top", "center", "put text at bottom"
- **Name Changes**: "change name to My App", "set title to Demo"
- **Reset Commands**: "reset", "clear", "default"

### 🎭 Advanced UI Components
- **Animated Backgrounds** with gradient effects and particle systems
- **Customizable Profile Card** with stats and quick actions
- **Smart Command Input** with autocomplete and suggestions
- **Command History** with filtering and statistics
- **Real-time Preview** with smooth animations

### 📊 State Management
- Provider-based architecture with SharedPreferences persistence
- Command history tracking (max 50 commands)
- Real-time statistics and success rate calculation
- Automatic configuration backup and restore

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.4.3 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Jak-Sidious/mobile-playground.git
   cd mobile-playground
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 📱 Usage Examples

### Basic Commands
```
"make background red"     → Changes background to red
"huge text"              → Sets text size to 32px
"move to top"            → Positions text at top
"change name to My App"  → Updates display name
"reset"                  → Restores all defaults
```

### Advanced Commands
```
"set background color to purple"
"change text size to tiny"
"put text at bottom"
"rename to Flutter Demo"
"clear everything"
```

## 🏗️ Architecture

### Project Structure
```
lib/
├── main.dart                          # App entry point
├── models/
│   ├── ui_configuration.dart         # UI state model
│   └── command_result.dart            # Command result model
├── services/
│   ├── command_processor.dart         # Original processor
│   └── hardcoded_command_processor.dart # Enhanced processor
├── providers/
│   └── playground_provider.dart      # State management
├── widgets/
│   ├── command_input_field.dart      # Advanced input widget
│   ├── playground_display.dart       # Preview area
│   ├── command_history.dart          # History display
│   ├── animated_background.dart      # Background animations
│   └── customizable_profile_card.dart # Profile widget
├── screens/
│   └── playground_screen.dart        # Main screen
└── utils/
    └── constants.dart                 # App constants & patterns
```

### State Flow
```
User Input → Command Processor → Provider → UI Update → Persistence
     ↑                                                        ↓
     ←---------------- Command History ←---------------------
```

## 🧪 Testing

### Run All Tests
```bash
flutter test
```

### Run Specific Test Suites
```bash
# Unit tests
flutter test test/unit/

# Widget tests  
flutter test test/widget/

# Integration tests
flutter test integration_test/
```

### Test Coverage
- **Unit Tests**: Models, Services, Providers (100% coverage)
- **Widget Tests**: All UI components and interactions
- **Integration Tests**: Complete user workflows and error handling

## 🛠️ Development

### Adding New Commands

1. **Update Constants** (`lib/utils/constants.dart`)
   ```dart
   // Add new color to colorMap
   static const Map<String, Color> colorMap = {
     'red': Colors.red,
     'newcolor': Colors.cyan, // Add here
   };
   
   // Add regex pattern
   static final newCommandPattern = RegExp(
     r'\b(?:your|pattern|here)\b',
     caseSensitive: false,
   );
   ```

2. **Update Command Processor** (`lib/services/hardcoded_command_processor.dart`)
   ```dart
   // Add processing logic
   final newCommandMatch = RegexPatterns.newCommandPattern.firstMatch(trimmedCommand);
   if (newCommandMatch != null) {
     // Handle new command
   }
   ```

3. **Add Tests** (`test/unit/services_test.dart`)
   ```dart
   test('should process new command', () {
     final result = HardcodedCommandProcessor.processCommand('new command', defaultConfig);
     expect(result.isSuccessful, true);
   });
   ```

### Custom Animations

1. **Extend AnimatedBackground** (`lib/widgets/animated_background.dart`)
2. **Add new animation controllers**
3. **Implement custom painters for complex effects**

## 📦 Dependencies

### Core Dependencies
- **flutter**: SDK framework
- **provider**: State management
- **shared_preferences**: Local persistence
- **flutter_animate**: Animation effects
- **google_fonts**: Typography

### Dev Dependencies
- **flutter_test**: Testing framework
- **flutter_lints**: Code analysis
- **integration_test**: E2E testing

## 🔧 Configuration

### App Constants (`lib/utils/constants.dart`)
- **Colors**: Supported background colors
- **Text Sizes**: Available font sizes (12px - 32px)
- **Positions**: Text alignment options
- **Regex Patterns**: Command recognition patterns

### Persistence Settings
- **Max History**: 50 commands (configurable)
- **Auto-save**: Configuration saved after each change
- **Cache Duration**: Session-based with SharedPreferences

## 🚀 Deployment

### Android APK
```bash
flutter build apk --release
```

### iOS IPA
```bash
flutter build ios --release
```

### Web (PWA)
```bash
flutter build web --release
```

## 🤝 Contributing

1. **Fork the repository**
2. **Create feature branch** (`git checkout -b feature/amazing-feature`)
3. **Commit changes** (`git commit -m 'Add amazing feature'`)
4. **Push to branch** (`git push origin feature/amazing-feature`)
5. **Open Pull Request**

### Contribution Guidelines
- Follow Dart/Flutter style guide
- Add tests for new features
- Update documentation
- Ensure all tests pass

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🐛 Issue Reporting

Found a bug? Please create an issue with:
- Flutter/Dart version
- Device/Platform information
- Steps to reproduce
- Expected vs actual behavior
- Screenshots (if applicable)

## 🎯 Roadmap

### Version 2.0
- [ ] Voice input integration
- [ ] Custom color picker
- [ ] Animation speed controls
- [ ] Export configuration as code
- [ ] Multiple theme support

### Version 2.1
- [ ] Undo/Redo functionality
- [ ] Command shortcuts
- [ ] Advanced text formatting
- [ ] Layout templates
- [ ] Cloud synchronization

## 📞 Support

- **Email**: jakkiwa@gmail.com

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Provider package contributors
- Flutter Animate library creators
- Open source community

---

Made with ❤️ using Flutter

**Happy Coding!** 🎉