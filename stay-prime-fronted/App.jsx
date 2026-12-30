import React, { useEffect } from "react";
import { Toaster } from "react-hot-toast";
import { useDispatch } from "react-redux";
import Cookies from "js-cookie";
import AppRoutes from "./routes/AppRoutes";
import { loadUser } from "./store/auth/authThunk";

const App = () => {
  const dispatch = useDispatch();

  useEffect(() => {
    const token = Cookies.get("token");
    if (token) {
      dispatch(loadUser());
    }
  }, [dispatch]);

  return (
    <>
      <Toaster
        position="top-right"
        reverseOrder={false}
        containerStyle={{ zIndex: 999999 }}
      />
      <AppRoutes />
    </>
  );
};

export default App;
