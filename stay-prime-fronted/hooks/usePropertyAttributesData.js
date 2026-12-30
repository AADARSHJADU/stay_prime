import { useEffect } from 'react';
import { useDispatch, useSelector } from 'react-redux';
import {
  getAmenities,
  getBusinessTypes,
  getPropertyTypes,
  getListingTypes
} from '../store/propertyAttributes/propertyAttributesThunk';

export const usePropertyAttributesData = () => {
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
    // Always fetch all attributes with large limit to ensure we get all options for filters
    dispatch(getAmenities({ page: 1, limit: 100 }));
    dispatch(getBusinessTypes());
    dispatch(getPropertyTypes({ page: 1, limit: 100 }));
    dispatch(getListingTypes({ page: 1, limit: 100 }));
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
