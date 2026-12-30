import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { useDispatch } from 'react-redux';
import Cookies from 'js-cookie';
import toast from 'react-hot-toast';
import { 
  User, Phone, MapPin, Building, Briefcase, Calendar, Home, FileText, CheckCircle2, 
  ChevronRight, ChevronLeft, Upload, Camera, Locate, Pencil, Trash2, CreditCard, 
  ExternalLink, RefreshCw, AlertCircle, ShieldCheck, Lock, Smartphone
} from 'lucide-react';
import onboardingService from '../../api/services/onboardingService';
import paymentConfigService from '../../api/services/paymentConfigService';
import { loadUser } from '../../store/auth/authThunk';
import { ROUTES } from '../../routes/routeConstants';
import useAuth from '../../hooks/useAuth';

// File types allowed for Government ID and Proof of Address uploads.
const DOCUMENT_IMAGE_TYPES = ['image/jpeg', 'image/png', 'image/webp'];

const LandlordOnboarding = () => {
    const navigate = useNavigate();
    const dispatch = useDispatch();
    const { user } = useAuth();

    const [currentStep, setCurrentStep] = useState(1);
    const [cameFromReview, setCameFromReview] = useState(false);
    const [loading, setLoading] = useState(false);
    const [businessTypes, setBusinessTypes] = useState([]);

    // Stripe Connect State
    const [stripeStatus, setStripeStatus] = useState({
        connected: false,
        checking: false,
        onboardingLoading: false,
        detailsSubmitted: false,
        chargesEnabled: false,
        payoutsEnabled: false,
        stripeAccountId: null,
        error: null,
    });

    // MTN Mobile Money State
    const [mtnState, setMtnState] = useState({
        number: user?.verifiedMtnNumber || '',
        verified: !!user?.verifiedMtnNumber,
        verifying: false,
        registeredName: '',
    });

    // Orange Money State
    const [orangeState, setOrangeState] = useState({
        number: user?.verifiedOrangeNumber || '',
        verified: !!user?.verifiedOrangeNumber,
        verifying: false,
        registeredName: '',
    });

    // Form Data matching landlordOnboarding.model.js
    const [formData, setFormData] = useState({
        // Step 1: Personal Info
        fullName: user?.name || '',
        phoneNumber: user?.mobile || '',
        city: '',
        aboutYou: '',
        profile_pic: null,

        // Step 2: Business Info
        businessName: '',
        businessTypeId: '',
        yearsInBusiness: '',
        numberOfProperties: '',

        // Step 3: Verification
        governmentId: null,
        proofOfAddress: null,
    });

    // File Preview States
    const [previews, setPreviews] = useState({
        profile_pic: null,
        governmentId: null,
        proofOfAddress: null,
    });

    const [errors, setErrors] = useState({});
    const [existingDocuments, setExistingDocuments] = useState({});
    const [rejectReason, setRejectReason] = useState('');

    useEffect(() => {
        if (user?.isVerified !== 'rejected') return;
        onboardingService.getOnboarding().then((response) => {
            const data = response?.data;
            if (!data) return;
            setFormData(prev => ({ ...prev, ...Object.fromEntries(['fullName', 'phoneNumber', 'city', 'aboutYou', 'businessName', 'businessTypeId', 'yearsInBusiness', 'numberOfProperties'].map(key => [key, data[key] ?? ''])) }));
            setExistingDocuments({ governmentId: data.hasGovernmentId, proofOfAddress: data.hasProofOfAddress });
            setRejectReason(data.rejectReason || '');
        }).catch(() => toast.error('Could not load your previous onboarding details.'));
    }, [user?.isVerified]);

    // Redirect away if user has already completed onboarding (isFirstTime === false)
    useEffect(() => {
        if (user && user.isFirstTime === false && user.isVerified !== 'rejected') {
            toast.error("You have already completed your landlord onboarding!");
            navigate(ROUTES.Entry);
        }
    }, [user, navigate]);

    // Fetch Business Types on mount
    useEffect(() => {
        const fetchBusinessTypes = async () => {
            try {
                const res = await onboardingService.getBusinessTypes();
                if (res?.data) {
                    setBusinessTypes(Array.isArray(res.data) ? res.data : res.data.data || []);
                }
            } catch (err) {
                console.error("Error fetching business types:", err);
            }
        };
        fetchBusinessTypes();
    }, []);

    // Check Stripe Status function
    const checkStripeStatus = async (showToast = false) => {
        setStripeStatus((prev) => ({ ...prev, checking: true, error: null }));
        try {
            const res = await paymentConfigService.getStripeStatus();
            const data = res?.data?.data || res?.data || {};
            
            const detailsSubmitted = !!(data.details_submitted ?? data.detailsSubmitted);
            const payoutsEnabled = !!(data.payouts_enabled ?? data.payoutsEnabled);
            const chargesEnabled = !!(data.charges_enabled ?? data.chargesEnabled);
            const stripeAccountId = data.stripe_account_id || data.stripeAccountId || data.id || null;

            // In Stripe Connect, if details_submitted is true (or payouts/charges enabled), the onboarding is complete!
            const isConnected = !!(detailsSubmitted || payoutsEnabled || chargesEnabled || stripeAccountId);

            setStripeStatus({
                connected: isConnected,
                checking: false,
                onboardingLoading: false,
                detailsSubmitted,
                chargesEnabled,
                payoutsEnabled,
                stripeAccountId,
                error: null,
            });

            if (isConnected) {
                if (errors.stripe) {
                    setErrors((prev) => ({ ...prev, stripe: '' }));
                }
                if (showToast) {
                    toast.success("Stripe Connect account status verified!");
                }
            } else if (showToast) {
                toast.error("Stripe Connect setup incomplete. Please complete Stripe onboarding.");
            }
            return isConnected;
        } catch (err) {
            console.log("Stripe status check:", err?.response?.data?.message || err?.message);
            setStripeStatus((prev) => ({
                ...prev,
                checking: false,
                connected: false,
                error: "Stripe account not connected yet",
            }));
            if (showToast) {
                toast.error(err?.response?.data?.message || "Stripe account not connected yet. Click 'Connect with Stripe' below.");
            }
            return false;
        }
    };

    // Auto-check Stripe status when entering Step 4
    useEffect(() => {
        if (currentStep === 4) {
            checkStripeStatus(false);
        }
    }, [currentStep]);

    // Handle Stripe Onboarding Button Click
    const handleInitiateStripe = async () => {
        setStripeStatus((prev) => ({ ...prev, onboardingLoading: true }));
        try {
            const res = await paymentConfigService.initiateStripeOnboarding();
            const url = res?.data?.data?.url || res?.data?.url;
            if (url) {
                toast.success("Redirecting to Stripe Connect onboarding...");
                window.open(url, '_blank');
            } else {
                toast.error("Failed to generate Stripe onboarding URL");
            }
        } catch (err) {
            console.error("Error initiating Stripe onboarding:", err);
            toast.error(err?.response?.data?.message || "Failed to start Stripe onboarding");
        } finally {
            setStripeStatus((prev) => ({ ...prev, onboardingLoading: false }));
        }
    };

    // Handle MTN Mobile Money Number Verification
    const handleVerifyMtn = async () => {
        if (!mtnState.number.trim()) {
            toast.error("Please enter a valid MTN Mobile Money number");
            return;
        }

        setMtnState((prev) => ({ ...prev, verifying: true }));
        try {
            const res = await paymentConfigService.verifyMobilePayment({
                mobileNumber: mtnState.number.trim(),
                gateway: 'mtn',
            });

            if (res?.status === 'success' || res?.data?.registeredName || res?.registeredName || res?.data) {
                const regName = res?.data?.registeredName || res?.registeredName || res?.data?.data?.registeredName || 'Verified MTN Account';
                setMtnState((prev) => ({
                    ...prev,
                    verifying: false,
                    verified: true,
                    registeredName: regName,
                }));
                if (errors.stripe) setErrors((prev) => ({ ...prev, stripe: '' }));
                toast.success(`MTN Mobile Money verified successfully! (${regName})`);
            } else {
                toast.error(res?.message || "Failed to verify MTN Mobile Money number.");
                setMtnState((prev) => ({ ...prev, verifying: false }));
            }
        } catch (err) {
            console.error("MTN Verification Error:", err);
            const msg = err?.response?.data?.message || err?.message || "Failed to verify MTN number. Please check the number.";
            toast.error(msg);
            setMtnState((prev) => ({ ...prev, verifying: false }));
        }
    };

    // Handle Orange Money Number Verification
    const handleVerifyOrange = async () => {
        if (!orangeState.number.trim()) {
            toast.error("Please enter a valid Orange Money number");
            return;
        }

        setOrangeState((prev) => ({ ...prev, verifying: true }));
        try {
            const res = await paymentConfigService.verifyMobilePayment({
                mobileNumber: orangeState.number.trim(),
                gateway: 'orange',
            });

            if (res?.status === 'success' || res?.data?.registeredName || res?.registeredName || res?.data) {
                const regName = res?.data?.registeredName || res?.registeredName || res?.data?.data?.registeredName || 'Verified Orange Account';
                setOrangeState((prev) => ({
                    ...prev,
                    verifying: false,
                    verified: true,
                    registeredName: regName,
                }));
                if (errors.stripe) setErrors((prev) => ({ ...prev, stripe: '' }));
                toast.success(`Orange Money verified successfully! (${regName})`);
            } else {
                toast.error(res?.message || "Failed to verify Orange Money number.");
                setOrangeState((prev) => ({ ...prev, verifying: false }));
            }
        } catch (err) {
            console.error("Orange Verification Error:", err);
            const msg = err?.response?.data?.message || err?.message || "Failed to verify Orange number. Please check the number.";
            toast.error(msg);
            setOrangeState((prev) => ({ ...prev, verifying: false }));
        }
    };

    // Form input handlers
    const handleChange = (e) => {
        const { name, value } = e.target;
        setFormData((prev) => ({ ...prev, [name]: value }));
        if (errors[name]) {
            setErrors((prev) => ({ ...prev, [name]: '' }));
        }
    };

    // Geolocation handler to get city name
    const handleGetLocation = () => {
        if (!navigator.geolocation) {
            toast.error("Geolocation is not supported by your browser");
            return;
        }

        const toastId = toast.loading("Accessing your location...");

        navigator.geolocation.getCurrentPosition(
            async (position) => {
                const { latitude, longitude } = position.coords;
                try {
                    toast.loading("Fetching city name...", { id: toastId });
                    
                    const response = await fetch(
                        `https://nominatim.openstreetmap.org/reverse?format=json&lat=${latitude}&lon=${longitude}&zoom=10&addressdetails=1`,
                        {
                            headers: {
                                'Accept-Language': 'en'
                            }
                        }
                    );
                    const data = await response.json();
                    
                    const address = data.address || {};
                    const city = address.city || address.town || address.village || address.suburb || address.county || address.state || '';
                    
                    if (city) {
                        setFormData((prev) => ({ ...prev, city }));
                        if (errors.city) {
                            setErrors((prev) => ({ ...prev, city: '' }));
                        }
                        toast.success(`Location set to ${city}`, { id: toastId });
                    } else {
                        toast.error("Could not determine city name. Please type manually.", { id: toastId });
                    }
                } catch (error) {
                    console.error("Error in reverse geocoding:", error);
                    toast.error("Failed to fetch city details. Please type manually.", { id: toastId });
                }
            },
            (error) => {
                console.error("Geolocation error:", error);
                let errorMsg = "Failed to get location";
                if (error.code === error.PERMISSION_DENIED) {
                    errorMsg = "Location access denied. Please enable location permissions.";
                } else if (error.code === error.POSITION_UNAVAILABLE) {
                    errorMsg = "Location information is unavailable.";
                } else if (error.code === error.TIMEOUT) {
                    errorMsg = "Location request timed out.";
                }
                toast.error(errorMsg, { id: toastId });
            },
            { enableHighAccuracy: true, timeout: 10000 }
        );
    };

    // File change handler
    const handleFileChange = (e) => {
        const { name, files } = e.target;
        if (files && files[0]) {
            const file = files[0];
            // Verification documents must be images (no PDF).
            if (['governmentId', 'proofOfAddress'].includes(name) && !DOCUMENT_IMAGE_TYPES.includes(file.type)) {
                setErrors((prev) => ({ ...prev, [name]: 'Please upload an image (PNG, JPG or WEBP). PDF files are not accepted.' }));
                e.target.value = '';
                return;
            }
            setFormData((prev) => ({ ...prev, [name]: file }));
            setPreviews((prev) => ({ ...prev, [name]: URL.createObjectURL(file) }));
            if (errors[name]) {
                setErrors((prev) => ({ ...prev, [name]: '' }));
            }
        }
    };

    // Remove file handler
    const handleRemoveFile = (name) => {
        setFormData((prev) => ({ ...prev, [name]: null }));
        setPreviews((prev) => ({ ...prev, [name]: null }));
    };

    // Step Validation
    const validateStep = (step) => {
        const newErrors = {};
        if (step === 1) {
            if (!formData.fullName.trim()) newErrors.fullName = 'Full name is required';
            if (!formData.phoneNumber.trim()) newErrors.phoneNumber = 'Phone number is required';
            if (!formData.city.trim()) newErrors.city = 'City is required';
        } else if (step === 2) {
            if (!formData.businessName.trim()) newErrors.businessName = 'Business name is required';
            if (!formData.yearsInBusiness) newErrors.yearsInBusiness = 'Years in business is required';
            if (!formData.numberOfProperties) newErrors.numberOfProperties = 'Number of properties is required';
        } else if (step === 3) {
            if (!formData.governmentId && !existingDocuments.governmentId) newErrors.governmentId = 'Government ID document is required';
            if (!formData.proofOfAddress && !existingDocuments.proofOfAddress) newErrors.proofOfAddress = 'Proof of address document is required';
        } else if (step === 4) {
            // Mandatory Payout Method Verification (MTN MoMo, Orange Money, or Stripe Connect)
            const hasVerifiedPayout = stripeStatus.connected || mtnState.verified || orangeState.verified;
            if (!hasVerifiedPayout) {
                newErrors.stripe = 'At least one payout method (MTN Mobile Money, Orange Money, or Stripe Connect) is MANDATORY before completing onboarding!';
                toast.error('Please verify at least one payout method (MTN MoMo, Orange Money, or Stripe) to proceed!');
            }
        }
        setErrors(newErrors);
        return Object.keys(newErrors).length === 0;
    };

    const handleNext = () => {
        if (validateStep(currentStep)) {
            if (cameFromReview) {
                setCurrentStep(5);
                setCameFromReview(false);
            } else {
                setCurrentStep((prev) => Math.min(prev + 1, 5));
            }
            window.scrollTo(0, 0);
        }
    };

    const handleBack = () => {
        if (cameFromReview) {
            setCameFromReview(false);
        }
        setCurrentStep((prev) => Math.max(prev - 1, 1));
        window.scrollTo(0, 0);
    };

    // Submit Handler
    const handleSubmit = async (e) => {
        e.preventDefault();
        
        // Prevent form submission via Enter key on steps 1..4
        if (currentStep !== 5) {
            handleNext();
            return;
        }

        if (!validateStep(1) || !validateStep(2) || !validateStep(3) || !validateStep(4)) return;

        setLoading(true);
        try {
            const submitData = new FormData();
            submitData.append('fullName', formData.fullName);
            submitData.append('phoneNumber', formData.phoneNumber);
            submitData.append('city', formData.city);
            submitData.append('aboutYou', formData.aboutYou);
            submitData.append('businessName', formData.businessName);
            if (formData.businessTypeId) submitData.append('businessTypeId', formData.businessTypeId);
            submitData.append('yearsInBusiness', formData.yearsInBusiness);
            submitData.append('numberOfProperties', formData.numberOfProperties);

            if (formData.profile_pic) submitData.append('profile_pic', formData.profile_pic);
            if (formData.governmentId) submitData.append('governmentId', formData.governmentId);
            if (formData.proofOfAddress) submitData.append('proofOfAddress', formData.proofOfAddress);

            await onboardingService.submitOnboarding(submitData);
            
            // Fetch fresh user profile and store in cookies & localStorage
            try {
                const resultAction = await dispatch(loadUser());
                if (loadUser.fulfilled.match(resultAction)) {
                    const freshUser = resultAction.payload?.data || resultAction.payload?.user || resultAction.payload;
                    if (freshUser) {
                        Cookies.set('user', JSON.stringify(freshUser), { expires: 7 });
                        localStorage.setItem('user', JSON.stringify(freshUser));
                    }
                }
            } catch (err) {
                console.error("Failed to load updated user profile:", err);
            }

            toast.success("Landlord onboarding profile submitted successfully!");
            navigate(ROUTES.OnboardingSuccess);
        } catch (err) {
            console.error("Onboarding submission failed:", err);
            const msg = err?.response?.data?.message || "Failed to submit onboarding profile";
            toast.error(msg);
        } finally {
            setLoading(false);
        }
    };

    return (
        <div className="w-full min-h-screen bg-slate-50 py-12 px-4 sm:px-6 lg:px-8 font-sans">
            <div className="max-w-3xl mx-auto">
                {rejectReason && <div className="mb-4 rounded-lg bg-red-50 p-4 text-red-800">Your onboarding was rejected: {rejectReason}. Please update and resubmit your details.</div>}
                {(existingDocuments.governmentId || existingDocuments.proofOfAddress) && <div className="mb-4 rounded-lg bg-blue-50 p-4 text-blue-800">Previously uploaded documents are saved. Upload a new file only if you need to replace one.</div>}

                {/* Progress Header */}
                <div className="text-center mb-10">
                    <h1 className="text-3xl font-extrabold text-slate-900 mb-2 tracking-tight">
                        Landlord Verification & Onboarding
                    </h1>
                    <p className="text-sm text-slate-600 font-medium">
                        Complete your profile and connect payout accounts to start listing properties on StayPrime
                    </p>
                </div>

                {/* Stepper Tabs (5 Steps) */}
                <div className="bg-white rounded-2xl p-4 shadow-sm border border-slate-200 mb-8 flex justify-between items-center relative overflow-hidden">
                    <div className="flex items-center gap-2 relative z-10 w-full justify-between overflow-x-auto">
                        
                        {/* Step 1 */}
                        <div className={`flex items-center gap-1.5 shrink-0 ${currentStep >= 1 ? 'text-blue-600 font-bold' : 'text-slate-400 font-medium'}`}>
                            <div className={`w-8 h-8 rounded-xl flex items-center justify-center text-xs transition-all ${currentStep >= 1 ? 'bg-blue-600 text-white shadow-md' : 'bg-slate-100 text-slate-500'}`}>
                                1
                            </div>
                            <span className="hidden md:inline text-xs">Personal</span>
                        </div>

                        <div className={`h-1 flex-1 min-w-[12px] mx-1 rounded-full ${currentStep >= 2 ? 'bg-blue-600' : 'bg-slate-200'}`} />

                        {/* Step 2 */}
                        <div className={`flex items-center gap-1.5 shrink-0 ${currentStep >= 2 ? 'text-blue-600 font-bold' : 'text-slate-400 font-medium'}`}>
                            <div className={`w-8 h-8 rounded-xl flex items-center justify-center text-xs transition-all ${currentStep >= 2 ? 'bg-blue-600 text-white shadow-md' : 'bg-slate-100 text-slate-500'}`}>
                                2
                            </div>
                            <span className="hidden md:inline text-xs">Business</span>
                        </div>

                        <div className={`h-1 flex-1 min-w-[12px] mx-1 rounded-full ${currentStep >= 3 ? 'bg-blue-600' : 'bg-slate-200'}`} />

                        {/* Step 3 */}
                        <div className={`flex items-center gap-1.5 shrink-0 ${currentStep >= 3 ? 'text-blue-600 font-bold' : 'text-slate-400 font-medium'}`}>
                            <div className={`w-8 h-8 rounded-xl flex items-center justify-center text-xs transition-all ${currentStep >= 3 ? 'bg-blue-600 text-white shadow-md' : 'bg-slate-100 text-slate-500'}`}>
                                3
                            </div>
                            <span className="hidden md:inline text-xs">Identity</span>
                        </div>

                        <div className={`h-1 flex-1 min-w-[12px] mx-1 rounded-full ${currentStep >= 4 ? 'bg-blue-600' : 'bg-slate-200'}`} />

                        {/* Step 4 */}
                        <div className={`flex items-center gap-1.5 shrink-0 ${currentStep >= 4 ? 'text-blue-600 font-bold' : 'text-slate-400 font-medium'}`}>
                            <div className={`w-8 h-8 rounded-xl flex items-center justify-center text-xs transition-all ${currentStep >= 4 ? 'bg-blue-600 text-white shadow-md' : 'bg-slate-100 text-slate-500'}`}>
                                4
                            </div>
                            <span className="hidden md:inline text-xs">Payout Setup</span>
                        </div>

                        <div className={`h-1 flex-1 min-w-[12px] mx-1 rounded-full ${currentStep >= 5 ? 'bg-blue-600' : 'bg-slate-200'}`} />

                        {/* Step 5 */}
                        <div className={`flex items-center gap-1.5 shrink-0 ${currentStep >= 5 ? 'text-blue-600 font-bold' : 'text-slate-400 font-medium'}`}>
                            <div className={`w-8 h-8 rounded-xl flex items-center justify-center text-xs transition-all ${currentStep >= 5 ? 'bg-blue-600 text-white shadow-md' : 'bg-slate-100 text-slate-500'}`}>
                                5
                            </div>
                            <span className="hidden md:inline text-xs">Review</span>
                        </div>

                    </div>
                </div>

                {/* Form Card */}
                <div className="bg-white rounded-3xl p-6 sm:p-10 shadow-[0_8px_30px_rgb(0,0,0,0.04)] border border-slate-200">
                    <form onSubmit={handleSubmit}>

                        {/* STEP 1: PERSONAL INFO */}
                        {currentStep === 1 && (
                            <div className="space-y-6 animate-in fade-in duration-200">
                                <h2 className="text-xl font-bold text-slate-900 pb-3 border-b border-slate-100 flex items-center gap-2">
                                    <User className="text-blue-600" size={22} /> Step 1: Personal Details
                                </h2>

                                {/* Profile Photo Upload */}
                                <div className="flex flex-col items-center justify-center py-2">
                                    <div className="relative group">
                                        <div className="w-24 h-24 rounded-full overflow-hidden bg-slate-100 border-2 border-slate-200 flex items-center justify-center shadow-inner">
                                            {previews.profile_pic ? (
                                                <img src={previews.profile_pic} alt="Profile Preview" className="w-full h-full object-cover" />
                                            ) : (
                                                <User size={40} className="text-slate-400" />
                                            )}
                                        </div>
                                        <label htmlFor="profile_pic" className="absolute bottom-0 right-0 bg-blue-600 hover:bg-blue-700 text-white p-2 rounded-full cursor-pointer shadow-md transition-all">
                                            <Camera size={16} />
                                            <input type="file" id="profile_pic" name="profile_pic" accept="image/*" onChange={handleFileChange} className="hidden" />
                                        </label>
                                    </div>
                                    <span className="text-xs text-slate-500 font-medium mt-2">Upload Profile Photo (Optional)</span>
                                </div>

                                {/* Full Name */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Full Name *
                                    </label>
                                    <div className="relative">
                                        <input
                                            type="text"
                                            name="fullName"
                                            value={formData.fullName}
                                            onChange={handleChange}
                                            placeholder="John Doe"
                                            className={`w-full pl-11 pr-4 py-3 bg-slate-50 border ${errors.fullName ? 'border-red-400' : 'border-slate-200'} rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all`}
                                        />
                                        <User className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                    {errors.fullName && <p className="text-xs text-red-500 mt-1">{errors.fullName}</p>}
                                </div>

                                {/* Phone Number */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Phone Number *
                                    </label>
                                    <div className="relative">
                                        <input
                                            type="tel"
                                            name="phoneNumber"
                                            value={formData.phoneNumber}
                                            onChange={handleChange}
                                            placeholder="9876543210"
                                            className={`w-full pl-11 pr-4 py-3 bg-slate-50 border ${errors.phoneNumber ? 'border-red-400' : 'border-slate-200'} rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all`}
                                        />
                                        <Phone className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                    {errors.phoneNumber && <p className="text-xs text-red-500 mt-1">{errors.phoneNumber}</p>}
                                </div>

                                {/* City */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        City *
                                    </label>
                                    <div className="relative flex items-center">
                                        <input
                                            type="text"
                                            name="city"
                                            value={formData.city}
                                            onChange={handleChange}
                                            placeholder="e.g. New York, London, Douala"
                                            className={`w-full pl-11 pr-32 py-3 bg-slate-50 border ${errors.city ? 'border-red-400' : 'border-slate-200'} rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all`}
                                        />
                                        <MapPin className="absolute left-4 text-slate-400" size={18} />
                                        <button
                                            type="button"
                                            onClick={handleGetLocation}
                                            className="absolute right-2 px-3 py-1.5 bg-blue-50 hover:bg-blue-100 text-blue-600 rounded-lg text-xs font-semibold flex items-center gap-1 transition-all border border-blue-200/50"
                                        >
                                            <Locate size={14} className="animate-pulse" />
                                            Get Location
                                        </button>
                                    </div>
                                    {errors.city && <p className="text-xs text-red-500 mt-1">{errors.city}</p>}
                                </div>

                                {/* About You */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        About You / Bio
                                    </label>
                                    <textarea
                                        name="aboutYou"
                                        rows={3}
                                        value={formData.aboutYou}
                                        onChange={handleChange}
                                        placeholder="Briefly describe your experience as a property manager or landlord..."
                                        className="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all"
                                    />
                                </div>
                            </div>
                        )}

                        {/* STEP 2: BUSINESS INFO */}
                        {currentStep === 2 && (
                            <div className="space-y-6 animate-in fade-in duration-200">
                                <h2 className="text-xl font-bold text-slate-900 pb-3 border-b border-slate-100 flex items-center gap-2">
                                    <Building className="text-blue-600" size={22} /> Step 2: Business Information
                                </h2>

                                {/* Business Name */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Company / Business Name *
                                    </label>
                                    <div className="relative">
                                        <input
                                            type="text"
                                            name="businessName"
                                            value={formData.businessName}
                                            onChange={handleChange}
                                            placeholder="Apex Property Management Ltd."
                                            className={`w-full pl-11 pr-4 py-3 bg-slate-50 border ${errors.businessName ? 'border-red-400' : 'border-slate-200'} rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all`}
                                        />
                                        <Building className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                    {errors.businessName && <p className="text-xs text-red-500 mt-1">{errors.businessName}</p>}
                                </div>

                                {/* Business Type Selection */}
                                {businessTypes.length > 0 && (
                                    <div>
                                        <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                            Business Type
                                        </label>
                                        <div className="relative">
                                            <select
                                                name="businessTypeId"
                                                value={formData.businessTypeId}
                                                onChange={handleChange}
                                                className="w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all appearance-none"
                                            >
                                                <option value="">Select Business Type</option>
                                                {businessTypes.map((type) => (
                                                    <option key={type.id} value={type.id}>
                                                        {type.name || type.title}
                                                    </option>
                                                ))}
                                            </select>
                                            <Briefcase className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                        </div>
                                    </div>
                                )}

                                {/* Years in Business */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Years in Business *
                                    </label>
                                    <div className="relative">
                                        <select
                                            name="yearsInBusiness"
                                            value={formData.yearsInBusiness}
                                            onChange={handleChange}
                                            className={`w-full pl-11 pr-4 py-3 bg-slate-50 border ${errors.yearsInBusiness ? 'border-red-400' : 'border-slate-200'} rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all appearance-none`}
                                        >
                                            <option value="">Select Experience</option>
                                            <option value="1">Less than 1 Year</option>
                                            <option value="1-3">1 - 3 Years</option>
                                            <option value="3-5">3 - 5 Years</option>
                                            <option value="5+">5+ Years</option>
                                        </select>
                                        <Calendar className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                    {errors.yearsInBusiness && <p className="text-xs text-red-500 mt-1">{errors.yearsInBusiness}</p>}
                                </div>

                                {/* Number of Properties */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Number of Properties Managed *
                                    </label>
                                    <div className="relative">
                                        <select
                                            name="numberOfProperties"
                                            value={formData.numberOfProperties}
                                            onChange={handleChange}
                                            className={`w-full pl-11 pr-4 py-3 bg-slate-50 border ${errors.numberOfProperties ? 'border-red-400' : 'border-slate-200'} rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500/30 transition-all appearance-none`}
                                        >
                                            <option value="">Select Properties Range</option>
                                            <option value="1-5">1 - 5 Properties</option>
                                            <option value="5-10">5 - 10 Properties</option>
                                            <option value="10-25">10 - 25 Properties</option>
                                            <option value="25+">25+ Properties</option>
                                        </select>
                                        <Home className="absolute left-4 top-3.5 text-slate-400" size={18} />
                                    </div>
                                    {errors.numberOfProperties && <p className="text-xs text-red-500 mt-1">{errors.numberOfProperties}</p>}
                                </div>
                            </div>
                        )}

                        {/* STEP 3: VERIFICATION DOCUMENTS */}
                        {currentStep === 3 && (
                            <div className="space-y-6 animate-in fade-in duration-200">
                                <h2 className="text-xl font-bold text-slate-900 pb-3 border-b border-slate-100 flex items-center gap-2">
                                    <FileText className="text-blue-600" size={22} /> Step 3: Identity Verification
                                </h2>

                                {/* Government ID Upload */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Government ID (Passport / Driving License / National ID) *
                                    </label>
                                    <div className={`relative border-2 border-dashed ${errors.governmentId ? 'border-red-400 bg-red-50/20' : 'border-slate-200 bg-slate-50'} rounded-2xl p-6 text-center hover:bg-slate-100/60 transition-all cursor-pointer overflow-hidden min-h-[160px] flex items-center justify-center`}>
                                        <input
                                            type="file"
                                            id="governmentId"
                                            name="governmentId"
                                            accept={DOCUMENT_IMAGE_TYPES.join(',')}
                                            onChange={handleFileChange}
                                            className="hidden"
                                        />
                                        {previews.governmentId ? (
                                            <div className="w-full h-full flex flex-col items-center justify-center gap-2 py-2">
                                                {formData.governmentId?.type?.startsWith('image/') ? (
                                                    <img src={previews.governmentId} alt="Government ID Preview" className="max-h-[120px] rounded-lg object-contain border border-slate-200 shadow-sm" />
                                                ) : (
                                                    <div className="flex flex-col items-center">
                                                        <FileText className="text-red-500 mb-2" size={40} />
                                                        <span className="text-xs font-bold text-slate-800 truncate max-w-xs">{formData.governmentId.name}</span>
                                                    </div>
                                                )}
                                                <div className="flex gap-2 mt-1">
                                                    <label htmlFor="governmentId" className="text-xs font-bold text-blue-600 hover:text-blue-700 cursor-pointer bg-blue-50 px-3 py-1.5 rounded-lg border border-blue-200 transition-all flex items-center gap-1">
                                                        Change File
                                                    </label>
                                                    <button
                                                        type="button"
                                                        onClick={() => handleRemoveFile('governmentId')}
                                                        className="text-xs font-bold text-red-600 hover:text-red-700 hover:bg-red-55 bg-red-50 px-3 py-1.5 rounded-lg border border-red-200/50 transition-all flex items-center gap-1"
                                                    >
                                                        <Trash2 size={12} /> Remove
                                                    </button>
                                                </div>
                                            </div>
                                        ) : (
                                            <label htmlFor="governmentId" className="cursor-pointer flex flex-col items-center w-full h-full py-4">
                                                <Upload className="text-blue-600 mb-2" size={32} />
                                                <span className="text-sm font-bold text-slate-800">Upload Government ID</span>
                                                <span className="text-xs text-slate-500 mt-1">PNG, JPG or WEBP up to 5MB</span>
                                            </label>
                                        )}
                                    </div>
                                    {errors.governmentId && <p className="text-xs text-red-500 mt-1">{errors.governmentId}</p>}
                                </div>

                                {/* Proof of Address Upload */}
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 uppercase tracking-wider mb-2">
                                        Proof of Address (Utility Bill / Bank Statement) *
                                    </label>
                                    <div className={`relative border-2 border-dashed ${errors.proofOfAddress ? 'border-red-400 bg-red-50/20' : 'border-slate-200 bg-slate-50'} rounded-2xl p-6 text-center hover:bg-slate-100/60 transition-all cursor-pointer overflow-hidden min-h-[160px] flex items-center justify-center`}>
                                        <input
                                            type="file"
                                            id="proofOfAddress"
                                            name="proofOfAddress"
                                            accept={DOCUMENT_IMAGE_TYPES.join(',')}
                                            onChange={handleFileChange}
                                            className="hidden"
                                        />
                                        {previews.proofOfAddress ? (
                                            <div className="w-full h-full flex flex-col items-center justify-center gap-2 py-2">
                                                {formData.proofOfAddress?.type?.startsWith('image/') ? (
                                                    <img src={previews.proofOfAddress} alt="Proof of Address Preview" className="max-h-[120px] rounded-lg object-contain border border-slate-200 shadow-sm" />
                                                ) : (
                                                    <div className="flex flex-col items-center">
                                                        <FileText className="text-red-500 mb-2" size={40} />
                                                        <span className="text-xs font-bold text-slate-800 truncate max-w-xs">{formData.proofOfAddress.name}</span>
                                                    </div>
                                                )}
                                                <div className="flex gap-2 mt-1">
                                                    <label htmlFor="proofOfAddress" className="text-xs font-bold text-blue-600 hover:text-blue-700 cursor-pointer bg-blue-50 px-3 py-1.5 rounded-lg border border-blue-200 transition-all flex items-center gap-1">
                                                        Change File
                                                    </label>
                                                    <button
                                                        type="button"
                                                        onClick={() => handleRemoveFile('proofOfAddress')}
                                                        className="text-xs font-bold text-red-600 hover:text-red-700 hover:bg-red-55 bg-red-50 px-3 py-1.5 rounded-lg border border-red-200/50 transition-all flex items-center gap-1"
                                                    >
                                                        <Trash2 size={12} /> Remove
                                                    </button>
                                                </div>
                                            </div>
                                        ) : (
                                            <label htmlFor="proofOfAddress" className="cursor-pointer flex flex-col items-center w-full h-full py-4">
                                                <Upload className="text-blue-600 mb-2" size={32} />
                                                <span className="text-sm font-bold text-slate-800">Upload Proof of Address</span>
                                                <span className="text-xs text-slate-500 mt-1">PNG, JPG or WEBP up to 5MB</span>
                                            </label>
                                        )}
                                    </div>
                                    {errors.proofOfAddress && <p className="text-xs text-red-500 mt-1">{errors.proofOfAddress}</p>}
                                </div>
                            </div>
                        )}

                        {/* STEP 4: PAYOUT ACCOUNTS SETUP (MTN MOMO, ORANGE MONEY, & STRIPE CONNECT) */}
                        {currentStep === 4 && (
                            <div className="space-y-6 animate-in fade-in duration-200">
                                <div className="flex items-center justify-between pb-3 border-b border-slate-100">
                                    <h2 className="text-xl font-bold text-slate-900 flex items-center gap-2">
                                        <CreditCard className="text-blue-600" size={22} /> Step 4: Payout Accounts Setup
                                    </h2>
                                    <span className="bg-blue-100 text-blue-800 font-extrabold text-[10px] uppercase px-2.5 py-1 rounded-md">
                                        Mandatory Step
                                    </span>
                                </div>

                                <p className="text-xs text-slate-600 font-medium leading-relaxed">
                                    Verify your payout account(s) so StayPrime can route tenant rent payments directly to you. You can verify <strong>MTN Mobile Money</strong>, <strong>Orange Money</strong>, or connect via <strong>Stripe Connect</strong>.
                                </p>

                                {/* 🟡 METHOD 1: MTN MOBILE MONEY NUMBER (CAMPAY) */}
                                <div className="bg-amber-50/60 rounded-2xl p-6 border border-amber-200/80 shadow-2xs space-y-4">
                                    <div className="flex items-start justify-between gap-3">
                                        <div className="flex items-center gap-3">
                                            <div className="w-10 h-10 rounded-xl bg-amber-500 text-white flex items-center justify-center shrink-0 shadow-md font-black text-xs">
                                                MTN
                                            </div>
                                            <div>
                                                <h3 className="font-extrabold text-slate-900 text-sm">
                                                    MTN Mobile Money Payout Number
                                                </h3>
                                                <p className="text-[11px] text-amber-800 font-medium">
                                                    Receive payouts directly to your MTN MoMo account via Campay
                                                </p>
                                            </div>
                                        </div>
                                        {mtnState.verified && (
                                            <span className="px-2.5 py-1 bg-emerald-100 text-emerald-700 font-extrabold text-[10px] uppercase rounded-md flex items-center gap-1">
                                                <ShieldCheck size={12} /> Verified
                                            </span>
                                        )}
                                    </div>

                                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 pt-1">
                                        <div className="sm:col-span-2">
                                            <label className="block text-[11px] font-bold text-slate-700 uppercase tracking-wider mb-1">
                                                MTN Mobile Money Number *
                                            </label>
                                            <div className="relative">
                                                <input
                                                    type="tel"
                                                    value={mtnState.number}
                                                    onChange={(e) => setMtnState((prev) => ({ ...prev, number: e.target.value, verified: false }))}
                                                    placeholder="e.g. 670000000 or 237670000000"
                                                    disabled={mtnState.verified}
                                                    className="w-full pl-10 pr-4 py-2.5 bg-white border border-amber-200 rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-amber-500/30 transition-all disabled:bg-amber-100/50 disabled:text-slate-500"
                                                />
                                                <Smartphone className="absolute left-3 top-3 text-amber-500" size={16} />
                                            </div>
                                        </div>

                                        <div className="flex flex-col justify-end">
                                            {mtnState.verified ? (
                                                <button
                                                    type="button"
                                                    onClick={() => setMtnState((prev) => ({ ...prev, verified: false }))}
                                                    className="w-full py-2.5 bg-amber-200/80 hover:bg-amber-300/80 text-slate-800 font-bold text-xs rounded-xl transition-all cursor-pointer"
                                                >
                                                    Edit Number
                                                </button>
                                            ) : (
                                                <button
                                                    type="button"
                                                    onClick={handleVerifyMtn}
                                                    disabled={mtnState.verifying || !mtnState.number.trim()}
                                                    className="w-full py-2.5 bg-amber-600 hover:bg-amber-700 text-white font-bold text-xs rounded-xl shadow-md transition-all flex items-center justify-center gap-1.5 cursor-pointer disabled:opacity-50"
                                                >
                                                    {mtnState.verifying ? (
                                                        <>
                                                            <RefreshCw size={14} className="animate-spin" /> Verifying...
                                                        </>
                                                    ) : (
                                                        <>
                                                            <ShieldCheck size={15} /> Verify MTN
                                                        </>
                                                    )}
                                                </button>
                                            )}
                                        </div>
                                    </div>

                                    {mtnState.verified && (
                                        <div className="p-3 bg-emerald-50 rounded-xl border border-emerald-200 flex items-center justify-between text-xs font-semibold text-emerald-800">
                                            <div className="flex items-center gap-2">
                                                <CheckCircle2 size={16} className="text-emerald-600" />
                                                <span>Registered: <strong>{mtnState.registeredName || 'Verified MTN Account'}</strong></span>
                                            </div>
                                            <span className="text-[11px] text-emerald-600 font-mono">({mtnState.number})</span>
                                        </div>
                                    )}
                                </div>

                                {/* 🟠 METHOD 2: ORANGE MONEY NUMBER (CAMPAY) */}
                                <div className="bg-orange-50/60 rounded-2xl p-6 border border-orange-200/80 shadow-2xs space-y-4">
                                    <div className="flex items-start justify-between gap-3">
                                        <div className="flex items-center gap-3">
                                            <div className="w-10 h-10 rounded-xl bg-orange-600 text-white flex items-center justify-center shrink-0 shadow-md font-black text-xs">
                                                ORG
                                            </div>
                                            <div>
                                                <h3 className="font-extrabold text-slate-900 text-sm">
                                                    Orange Money Payout Number
                                                </h3>
                                                <p className="text-[11px] text-orange-800 font-medium">
                                                    Receive payouts directly to your Orange Money account via Campay
                                                </p>
                                            </div>
                                        </div>
                                        {orangeState.verified && (
                                            <span className="px-2.5 py-1 bg-emerald-100 text-emerald-700 font-extrabold text-[10px] uppercase rounded-md flex items-center gap-1">
                                                <ShieldCheck size={12} /> Verified
                                            </span>
                                        )}
                                    </div>

                                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 pt-1">
                                        <div className="sm:col-span-2">
                                            <label className="block text-[11px] font-bold text-slate-700 uppercase tracking-wider mb-1">
                                                Orange Money Number *
                                            </label>
                                            <div className="relative">
                                                <input
                                                    type="tel"
                                                    value={orangeState.number}
                                                    onChange={(e) => setOrangeState((prev) => ({ ...prev, number: e.target.value, verified: false }))}
                                                    placeholder="e.g. 690000000 or 237690000000"
                                                    disabled={orangeState.verified}
                                                    className="w-full pl-10 pr-4 py-2.5 bg-white border border-orange-200 rounded-xl text-sm font-medium text-slate-900 focus:outline-none focus:ring-2 focus:ring-orange-500/30 transition-all disabled:bg-orange-100/50 disabled:text-slate-500"
                                                />
                                                <Smartphone className="absolute left-3 top-3 text-orange-500" size={16} />
                                            </div>
                                        </div>

                                        <div className="flex flex-col justify-end">
                                            {orangeState.verified ? (
                                                <button
                                                    type="button"
                                                    onClick={() => setOrangeState((prev) => ({ ...prev, verified: false }))}
                                                    className="w-full py-2.5 bg-orange-200/80 hover:bg-orange-300/80 text-slate-800 font-bold text-xs rounded-xl transition-all cursor-pointer"
                                                >
                                                    Edit Number
                                                </button>
                                            ) : (
                                                <button
                                                    type="button"
                                                    onClick={handleVerifyOrange}
                                                    disabled={orangeState.verifying || !orangeState.number.trim()}
                                                    className="w-full py-2.5 bg-orange-600 hover:bg-orange-700 text-white font-bold text-xs rounded-xl shadow-md transition-all flex items-center justify-center gap-1.5 cursor-pointer disabled:opacity-50"
                                                >
                                                    {orangeState.verifying ? (
                                                        <>
                                                            <RefreshCw size={14} className="animate-spin" /> Verifying...
                                                        </>
                                                    ) : (
                                                        <>
                                                            <ShieldCheck size={15} /> Verify Orange
                                                        </>
                                                    )}
                                                </button>
                                            )}
                                        </div>
                                    </div>

                                    {orangeState.verified && (
                                        <div className="p-3 bg-emerald-50 rounded-xl border border-emerald-200 flex items-center justify-between text-xs font-semibold text-emerald-800">
                                            <div className="flex items-center gap-2">
                                                <CheckCircle2 size={16} className="text-emerald-600" />
                                                <span>Registered: <strong>{orangeState.registeredName || 'Verified Orange Account'}</strong></span>
                                            </div>
                                            <span className="text-[11px] text-emerald-600 font-mono">({orangeState.number})</span>
                                        </div>
                                    )}
                                </div>

                                {/* 💳 METHOD 3: STRIPE CONNECT PAYOUT ACCOUNT */}
                                <div className="bg-gradient-to-br from-indigo-50/70 via-purple-50/40 to-blue-50/50 rounded-2xl p-6 border border-purple-100 shadow-2xs space-y-4">
                                    <div className="flex items-start justify-between gap-3">
                                        <div className="flex items-center gap-3">
                                            <div className="w-10 h-10 rounded-xl bg-purple-600 text-white flex items-center justify-center shrink-0 shadow-md">
                                                <CreditCard size={20} />
                                            </div>
                                            <div>
                                                <h3 className="font-extrabold text-slate-900 text-sm">
                                                    Stripe Connect Payout Account
                                                </h3>
                                                <p className="text-[11px] text-slate-500 font-medium">
                                                    Connect your Stripe account for international credit card rent payouts
                                                </p>
                                            </div>
                                        </div>
                                        {stripeStatus.connected && (
                                            <span className="px-2.5 py-1 bg-emerald-100 text-emerald-700 font-extrabold text-[10px] uppercase rounded-md flex items-center gap-1">
                                                <ShieldCheck size={12} /> Connected
                                            </span>
                                        )}
                                    </div>

                                    {/* Stripe Status Indicator Card */}
                                    <div className="bg-white rounded-xl p-4 border border-slate-200 shadow-xs space-y-3">
                                        <div className="flex flex-wrap items-center justify-between gap-3">
                                            <div className="flex items-center gap-2.5">
                                                {stripeStatus.checking ? (
                                                    <RefreshCw size={16} className="text-blue-600 animate-spin" />
                                                ) : stripeStatus.connected ? (
                                                    <ShieldCheck size={20} className="text-emerald-600" />
                                                ) : (
                                                    <AlertCircle size={20} className="text-amber-500" />
                                                )}
                                                <div>
                                                    <span className="text-[11px] text-slate-500 font-bold block">Stripe Connection</span>
                                                    <span className={`text-xs font-black ${stripeStatus.connected ? 'text-emerald-700' : 'text-amber-600'}`}>
                                                        {stripeStatus.checking 
                                                            ? 'Verifying...' 
                                                            : stripeStatus.connected 
                                                            ? 'Connected & Active' 
                                                            : 'Not Connected'}
                                                    </span>
                                                </div>
                                            </div>

                                            <button
                                                type="button"
                                                onClick={() => checkStripeStatus(true)}
                                                disabled={stripeStatus.checking}
                                                className="px-3 py-1.5 bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold text-xs rounded-lg transition-colors inline-flex items-center gap-1.5 cursor-pointer"
                                            >
                                                <RefreshCw size={12} className={stripeStatus.checking ? 'animate-spin' : ''} /> Check Status
                                            </button>
                                        </div>

                                        {!stripeStatus.connected && (
                                            <div className="pt-1">
                                                <button
                                                    type="button"
                                                    onClick={handleInitiateStripe}
                                                    disabled={stripeStatus.onboardingLoading}
                                                    className="w-full py-3 bg-purple-600 hover:bg-purple-700 text-white font-bold text-xs rounded-xl shadow-md transition-all flex items-center justify-center gap-2 cursor-pointer disabled:opacity-50"
                                                >
                                                    {stripeStatus.onboardingLoading ? (
                                                        <>
                                                            <RefreshCw size={14} className="animate-spin" /> Generating Link...
                                                        </>
                                                    ) : (
                                                        <>
                                                            <CreditCard size={16} /> Connect with Stripe <ExternalLink size={14} />
                                                        </>
                                                    )}
                                                </button>
                                            </div>
                                        )}
                                    </div>
                                </div>

                                <div className="p-3 bg-amber-50 border border-amber-200/80 rounded-xl flex gap-2.5 items-start">
                                    <Lock size={16} className="text-amber-600 shrink-0 mt-0.5" />
                                    <p className="text-xs text-amber-800 font-medium leading-relaxed">
                                        <strong className="font-bold">Required Step:</strong> You must verify at least one payout method (MTN MoMo, Orange Money, or Stripe Connect) to advance to final review.
                                    </p>
                                </div>

                                {errors.stripe && (
                                    <div className="p-3 bg-rose-50 border border-rose-200 rounded-xl flex items-center gap-2 text-rose-700 text-xs font-bold">
                                        <AlertCircle size={16} /> {errors.stripe}
                                    </div>
                                )}
                            </div>
                        )}

                        {/* STEP 5: REVIEW & CONFIRM */}
                        {currentStep === 5 && (
                            <div className="space-y-6 animate-in fade-in duration-200">
                                <h2 className="text-xl font-bold text-slate-900 pb-3 border-b border-slate-100 flex items-center gap-2">
                                    <FileText className="text-blue-600" size={22} /> Step 5: Review Your Details
                                </h2>

                                <div className="bg-slate-50 rounded-2xl p-6 space-y-6 border border-slate-200">
                                    
                                    {/* Personal Info Header with Edit */}
                                    <div className="flex justify-between items-center pb-2 border-b border-slate-200">
                                        <h3 className="text-sm font-bold text-slate-900 uppercase tracking-wider">Personal Info</h3>
                                        <button
                                            type="button"
                                            onClick={() => {
                                                setCurrentStep(1);
                                                setCameFromReview(true);
                                            }}
                                            className="inline-flex items-center gap-1 text-xs font-bold text-blue-600 hover:text-blue-700 bg-blue-50 hover:bg-blue-100 px-2 py-1 rounded transition-colors"
                                        >
                                            <Pencil size={11} /> Edit
                                        </button>
                                    </div>

                                    {/* Profile Image & Personal details */}
                                    <div className="flex flex-col sm:flex-row gap-6 items-center sm:items-start pb-4 border-b border-slate-200">
                                        <div className="w-20 h-20 rounded-full overflow-hidden bg-slate-100 border-2 border-slate-200 flex-shrink-0">
                                            {previews.profile_pic ? (
                                                <img src={previews.profile_pic} alt="Profile Preview" className="w-full h-full object-cover" />
                                            ) : (
                                                <div className="w-full h-full flex items-center justify-center text-slate-400 font-bold bg-slate-100">
                                                    <User size={30} />
                                                </div>
                                            )}
                                        </div>
                                        <div className="flex-1 grid grid-cols-1 sm:grid-cols-2 gap-4 w-full">
                                            <div>
                                                <span className="block text-xs font-bold text-slate-500 uppercase tracking-wider">Full Name</span>
                                                <span className="text-sm font-semibold text-slate-800">{formData.fullName || '-'}</span>
                                            </div>
                                            <div>
                                                <span className="block text-xs font-bold text-slate-500 uppercase tracking-wider">Phone Number</span>
                                                <span className="text-sm font-semibold text-slate-800">{formData.phoneNumber || '-'}</span>
                                            </div>
                                            <div>
                                                <span className="block text-xs font-bold text-slate-500 uppercase tracking-wider">City</span>
                                                <span className="text-sm font-semibold text-slate-800">{formData.city || '-'}</span>
                                            </div>
                                            <div>
                                                <span className="block text-xs font-bold text-slate-500 uppercase tracking-wider">About You</span>
                                                <span className="text-sm font-semibold text-slate-800 block truncate max-w-xs">{formData.aboutYou || '-'}</span>
                                            </div>
                                        </div>
                                    </div>

                                    {/* Business Details Header with Edit */}
                                    <div className="flex justify-between items-center pb-2 border-b border-slate-200">
                                        <h3 className="text-sm font-bold text-slate-900 uppercase tracking-wider">Business Information</h3>
                                        <button
                                            type="button"
                                            onClick={() => {
                                                setCurrentStep(2);
                                                setCameFromReview(true);
                                            }}
                                            className="inline-flex items-center gap-1 text-xs font-bold text-blue-600 hover:text-blue-700 bg-blue-50 hover:bg-blue-100 px-2 py-1 rounded transition-colors"
                                        >
                                            <Pencil size={11} /> Edit
                                        </button>
                                    </div>

                                    {/* Business Details */}
                                    <div className="pb-4 border-b border-slate-200">
                                        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
                                            <div>
                                                <span className="block text-xs font-bold text-slate-500 uppercase tracking-wider">Business Name</span>
                                                <span className="text-sm font-semibold text-slate-800">{formData.businessName || '-'}</span>
                                            </div>
                                            <div>
                                                <span className="block text-xs font-bold text-slate-500 uppercase tracking-wider">Years in Business</span>
                                                <span className="text-sm font-semibold text-slate-800">
                                                    {formData.yearsInBusiness === '1' ? 'Less than 1 Year' : formData.yearsInBusiness + ' Years'}
                                                </span>
                                            </div>
                                            <div>
                                                <span className="block text-xs font-bold text-slate-500 uppercase tracking-wider">Properties Managed</span>
                                                <span className="text-sm font-semibold text-slate-800">{formData.numberOfProperties || '-'}</span>
                                            </div>
                                        </div>
                                    </div>

                                    {/* Verification Header with Edit */}
                                    <div className="flex justify-between items-center pb-2 border-b border-slate-200">
                                        <h3 className="text-sm font-bold text-slate-900 uppercase tracking-wider">Uploaded Documents</h3>
                                        <button
                                            type="button"
                                            onClick={() => {
                                                setCurrentStep(3);
                                                setCameFromReview(true);
                                            }}
                                            className="inline-flex items-center gap-1 text-xs font-bold text-blue-600 hover:text-blue-700 bg-blue-50 hover:bg-blue-100 px-2 py-1 rounded transition-colors"
                                        >
                                            <Pencil size={11} /> Edit
                                        </button>
                                    </div>

                                    {/* Verification Details */}
                                    <div className="pb-4 border-b border-slate-200">
                                        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                                            <div className="p-4 bg-white border border-slate-200 rounded-xl flex flex-col gap-3">
                                                <div className="flex items-center gap-3">
                                                    <FileText className="text-blue-600 flex-shrink-0" size={24} />
                                                    <div className="min-w-0 flex-1">
                                                        <span className="block text-xs font-semibold text-slate-500">Government ID</span>
                                                        <span className="block text-xs font-bold text-slate-800 truncate">{formData.governmentId?.name || (existingDocuments.governmentId ? 'Previously uploaded' : 'Not Uploaded')}</span>
                                                    </div>
                                                </div>
                                                {previews.governmentId && formData.governmentId?.type?.startsWith('image/') && (
                                                    <div className="w-full flex justify-center bg-slate-50 p-2 rounded-lg border border-slate-100">
                                                        <img src={previews.governmentId} alt="Government ID Preview" className="max-h-[120px] rounded object-contain" />
                                                    </div>
                                                )}
                                            </div>
                                            <div className="p-4 bg-white border border-slate-200 rounded-xl flex flex-col gap-3">
                                                <div className="flex items-center gap-3">
                                                    <FileText className="text-blue-600 flex-shrink-0" size={24} />
                                                    <div className="min-w-0 flex-1">
                                                        <span className="block text-xs font-semibold text-slate-500">Proof of Address</span>
                                                        <span className="block text-xs font-bold text-slate-800 truncate">{formData.proofOfAddress?.name || (existingDocuments.proofOfAddress ? 'Previously uploaded' : 'Not Uploaded')}</span>
                                                    </div>
                                                </div>
                                                {previews.proofOfAddress && formData.proofOfAddress?.type?.startsWith('image/') && (
                                                    <div className="w-full flex justify-center bg-slate-50 p-2 rounded-lg border border-slate-100">
                                                        <img src={previews.proofOfAddress} alt="Proof of Address Preview" className="max-h-[120px] rounded object-contain" />
                                                    </div>
                                                )}
                                            </div>
                                        </div>
                                    </div>

                                    {/* Payout Methods Summary Header with Edit */}
                                    <div className="flex justify-between items-center pb-2 border-b border-slate-200">
                                        <h3 className="text-sm font-bold text-slate-900 uppercase tracking-wider">Verified Payout Methods</h3>
                                        <button
                                            type="button"
                                            onClick={() => {
                                                setCurrentStep(4);
                                                setCameFromReview(true);
                                            }}
                                            className="inline-flex items-center gap-1 text-xs font-bold text-blue-600 hover:text-blue-700 bg-blue-50 hover:bg-blue-100 px-2 py-1 rounded transition-colors"
                                        >
                                            <Pencil size={11} /> Edit
                                        </button>
                                    </div>

                                    {/* Payout Summary */}
                                    <div className="space-y-3">
                                        {mtnState.verified && (
                                            <div className="p-4 bg-amber-50 border border-amber-200 rounded-xl flex items-center justify-between">
                                                <div className="flex items-center gap-3">
                                                    <Smartphone size={22} className="text-amber-600 shrink-0" />
                                                    <div>
                                                        <span className="text-xs font-extrabold text-amber-900 block">MTN Mobile Money Payout Number</span>
                                                        <span className="text-[11px] font-semibold text-amber-700">{mtnState.number} ({mtnState.registeredName || 'Verified MTN Account'})</span>
                                                    </div>
                                                </div>
                                                <span className="px-2.5 py-1 bg-amber-600 text-white font-extrabold text-[10px] uppercase rounded-md">
                                                    Verified
                                                </span>
                                            </div>
                                        )}

                                        {orangeState.verified && (
                                            <div className="p-4 bg-orange-50 border border-orange-200 rounded-xl flex items-center justify-between">
                                                <div className="flex items-center gap-3">
                                                    <Smartphone size={22} className="text-orange-600 shrink-0" />
                                                    <div>
                                                        <span className="text-xs font-extrabold text-orange-900 block">Orange Money Payout Number</span>
                                                        <span className="text-[11px] font-semibold text-orange-700">{orangeState.number} ({orangeState.registeredName || 'Verified Orange Account'})</span>
                                                    </div>
                                                </div>
                                                <span className="px-2.5 py-1 bg-orange-600 text-white font-extrabold text-[10px] uppercase rounded-md">
                                                    Verified
                                                </span>
                                            </div>
                                        )}

                                        {stripeStatus.connected && (
                                            <div className="p-4 bg-purple-50 border border-purple-200 rounded-xl flex items-center justify-between">
                                                <div className="flex items-center gap-3">
                                                    <CheckCircle2 size={22} className="text-purple-600 shrink-0" />
                                                    <div>
                                                        <span className="text-xs font-extrabold text-purple-900 block">Stripe Connect Account</span>
                                                        <span className="text-[11px] font-semibold text-purple-700">Account ID: {stripeStatus.stripeAccountId || 'Connected'}</span>
                                                    </div>
                                                </div>
                                                <span className="px-2.5 py-1 bg-purple-600 text-white font-extrabold text-[10px] uppercase rounded-md">
                                                    Active
                                                </span>
                                            </div>
                                        )}
                                    </div>

                                </div>
                                
                                <div className="bg-blue-50 border border-blue-200 rounded-2xl p-4 flex gap-3 items-start">
                                    <CheckCircle2 className="text-blue-600 flex-shrink-0 mt-0.5" size={18} />
                                    <p className="text-xs text-blue-800 font-medium leading-relaxed">
                                        Please review all information above carefully before submission. Once submitted, your profile will be sent to the administrator for review and approval.
                                    </p>
                                </div>
                            </div>
                        )}

                        {/* Navigation Buttons */}
                        <div className="flex items-center justify-between pt-8 mt-8 border-t border-slate-100">
                            {currentStep > 1 ? (
                                <button
                                    key="btn-back"
                                    type="button"
                                    onClick={handleBack}
                                    className="inline-flex items-center gap-2 px-6 py-3 rounded-xl border border-slate-200 text-sm font-bold text-slate-700 hover:bg-slate-50 transition-colors cursor-pointer"
                                >
                                    <ChevronLeft size={18} /> Back
                                </button>
                            ) : <div />}

                            {currentStep < 5 ? (
                                <button
                                    key="btn-next"
                                    type="button"
                                    onClick={handleNext}
                                    className="inline-flex items-center gap-2 px-8 py-3 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-sm font-bold shadow-md transition-all ml-auto cursor-pointer"
                                >
                                    {cameFromReview ? "Save & Return to Review" : "Next"} <ChevronRight size={18} />
                                </button>
                            ) : (
                                <button
                                    key="btn-submit"
                                    type="submit"
                                    disabled={loading}
                                    className="inline-flex items-center gap-2 px-8 py-3 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-sm font-bold shadow-md transition-all disabled:opacity-50 ml-auto cursor-pointer"
                                >
                                    {loading ? "Submitting..." : "Submit Onboarding"} <CheckCircle2 size={18} />
                                </button>
                            )}
                        </div>

                    </form>
                </div>

            </div>
        </div>
    );
};

export default LandlordOnboarding;
