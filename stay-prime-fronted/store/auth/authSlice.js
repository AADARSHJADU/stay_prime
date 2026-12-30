import { createSlice } from "@reduxjs/toolkit";
import Cookies from "js-cookie";
import { login, register, loadUser, updateProfile, logout } from "../auth/authThunk";
import toast from "react-hot-toast";
import { MESSAGES } from "../../constants/messages";

const storedToken = Cookies.get("token") || localStorage.getItem("token");
const storedUserStr = localStorage.getItem("user");

let initialUser = null;
if (storedUserStr) {
  try {
    initialUser = JSON.parse(storedUserStr);
  } catch (e) {
    initialUser = null;
  }
}

const initialState = {
  user: initialUser,
  isAuthenticated: !!(storedToken && initialUser),
  loading: false,
  error: null,
};

const authSlice = createSlice({
  name: "auth",
  initialState,
  reducers: {
    clearError: (state) => {
      state.error = null;
    },
  },

  extraReducers: (builder) => {
    builder

      // LOGIN
      .addCase(login.pending, (state) => {
        state.loading = true;
        state.error = null;
      })

      .addCase(login.fulfilled, (state, action) => {
        state.loading = false;
        state.isAuthenticated = true;
        const user = action.payload.data?.user || action.payload?.user;
        const token = action.payload.data?.token || action.payload?.token;
        state.user = user;

        if (user) {
          localStorage.setItem("user", JSON.stringify(user));
        }
        if (token) {
          Cookies.set("token", token, { expires: 7, path: "/" });
          localStorage.setItem("token", token);
        }
      })

      .addCase(login.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || MESSAGES.AUTH.LOGIN_FAILED;
      })

      // REGISTER
      .addCase(register.pending, (state) => {
        state.loading = true;
      })

      .addCase(register.fulfilled, (state, action) => {
        state.loading = false;
        state.isAuthenticated = true;
        const user = action.payload.data?.user || action.payload?.user;
        const token = action.payload.data?.token || action.payload?.token;
        state.user = user;

        if (user) {
          localStorage.setItem("user", JSON.stringify(user));
        }
        if (token) {
          Cookies.set("token", token, { expires: 7, path: "/" });
          localStorage.setItem("token", token);
        }
      })

      .addCase(register.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message;
      })

      // LOAD USER (GET /auth/me for dynamic fresh data)
      .addCase(loadUser.pending, (state) => {
        // Do NOT set loading = true to prevent blocking/unmounting UI components on refresh
      })

      .addCase(loadUser.fulfilled, (state, action) => {
        state.loading = false;
        const payload = action.payload;
        const user = payload?.data || payload?.user || payload;

        if (user && (user.id || user.email)) {
          state.user = user;
          state.isAuthenticated = true;
          localStorage.setItem("user", JSON.stringify(user));
        }
      })

      .addCase(loadUser.rejected, (state, action) => {
        state.loading = false;
        // Only clear session if server returns 401 Unauthorized or no token exists
        if (action.payload?.status === 401 || (!Cookies.get("token") && !localStorage.getItem("token"))) {
          state.isAuthenticated = false;
          state.user = null;
          Cookies.remove("token");
          Cookies.remove("user");
          localStorage.removeItem("token");
          localStorage.removeItem("user");
        }
      })

      // UPDATE PROFILE
      .addCase(updateProfile.pending, (state) => {
        state.loading = true;
      })

      .addCase(updateProfile.fulfilled, (state, action) => {
        state.loading = false;
        const user = action.payload?.data?.user || action.payload?.data;
        if (user) {
          state.user = user;
          localStorage.setItem("user", JSON.stringify(user));
          Cookies.set("user", JSON.stringify(user), { expires: 7, path: "/" });
        }
      })

      .addCase(updateProfile.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload?.message || MESSAGES.AUTH.UPDATE_FAILED;
      })

      // LOGOUT
      .addCase(logout.pending, (state) => {
        state.loading = true;
      })
      .addCase(logout.fulfilled, (state, action) => {
        state.user = null;
        state.isAuthenticated = false;
        state.loading = false;
        Cookies.remove("user");
        Cookies.remove("token");
        localStorage.removeItem("user");
        localStorage.removeItem("token");
        if (action.meta.arg?.showToast !== false) {
          toast.success(MESSAGES.AUTH.LOGOUT_SUCCESS);
        }
      })
      .addCase(logout.rejected, (state, action) => {
        state.user = null;
        state.isAuthenticated = false;
        state.loading = false;
        Cookies.remove("user");
        Cookies.remove("token");
        localStorage.removeItem("user");
        localStorage.removeItem("token");
        if (action.meta.arg?.showToast !== false) {
          toast.success(MESSAGES.AUTH.LOGOUT_GENERIC);
        }
      });
  },
});

export const { clearError } = authSlice.actions;

export default authSlice.reducer;