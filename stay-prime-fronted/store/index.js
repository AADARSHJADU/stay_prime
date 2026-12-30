import { configureStore } from '@reduxjs/toolkit';
import authReducer from './auth/authSlice';
import appContentReducer from './appContent/appContentSlice';
import propertyAttributesReducer from "./propertyAttributes/propertyAttributesSlice";
import userManagementReducer from "./userManagement/userSlice";
import bookingsReducer from "./bookings/bookingsSlice";
import listingsReducer from "./listings/listingsSlice";
import favoritesReducer from "./favorites/favoritesSlice";

export const store = configureStore({
  reducer: {
    auth: authReducer,
    appContent: appContentReducer,
    propertyAttributes: propertyAttributesReducer,
    userManagement: userManagementReducer,
    bookings: bookingsReducer,
    listings: listingsReducer,
    favorites: favoritesReducer,
  },
});