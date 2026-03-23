import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
import { DynamoService } from '../services/dynamoService';
import { successResponse, errorResponse } from '../utils/response';

const dynamoService = new DynamoService();

export async function handler(event: APIGatewayProxyEvent): Promise<APIGatewayProxyResult> {
  console.log('Delete URL request:', JSON.stringify(event, null, 2));

  try {
    // Extract short code from path
    const shortCode = event.pathParameters?.shortCode;
    if (!shortCode) {
      return errorResponse('Short code is required', 400);
    }

    // Check if URL exists
    const urlRecord = await dynamoService.getUrl(shortCode);
    if (!urlRecord) {
      return errorResponse('Short URL not found', 404);
    }

    // Delete URL
    await dynamoService.deleteUrl(shortCode);

    console.log('URL deleted successfully:', shortCode);
    return successResponse({
      message: 'Short URL deleted successfully',
      shortCode,
    });
  } catch (error: any) {
    console.error('Error deleting URL:', error);
    return errorResponse(error.message || 'Internal server error', 500);
  }
}
