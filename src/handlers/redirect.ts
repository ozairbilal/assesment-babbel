import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
import { DynamoService } from '../services/dynamoService';
import { GeoService } from '../services/geoService';
import { redirectResponse, errorResponse } from '../utils/response';
import { AnalyticsRecord } from '../types';

const dynamoService = new DynamoService();
const geoService = new GeoService();

export async function handler(event: APIGatewayProxyEvent): Promise<APIGatewayProxyResult> {
  console.log('Redirect request:', JSON.stringify(event, null, 2));

  try {
    // Extract short code from path
    const shortCode = event.pathParameters?.shortCode;
    if (!shortCode) {
      return errorResponse('Short code is required', 400);
    }

    // Get URL from database
    const urlRecord = await dynamoService.getUrl(shortCode);
    if (!urlRecord) {
      return errorResponse('Short URL not found', 404);
    }

    // Check if expired
    if (urlRecord.expiresAt) {
      const expirationDate = new Date(urlRecord.expiresAt);
      if (expirationDate < new Date()) {
        return errorResponse('This short URL has expired', 410);
      }
    }

    // Record analytics (async, non-blocking)
    const ipAddress = geoService.extractIpAddress(event.headers);
    const geoLocation = await geoService.getLocation(ipAddress);
    
    const analyticsRecord: AnalyticsRecord = {
      id: `${shortCode}#${new Date().toISOString()}`,
      shortCode,
      timestamp: new Date().toISOString(),
      ipAddress,
      userAgent: event.headers['User-Agent'] || 'Unknown',
      referer: event.headers['Referer'] || event.headers['referer'],
      country: geoLocation.country,
      city: geoLocation.city,
    };

    // Fire-and-forget analytics recording
    dynamoService.recordAnalytics(analyticsRecord);

    console.log('Redirecting:', shortCode, '->', urlRecord.originalUrl);
    return redirectResponse(urlRecord.originalUrl);
  } catch (error: any) {
    console.error('Error processing redirect:', error);
    return errorResponse(error.message || 'Internal server error', 500);
  }
}
