import { createAsyncThunk } from "@reduxjs/toolkit";
import userService from "../../api/services/userService";

const getErrorMessage = (error, defaultMessage) => {
  return error.response?.data?.message || error.message || defaultMessage;
};

export const fetchUsers = createAsyncThunk(
  "userManagement/fetchUsers",
  async ({ page = 1, limit = 10, search = '', role = 'All', status = 'All' } = {}, { rejectWithValue }) => {
    try {
      const response = await userService.getAll(page, limit, search, role, status);
      return response.data; // Assuming response.data contains { items, pagination } or { count, rows }
    } catch (error) {
      return rejectWithValue(getErrorMessage(error, "Failed to fetch users"));
    }
  }
);

export const createUser = createAsyncThunk(
  "userManagement/createUser",
  async (userData, { rejectWithValue }) => {
    try {
      const response = await userService.create(userData);
      return response.data;
    } catch (error) {
      return rejectWithValue(getErrorMessage(error, "Failed to create user"));
    }
  }
);

export const updateUser = createAsyncThunk(
  "userManagement/updateUser",
  async ({ id, data }, { rejectWithValue }) => {
    try {
      const response = await userService.update(id, data);
      return response.data;
    } catch (error) {
      return rejectWithValue(getErrorMessage(error, "Failed to update user"));
    }
  }
);

export const deleteUser = createAsyncThunk(
  "userManagement/deleteUser",
  async (id, { rejectWithValue }) => {
    try {
      await userService.delete(id);
      return id;
    } catch (error) {
      return rejectWithValue(getErrorMessage(error, "Failed to delete user"));
    }
  }
);
