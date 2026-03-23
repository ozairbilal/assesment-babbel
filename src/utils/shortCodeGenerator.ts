import { customAlphabet } from 'nanoid';

// Use URL-safe characters (no ambiguous characters like 0, O, I, l)
const alphabet = '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';
const nanoid = customAlphabet(alphabet, 7);

export function generateShortCode(): string {
  return nanoid();
}

export function isShortCodeAvailable(code: string, existingCodes: Set<string>): boolean {
  return !existingCodes.has(code);
}
