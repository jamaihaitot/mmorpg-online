#!/bin/bash
# Deployment script for MMORPG Online SpacetimeDB module

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
MODULE_NAME="${MODULE_NAME:-mmorpg-online}"
SERVER_TYPE="${SERVER_TYPE:-cloud}" # cloud or local
SPACETIME_CLI="${SPACETIME_CLI:-spacetimedb-cli}"

echo -e "${GREEN}🚀 MMORPG Online Deployment Script${NC}"
echo "Module: $MODULE_NAME"
echo "Target: $SERVER_TYPE"
echo "----------------------------------------"

# Check prerequisites
echo -e "${YELLOW}📋 Checking prerequisites...${NC}"

# Check if cargo is available
if ! command -v cargo &> /dev/null; then
    echo -e "${RED}❌ Cargo is not installed. Please install Rust.${NC}"
    exit 1
fi

# Check if SpacetimeDB CLI is available
if ! command -v $SPACETIME_CLI &> /dev/null; then
    echo -e "${YELLOW}⚠️  SpacetimeDB CLI not found. Installing...${NC}"
    cargo install spacetimedb-cli
fi

echo -e "${GREEN}✅ Prerequisites satisfied${NC}"

# Navigate to server directory
cd "$(dirname "$0")/spacetimedb-server"

# Build the module
echo -e "${YELLOW}🔨 Building SpacetimeDB module...${NC}"
$SPACETIME_CLI build

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Module built successfully${NC}"
else
    echo -e "${RED}❌ Build failed${NC}"
    exit 1
fi

# Deploy based on server type
if [ "$SERVER_TYPE" = "local" ]; then
    echo -e "${YELLOW}🏠 Deploying to local SpacetimeDB...${NC}"
    
    # Check if local server is running
    if ! curl -s http://localhost:3000/health > /dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  Local SpacetimeDB not running. Starting...${NC}"
        $SPACETIME_CLI start &
        sleep 5
    fi
    
    # Deploy to local
    $SPACETIME_CLI publish --server local $MODULE_NAME
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Module deployed to local SpacetimeDB${NC}"
        echo -e "${GREEN}🔗 Connection URL: ws://localhost:3000${NC}"
        echo -e "${GREEN}🗄️  Database: $MODULE_NAME${NC}"
    else
        echo -e "${RED}❌ Local deployment failed${NC}"
        exit 1
    fi
    
elif [ "$SERVER_TYPE" = "cloud" ]; then
    echo -e "${YELLOW}☁️  Deploying to SpacetimeDB Cloud...${NC}"
    
    # Check if user is logged in
    if ! $SPACETIME_CLI list > /dev/null 2>&1; then
        echo -e "${YELLOW}🔐 Please log in to SpacetimeDB Cloud:${NC}"
        $SPACETIME_CLI login
    fi
    
    # Deploy to cloud
    $SPACETIME_CLI publish $MODULE_NAME
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Module deployed to SpacetimeDB Cloud${NC}"
        echo -e "${GREEN}🔗 Connection URL: wss://$MODULE_NAME.spacetimedb.com${NC}"
        echo -e "${GREEN}🗄️  Database: $MODULE_NAME${NC}"
    else
        echo -e "${RED}❌ Cloud deployment failed${NC}"
        exit 1
    fi
else
    echo -e "${RED}❌ Invalid server type: $SERVER_TYPE. Use 'local' or 'cloud'${NC}"
    exit 1
fi

# Generate client configuration
echo -e "${YELLOW}⚙️  Generating client configuration...${NC}"

CONFIG_FILE="../client_config.env"
if [ "$SERVER_TYPE" = "local" ]; then
    cat > "$CONFIG_FILE" << EOF
# Client configuration for local SpacetimeDB
export SPACETIMEDB_URL=ws://localhost:3000
export SPACETIMEDB_DB=$MODULE_NAME
# Remove debug seed for live connection
unset SPACETIMEDB_DEBUG_SEED
EOF
else
    cat > "$CONFIG_FILE" << EOF
# Client configuration for SpacetimeDB Cloud
export SPACETIMEDB_URL=wss://$MODULE_NAME.spacetimedb.com
export SPACETIMEDB_DB=$MODULE_NAME
# Remove debug seed for live connection
unset SPACETIMEDB_DEBUG_SEED
EOF
fi

echo -e "${GREEN}✅ Configuration saved to $CONFIG_FILE${NC}"
echo -e "${YELLOW}📝 To configure your client, run: source $CONFIG_FILE${NC}"

# Final instructions
echo -e "${GREEN}🎉 Deployment completed successfully!${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Configure your client:"
echo "   source $CONFIG_FILE"
echo "2. Run the Godot client:"
echo "   cd ../godot-client && godot"
echo "3. Test the connection:"
if [ "$SERVER_TYPE" = "local" ]; then
    echo "   godot --headless --path ../godot-client --quit-after 10"
else
    echo "   SPACETIMEDB_URL=wss://$MODULE_NAME.spacetimedb.com godot --headless --path ../godot-client --quit-after 10"
fi
echo ""
echo -e "${GREEN}Happy gaming! 🎮${NC}"
