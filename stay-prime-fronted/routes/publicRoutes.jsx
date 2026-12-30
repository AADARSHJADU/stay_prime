import React, { lazy, Suspense } from "react";
import { Navigate, useLocation } from "react-router-dom";
import { ROUTES } from "./routeConstants";
import ProtectedRoute from "./ProtectedRoute";
import images from "../constants/images";

import MainLayout from "../pages/website/layout/mainLayout";
import Home from "../pages/website/Home";

// Lazy loading website & auth components
const ContactUs = lazy(() => import("../pages/website/ContactUs"));
const Faq = lazy(() => import("../pages/website/Faq"));
const Browse = lazy(() => import("../pages/website/Browse"));
const Testimonials = lazy(() => import("../pages/website/Testimonials"));
const CategoryDetails = lazy(() => import("../pages/website/CategoryDetails"));
const HowsitWork = lazy(() => import("../pages/website/HowsitWork"));
const Pricing = lazy(() => import("../pages/website/Pricing"));
const PropertyDetail = lazy(() => import("../pages/website/PropertyDetail"));
const Reserve = lazy(() => import("../pages/website/Reserve"));
const BookingSuccess = lazy(() => import("../pages/website/BookingSuccess"));
const MyBookings = lazy(() => import("../pages/website/MyBookings"));
const ReviewProperty = lazy(() => import("../pages/website/ReviewProperty"));
const Login = lazy(() => import("../pages/website/auth/Login"));
const Signup = lazy(() => import("../pages/website/auth/Signup"));
const PrivacyPolicy = lazy(() => import("../pages/website/PrivacyPolicy"));
const TermsConditions = lazy(() => import("../pages/website/TermsConditions"));
const AllPlans = lazy(() => import("../pages/website/AllPlans"));
const LandlordOnboarding = lazy(() => import("../pages/website/LandlordOnboarding"));
const OnboardingSuccess = lazy(() => import("../pages/website/OnboardingSuccess"));
const MyProfile = lazy(() => import("../pages/website/MyProfile"));
const MyPlans = lazy(() => import("../pages/website/MyPlans"));
const MyFavorites = lazy(() => import("../pages/website/MyFavorites"));
const MyConversations = lazy(() => import("../pages/website/MyConversations"));
const MyListings = lazy(() => import("../pages/website/MyListings"));
const MyNotifications = lazy(() => import("../pages/website/MyNotifications"));
const LandlordPropertyDetail = lazy(() => import("../pages/website/LandlordPropertyDetail"));
const LandlordListingForm = lazy(() => import("../pages/website/LandlordListingForm"));
const AllFeaturedProperties = lazy(() => import("../pages/website/AllFeaturedProperties"));
const AllTrendingProperties = lazy(() => import("../pages/website/AllTrendingProperties"));
const AllCategories = lazy(() => import("../pages/website/AllCategories"));
const AllPropertyTypes = lazy(() => import("../pages/website/AllPropertyTypes"));
const AllAmenities = lazy(() => import("../pages/website/AllAmenities"));
const SearchPage = lazy(() => import("../pages/website/SearchPage"));
const BuyPage = lazy(() => import("../pages/website/BuyPage"));
const SalePropertyDetail = lazy(() => import("../pages/website/SalePropertyDetail"));
const SaleListingForm = lazy(() => import("../pages/website/SaleListingForm"));

// Auth pages
const AdminLogin = lazy(() => import("../pages/admin/auth/Login"));
const ForgotPassword = lazy(() => import("../pages/admin/auth/ForgotPassword"));

// Full screen website loader on initial website load
const FullPageWebsiteLoader = () => (
  <div className="flex h-screen w-screen flex-col items-center justify-center bg-white text-slate-800 relative overflow-hidden">
    <div className="relative z-10 flex flex-col items-center gap-4">
      <div className="relative flex items-center justify-center">
        <div className="h-16 w-16 rounded-full border-4 border-blue-600/20 border-t-blue-600 animate-spin"></div>
        <div className="absolute inset-0 flex items-center justify-center">
          <img src={images.logo} alt="StayPrime Logo" className="h-8 w-8 object-contain animate-pulse" />
        </div>
      </div>
      <div className="flex flex-col items-center gap-1">
        <span className="text-base font-bold tracking-wide text-slate-900">StayPrime</span>
        <span className="text-xs text-blue-600 font-semibold tracking-wider">Loading...</span>
      </div>
    </div>
  </div>
);

const LegacyPropertyRedirect = ({ purpose }) => {
  const location = useLocation();
  const params = new URLSearchParams(location.search);
  if (purpose === 'sale') params.set('purpose', 'sale');
  else params.delete('purpose');
  const query = params.toString();
  return <Navigate to={`${ROUTES.Browse}${query ? `?${query}` : ''}${location.hash}`} replace />;
};

export const publicRoutes = [
  {
    element: (
      <Suspense fallback={<FullPageWebsiteLoader />}>
        <MainLayout />
      </Suspense>
    ),
    children: [
      { name: "LegacyBuy", path: "/buy", element: <LegacyPropertyRedirect purpose="sale" /> },
      { name: "SalePropertyDetail", path: ROUTES.SalePropertyDetail, element: <SalePropertyDetail /> },
      { name: "LandlordAddSale", path: ROUTES.LandlordAddSale, element: <ProtectedRoute allowedRoles={["landlord"]}><SaleListingForm /></ProtectedRoute> },
      { name: "LandlordEditSale", path: ROUTES.LandlordEditSale, element: <ProtectedRoute allowedRoles={["landlord"]}><SaleListingForm /></ProtectedRoute> },
      {
        name: "Home",
        path: ROUTES.Entry,
        element: <Home />,
      },
      {
        name: "Search",
        path: ROUTES.Search,
        element: <SearchPage />,
      },
      {
        name: "Browse",
        path: ROUTES.Browse,
        element: <BuyPage />,
      },
      { name: "LegacyRent", path: "/rent", element: <LegacyPropertyRedirect purpose="rent" /> },
      {
        name: "AllFeaturedProperties",
        path: ROUTES.AllFeaturedProperties,
        element: <AllFeaturedProperties />,
      },
      {
        name: "AllTrendingProperties",
        path: ROUTES.AllTrendingProperties,
        element: <AllTrendingProperties />,
      },
      {
        name: "AllCategories",
        path: ROUTES.AllCategories,
        element: <AllCategories />,
      },
      {
        name: "AllPropertyTypes",
        path: ROUTES.AllPropertyTypes,
        element: <AllPropertyTypes />,
      },  
      {
        name: "AllAmenities",
        path: ROUTES.AllAmenities,
        element: <AllAmenities />,
      },
      {
        name: "How It Works",
        path: ROUTES.HowItWorks,
        element: <HowsitWork />,
      },
      {
        name: "Pricing",
        path: ROUTES.Pricing,
        element: <Pricing />,
      },
      {
        name: "AllPlans",
        path: ROUTES.AllPlans,
        element: <AllPlans />,
      },
      {
        name: "Contact Us",
        path: ROUTES.ContactUs,
        element: <ContactUs />,
      },
      {
        name: "FAQ",
        path: ROUTES.Faq,
        element: <Faq />,
      },
      {
        name: "Testimonials",
        path: ROUTES.Testimonials,
        element: <Testimonials />,
      },
      {
        name: "CategoryDetails",
        path: ROUTES.CategoryDetails,
        element: <CategoryDetails />,
      },
      {
        name: "PropertyDetail",
        path: ROUTES.PropertyDetail,
        element: <PropertyDetail />,
      },
      {
        name: "Reserve",
        path: ROUTES.Reserve,
        element: <Reserve />,
      },
      {
        name: "BookingSuccess",
        path: ROUTES.BookingSuccess,
        element: <BookingSuccess />,
      },
      {
        name: "MyBookings",
        path: ROUTES.MyBookings,
        element: <MyBookings />,
      },
      {
        name: "ReviewProperty",
        path: ROUTES.ReviewProperty,
        element: <ReviewProperty />,
      },
      {
        name: "PrivacyPolicy",
        path: ROUTES.PrivacyPolicy,
        element: <PrivacyPolicy />,
      },
      {
        name: "TermsConditions",
        path: ROUTES.TermsConditions,
        element: <TermsConditions />,
      },
      {
        name: "LandlordOnboarding",
        path: ROUTES.LandlordOnboarding,
        element: (
          <ProtectedRoute allowedRoles={["landlord"]} requireFirstTime={true}>
            <LandlordOnboarding />
          </ProtectedRoute>
        ),
      },
      {
        name: "OnboardingSuccess",
        path: ROUTES.OnboardingSuccess,
        element: (
          <ProtectedRoute allowedRoles={["landlord"]}>
            <OnboardingSuccess />
          </ProtectedRoute>
        ),
      },
      {
        name: "MyProfile",
        path: ROUTES.MyProfile,
        element: (
          <ProtectedRoute allowedRoles={["landlord", "tenant"]}>
            <MyProfile />
          </ProtectedRoute>
        ),
      },
      {
        name: "MyPlans",
        path: ROUTES.MyPlans,
        element: (
          <ProtectedRoute allowedRoles={["landlord", "tenant"]}>
            <MyPlans />
          </ProtectedRoute>
        ),
      },
      {
        name: "MyFavorites",
        path: ROUTES.MyFavorites,
        element: (
          <ProtectedRoute allowedRoles={["landlord", "tenant"]}>
            <MyFavorites />
          </ProtectedRoute>
        ),
      },
      {
        name: "MyConversations",
        path: ROUTES.MyConversations,
        element: (
          <ProtectedRoute allowedRoles={["landlord", "tenant"]}>
            <MyConversations />
          </ProtectedRoute>
        ),
      },
      {
        name: "MyNotifications",
        path: ROUTES.MyNotifications,
        element: (
          <ProtectedRoute allowedRoles={["landlord", "tenant"]}>
            <MyNotifications />
          </ProtectedRoute>
        ),
      },
      {
        name: "MyListings",
        path: ROUTES.MyListings,
        element: (
          <ProtectedRoute allowedRoles={["landlord"]}>
            <MyListings />
          </ProtectedRoute>
        ),
      },
      {
        name: "LandlordPropertyDetail",
        path: ROUTES.LandlordPropertyDetail,
        element: (
          <ProtectedRoute allowedRoles={["landlord"]}>
            <LandlordPropertyDetail />
          </ProtectedRoute>
        ),
      },
      {
        name: "LandlordAddProperty",
        path: ROUTES.LandlordAddProperty,
        element: (
          <ProtectedRoute allowedRoles={["landlord"]}>
            <LandlordListingForm />
          </ProtectedRoute>
        ),
      },
      {
        name: "LandlordEditProperty",
        path: ROUTES.LandlordEditProperty,
        element: (
          <ProtectedRoute allowedRoles={["landlord"]}>
            <LandlordListingForm />
          </ProtectedRoute>
        ),
      },
      {
        name: "Login",
        path: ROUTES.Login,
        element: <Login />,
      },
      {
        name: "Signup",
        path: ROUTES.Signup,
        element: <Signup />,
      },
    ]
  },

  {
    name: "ForgotPassword",
    path: ROUTES.ForgotPassword,
    element: (
      <Suspense fallback={<FullPageWebsiteLoader />}>
        <ForgotPassword />
      </Suspense>
    ),
  },
  {
    name: "AdminLogin",
    path: ROUTES.AdminLogin,
    element: (
      <Suspense fallback={<FullPageWebsiteLoader />}>
        <AdminLogin />
      </Suspense>
    ),
  },
];
