// Environment variables configuration
const config = {
  apiUrl: import.meta.env.VITE_API_URL || 'https://grower-giant-afar.ngrok-free.dev/api/v1',
  uploadsUrl: import.meta.env.VITE_UPLOADS_URL || 'https://grower-giant-afar.ngrok-free.dev/uploads',
};

export default config;