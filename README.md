# Touch Detection App

A Flutter application that captures and displays comprehensive touch information when users draw on the screen. The app runs exclusively in landscape mode.

## Features

- **Drawing Canvas**: Large white canvas area for drawing with touch input
- **Comprehensive Touch Data Capture**: Captures ALL available touch information including:
  - **Position**: Global X/Y, Local X/Y, Delta X/Y (movement)
  - **Pressure**: Current pressure, Min/Max pressure ranges
  - **Contact Area**: Size, Radius Major/Minor, Radius Min/Max
  - **Orientation & Tilt**: Device orientation and tilt angles (in degrees)
  - **Distance**: Distance from screen (for hovering stylus), Min/Max ranges
  - **Device Info**: Pointer ID, Device ID, Button states (hex)
  - **Timing**: Timestamp (millisecond precision), Event duration
- **Visual Feedback**: 
  - Touch points are drawn with pressure-sensitive sizing
  - Color-coded by pressure (green = light, orange = medium, red = heavy)
  - Connected lines show drawing path
  - Line thickness varies with pressure
- **Information Panel**: Real-time display of:
  - Total touch events
  - Total points recorded
  - Current touch details
- **Clear Canvas**: Button to reset the drawing and data

## Layout

The app features a split-screen layout in landscape mode:
- **Left side (75%)**: Drawing canvas with white background
- **Right side (25%)**: Dark information panel showing touch data

## Running the App

```bash
flutter run
```

## How It Works

The app uses Flutter's `Listener` widget to capture low-level pointer events:
- `onPointerDown`: Detects when touch begins
- `onPointerMove`: Tracks touch movement
- `onPointerUp`: Detects when touch ends

A custom `TouchPainter` renders the drawing using Flutter's `CustomPaint` widget, visualizing the captured touch data with pressure-sensitive drawing.

## Platform Support

This app works on all Flutter-supported platforms (iOS, Android, Web, Desktop) but is optimized for touchscreen devices where pressure sensitivity is available.
