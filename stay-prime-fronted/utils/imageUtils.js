import config from '../config/env';
import dummyPic from '../assets/images/dummy-pic.png';

/**
 * Robust utility to resolve image URLs from backend database or external sources.
 * Handles Windows paths (\), relative upload paths, double slashes, outdated domain URLs, and missing image fallbacks.
 */
export const getImageUrl = (imageInput, fallback = dummyPic) => {
  if (!imageInput) return fallback;

  let imagePath = imageInput;

  // Handle Array of images
  if (Array.isArray(imagePath)) {
    if (imagePath.length === 0) return fallback;
    imagePath = imagePath[0];
  }

  // Handle Image Object { imageUrl, url, path, src }
  if (typeof imagePath === 'object' && imagePath !== null) {
    imagePath = imagePath.imageUrl || imagePath.url || imagePath.path || imagePath.src || '';
  }

  if (!imagePath || typeof imagePath !== 'string') return fallback;

  // Normalize Windows backslashes to forward slashes
  let cleanPath = imagePath.trim().replace(/\\/g, '/');

  // Base Uploads URL from env config
  const baseUrl = (config.uploadsUrl || 'http://localhost:7000/uploads').replace(/\/+$/, '');

  // Handle full HTTP / HTTPS URLs
  if (cleanPath.startsWith('http://') || cleanPath.startsWith('https://')) {
    // If it points to an uploads path, rewrite host to current config.uploadsUrl
    if (cleanPath.includes('/uploads/')) {
      const relativePart = cleanPath.substring(cleanPath.indexOf('/uploads/') + 9);
      return `${baseUrl}/${relativePart.replace(/^\/+/, '')}`;
    }
    return cleanPath;
  }

  // Handle paths containing 'uploads/'
  if (cleanPath.includes('uploads/')) {
    const relativePart = cleanPath.substring(cleanPath.indexOf('uploads/') + 8);
    return `${baseUrl}/${relativePart.replace(/^\/+/, '')}`;
  }

  // Relative path fallback
  return `${baseUrl}/${cleanPath.replace(/^\/+/, '')}`;
};

export default getImageUrl;
