# Demo Application

This directory contains demo videos and screenshots showcasing the BS/AD Calendar package features.

## Demo Video

### Calendar Widget Demo

https://github.com/bibashpoudel7/bs_ad_calendar/demo/Screen%20Recording%202026-03-03%20at%2020.12.37.mov

The demo video showcases:

1. **Nepali Calendar Widget**
   - Interactive date selection
   - BS to AD conversion in real-time
   - Month and year navigation

2. **Date Picker Dialog**
   - Single date selection
   - Responsive UI design

3. **Date Range Picker**
   - Range selection with visual feedback
   - Start and end date highlighting
   - In-range date styling

4. **Calendar Customization**
   - Theme customization options
   - Different calendar modes (Nepali/Gregorian)
   - Locale options (English/Nepali/Both)

### Try it Yourself

Want to test the calendar on your device? Check out the full test application:

**[Calendar Test App Repository](https://github.com/bibashpoudel7/calendar_test_app)**

```bash
git clone https://github.com/bibashpoudel7/calendar_test_app.git
cd calendar_test_app
flutter pub get
flutter run
```

## Features Demonstrated

### 1. Nepali (Bikram Sambat) Calendar
- Native Nepali month structure
- Accurate BS date calculations
- Multiple locale support

### 2. Gregorian Calendar with BS Dates
- Standard English calendar
- Optional Nepali date sub-labels
- Seamless date conversion

### 3. Date Pickers
- Single date selection dialog
- Date range picker with visual feedback
- Customizable themes and styles

### 4. Customization Options
- Primary color customization
- Font size adjustments
- Cell shape options (circle/rectangle)
- Custom date priority (BS/AD)

## Screenshots

For static screenshots of the calendar in different modes, add them to a `screenshots` directory:

```
demo/
├── README.md
├── Screen Recording 2026-03-03 at 20.12.37.mov
└── screenshots/
    ├── calendar-view.png
    ├── date-picker.png
    └── range-picker.png
```

## Recording Information

- **Video Format**: MOV (QuickTime)
- **Platform**: iOS Simulator / macOS
- **Flutter Version**: Latest stable
- **Package Version**: 1.0.0

## Additional Resources

- **Package Repository**: [bs_ad_calendar](https://github.com/bibashpoudel7/bs_ad_calendar)
- **Test App Repository**: [calendar_test_app](https://github.com/bibashpoudel7/calendar_test_app)
- **Documentation**: See main [README.md](../README.md) for full API documentation
