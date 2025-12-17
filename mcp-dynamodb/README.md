# DynamoDB MCP Server

A Model Context Protocol (MCP) server that provides tools for AWS DynamoDB operations.

## Features

This MCP server provides the following DynamoDB operations as tools:

- **dynamodb_scan** - Scan a table and return all items
- **dynamodb_query** - Query a table using key conditions
- **dynamodb_get_item** - Get a single item by primary key
- **dynamodb_put_item** - Add or replace an item
- **dynamodb_delete_item** - Delete an item
- **dynamodb_update_item** - Update an existing item
- **dynamodb_batch_get** - Get multiple items in one request

## Installation

### 1. Install Dependencies

```bash
cd mcp-dynamodb
npm install
```

### 2. Configure AWS Credentials

Make sure you have AWS credentials configured:

```bash
# Option 1: AWS CLI credentials
aws configure

# Option 2: Environment variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_REGION="us-east-1"
```

### 3. Install as Global MCP Server (Optional)

```bash
npm link
```

## Usage with Claude Desktop

### Configure Claude Desktop

Add to your Claude Desktop config file:

**macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`

```json
{
  "mcpServers": {
    "dynamodb": {
      "command": "node",
      "args": ["/Users/bharatkpkbk/icode/claude_projects/first_react_k8/mcp-dynamodb/index.js"],
      "env": {
        "AWS_REGION": "us-east-1"
      }
    }
  }
}
```

Or if you used `npm link`:

```json
{
  "mcpServers": {
    "dynamodb": {
      "command": "mcp-dynamodb"
    }
  }
}
```

### Restart Claude Desktop

After updating the config, restart Claude Desktop to load the MCP server.

## Tool Usage Examples

Once configured, you can use these tools in Claude:

### Scan a Table

```
Can you scan the "users" table in DynamoDB?
```

Claude will use:
```json
{
  "tool": "dynamodb_scan",
  "arguments": {
    "tableName": "users",
    "limit": 100
  }
}
```

### Get an Item

```
Get the user with userId "123" from the users table
```

Claude will use:
```json
{
  "tool": "dynamodb_get_item",
  "arguments": {
    "tableName": "users",
    "key": {
      "userId": "123"
    }
  }
}
```

### Add an Item

```
Add a new user to the users table with userId "456", name "John Doe", and email "john@example.com"
```

Claude will use:
```json
{
  "tool": "dynamodb_put_item",
  "arguments": {
    "tableName": "users",
    "item": {
      "userId": "456",
      "name": "John Doe",
      "email": "john@example.com"
    }
  }
}
```

### Query with Conditions

```
Query the users table where userId equals "123"
```

Claude will use:
```json
{
  "tool": "dynamodb_query",
  "arguments": {
    "tableName": "users",
    "keyConditionExpression": "userId = :userId",
    "expressionAttributeValues": {
      ":userId": "123"
    }
  }
}
```

### Update an Item

```
Update user "123" in the users table to set age to 30
```

Claude will use:
```json
{
  "tool": "dynamodb_update_item",
  "arguments": {
    "tableName": "users",
    "key": {
      "userId": "123"
    },
    "updateExpression": "SET age = :age",
    "expressionAttributeValues": {
      ":age": 30
    }
  }
}
```

### Delete an Item

```
Delete user "123" from the users table
```

Claude will use:
```json
{
  "tool": "dynamodb_delete_item",
  "arguments": {
    "tableName": "users",
    "key": {
      "userId": "123"
    }
  }
}
```

## Direct Testing (Without Claude)

You can test the MCP server directly using the MCP inspector:

```bash
# Install MCP inspector
npm install -g @modelcontextprotocol/inspector

# Run inspector
mcp-inspector node index.js
```

Or test with a simple script:

```bash
# Run the server
node index.js
```

## AWS IAM Permissions Required

Your AWS credentials need these DynamoDB permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:Scan",
        "dynamodb:Query",
        "dynamodb:GetItem",
        "dynamodb:PutItem",
        "dynamodb:DeleteItem",
        "dynamodb:UpdateItem",
        "dynamodb:BatchGetItem"
      ],
      "Resource": "arn:aws:dynamodb:*:*:table/*"
    }
  ]
}
```

For production, restrict to specific tables:

```json
{
  "Resource": [
    "arn:aws:dynamodb:us-east-1:123456789012:table/users",
    "arn:aws:dynamodb:us-east-1:123456789012:table/orders"
  ]
}
```

## Environment Variables

- `AWS_REGION` - AWS region (default: us-east-1)
- `AWS_ACCESS_KEY_ID` - AWS access key
- `AWS_SECRET_ACCESS_KEY` - AWS secret key
- `AWS_SESSION_TOKEN` - AWS session token (for temporary credentials)

## Troubleshooting

### Server Not Starting

Check logs in Claude Desktop:
- macOS: `~/Library/Logs/Claude/mcp*.log`

### AWS Credentials Not Working

```bash
# Verify credentials
aws sts get-caller-identity

# Test DynamoDB access
aws dynamodb list-tables
```

### Tools Not Appearing in Claude

1. Check config file syntax (must be valid JSON)
2. Restart Claude Desktop completely
3. Check MCP server logs for errors

## Advanced Usage

### Filter Expressions

```
Scan the users table where age is greater than 25
```

Claude will use:
```json
{
  "tool": "dynamodb_scan",
  "arguments": {
    "tableName": "users",
    "filterExpression": "age > :age",
    "expressionAttributeValues": {
      ":age": 25
    }
  }
}
```

### Query with Index

```
Query the users table using the email-index where email equals "john@example.com"
```

Claude will use:
```json
{
  "tool": "dynamodb_query",
  "arguments": {
    "tableName": "users",
    "indexName": "email-index",
    "keyConditionExpression": "email = :email",
    "expressionAttributeValues": {
      ":email": "john@example.com"
    }
  }
}
```

### Batch Get Items

```
Get users with IDs "123", "456", and "789" from the users table
```

Claude will use:
```json
{
  "tool": "dynamodb_batch_get",
  "arguments": {
    "tableName": "users",
    "keys": [
      {"userId": "123"},
      {"userId": "456"},
      {"userId": "789"}
    ]
  }
}
```

## Security Best Practices

1. **Use IAM Roles** instead of access keys when possible
2. **Restrict permissions** to only necessary tables
3. **Use read-only credentials** if you only need to query data
4. **Enable CloudTrail** to audit DynamoDB access
5. **Use VPC endpoints** for DynamoDB in production

## Development

### Project Structure

```
mcp-dynamodb/
├── index.js          # Main MCP server
├── package.json      # Dependencies
└── README.md         # This file
```

### Adding New Tools

To add a new DynamoDB operation:

1. Add tool definition in `ListToolsRequestSchema` handler
2. Add tool implementation in `CallToolRequestSchema` handler
3. Update this README with usage examples

## License

MIT
