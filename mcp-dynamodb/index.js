#!/usr/bin/env node

/**
 * MCP Server for AWS DynamoDB
 * Provides tools for DynamoDB operations: scan, query, put, get, delete, update
 */

import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from '@modelcontextprotocol/sdk/types.js';

import { DynamoDBClient } from '@aws-sdk/client-dynamodb';
import {
  DynamoDBDocumentClient,
  ScanCommand,
  QueryCommand,
  GetCommand,
  PutCommand,
  DeleteCommand,
  UpdateCommand,
} from '@aws-sdk/lib-dynamodb';

// Initialize DynamoDB client
const dynamoClient = new DynamoDBClient({
  region: process.env.AWS_REGION || 'us-east-1',
});

const docClient = DynamoDBDocumentClient.from(dynamoClient);

// Create MCP server
const server = new Server(
  {
    name: 'mcp-dynamodb-server',
    version: '1.0.0',
  },
  {
    capabilities: {
      tools: {},
    },
  }
);

// List all available tools
server.setRequestHandler(ListToolsRequestSchema, async () => {
  return {
    tools: [
      {
        name: 'dynamodb_scan',
        description: 'Scan a DynamoDB table and return all items. Use with caution on large tables.',
        inputSchema: {
          type: 'object',
          properties: {
            tableName: {
              type: 'string',
              description: 'Name of the DynamoDB table to scan',
            },
            limit: {
              type: 'number',
              description: 'Maximum number of items to return (optional)',
            },
            filterExpression: {
              type: 'string',
              description: 'Filter expression to apply (optional)',
            },
            expressionAttributeValues: {
              type: 'object',
              description: 'Expression attribute values for filter (optional)',
            },
          },
          required: ['tableName'],
        },
      },
      {
        name: 'dynamodb_query',
        description: 'Query a DynamoDB table using key condition expression',
        inputSchema: {
          type: 'object',
          properties: {
            tableName: {
              type: 'string',
              description: 'Name of the DynamoDB table to query',
            },
            keyConditionExpression: {
              type: 'string',
              description: 'Key condition expression (e.g., "userId = :userId")',
            },
            expressionAttributeValues: {
              type: 'object',
              description: 'Expression attribute values (e.g., {":userId": "123"})',
            },
            indexName: {
              type: 'string',
              description: 'Name of the index to query (optional)',
            },
            limit: {
              type: 'number',
              description: 'Maximum number of items to return (optional)',
            },
          },
          required: ['tableName', 'keyConditionExpression', 'expressionAttributeValues'],
        },
      },
      {
        name: 'dynamodb_get_item',
        description: 'Get a single item from DynamoDB table by primary key',
        inputSchema: {
          type: 'object',
          properties: {
            tableName: {
              type: 'string',
              description: 'Name of the DynamoDB table',
            },
            key: {
              type: 'object',
              description: 'Primary key of the item (e.g., {"userId": "123"})',
            },
          },
          required: ['tableName', 'key'],
        },
      },
      {
        name: 'dynamodb_put_item',
        description: 'Add or replace an item in DynamoDB table',
        inputSchema: {
          type: 'object',
          properties: {
            tableName: {
              type: 'string',
              description: 'Name of the DynamoDB table',
            },
            item: {
              type: 'object',
              description: 'Item to add (must include primary key)',
            },
          },
          required: ['tableName', 'item'],
        },
      },
      {
        name: 'dynamodb_delete_item',
        description: 'Delete an item from DynamoDB table',
        inputSchema: {
          type: 'object',
          properties: {
            tableName: {
              type: 'string',
              description: 'Name of the DynamoDB table',
            },
            key: {
              type: 'object',
              description: 'Primary key of the item to delete',
            },
          },
          required: ['tableName', 'key'],
        },
      },
      {
        name: 'dynamodb_update_item',
        description: 'Update an existing item in DynamoDB table',
        inputSchema: {
          type: 'object',
          properties: {
            tableName: {
              type: 'string',
              description: 'Name of the DynamoDB table',
            },
            key: {
              type: 'object',
              description: 'Primary key of the item to update',
            },
            updateExpression: {
              type: 'string',
              description: 'Update expression (e.g., "SET age = :age, #n = :name")',
            },
            expressionAttributeValues: {
              type: 'object',
              description: 'Expression attribute values (e.g., {":age": 30, ":name": "John"})',
            },
            expressionAttributeNames: {
              type: 'object',
              description: 'Expression attribute names for reserved words (optional)',
            },
          },
          required: ['tableName', 'key', 'updateExpression', 'expressionAttributeValues'],
        },
      },
      {
        name: 'dynamodb_batch_get',
        description: 'Get multiple items from DynamoDB table in a single request',
        inputSchema: {
          type: 'object',
          properties: {
            tableName: {
              type: 'string',
              description: 'Name of the DynamoDB table',
            },
            keys: {
              type: 'array',
              description: 'Array of primary keys to retrieve',
              items: {
                type: 'object',
              },
            },
          },
          required: ['tableName', 'keys'],
        },
      },
    ],
  };
});

// Handle tool execution
server.setRequestHandler(CallToolRequestSchema, async (request) => {
  const { name, arguments: args } = request.params;

  try {
    switch (name) {
      case 'dynamodb_scan': {
        const params = {
          TableName: args.tableName,
          ...(args.limit && { Limit: args.limit }),
          ...(args.filterExpression && { FilterExpression: args.filterExpression }),
          ...(args.expressionAttributeValues && {
            ExpressionAttributeValues: args.expressionAttributeValues,
          }),
        };

        const command = new ScanCommand(params);
        const result = await docClient.send(command);

        return {
          content: [
            {
              type: 'text',
              text: JSON.stringify(
                {
                  items: result.Items,
                  count: result.Count,
                  scannedCount: result.ScannedCount,
                },
                null,
                2
              ),
            },
          ],
        };
      }

      case 'dynamodb_query': {
        const params = {
          TableName: args.tableName,
          KeyConditionExpression: args.keyConditionExpression,
          ExpressionAttributeValues: args.expressionAttributeValues,
          ...(args.indexName && { IndexName: args.indexName }),
          ...(args.limit && { Limit: args.limit }),
        };

        const command = new QueryCommand(params);
        const result = await docClient.send(command);

        return {
          content: [
            {
              type: 'text',
              text: JSON.stringify(
                {
                  items: result.Items,
                  count: result.Count,
                  scannedCount: result.ScannedCount,
                },
                null,
                2
              ),
            },
          ],
        };
      }

      case 'dynamodb_get_item': {
        const params = {
          TableName: args.tableName,
          Key: args.key,
        };

        const command = new GetCommand(params);
        const result = await docClient.send(command);

        return {
          content: [
            {
              type: 'text',
              text: JSON.stringify(
                {
                  item: result.Item || null,
                  found: !!result.Item,
                },
                null,
                2
              ),
            },
          ],
        };
      }

      case 'dynamodb_put_item': {
        const params = {
          TableName: args.tableName,
          Item: args.item,
        };

        const command = new PutCommand(params);
        await docClient.send(command);

        return {
          content: [
            {
              type: 'text',
              text: JSON.stringify(
                {
                  success: true,
                  message: 'Item added successfully',
                  item: args.item,
                },
                null,
                2
              ),
            },
          ],
        };
      }

      case 'dynamodb_delete_item': {
        const params = {
          TableName: args.tableName,
          Key: args.key,
          ReturnValues: 'ALL_OLD',
        };

        const command = new DeleteCommand(params);
        const result = await docClient.send(command);

        return {
          content: [
            {
              type: 'text',
              text: JSON.stringify(
                {
                  success: true,
                  message: 'Item deleted successfully',
                  deletedItem: result.Attributes || null,
                },
                null,
                2
              ),
            },
          ],
        };
      }

      case 'dynamodb_update_item': {
        const params = {
          TableName: args.tableName,
          Key: args.key,
          UpdateExpression: args.updateExpression,
          ExpressionAttributeValues: args.expressionAttributeValues,
          ...(args.expressionAttributeNames && {
            ExpressionAttributeNames: args.expressionAttributeNames,
          }),
          ReturnValues: 'ALL_NEW',
        };

        const command = new UpdateCommand(params);
        const result = await docClient.send(command);

        return {
          content: [
            {
              type: 'text',
              text: JSON.stringify(
                {
                  success: true,
                  message: 'Item updated successfully',
                  updatedItem: result.Attributes,
                },
                null,
                2
              ),
            },
          ],
        };
      }

      case 'dynamodb_batch_get': {
        const params = {
          RequestItems: {
            [args.tableName]: {
              Keys: args.keys,
            },
          },
        };

        const { BatchGetCommand } = await import('@aws-sdk/lib-dynamodb');
        const command = new BatchGetCommand(params);
        const result = await docClient.send(command);

        return {
          content: [
            {
              type: 'text',
              text: JSON.stringify(
                {
                  items: result.Responses?.[args.tableName] || [],
                  count: result.Responses?.[args.tableName]?.length || 0,
                },
                null,
                2
              ),
            },
          ],
        };
      }

      default:
        throw new Error(`Unknown tool: ${name}`);
    }
  } catch (error) {
    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify(
            {
              error: true,
              message: error.message,
              code: error.name,
            },
            null,
            2
          ),
        },
      ],
      isError: true,
    };
  }
});

// Start the server
async function main() {
  const transport = new StdioServerTransport();
  await server.connect(transport);
  console.error('DynamoDB MCP server running on stdio');
}

main().catch((error) => {
  console.error('Server error:', error);
  process.exit(1);
});
