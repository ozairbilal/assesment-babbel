import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
import { DynamoService } from '../services/dynamoService';
import { generateShortCode } from '../utils/shortCodeGenerator';
import { isValidUrl, isValidShortCode, sanitizeInput, extractUserId } from '../utils/validator';
import { successResponse, errorResponse } from '../utils/response';
import { CreateUrlRequest, CreateUrlResponse, UrlRecord } from '../types';

const dynamoService = new DynamoService();
const BASE_URL = process.env.BASE_URL || 'https://example.com';

export async function handler(event: APIGatewayProxyEvent): Promise<APIGatewayProxyResult> {
  console.log('Create URL request:', JSON.stringify(event, null, 2));

  try {
    // Parse request body
    if (!event.body) {
      return errorResponse('Request body is required', 400);
    }

    const request: CreateUrlRequest = JSON.parse(event.body);

    // Validate URL
    if (!request.url || !isValidUrl(request.url)) {
      return errorResponse('Invalid URL provided', 400);
    }

    const originalUrl = sanitizeInput(request.url);

    // Generate or validate custom short code
    let shortCode: string;
    if (request.customCode) {
      const customCode = sanitizeInput(request.customCode);
      if (!isValidShortCode(customCode)) {
        return errorResponse(
          'Invalid custom code. Must be 4-20 characters (alphanumeric, hyphens, underscores)',
          400
        );
      }
      shortCode = customCode;
    } else {
      shortCode = generateShortCode();
    }

    // Calculate expiration if provided
    let expiresAt: string | undefined;
    if (request.expiresIn && request.expiresIn > 0) {
      const expirationDate = new Date();
      expirationDate.setDate(expirationDate.getDate() + request.expiresIn);
      expiresAt = expirationDate.toISOString();
    }

    // Extract user ID from API key (simplified)
    const apiKey = event.headers['x-api-key'] || 'anonymous';
    const userId = extractUserId(apiKey);

    // Create URL record
    const urlRecord: UrlRecord = {
      shortCode,
      originalUrl,
      userId,
      createdAt: new Date().toISOString(),
      expiresAt,
    };

    // Save to DynamoDB
    try {
      await dynamoService.createUrl(urlRecord);
    } catch (error: any) {
      if (error.message.includes('already exists')) {
        return errorResponse('Short code already in use. Try a different one.', 409);
      }
      throw error;
    }

    // Build response
    const response: CreateUrlResponse = {
      shortCode,
      shortUrl: `${BASE_URL}/${shortCode}`,
      originalUrl,
      createdAt: urlRecord.createdAt,
      expiresAt: urlRecord.expiresAt,
    };

    console.log('URL created successfully:', shortCode);
    return successResponse(response, 201);
  } catch (error: any) {
    console.error('Error creating URL:', error);
    return errorResponse(error.message || 'Internal server error', 500);
  }
}
