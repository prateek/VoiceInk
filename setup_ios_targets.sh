#!/bin/bash

echo "iOS/iPadOS VoiceInk Setup Script"
echo "================================"
echo ""
echo "This script provides instructions for setting up the iOS targets in Xcode."
echo ""

echo "1. Open VoiceInk.xcodeproj in Xcode"
echo ""

echo "2. Add iOS App Target:"
echo "   - File > New > Target > iOS > App"
echo "   - Product Name: VoiceInkiOS"
echo "   - Interface: SwiftUI"
echo "   - Language: Swift"
echo "   - Use Core Data: No"
echo "   - Include Tests: Yes"
echo ""

echo "3. Add Keyboard Extension Target:"
echo "   - File > New > Target > iOS > Keyboard Extension"
echo "   - Product Name: VoiceInkKeyboard"
echo "   - Language: Swift"
echo "   - Embed in Application: VoiceInkiOS"
echo ""

echo "4. Configure App Groups:"
echo "   - Select VoiceInkiOS target > Signing & Capabilities"
echo "   - Add Capability > App Groups"
echo "   - Add group: group.com.voiceink.app"
echo "   - Repeat for VoiceInkKeyboard target"
echo ""

echo "5. Add Files to Targets:"
echo "   - Remove default generated files from both targets"
echo "   - Add all files from VoiceInkiOS/ to VoiceInkiOS target"
echo "   - Add all files from VoiceInkKeyboard/ to VoiceInkKeyboard target"
echo ""

echo "6. Configure Build Settings:"
echo "   - iOS Deployment Target: 16.0"
echo "   - Swift Language Version: 5.9"
echo "   - Add whisper.xcframework to VoiceInkiOS target"
echo ""

echo "7. Update Bundle Identifiers:"
echo "   - VoiceInkiOS: com.voiceink.app"
echo "   - VoiceInkKeyboard: com.voiceink.app.VoiceInkKeyboard"
echo ""

echo "8. Add Required Frameworks:"
echo "   - SwiftData (VoiceInkiOS)"
echo "   - AVFoundation (Both targets)"
echo "   - Speech (Both targets)"
echo ""

echo "Files created:"
find ./VoiceInkiOS -name "*.swift" -o -name "*.plist" | sort
echo ""
find ./VoiceInkKeyboard -name "*.swift" -o -name "*.plist" | sort
echo ""

echo "Total iOS files created: $(find . -name "*.swift" -path "./VoiceInkiOS/*" -o -path "./VoiceInkKeyboard/*" | wc -l | tr -d ' ')"
echo ""
echo "Please follow the steps above in Xcode to complete the iOS setup."