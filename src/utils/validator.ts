export function isValidUrl(url: string): boolean {
  try {
    const urlObj = new URL(url);
    return urlObj.protocol === 'http:' || urlObj.protocol === 'https:';
  } catch {
    return false;
  }
}

export function isValidShortCode(code: string): boolean {
  // Allow alphanumeric characters, hyphens, and underscores
  const pattern = /^[a-zA-Z0-9_-]{4,20}$/;
  return pattern.test(code);
}

export function sanitizeInput(input: string): string {
  // Remove potentially dangerous characters
  return input.trim().replace(/[<>'"]/g, '');
}

export function extractUserId(apiKey: string): string {
  // In a real implementation, this would look up the user from the API key
  // For this demo, we'll just hash the key
  return `user_${apiKey.substring(0, 8)}`;
}
