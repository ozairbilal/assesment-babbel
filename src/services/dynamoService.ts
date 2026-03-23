import { DynamoDB } from 'aws-sdk';
import { UrlRecord, AnalyticsRecord } from '../types';

const dynamodb = new DynamoDB.DocumentClient();

const URLS_TABLE = process.env.URLS_TABLE_NAME || 'url-shortener-urls';
const ANALYTICS_TABLE = process.env.ANALYTICS_TABLE_NAME || 'url-shortener-analytics';

export class DynamoService {
  async createUrl(record: UrlRecord): Promise<void> {
    const params = {
      TableName: URLS_TABLE,
      Item: record,
      ConditionExpression: 'attribute_not_exists(shortCode)',
    };

    try {
      await dynamodb.put(params).promise();
    } catch (error: any) {
      if (error.code === 'ConditionalCheckFailedException') {
        throw new Error('Short code already exists');
      }
      throw error;
    }
  }

  async getUrl(shortCode: string): Promise<UrlRecord | null> {
    const params = {
      TableName: URLS_TABLE,
      Key: { shortCode },
    };

    const result = await dynamodb.get(params).promise();
    return result.Item as UrlRecord | null;
  }

  async deleteUrl(shortCode: string): Promise<void> {
    const params = {
      TableName: URLS_TABLE,
      Key: { shortCode },
    };

    await dynamodb.delete(params).promise();
  }

  async recordAnalytics(record: AnalyticsRecord): Promise<void> {
    const params = {
      TableName: ANALYTICS_TABLE,
      Item: record,
    };

    // Fire-and-forget for better performance
    dynamodb.put(params).promise().catch((error) => {
      console.error('Failed to record analytics:', error);
    });
  }

  async getAnalytics(shortCode: string, limit: number = 100): Promise<AnalyticsRecord[]> {
    const params = {
      TableName: ANALYTICS_TABLE,
      IndexName: 'shortCode-timestamp-index',
      KeyConditionExpression: 'shortCode = :shortCode',
      ExpressionAttributeValues: {
        ':shortCode': shortCode,
      },
      ScanIndexForward: false, // Most recent first
      Limit: limit,
    };

    const result = await dynamodb.query(params).promise();
    return result.Items as AnalyticsRecord[];
  }

  async getClickCount(shortCode: string): Promise<number> {
    const params = {
      TableName: ANALYTICS_TABLE,
      IndexName: 'shortCode-timestamp-index',
      KeyConditionExpression: 'shortCode = :shortCode',
      ExpressionAttributeValues: {
        ':shortCode': shortCode,
      },
      Select: 'COUNT',
    };

    const result = await dynamodb.query(params).promise();
    return result.Count || 0;
  }
}
