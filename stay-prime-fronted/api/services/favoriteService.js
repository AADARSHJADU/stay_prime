import api from './api';

const favoriteService = {
  getFavoriteIds: () => api.get('/common/favorites/ids'),

  // Toggle favorite status for a property listing
  toggleFavorite: (listingId) => {
    return api.post('/common/favorites', { listingId });
  },

  // Get user's favorite listings (paginated)
  getFavorites: (params = { page: 1, limit: 10 }) => {
    return api.get('/common/favorites', { params });
  },
};

export default favoriteService;
