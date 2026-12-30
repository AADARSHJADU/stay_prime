import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { toast } from 'react-hot-toast';
import adminListingService from '../../api/services/adminListingService';

export const useGetAdminListings = (params) => {
    return useQuery({
        queryKey: ['admin-listings', params],
        queryFn: () => adminListingService.getListings(params),
        keepPreviousData: true,
        staleTime: 5 * 60 * 1000 // 5 minutes
    });
};

export const useCreateAdminListing = () => {
    const queryClient = useQueryClient();
    return useMutation({
        mutationFn: (formData) => adminListingService.createListing(formData),
        onSuccess: (data) => {
            toast.success(data?.message || 'Listing created successfully');
            queryClient.invalidateQueries({ queryKey: ['admin-listings'] });
            queryClient.invalidateQueries({ queryKey: ['admin-listing-stats'] });
            queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
        },
        onError: (error) => {
            toast.error(error?.response?.data?.message || 'Failed to create listing');
        }
    });
};

export const useGetAdminListingStats = (purpose) => {
    return useQuery({
        queryKey: ['admin-listing-stats', purpose],
        queryFn: () => adminListingService.getListingStats(purpose),
        staleTime: 5 * 60 * 1000 // 5 minutes
    });
};

export const useGetAdminListingDetails = (id) => {
    return useQuery({
        queryKey: ['admin-listing-details', id],
        queryFn: () => adminListingService.getListingDetails(id),
        enabled: !!id,
        staleTime: 5 * 60 * 1000 // 5 minutes
    });
};

export const useToggleFeaturedListing = () => {
    const queryClient = useQueryClient();
    return useMutation({
        mutationFn: (id) => adminListingService.toggleFeatured(id),
        onSuccess: (data) => {
            toast.success(data?.message || 'Featured status updated');
            queryClient.invalidateQueries({ queryKey: ['admin-listings'] });
            queryClient.invalidateQueries({ queryKey: ['admin-listing-stats'] });
            queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
        },
        onError: (error) => {
            toast.error(error?.response?.data?.message || 'Failed to update featured status');
        }
    });
};

export const useToggleTrendingListing = () => {
    const queryClient = useQueryClient();
    return useMutation({
        mutationFn: (id) => adminListingService.toggleTrending(id),
        onSuccess: (data) => {
            toast.success(data?.message || 'Trending status updated');
            queryClient.invalidateQueries({ queryKey: ['admin-listings'] });
            queryClient.invalidateQueries({ queryKey: ['admin-listing-stats'] });
            queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
        },
        onError: (error) => {
            toast.error(error?.response?.data?.message || 'Failed to update trending status');
        }
    });
};

export const useApproveListing = () => {
    const queryClient = useQueryClient();
    return useMutation({
        mutationFn: (id) => adminListingService.approveListing(id),
        onSuccess: (data) => {
            toast.success(data?.message || 'Listing approved successfully');
            queryClient.invalidateQueries({ queryKey: ['admin-listings'] });
            queryClient.invalidateQueries({ queryKey: ['admin-listing-stats'] });
            queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
        },
        onError: (error) => {
            toast.error(error?.response?.data?.message || 'Failed to approve listing');
        }
    });
};

export const useRejectListing = () => {
    const queryClient = useQueryClient();
    return useMutation({
        mutationFn: ({ id, reason }) => adminListingService.rejectListing({ id, reason }),
        onSuccess: (data) => {
            toast.success(data?.message || 'Listing rejected successfully');
            queryClient.invalidateQueries({ queryKey: ['admin-listings'] });
            queryClient.invalidateQueries({ queryKey: ['admin-listing-stats'] });
            queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
        },
        onError: (error) => {
            toast.error(error?.response?.data?.message || 'Failed to reject listing');
        }
    });
};

export const useDeleteListing = () => {
    const queryClient = useQueryClient();
    return useMutation({
        mutationFn: (id) => adminListingService.deleteListing(id),
        onSuccess: (data) => {
            toast.success(data?.message || 'Listing deleted successfully');
            queryClient.invalidateQueries({ queryKey: ['admin-listings'] });
            queryClient.invalidateQueries({ queryKey: ['admin-listing-stats'] });
            queryClient.invalidateQueries({ queryKey: ['recent-activities'] });
        },
        onError: (error) => {
            toast.error(error?.response?.data?.message || 'Failed to delete listing');
        }
    });
};
