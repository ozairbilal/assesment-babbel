import { ApiResponse } from '../types';

export function successResponse(data: unknown, statusCode: number = 200): ApiResponse {
  return {
    statusCode,
    headers: {
      'Content-Type': 'application/json',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Credentials': 'true',
    },
    body: JSON.stringify(data),
  };
}

export function errorResponse(message: string, statusCode: number = 500): ApiResponse {
  return {
    statusCode,
    headers: {
      'Content-Type': 'application/json',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Credentials': 'true',
    },
    body: JSON.stringify({
      error: message,
    }),
  };
}

export function redirectResponse(url: string): ApiResponse {
  return {
    statusCode: 301,
    headers: {
      Location: url,
      'Cache-Control': 'no-cache, no-store, must-revalidate',
    },
    body: '',
  };
}
