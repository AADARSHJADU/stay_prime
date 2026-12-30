import { createSlice } from "@reduxjs/toolkit";
import { fetchUsers, createUser, updateUser, deleteUser } from "./userThunk";

const initialState = {
  users: [],
  pagination: {
    totalItems: 0,
    totalPages: 1,
    currentPage: 1,
    itemsPerPage: 10,
  },
  loading: false,
  error: null,
};

const userSlice = createSlice({
  name: "userManagement",
  initialState,
  reducers: {
    clearError: (state) => {
      state.error = null;
    },
  },
  extraReducers: (builder) => {
    const handlePending = (state) => {
      state.loading = true;
      state.error = null;
    };
    
    const handleRejected = (state, action) => {
      state.loading = false;
      state.error = action.payload || "An error occurred";
    };

    builder
      // Fetch Users
      .addCase(fetchUsers.pending, handlePending)
      .addCase(fetchUsers.fulfilled, (state, action) => {
        state.loading = false;
        // The API returns { data: { items: [], pagination: {} }, message: "...", status: 200 }
        // We unpack action.payload.data (which is response.data from axios if unwrapped properly)
        // Wait, axios returns { data: { data: { items: ... } } }
        // Our API standard: response.data.data contains the actual payload
        const payloadData = action.payload?.data || action.payload || {};
        state.users = payloadData.items || [];
        if (payloadData.pagination) {
          state.pagination = payloadData.pagination;
        }
      })
      .addCase(fetchUsers.rejected, handleRejected)

      // Create User
      .addCase(createUser.pending, handlePending)
      .addCase(createUser.fulfilled, (state) => {
        state.loading = false;
        // Don't append manually to avoid messing up pagination, just let the component refetch
      })
      .addCase(createUser.rejected, handleRejected)

      // Update User
      .addCase(updateUser.pending, handlePending)
      .addCase(updateUser.fulfilled, (state) => {
        state.loading = false;
      })
      .addCase(updateUser.rejected, handleRejected)

      // Delete User
      .addCase(deleteUser.pending, handlePending)
      .addCase(deleteUser.fulfilled, (state) => {
        state.loading = false;
      })
      .addCase(deleteUser.rejected, handleRejected);
  },
});

export const { clearError } = userSlice.actions;
export default userSlice.reducer;
