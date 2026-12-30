import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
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
  const [formData, setFormData] = useState({
    email: "",
    password: "",
  });

  const handleChange = (e) => {
    setFormData({ ...formData, [e.target.name]: e.target.value });
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!formData.email || !formData.password) {
      toast.error(MESSAGES.VALIDATION.FILL_ALL_FIELDS);
      return;
    }

    setLoading(true);
    try {
      const resultAction = await login({ credentials: formData, showToast: false });
      if (resultAction?.payload?.data) {
        const userRole = resultAction.payload.data.user?.role;
        
        if (userRole !== "admin") {
          toast.error(MESSAGES.AUTH.ADMIN_ONLY);
          logout({ showToast: false });
          return;
        }

        toast.success(MESSAGES.AUTH.LOGIN_SUCCESS);
        navigate(ROUTES.AdminDashboard);
      }
    } catch (error) {
      console.error("Login Error:", error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-slate-50 flex items-center justify-center relative overflow-hidden px-4 py-8 font-['Inter',sans-serif] [&_label]:block [&_label]:normal-case [&_label]:tracking-normal [&_label]:text-sm [&_label]:font-medium">
      {/* Background Decor */}
      <div className="absolute top-0 left-0 w-full h-full overflow-hidden pointer-events-none z-0">
        <div className="absolute -top-[20%] -left-[10%] w-[50%] h-[50%] rounded-full bg-blue-200/50 blur-[120px]"></div>
        <div className="absolute bottom-[10%] -right-[10%] w-[40%] h-[40%] rounded-full bg-indigo-200/50 blur-[100px]"></div>
        <div className="absolute top-[40%] left-[20%] w-[30%] h-[30%] rounded-full bg-blue-100/50 blur-[80px]"></div>
      </div>

      <div className="w-full max-w-md relative z-10">
        <div className="bg-white/80 backdrop-blur-xl border border-slate-200 rounded-3xl p-8 sm:p-10 shadow-[0_8px_40px_-12px_rgba(0,0,0,0.1)]">
          
          <div className="flex flex-col items-center mb-8">
            <div className="p-3 bg-slate-50 rounded-2xl border border-slate-100 mb-4 shadow-sm">
              <img src={images.logo} alt="StayPrime Logo" className="h-10 w-10 object-contain" />
            </div>
            <h1 className="text-2xl sm:text-3xl font-semibold text-slate-900 mb-2 tracking-tight">Welcome Back</h1>
            <p className="text-slate-500 text-sm text-center">Sign in to access the StayPrime admin portal</p>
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
                placeholder="admin@stayprime.net"
              >
                <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                  <Mail className="h-5 w-5 text-slate-400 group-focus-within:text-blue-600 transition-colors" />
                </div>
              </Input>
            </div>

            <div className="space-y-1">
              <div className="flex items-center justify-between ml-1">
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
              className="w-full relative group overflow-hidden rounded-xl bg-blue-600 hover:bg-blue-700 text-white font-semibold py-3.5 px-4 transition-all duration-300 mt-2 shadow-[0_4px_14px_0_rgba(37,99,235,0.39)] hover:shadow-[0_6px_20px_rgba(37,99,235,0.23)]"
              rightIcon={<ArrowRight className="h-4 w-4 group-hover:translate-x-1 transition-transform" />}
            >
              Sign In
            </Button>
          </form>

        </div>
        
        <p className="text-center text-slate-500 text-xs mt-6">
          © {new Date().getFullYear()} StayPrime. All rights reserved.
        </p>
      </div>
    </div>
  );
};

export default Login;
