# NEXUS OS

### Advanced Windows System Monitoring & Performance Analytics

**NEXUS OS** is a modern Windows system monitoring application built with Flutter. It provides a centralized platform for monitoring hardware resources, analyzing system performance, inspecting running processes, exploring storage usage, and viewing hardware statistics through a beautiful, responsive desktop interface.

Designed with a focus on performance, usability, and detailed system insights, NEXUS OS brings essential system monitoring tools together in one application.

---

## Overview

NEXUS OS transforms traditional system monitoring into a modern desktop experience.

Instead of navigating through multiple Windows utilities, users can access important system information from a single dashboard.

The application provides real-time monitoring of CPU usage, memory consumption, logical processors, running processes, storage devices, GPU information, and additional performance metrics.

Whether you are a developer, computer enthusiast, student, or everyday Windows user, NEXUS OS helps you understand what is happening inside your computer.

---

## Features

### 1. System Dashboard

The Dashboard provides an overview of your computer's current performance.

**Monitoring capabilities:**
- Real-time CPU usage monitoring.
- RAM utilization and memory statistics.
- Logical processor monitoring.
- Running process statistics.
- System performance histories.
- CPU and RAM usage visualizations.
- Top running processes.
- Disk read and write throughput when supported.
- CPU interrupt and DPC statistics.
- Cache hit information when available.
- Automatic dashboard updates.

The dashboard refreshes system information approximately every 2 seconds.

### 2. CPU Monitoring

Monitor processor activity and understand how your CPU resources are being utilized.

**Features:**
- Overall CPU utilization.
- Individual logical processor monitoring.
- Logical processor identification.
- Processor usage visualization.
- Historical CPU performance information.
- Interrupt time monitoring.
- Deferred Procedure Call (DPC) metrics.
- Cache hit counter when supported by the available hardware counters.

### 3. GPU Monitoring

The GPU section provides access to graphics hardware information and supported GPU monitoring statistics.

**Features:**
- Graphics adapter information.
- GPU hardware identification.
- Available graphics memory information.
- GPU performance statistics where supported.

GPU monitoring capabilities depend on the available Windows hardware interfaces, graphics drivers, and hardware support.

### 4. Memory Monitoring

Understand how your system uses physical memory.

**Features:**
- Total RAM.
- Used RAM.
- Available RAM.
- RAM utilization percentage.
- Memory usage history.
- Visual memory utilization indicators.

### 5. Running Processes

Inspect the applications and processes currently running on your computer.

**Features:**
- Running process information.
- Process identification.
- CPU usage information where available.
- Memory consumption.
- Top-process monitoring.
- Process statistics and sorting.

This section helps identify applications that consume significant system resources.

### 6. Storage Analyzer

Explore your storage devices and understand how disk space is being utilized.

**Features:**
- Automatic drive detection.
- Drive information.
- Storage capacity monitoring.
- Used and available storage.
- Drive scanning.
- Folder size analysis.
- Largest file identification.
- Folder and file exploration.
- Storage search.
- Storage breakdown visualization.
- Disk usage charts.

The Storage section helps users identify large folders and files that occupy significant disk space.

### 7. Reports & Performance Analytics

The Reports section provides a dedicated environment for inspecting system performance information.

**Features:**
- Performance charts.
- Historical performance information.
- Data filtering.
- Sorting.
- Search functionality.
- CSV-compatible data export through clipboard functionality.
- Automatic report updates.

The Reports section uses an approximately 3-second refresh interval.

### 8. Settings

NEXUS OS includes a dedicated Settings section for accessing application settings and configuration options.

---

## Performance Metrics Explained

NEXUS OS brings several important hardware and operating system metrics into one interface.

| Metric | Description |
|---|---|
| CPU Usage | Percentage of processor utilization |
| Logical Processors | Individual logical CPU processing units |
| RAM Usage | Physical memory consumption |
| GPU Information | Graphics adapter and supported statistics |
| Cache Hits | Successful cache access counter when available |
| DPC Time | Processor time spent executing deferred procedure calls |
| Interrupt Time | Processor time spent handling hardware interrupts |
| Disk Read | Storage data read activity |
| Disk Write | Storage data write activity |
| Process Count | Number of running processes |

**Note:** Some hardware-level statistics depend on processor architecture, Windows interfaces, available performance counters, and driver support. Unsupported metrics may not be available on every computer.

---

## Technology Stack

NEXUS OS is developed using modern technologies for desktop application development.

| Technology | Purpose |
|---|---|
| Flutter | Desktop application framework |
| Dart | Application programming language |
| Windows Native APIs | System-level information retrieval |
| C++ / Windows Integration | Native Windows functionality |
| Method Channels | Communication between Flutter and native Windows code |
| fl_chart | Performance charts and visualizations |
| Windows SDK | Windows application development |
| Inno Setup | Windows installer creation |

---

## Project Architecture

NEXUS OS follows a modular architecture to keep the application organized, maintainable, and scalable.

The project separates application logic, data models, controllers, UI components, and Windows-specific functionality.

```text
nexus_os/
│
├── lib/
│   │
│   ├── core/
│   │   └── theme/
│   │
│   ├── data/
│   │   └── models/
│   │       └── dashboard/
│   │
│   ├── controllers/
│   │
│   ├── views/
│   │
│   ├── widgets/
│   │
│   └── main.dart
│
├── windows/
│   ├── runner/
│   ├── flutter/
│   └── CMakeLists.txt
│
├── assets/
│
├── test/
│
├── pubspec.yaml
│
└── README.md
```

*The directory tree represents the main architectural organization; individual files and folders may vary between versions.*

### Native Windows Communication

NEXUS OS uses Flutter Method Channels to communicate with Windows-native functionality.

The established communication channels include:

- `nexus_os/system`
- `nexus_os/processes`
- `nexus_os/storage`
- `nexus_os/gpu`

This architecture allows the Flutter interface to request system information through Windows-specific implementations.

---

## Installation

### Option 1: Download the Installer

1. Visit the GitHub repository.
2. Open the Releases section.
3. Download the latest NEXUS OS installer.
4. Run the downloaded setup file.
5. Follow the installation instructions.
6. Launch NEXUS OS from the installed application shortcut.

**Note:** Installer availability depends on published GitHub releases.

### Option 2: Run the Executable

If a portable release package is provided:

1. Download the Windows release package.
2. Extract its contents.
3. Open the extracted folder.
4. Run `nexus_os.exe`.

Keep the supporting DLL files and the `data` directory alongside the executable.

---

## Run From Source

If you want to explore the source code or contribute to development, follow these instructions.

### Prerequisites

Install the following development tools:

- Flutter SDK
- Dart SDK (included with Flutter)
- Visual Studio with Desktop development with C++
- Windows 10 or Windows 11
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/nexus_os.git
```

### 2. Navigate to the Project

```bash
cd nexus_os
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Check the Project

```bash
flutter doctor
```

### 5. Analyze the Code

```bash
flutter analyze
```

### 6. Run the Application

```bash
flutter run -d windows
```

---

## Build Windows Release

To generate an optimized Windows release build, execute:

```bash
flutter clean
flutter pub get
flutter build windows --release
```

After a successful build, the application files will be available inside:

```text
build/windows/x64/runner/Release/
```

The release directory contains the executable and its required supporting files.

**Important:** Distribute the complete Release directory rather than copying only `nexus_os.exe`.

---

## Create a Windows Installer

NEXUS OS supports packaging through Inno Setup.

To create an installer:

1. Build the Windows release.
2. Open the Inno Setup project script.
3. Configure the application name, version, publisher, and installation directory.
4. Include all files from the Flutter Release directory.
5. Compile the installer.

The resulting setup package can be distributed through GitHub Releases.

---

## System Requirements

| Component | Requirement |
|---|---|
| Operating System | Windows 10 / Windows 11 |
| Architecture | Windows x64 release |
| Processor | Compatible x64 processor |
| RAM | Depends on the monitored system and application workload |
| Storage | Sufficient space for installation |
| Graphics | Compatible Windows graphics environment |
| Dependencies | Required Windows runtime components |

Hardware monitoring availability may vary depending on the computer's hardware and installed drivers.

---

## Application Design

NEXUS OS focuses on presenting technical information in an accessible and organized way.

The interface is designed around:

- Modern desktop UI.
- Responsive layouts.
- Organized monitoring sections.
- Visual performance indicators.
- Interactive charts.
- Structured information cards.
- Dedicated monitoring pages.
- Clear presentation of hardware statistics.

The goal is to make detailed system information easier to understand without overwhelming the user.

---

## Screenshots

Screenshots of the application will be added here.

Suggested repository structure:

```text
screenshots/
│
├── dashboard.png
├── cpu-monitoring.png
├── gpu-monitoring.png
├── storage-analyzer.png
├── reports.png
└── settings.png
```

Add your actual application screenshots to this folder and reference them below.

### Dashboard

```markdown
![NEXUS OS Dashboard](screenshots/dashboard.png)
```

### CPU Monitoring

```markdown
![CPU Monitoring](screenshots/cpu-monitoring.png)
```

### GPU Monitoring

```markdown
![GPU Monitoring](screenshots/gpu-monitoring.png)
```

### Storage Analyzer

```markdown
![Storage Analyzer](screenshots/storage-analyzer.png)
```

### Reports

```markdown
![Performance Reports](screenshots/reports.png)
```

---

## Future Improvements

NEXUS OS is designed to be expandable. Potential future improvements include:

- Advanced CPU performance-counter monitoring.
- More detailed GPU utilization and temperature monitoring.
- Extended hardware sensor support.
- Advanced cache hit/miss analysis.
- Detailed process management.
- Historical performance reports.
- Additional storage analysis tools.
- System health monitoring.
- Hardware benchmarking.
- More export formats.
- Additional monitoring visualizations.

These are potential improvements and are not necessarily available in the current release.

---

## Contributing

Contributions, suggestions, and bug reports are welcome.

If you want to contribute:

1. Fork this repository.
2. Create a new branch.
3. Make your changes.
4. Test your implementation.
5. Submit a Pull Request.

For significant changes, consider opening an issue first to discuss the proposed improvement.

---

## Bug Reports & Feedback

If you encounter an issue or have an idea for improving NEXUS OS, please use the GitHub Issues section.

When reporting a bug, include:

- Windows version.
- Hardware specifications.
- Steps to reproduce the issue.
- Error messages or screenshots.
- Relevant application logs, if available.

---

## License

No open-source license has been specified yet.

Until a license is added to the repository, all rights are reserved by the copyright holder. Do not assume that the source code is available for unrestricted reuse, modification, or redistribution.

---

## Author

**Abu Bakar**

Flutter Developer | Software Engineering Student

Developed with Flutter, Dart, and Windows native integration.

---

## Project Information

| Property | Details |
|---|---|
| Project Name | NEXUS OS |
| Application Type | Windows Desktop Application |
| Version | 1.0.0 |
| Framework | Flutter |
| Language | Dart |
| Platform | Windows |
| Executable | `nexus_os.exe` |
| Installer | NEXUS OS Setup |
| Development Status | Version 1.0.0 |

---

## Support the Project

If you find NEXUS OS useful:

- Give the repository a ⭐ Star.
- Share the project with other developers.
- Report bugs and suggest improvements.
- Contribute to the source code.

Your support helps improve and expand NEXUS OS.

---

**NEXUS OS — Your System. Your Performance. Your Control.**