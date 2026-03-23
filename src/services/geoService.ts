// Simple IP to location service
// In production, use a service like MaxMind GeoIP2 or AWS Location Service

export interface GeoLocation {
  country?: string;
  city?: string;
}

export class GeoService {
  async getLocation(ipAddress: string): Promise<GeoLocation> {
    // For demo purposes, return mock data
    // In production, integrate with a real geo-IP service
    
    // Example integration with ipapi.co (free tier):
    // const response = await fetch(`https://ipapi.co/${ipAddress}/json/`);
    // const data = await response.json();
    // return { country: data.country_name, city: data.city };

    // Mock implementation
    if (ipAddress.startsWith('192.168') || ipAddress === '127.0.0.1') {
      return { country: 'Local', city: 'Local' };
    }

    return {
      country: 'Unknown',
      city: 'Unknown',
    };
  }

  extractIpAddress(headers: { [key: string]: string | undefined }): string {
    // Check common headers for real IP (in case of proxy/load balancer)
    return (
      headers['x-forwarded-for']?.split(',')[0].trim() ||
      headers['x-real-ip'] ||
      headers['cf-connecting-ip'] || // Cloudflare
      'unknown'
    );
  }
}
