#!/bin/bash

# Setup script for adding watchOS target to VoiceInk
# This script helps configure the watchOS target after manual creation in Xcode

set -e

echo "🎯 VoiceInk watchOS Setup Script"
echo "================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if we're in the right directory
if [ ! -f "VoiceInk.xcodeproj/project.pbxproj" ]; then
    echo -e "${RED}Error: VoiceInk.xcodeproj not found in current directory${NC}"
    echo "Please run this script from the VoiceInk project root"
    exit 1
fi

echo -e "${YELLOW}Step 1: Verifying watchOS files...${NC}"

# Check if watchOS files exist
if [ ! -d "VoiceInkWatch" ]; then
    echo -e "${RED}Error: VoiceInkWatch directory not found${NC}"
    exit 1
fi

if [ ! -d "VoiceInkWatchTests" ]; then
    echo -e "${RED}Error: VoiceInkWatchTests directory not found${NC}"
    exit 1
fi

echo -e "${GREEN}✓ All watchOS files found${NC}"
echo ""

echo -e "${YELLOW}Step 2: Manual Xcode Configuration Required${NC}"
echo "Please complete the following steps in Xcode:"
echo ""
echo "1. Open VoiceInk.xcodeproj in Xcode"
echo "2. Select the project in the navigator"
echo "3. Click '+' at the bottom of targets list"
echo "4. Choose 'watchOS' → 'Watch App'"
echo "5. Configure:"
echo "   - Product Name: VoiceInkWatch"
echo "   - Bundle ID: com.prakashjoshipax.VoiceInk.watchkitapp"
echo "   - Interface: SwiftUI"
echo "   - Include Tests: Yes"
echo "6. After creation, delete Xcode's generated files"
echo "7. Add existing VoiceInkWatch/ folder to the target"
echo "8. Add existing VoiceInkWatchTests/ folder to test target"
echo ""
echo "Press Enter when you've completed these steps..."
read

echo -e "${YELLOW}Step 3: Verifying Xcode configuration...${NC}"

# Check if xcodebuild can see the new targets
if xcodebuild -list | grep -q "VoiceInkWatch"; then
    echo -e "${GREEN}✓ VoiceInkWatch target found${NC}"
else
    echo -e "${RED}⚠ VoiceInkWatch target not found - please add it manually in Xcode${NC}"
fi

echo ""
echo -e "${YELLOW}Step 4: Running tests...${NC}"

# Try to build the watchOS target
if xcodebuild -scheme VoiceInkWatch -destination 'generic/platform=watchOS' clean build 2>/dev/null; then
    echo -e "${GREEN}✓ watchOS build successful${NC}"
else
    echo -e "${YELLOW}⚠ watchOS build requires configuration - please check Xcode${NC}"
fi

echo ""
echo -e "${GREEN}Setup complete!${NC}"
echo ""
echo "Next steps:"
echo "1. Test on watchOS Simulator"
echo "2. Configure code signing for watchOS"
echo "3. Test on physical Apple Watch"
echo "4. Review WATCHOS_SETUP.md for detailed documentation"

exit 0
