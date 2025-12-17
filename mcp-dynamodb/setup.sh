#!/bin/bash

# Setup script for DynamoDB MCP Server

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  DynamoDB MCP Server Setup                        ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}\n"

# Step 1: Install dependencies
echo -e "${YELLOW}Step 1: Installing dependencies...${NC}"
npm install
echo -e "${GREEN}✓ Dependencies installed${NC}\n"

# Step 2: Check AWS credentials
echo -e "${YELLOW}Step 2: Checking AWS credentials...${NC}"
if aws sts get-caller-identity &> /dev/null; then
    echo -e "${GREEN}✓ AWS credentials configured${NC}"
    AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
    echo -e "${GREEN}  Account: $AWS_ACCOUNT${NC}\n"
else
    echo -e "${YELLOW}⚠ AWS credentials not configured${NC}"
    echo -e "Run: ${BLUE}aws configure${NC}\n"
fi

# Step 3: Test DynamoDB access
echo -e "${YELLOW}Step 3: Testing DynamoDB access...${NC}"
if aws dynamodb list-tables &> /dev/null; then
    echo -e "${GREEN}✓ DynamoDB access confirmed${NC}"
    echo -e "${GREEN}  Tables in region:${NC}"
    aws dynamodb list-tables --query 'TableNames' --output table
else
    echo -e "${YELLOW}⚠ Could not access DynamoDB${NC}"
    echo -e "Check IAM permissions\n"
fi

# Step 4: Create example table (optional)
echo -e "\n${YELLOW}Step 4: Create example table?${NC}"
read -p "Create a test 'users' table? (y/n): " create_table

if [ "$create_table" = "y" ]; then
    echo -e "${YELLOW}Creating 'users' table...${NC}"

    aws dynamodb create-table \
        --table-name users \
        --attribute-definitions \
            AttributeName=userId,AttributeType=S \
        --key-schema \
            AttributeName=userId,KeyType=HASH \
        --billing-mode PAY_PER_REQUEST \
        --region ${AWS_REGION:-us-east-1} 2>/dev/null && \
    echo -e "${GREEN}✓ Table 'users' created${NC}" || \
    echo -e "${YELLOW}⚠ Table might already exist${NC}"

    # Wait for table to be active
    echo "Waiting for table to be active..."
    aws dynamodb wait table-exists --table-name users

    # Add sample data
    echo -e "${YELLOW}Adding sample data...${NC}"
    aws dynamodb put-item \
        --table-name users \
        --item '{
            "userId": {"S": "user-123"},
            "name": {"S": "John Doe"},
            "email": {"S": "john@example.com"},
            "age": {"N": "30"}
        }' \
        --region ${AWS_REGION:-us-east-1}

    aws dynamodb put-item \
        --table-name users \
        --item '{
            "userId": {"S": "user-456"},
            "name": {"S": "Jane Smith"},
            "email": {"S": "jane@example.com"},
            "age": {"N": "25"}
        }' \
        --region ${AWS_REGION:-us-east-1}

    echo -e "${GREEN}✓ Sample data added${NC}\n"
fi

# Step 5: Configure Claude Desktop
echo -e "${YELLOW}Step 5: Configure Claude Desktop${NC}"
CONFIG_PATH="$HOME/Library/Application Support/Claude/claude_desktop_config.json"
CURRENT_DIR=$(pwd)

if [ -f "$CONFIG_PATH" ]; then
    echo -e "${YELLOW}Claude Desktop config found${NC}"
    echo -e "Add this to your config:\n"
else
    echo -e "${YELLOW}Claude Desktop config not found${NC}"
    echo -e "Create file at: $CONFIG_PATH\n"
fi

cat <<EOF
{
  "mcpServers": {
    "dynamodb": {
      "command": "node",
      "args": ["$CURRENT_DIR/index.js"],
      "env": {
        "AWS_REGION": "${AWS_REGION:-us-east-1}"
      }
    }
  }
}
EOF

echo -e "\n${GREEN}Setup complete!${NC}\n"

echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}Next Steps:${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}\n"

echo -e "1. ${GREEN}Add MCP server config to Claude Desktop${NC}"
echo -e "   Config file: $CONFIG_PATH\n"

echo -e "2. ${GREEN}Restart Claude Desktop${NC}\n"

echo -e "3. ${GREEN}Test in Claude by asking:${NC}"
echo -e '   "Can you scan the users table in DynamoDB?"'
echo -e '   "Get user with userId user-123 from users table"'
echo -e '   "Add a new user to the users table"\n'

echo -e "${BLUE}Test the server directly:${NC}"
echo -e "  node index.js\n"

echo -e "${BLUE}View available tools:${NC}"
echo -e "  npm install -g @modelcontextprotocol/inspector"
echo -e "  mcp-inspector node index.js\n"
