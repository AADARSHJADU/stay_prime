import { useEffect } from 'react';
import { useDispatch, useSelector } from 'react-redux';
import {
  getPublicAmenities,
  getPublicPropertyTypes,
  getPublicListingTypes,
  getPublicBusinessTypes
} from '../store/propertyAttributes/propertyAttributesThunk';

export const usePublicPropertyAttributesData = () => {
  const dispatch = useDispatch();
  const {
    amenities,
    businessTypes,
    propertyTypes,
    listingTypes,
    loading,
    error
  } = useSelector((state) => state.propertyAttributes);

  useEffect(() => {
    // Fetch public attribute lists to show in search/filters on website
    dispatch(getPublicAmenities({ page: 1, limit: 100 }));
    dispatch(getPublicBusinessTypes());
    dispatch(getPublicPropertyTypes({ page: 1, limit: 100 }));
    dispatch(getPublicListingTypes({ page: 1, limit: 100 }));
  }, [dispatch]);

  return {
    amenities,
    businessTypes,
    propertyTypes,
    listingTypes,
    loading,
    error
  };
};
