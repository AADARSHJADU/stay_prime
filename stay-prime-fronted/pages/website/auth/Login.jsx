import React, { useState } from "react";
import { useNavigate, Link } from "react-router-dom";
import images from "../../../constants/images";
import { ROUTES } from "../../../routes/routeConstants";
import { Mail, Lock, Eye, EyeOff, ArrowRight } from "../../../constants/icons";
import toast from "react-hot-toast";
import useAuth from "../../../hooks/useAuth";
import Button from "../../../components/common/Button";
import Input from "../../../components/common/Input";
import { MESSAGES } from "../../../constants/messages";

const Login = () => {
  const { login, logout } = useAuth();
  const navigate = useNavigate();
  const [loading, setLoading] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const [role, setRole] = useState("tenant"); // "tenant" | "landlord"
  const [formData, setFormData] = useState({
    email: "",
    password: "",
  });
  const [isSubmitted, setIsSubmitted] = useState(false);
  const [errors, setErrors] = useState({});

  const validateField = (name, value) => {
    let errorMsg = "";
    if (!value || !value.trim()) {
      errorMsg = `${name.charAt(0).toUpperCase() + name.slice(1)} is required`;
    } else if (name === "email" && !/\S+@\S+\.\S+/.test(value)) {
      errorMsg = "Please enter a valid email address";
    }
    return errorMsg;
  };

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({ ...formData, [name]: value });

    if (isSubmitted) {
      const fieldError = validateField(name, value);
      setErrors((prevErrors) => ({
        ...prevErrors,
        [name]: fieldError,
      }));
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setIsSubmitted(true);
    const newErrors = {};

    Object.keys(formData).forEach((key) => {
      const err = validateField(key, formData[key]);
      if (err) newErrors[key] = err;
    });

    if (Object.keys(newErrors).length > 0) {
      setErrors(newErrors);
      return;
    }

    setLoading(true);
    try {
      const resultAction = await login({ credentials: formData, showToast: false });
      if (resultAction?.payload?.data) {
        const userRole = resultAction.payload.data.user?.role;
        
        // Ensure user logged in with matching role or allow normal authentication
        if (role === "landlord" && userRole !== "landlord" && userRole !== "admin") {
          toast.error("Account is registered as a Tenant. Please switch to Tenant login.");
          logout({ showToast: false });
          return;
        }

        if (role === "tenant" && userRole === "landlord") {
          toast.error("Account is registered as a Landlord. Please switch to Landlord login.");
          logout({ showToast: false });
          return;
        }

        toast.success(MESSAGES.AUTH.LOGIN_SUCCESS);
        const userObj = resultAction.payload.data.user;
        if (userRole === "admin") {
          navigate(ROUTES.AdminDashboard);
        } else if (userRole === "landlord" && (userObj?.isFirstTime !== false || userObj?.isVerified === "rejected")) {
          navigate(ROUTES.LandlordOnboarding);
        } else {
          navigate(ROUTES.Entry);
        }
      }
    } catch (error) {
      console.error("Login Error:", error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-slate-50 flex items-center justify-center relative overflow-hidden px-4 py-8 sm:py-12 font-['Inter',sans-serif] [&_label]:block [&_label]:normal-case [&_label]:tracking-normal [&_label]:text-sm [&_label]:font-medium">
      {/* Background Decor */}
      <div className="absolute top-0 left-0 w-full h-full overflow-hidden pointer-events-none z-0">
        <div className="absolute -top-[20%] -left-[10%] w-[50%] h-[50%] rounded-full bg-blue-200/50 blur-[120px]"></div>
        <div className="absolute bottom-[10%] -right-[10%] w-[40%] h-[40%] rounded-full bg-indigo-200/50 blur-[100px]"></div>
        <div className="absolute top-[40%] left-[20%] w-[30%] h-[30%] rounded-full bg-blue-100/50 blur-[80px]"></div>
      </div>

      <div className="w-full max-w-md relative z-10">
        <div className="bg-white/80 backdrop-blur-xl border border-slate-200 rounded-3xl p-6 sm:p-10 shadow-[0_8px_40px_-12px_rgba(0,0,0,0.1)]">
          
          <div className="flex flex-col items-center text-center mb-6">
            <div className="p-3 bg-slate-50 rounded-2xl border border-slate-100 mb-4 shadow-sm">
              <img src={images.logo} alt="StayPrime Logo" className="h-10 w-10 object-contain" />
            </div>
            <h1 className="text-2xl sm:text-3xl font-semibold text-slate-900 mb-2 tracking-tight">Welcome Back</h1>
            <p className="text-sm text-slate-500">Log in to your StayPrime account</p>
          </div>

          {/* Role Switcher (Tenant / Landlord) */}
          <div className="bg-slate-100 p-1.5 rounded-2xl grid grid-cols-2 gap-2 mb-6 border border-slate-200">
            <button
              type="button"
              onClick={() => setRole("tenant")}
              className={`w-full py-2.5 rounded-xl text-sm font-semibold transition-all duration-200 ${
                role === "tenant"
                  ? "bg-primary text-white shadow-sm"
                  : "text-slate-500 hover:text-slate-800"
              }`}
            >
              As Tenant
            </button>
            <button
              type="button"
              onClick={() => setRole("landlord")}
              className={`w-full py-2.5 rounded-xl text-sm font-semibold transition-all duration-200 ${
                role === "landlord"
                  ? "bg-primary text-white shadow-sm"
                  : "text-slate-500 hover:text-slate-800"
              }`}
            >
              As Landlord
            </button>
          </div>

          <form onSubmit={handleSubmit} className="space-y-5">
            <div className="space-y-1">
              <Input
                label="Email Address"
                id="email"
                name="email"
                type="email"
                value={formData.email}
                onChange={handleChange}
                placeholder={role === "landlord" ? "landlord@stayprime.net" : "tenant@stayprime.net"}
                error={errors.email}
              >
                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                  <Mail className="h-5 w-5 text-slate-400 group-focus-within:text-blue-600 transition-colors" />
                </div>
              </Input>
            </div>

            <div className="space-y-1">
              <div className="flex flex-wrap items-center justify-between gap-2 ml-1">
                <label className="text-xs font-semibold text-slate-600 uppercase tracking-wider">
                  Password
                </label>
                <button type="button" onClick={() => navigate(ROUTES.ForgotPassword)} className="text-xs font-medium text-blue-600 hover:text-blue-700 transition-colors">
                  Forgot Password?
                </button>
              </div>
              <Input
                id="password"
                name="password"
                type={showPassword ? "text" : "password"}
                value={formData.password}
                onChange={handleChange}
                placeholder="••••••••"
                error={errors.password}
              >
                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                  <Lock className="h-5 w-5 text-slate-400 group-focus-within:text-blue-600 transition-colors" />
                </div>
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute inset-y-0 right-0 pr-4 flex items-center text-slate-400 hover:text-slate-600 transition-colors"
                >
                  {showPassword ? <EyeOff className="h-5 w-5" /> : <Eye className="h-5 w-5" />}
                </button>
              </Input>
            </div>

            <Button
              type="submit"
              loading={loading}
              className="w-full relative group overflow-hidden rounded-xl bg-primary hover:opacity-90 text-white font-semibold py-3.5 px-4 transition-all duration-300 mt-2 shadow-[0_4px_14px_0_rgba(37,99,235,0.39)]"
              rightIcon={<ArrowRight className="h-4 w-4 group-hover:translate-x-1 transition-transform" />}
            >
              Sign In as {role === "landlord" ? "Landlord" : "Tenant"}
            </Button>
          </form>

          <div className="mt-6 text-center text-sm text-slate-600">
            Don't have an account?{" "}
            <Link to={ROUTES.Signup} className="font-semibold text-blue-600 hover:text-blue-700 transition-colors">
              Sign Up
            </Link>
          </div>

        </div>
        
        <p className="text-center text-slate-500 text-xs mt-6">
          © {new Date().getFullYear()} StayPrime. All rights reserved.
        </p>
      </div>
    </div>
  );
};

export default Login;
