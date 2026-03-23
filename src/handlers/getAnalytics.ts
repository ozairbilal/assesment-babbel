import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
import { DynamoService } from '../services/dynamoService';
import { successResponse, errorResponse } from '../utils/response';
import { AnalyticsResponse } from '../types';

const dynamoService = new DynamoService();

export async function handler(event: APIGatewayProxyEvent): Promise<APIGatewayProxyResult> {
  console.log('Get analytics request:', JSON.stringify(event, null, 2));

  try {
    // Extract short code from path
    const shortCode = event.pathParameters?.shortCode;
    if (!shortCode) {
      return errorResponse('Short code is required', 400);
    }

    // Get URL record
    const urlRecord = await dynamoService.getUrl(shortCode);
    if (!urlRecord) {
      return errorResponse('Short URL not found', 404);
    }

    // Get analytics data
    const limit = event.queryStringParameters?.limit
      ? parseInt(event.queryStringParameters.limit, 10)
      : 100;

    const [totalClicks, recentClicks] = await Promise.all([
      dynamoService.getClickCount(shortCode),
      dynamoService.getAnalytics(shortCode, limit),
    ]);

    // Build response
    const response: AnalyticsResponse = {
      shortCode,
      originalUrl: urlRecord.originalUrl,
      totalClicks,
      createdAt: urlRecord.createdAt,
      recentClicks,
    };

    console.log('Analytics retrieved:', shortCode, totalClicks, 'clicks');
    return successResponse(response);
  } catch (error: any) {
    console.error('Error getting analytics:', error);
    return errorResponse(error.message || 'Internal server error', 500);
  }
}
