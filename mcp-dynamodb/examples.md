# DynamoDB MCP Server - Usage Examples

Example queries you can ask Claude once the MCP server is configured.

## Setup

First, make sure the MCP server is configured in Claude Desktop:

```bash
cd mcp-dynamodb
./setup.sh
```

Then restart Claude Desktop.

---

## Example Conversations

### 1. Scan a Table

**You ask:**
> Can you scan the users table and show me all the items?

**Claude will:**
- Use `dynamodb_scan` tool
- Return all items from the table
- Show count and scanned count

---

### 2. Get a Specific Item

**You ask:**
> Get the user with userId "user-123" from the users table

**Claude will:**
- Use `dynamodb_get_item` tool
- Return the specific user item

---

### 3. Add a New Item

**You ask:**
> Add a new user to the users table with:
> - userId: "user-789"
> - name: "Alice Johnson"
> - email: "alice@example.com"
> - age: 28

**Claude will:**
- Use `dynamodb_put_item` tool
- Add the item with all specified attributes
- Confirm success

---

### 4. Query with Conditions

**You ask:**
> Query the users table where userId equals "user-123"

**Claude will:**
- Use `dynamodb_query` tool
- Apply key condition expression
- Return matching items

---

### 5. Update an Item

**You ask:**
> Update user "user-123" in the users table to set their age to 31

**Claude will:**
- Use `dynamodb_update_item` tool
- Apply update expression
- Return updated item

---

### 6. Delete an Item

**You ask:**
> Delete the user with userId "user-789" from the users table

**Claude will:**
- Use `dynamodb_delete_item` tool
- Delete the item
- Show the deleted item data

---

### 7. Complex Queries

**You ask:**
> Scan the users table and only show users where age is greater than 25, limit to 10 results

**Claude will:**
- Use `dynamodb_scan` tool with filter expression
- Apply age filter
- Limit results to 10

---

### 8. Batch Operations

**You ask:**
> Get users with IDs "user-123", "user-456", and "user-789" from the users table in a single request

**Claude will:**
- Use `dynamodb_batch_get` tool
- Retrieve all three items efficiently

---

## Advanced Examples

### Working with Nested Attributes

**You ask:**
> Add a user with a nested address object:
> - userId: "user-999"
> - name: "Bob Wilson"
> - address: { street: "123 Main St", city: "Seattle", zip: "98101" }

**Claude will handle:**
```json
{
  "userId": "user-999",
  "name": "Bob Wilson",
  "address": {
    "street": "123 Main St",
    "city": "Seattle",
    "zip": "98101"
  }
}
```

---

### Using Global Secondary Indexes

**You ask:**
> Query the users table using the email-index where email equals "john@example.com"

**Claude will:**
- Use `dynamodb_query` tool
- Specify the index name
- Query by email attribute

---

### Conditional Updates

**You ask:**
> Update user "user-123" to add a new attribute "status" with value "active"

**Claude will:**
- Use `dynamodb_update_item` tool
- Add new attribute with SET expression

---

### Multiple Attribute Updates

**You ask:**
> Update user "user-456" to:
> - Set age to 26
> - Set status to "premium"
> - Add lastLogin timestamp

**Claude will:**
- Create update expression for multiple attributes
- Apply all updates in single operation

---

## Real-World Use Cases

### 1. User Management System

**Scenario:** Managing user accounts

```
You: "Show me all users in the users table"
You: "Add a new user named Sarah with email sarah@example.com"
You: "Update Sarah's status to active"
You: "Delete inactive users"
```

---

### 2. Inventory Management

**Scenario:** E-commerce inventory

```
You: "Scan the products table and show items where quantity is less than 10"
You: "Update product SKU-123 to decrease quantity by 5"
You: "Add a new product with ID prod-456"
```

---

### 3. Analytics and Reporting

**Scenario:** Analyzing data

```
You: "Scan the orders table from the last week"
You: "Query orders where customerId equals cust-123"
You: "Count how many orders are in 'pending' status"
```

---

### 4. Data Migration

**Scenario:** Moving data between tables

```
You: "Scan all items from the old_users table"
You: "For each item, add it to the new_users table with additional field 'migrated': true"
```

---

## Testing with Sample Data

Create a test table and add sample data:

```bash
# Run setup script
./setup.sh

# Say yes when prompted to create test table
```

Then try these queries:

1. "Scan the users table"
2. "Get user user-123"
3. "Update user-123 age to 35"
4. "Add a new user with userId user-555"
5. "Delete user user-555"

---

## Tool Parameters Reference

### dynamodb_scan
```json
{
  "tableName": "users",
  "limit": 10,
  "filterExpression": "age > :age",
  "expressionAttributeValues": {
    ":age": 25
  }
}
```

### dynamodb_query
```json
{
  "tableName": "users",
  "keyConditionExpression": "userId = :userId",
  "expressionAttributeValues": {
    ":userId": "user-123"
  },
  "indexName": "email-index"
}
```

### dynamodb_put_item
```json
{
  "tableName": "users",
  "item": {
    "userId": "user-789",
    "name": "Alice",
    "email": "alice@example.com",
    "age": 28
  }
}
```

### dynamodb_update_item
```json
{
  "tableName": "users",
  "key": {
    "userId": "user-123"
  },
  "updateExpression": "SET age = :age, #status = :status",
  "expressionAttributeValues": {
    ":age": 31,
    ":status": "active"
  },
  "expressionAttributeNames": {
    "#status": "status"
  }
}
```

---

## Tips for Using the MCP Server

1. **Be specific** - Mention table name and keys clearly
2. **Use natural language** - Claude will construct proper DynamoDB syntax
3. **Ask for help** - "What tables are available?" or "Show me the structure"
4. **Batch operations** - Request multiple items at once for efficiency
5. **Error handling** - Claude will explain DynamoDB errors in plain English

---

## Troubleshooting

### "Table not found"
- Check table name spelling
- Verify table exists in your AWS region
- Ask: "What tables are available in DynamoDB?"

### "AccessDeniedException"
- Check AWS credentials
- Verify IAM permissions
- Run: `aws dynamodb list-tables` to test

### "ValidationException"
- Check attribute types match table schema
- Verify key attributes are included
- Ask Claude to explain the error

---

## Next Steps

- Create your own tables
- Query your real data
- Integrate with your applications
- Build automated workflows

Ask Claude: "Help me design a DynamoDB schema for [your use case]"
