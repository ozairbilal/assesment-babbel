export interface UrlRecord {
  shortCode: string;
  originalUrl: string;
  userId: string;
  createdAt: string;
  expiresAt?: string;
}

export interface AnalyticsRecord {
  id: string; // shortCode#timestamp
  shortCode: string;
  timestamp: string;
  ipAddress: string;
  userAgent: string;
  referer?: string;
  country?: string;
  city?: string;
}

export interface CreateUrlRequest {
  url: string;
  customCode?: string;
  expiresIn?: number; // days
}

export interface CreateUrlResponse {
  shortCode: string;
  shortUrl: string;
  originalUrl: string;
  createdAt: string;
  expiresAt?: string;
}

export interface AnalyticsResponse {
  shortCode: string;
  originalUrl: string;
  totalClicks: number;
  createdAt: string;
  recentClicks: AnalyticsRecord[];
}

export interface ApiResponse {
  statusCode: number;
  headers: { [key: string]: string };
  body: string;
}
