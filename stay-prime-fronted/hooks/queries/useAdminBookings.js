import { useQuery } from '@tanstack/react-query';
import { useDispatch } from 'react-redux';
import { getShortStayBookings, getLongStayBookings } from '../../store/bookings/bookingsThunk';

export const useGetShortStayBookings = (params) => {
    const dispatch = useDispatch();
    
    return useQuery({
        queryKey: ['admin-bookings-short', params],
        queryFn: async () => {
            const action = await dispatch(getShortStayBookings(params));
            if (getShortStayBookings.fulfilled.match(action)) {
                return action.payload?.data || action.payload || {};
            }
            throw new Error(action.payload || "Failed to fetch");
        },
        keepPreviousData: true,
        staleTime: 5 * 60 * 1000, // 5 minutes
        refetchOnWindowFocus: false,
        refetchOnMount: false,
    });
};

export const useGetLongStayBookings = (params) => {
    const dispatch = useDispatch();
    
    return useQuery({
        queryKey: ['admin-bookings-long', params],
        queryFn: async () => {
            const action = await dispatch(getLongStayBookings(params));
            if (getLongStayBookings.fulfilled.match(action)) {
                return action.payload?.data || action.payload || {};
            }
            throw new Error(action.payload || "Failed to fetch");
        },
        keepPreviousData: true,
        staleTime: 5 * 60 * 1000, // 5 minutes
        refetchOnWindowFocus: false,
        refetchOnMount: false,
    });
};
