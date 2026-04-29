# Product Requirements Document: SwiftBeam

**Project Name:** SwiftBeam  
**Version:** 1.0  
**Status:** Draft  
**Target Platforms:** Windows & Android

---

## 1. Executive Summary
SwiftBeam is a cross-platform utility designed for high-speed, local-network file sharing. It aims to eliminate the friction of moving files between a PC (Windows) and a mobile device (Android) by using Peer-to-Peer (P2P) Wi-Fi connections, bypassing the need for cloud storage or USB cables.

---

## 2. Goals & Objectives
- **High Speed:** Leverage local network bandwidth (Wi-Fi 5/6) for near-instant transfers.
- **Zero Configuration:** Auto-discovery of devices on the same network using mDNS.
- **Security:** Ensure data remains within the local network; never hitting the internet.
- **Simplicity:** A "Drag-and-Drop" experience on Desktop and "Share-Sheet" experience on Android.

---

## 3. Functional Requirements

### 3.1 Device Discovery
- The app must automatically list all devices running SwiftBeam on the same LAN.
- Users should be able to set a "Friendly Name" (e.g., "Tayyab's Surface") for identification.

### 3.2 File Transfer (Desktop)
- **Drag-and-Drop:** Users can drag files directly onto a device icon in the app.
- **Clipboard Sync:** One-click option to send the current clipboard text to the connected phone.
- **Tray Support:** Run in the background with a system tray icon for quick access.

### 3.3 File Transfer (Android)
- **System Share Menu:** SwiftBeam must appear as a destination in the native Android share sheet.
- **Selective Accept:** A popup notification to "Accept" or "Decline" incoming files before they download.
- **Media Gallery Integration:** Received photos/videos should optionally save directly to the DCIM folder.

### 3.4 Progress & Management
- Real-time progress bar with percentage and speed (MB/s).
- Transfer history log showing successful and failed attempts.

---

## 4. Technical Requirements
- **Framework:** Flutter (for Windows and Android).
- **Communication:** TCP/IP Sockets for data; UDP/mDNS for discovery.
- **Networking:** Support for both Wi-Fi and Ethernet (local).
- **Data Protocol:** Custom header containing `fileName`, `fileSize`, and `checksum` followed by the binary stream.

---

## 5. User Interface (UI) Design
- **Theme:** Minimalist Dark/Light mode support.
- **Desktop:** Sidebar for history, main area for active devices and drop zone.
- **Mobile:** Centered "Pulse" animation searching for devices; bottom sheet for incoming requests.

---

## 6. Success Metrics
- **Discovery Time:** Devices should be visible within 2 seconds of launching the app.
- **Stability:** 99.9% success rate for files up to 4GB.
- **Efficiency:** CPU usage < 2% while idling in the background.