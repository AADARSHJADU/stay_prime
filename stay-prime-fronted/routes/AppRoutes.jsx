import React from "react";
import { Routes, Route, Navigate } from "react-router-dom";
import { adminRoutes } from "./adminRoutes";
import { publicRoutes } from "./publicRoutes";
import { ROUTES } from "./routeConstants";

const AppRoutes = () => {
  return (
    <Routes>
      {/* Public Routes */}
      {publicRoutes.map((route, index) => (
        <Route key={index} path={route.path} element={route.element}>
          {route.children && route.children.map((child, childIndex) => (
            <Route
              key={childIndex}
              path={child.path}
              element={child.element}
              index={child.index}
            />
          ))}
        </Route>
      ))}

      {/* Admin Routes */}
      <Route path={adminRoutes.path} element={adminRoutes.element}>
        {adminRoutes.children.map((child, index) => (
          <Route
            key={index}
            path={child.path}
            element={child.element}
            index={child.index}
          />
        ))}
      </Route>

      <Route path="*" element={<Navigate to={ROUTES.Entry} />} />
    </Routes>
  );
};

export default AppRoutes;
