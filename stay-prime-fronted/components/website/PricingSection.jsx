import React, { useState, useEffect, useRef } from 'react';
import { Link, useSearchParams, useNavigate } from 'react-router-dom';
import { useQueryClient } from '@tanstack/react-query';
import { Check, Home, Users, BarChart, ShieldCheck, Search, Heart, Calendar, Shield, Zap, X, MapPin, Loader2 } from 'lucide-react';
import toast from 'react-hot-toast';
import useAuth from '../../hooks/useAuth';
import subscriptionService from '../../api/services/subscriptionService';
import listingService from '../../api/services/listingService';
import { useGetPublicSubscriptionPlans } from '../../hooks/useSubscription';
import TableSkeleton from '../common/TableSkeleton';
import { ROUTES } from '../../routes/routeConstants';
import getImageUrl from '../../utils/imageUtils';
import dummyPic from '../../assets/images/dummy-pic.png';

const getBannerData = (tab) => {
  const isRenters = tab === 'renters';
  return {
    label: isRenters ? 'For Renters' : 'For Landlords',
    titleMain: isRenters ? 'Find your dream home ' : 'Boost any property ',
    titleHighlight: isRenters ? 'Fast and easy.' : 'Appear at the top.',
    description: isRenters
      ? 'Choose a plan that helps you search, save, and secure your next rental home.'
      : 'Listing properties is completely free. Voluntarily boost individual properties to feature them first on StayPrime.',
    buttonText: isRenters ? 'View Renter Pricing' : 'View Booster Plans',
    primaryColor: isRenters ? 'text-[#3B82F6]' : 'text-[#7C3AED]',
    primaryBg: isRenters ? 'bg-[#EFF6FF]' : 'bg-[#F8F5FF]',
    iconBg: isRenters ? 'bg-[#DBEAFE] text-[#3B82F6]' : 'bg-[#E9D5FF] text-[#7C3AED]',
    buttonClass: isRenters ? 'border-[#3B82F6] text-[#3B82F6] hover:bg-[#DBEAFE]' : 'border-[#7C3AED] text-[#7C3AED] hover:bg-[#E9D5FF]',
    features: isRenters ? [
      { icon: Search, title: 'Search All Listings', desc: 'Browse thousands of available properties' },
      { icon: Heart, title: 'Save Favorites', desc: 'Keep track of homes you love' },
      { icon: Calendar, title: 'Easy Scheduling', desc: 'Book tours with landlords directly' },
      { icon: Shield, title: 'Safe & Secure', desc: 'Verified listings for your peace of mind' }
    ] : [
      { icon: Home, title: 'List Properties Free', desc: 'Post rental or sale listings with zero subscription fee' },
      { icon: Zap, title: 'Top Placement', desc: 'Boosted properties appear first across website results' },
      { icon: BarChart, title: 'Boost Per Property', desc: 'Promote multiple properties individually as needed' },
      { icon: ShieldCheck, title: 'Clear Expiry Control', desc: 'Each boost runs for its fixed duration automatically' }
    ]
  };
};

const safeParseFeatures = (features) => {
  if (Array.isArray(features)) return features;
  if (!features) return [];
  try {
    const parsed = JSON.parse(features);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
};

const isListingActivelyBoosted = (listing) =>
  Boolean(
    listing?.isActivelyBoosted ||
    (listing?.boostExpiresAt && new Date(listing.boostExpiresAt) > new Date())
  );

const PricingSection = () => {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const { isAuthenticated, user } = useAuth();
  const [searchParams] = useSearchParams();
  const preselectedListingId = searchParams.get('listingId') || searchParams.get('listing_id') || '';
  const initialTab =
    searchParams.get('type') === 'landlord' ||
    searchParams.get('tab') === 'landlords' ||
    Boolean(preselectedListingId)
      ? 'landlords'
      : 'renters';

  const [activeTab, setActiveTab] = useState(initialTab);
  const [animateState, setAnimateState] = useState('entered');
  const [displayTab, setDisplayTab] = useState(initialTab);
  const [selectedPlanIndex, setSelectedPlanIndex] = useState(0);

  // Property selector modal state for landlord boost purchases
  const [boostModalPlan, setBoostModalPlan] = useState(null);
  const [landlordProperties, setLandlordProperties] = useState([]);
  const [loadingProperties, setLoadingProperties] = useState(false);
  const [selectedListingId, setSelectedListingId] = useState(preselectedListingId);
  const [isInitiatingCheckout, setIsInitiatingCheckout] = useState(false);
  const confirmedSessionRef = useRef(null);

  useEffect(() => {
    const tabParam =
      searchParams.get('type') === 'landlord' ||
      searchParams.get('tab') === 'landlords' ||
      Boolean(searchParams.get('listingId') || searchParams.get('listing_id'))
        ? 'landlords'
        : 'renters';
    setActiveTab(tabParam);
    setDisplayTab(tabParam);
    if (preselectedListingId) {
      setSelectedListingId(preselectedListingId);
    }
  }, [searchParams, preselectedListingId]);

  // Handle Stripe Success Callback Redirect Verification (once per session_id)
  useEffect(() => {
    const sessionId = searchParams.get('session_id');
    const planId = searchParams.get('plan_id');
    const listingId = searchParams.get('listing_id');
    if (sessionId && planId && confirmedSessionRef.current !== sessionId) {
      confirmedSessionRef.current = sessionId;
      const confirmPayment = async () => {
        try {
          toast.loading("Verifying payment and activating your plan...", { id: "checkout-confirm" });
          const res = await subscriptionService.purchasePlan(planId, sessionId, 'stripe', listingId || null);
          toast.dismiss("checkout-confirm");
          if (res?.success) {
            queryClient.invalidateQueries({ queryKey: ['myActiveBoosts'] });
            queryClient.invalidateQueries({ queryKey: ['myActiveSubscription'] });
            queryClient.invalidateQueries({ queryKey: ['mySubscriptionHistory'] });
            queryClient.invalidateQueries({ queryKey: ['myLandlordListings'] });
            queryClient.invalidateQueries({ queryKey: ['landlordPropertyDetail'] });
            toast.success(listingId ? "Property boost activated successfully!" : "Subscription plan activated successfully!");
            const cleanUrl = window.location.pathname + (searchParams.get('tab') ? `?tab=${searchParams.get('tab')}` : '');
            window.history.replaceState({}, document.title, cleanUrl);
            setTimeout(() => {
              navigate(ROUTES.MyPlans);
            }, 800);
          } else {
            toast.error(res?.message || "Failed to confirm purchase. Please contact support.");
          }
        } catch (err) {
          toast.dismiss("checkout-confirm");
          console.error("Confirmation error:", err);
          toast.error(err?.response?.data?.message || "Failed to confirm purchase.");
        }
      };
      confirmPayment();
    }
  }, [searchParams, navigate]);

  const { data: apiPlansData, isLoading } = useGetPublicSubscriptionPlans(displayTab);

  const handleTabChange = (tab) => {
    if (activeTab === tab) return;
    setActiveTab(tab);
    setAnimateState('exiting');
    setTimeout(() => {
      setDisplayTab(tab);
      setSelectedPlanIndex(0);
      setAnimateState('entering');
      setTimeout(() => setAnimateState('entered'), 30);
    }, 200);
  };

  const getAnimationClass = () => {
    if (animateState === 'exiting' || animateState === 'entering') {
      return 'opacity-0 scale-[0.98] translate-y-4';
    }
    return 'opacity-100 scale-100 translate-y-0';
  };

  const isRenters = displayTab === 'renters';
  const primaryColor = isRenters ? '#3B82F6' : '#7C3AED';

  const plansArray = Array.isArray(apiPlansData)
    ? apiPlansData
    : (apiPlansData?.items || apiPlansData?.data || []);

  const displayedPlansArray = plansArray.slice(0, 3);

  const currentPlans = displayedPlansArray.length > 0 ? displayedPlansArray.map((p, index) => {
    const isCenter = index === selectedPlanIndex || displayedPlansArray.length === 1;
    const isFree = Number(p.price) === 0;

    const activeBtnClass = isRenters ? 'bg-[#2563EB] hover:bg-blue-700 text-white' : 'bg-[#7C3AED] hover:bg-purple-700 text-white';
    const activeBorderColor = isRenters ? 'border-[#2563EB]' : 'border-[#7C3AED]';
    const inactiveBtnClass = isRenters
      ? 'bg-white text-[#2563EB] border border-[#2563EB] hover:bg-blue-50'
      : 'bg-white text-[#7C3AED] border border-[#7C3AED] hover:bg-purple-50';
    const sideBorder = isRenters ? 'border-[#93C5FD]' : 'border-[#C4B5FD]';

    return {
      id: p.id,
      name: p.name,
      description: p.description || (isRenters ? "Plan tailored for home search" : "Boost 1 approved property to the top of StayPrime"),
      price: `XAF ${Number(p.price).toLocaleString()}`,
      durationDays: p.durationDays,
      buttonText: isFree ? "Current Plan" : (isRenters ? "Buy Plan" : "Select Property & Boost"),
      buttonStyle: isCenter ? activeBtnClass : inactiveBtnClass,
      borderColor: isCenter ? activeBorderColor : sideBorder,
      isPopular: isCenter,
      isFree,
      features: safeParseFeatures(p.features),
      originalPlan: p
    };
  }) : [];

  const startStripeCheckout = async (plan, listingId = null) => {
    try {
      setIsInitiatingCheckout(true);
      toast.loading("Redirecting to secure Stripe Checkout...", { id: "checkout-redirect" });
      const res = await subscriptionService.createPaymentIntent(plan.id, listingId);
      toast.dismiss("checkout-redirect");

      if (res?.success && res.data?.checkoutUrl) {
        window.location.href = res.data.checkoutUrl;
      } else {
        toast.error(res?.message || "Failed to initiate payment. Please try again.");
      }
    } catch (err) {
      toast.dismiss("checkout-redirect");
      console.error("Checkout session initiation error:", err);
      toast.error(err?.response?.data?.message || "Failed to initiate payment. Please try again.");
    } finally {
      setIsInitiatingCheckout(false);
    }
  };

  const openLandlordBoostModal = async (plan) => {
    setBoostModalPlan(plan);
    setLoadingProperties(true);
    try {
      const res = await listingService.getMyListings({ filter: 'approved', limit: 100, page: 1 });
      const items = res?.data?.items || res?.items || [];
      const eligible = items.filter((item) => {
        if (item.isArchived) return false;
        if (item.purpose === 'sale') return item.saleStatus !== 'sold';
        return !item.isBooked;
      });
      setLandlordProperties(eligible);

      const preselectedEligible = preselectedListingId
        ? eligible.find((item) => String(item.listingId) === String(preselectedListingId) && !isListingActivelyBoosted(item))
        : null;
      if (preselectedEligible) {
        setSelectedListingId(preselectedEligible.listingId);
      } else {
        const firstAvailable = eligible.find((item) => !isListingActivelyBoosted(item));
        setSelectedListingId(firstAvailable ? firstAvailable.listingId : '');
      }
    } catch (err) {
      console.error("Failed to fetch landlord properties:", err);
      toast.error("Could not load your approved properties.");
      setLandlordProperties([]);
    } finally {
      setLoadingProperties(false);
    }
  };

  const handleBuyPlan = async (plan) => {
    if (plan.isFree) return;

    if (!isAuthenticated) {
      toast.error("Please log in to continue.");
      navigate('/login');
      return;
    }

    if (user?.role === 'landlord' && user?.isVerified !== 'approved') {
      toast.error('Your landlord account must be approved before you can boost a property.');
      return;
    }

    const planRole = plan.originalPlan.userType;
    if (planRole !== 'both' && user?.role !== planRole) {
      const displayRole = planRole === 'tenant' ? 'Renter' : 'Landlord';
      toast.error(`This plan is only available for ${displayRole} accounts.`);
      return;
    }

    if (user?.role === 'landlord') {
      await openLandlordBoostModal(plan);
      return;
    }

    await startStripeCheckout(plan);
  };

  const handleConfirmBoostCheckout = async () => {
    if (!boostModalPlan) return;
    if (!selectedListingId) {
      toast.error("Please select an approved property to boost.");
      return;
    }
    const target = landlordProperties.find((p) => String(p.listingId) === String(selectedListingId));
    if (target && isListingActivelyBoosted(target)) {
      toast.error("This property already has an active boost.");
      return;
    }
    await startStripeCheckout(boostModalPlan, selectedListingId);
  };

  const bannerData = getBannerData(displayTab);

  return (
    <div className="w-full font-['Inter',sans-serif]">

      {/* Toggle Buttons & Header */}
      <section className="w-full pt-16 pb-8 px-6 lg:px-16 max-w-6xl mx-auto">
        <div className="flex justify-center mb-8 gap-2 sm:gap-4 px-2">
          <button
            className={`flex-1 sm:flex-initial px-4 sm:px-12 py-3 sm:py-3.5 text-xs sm:text-base font-bold rounded-md border transition-all duration-300 active:scale-95 whitespace-nowrap ${
              activeTab === 'renters'
                ? 'bg-[#3B82F6] border-[#3B82F6] text-white shadow-md hover:bg-[#2563EB]'
                : 'bg-white border-transparent text-gray-400 hover:text-gray-700 hover:bg-gray-50'
            }`}
            onClick={() => handleTabChange('renters')}
          >
            For Renters
          </button>
          <button
            className={`flex-1 sm:flex-initial px-4 sm:px-12 py-3 sm:py-3.5 text-xs sm:text-base font-bold rounded-md border transition-all duration-300 active:scale-95 whitespace-nowrap ${
              activeTab === 'landlords'
                ? 'bg-[#7C3AED] border-[#7C3AED] text-white shadow-md hover:bg-[#6D28D9]'
                : 'bg-white border-transparent text-gray-400 hover:text-gray-700 hover:bg-gray-50'
            }`}
            onClick={() => handleTabChange('landlords')}
          >
            For Landlords
          </button>
        </div>

        <div className="text-center">
          <h2 className="text-2xl font-semibold tracking-tight text-gray-900 mb-2">
            {activeTab === 'renters' ? 'Plans for Renters' : 'Property Booster Plans for Landlords'}
          </h2>
          <p className="text-gray-600 text-sm md:text-base leading-relaxed">
            {activeTab === 'renters'
              ? 'Find the right plan to match your needs.'
              : 'Listing properties is free. Voluntarily boost any approved property to appear first on StayPrime — starting at XAF 3,500 for 7 days.'}
          </p>
          {displayTab === 'landlords' && preselectedListingId && (
            <div className="mt-3 inline-flex items-center gap-2 rounded-full bg-amber-50 border border-amber-200 px-4 py-1.5 text-xs font-bold text-amber-800">
              <Zap size={13} className="fill-amber-500 text-amber-500" />
              <span>Selected property to boost: {preselectedListingId}</span>
            </div>
          )}
          {displayTab === 'landlords' && isAuthenticated && user?.role === 'landlord' && user?.isVerified !== 'approved' && (
            <p className="mt-3 text-sm font-semibold text-amber-700" role="status">
              Your landlord onboarding must be approved before you can boost a property.{' '}
              <Link className="underline" to={user?.isFirstTime || user?.isVerified === 'rejected' ? ROUTES.LandlordOnboarding : ROUTES.OnboardingSuccess}>View onboarding status</Link>
            </p>
          )}
        </div>
      </section>

      {/* Pricing Grid */}
      <section className="w-full pb-20 pt-10 px-6 lg:px-16 max-w-6xl mx-auto">
        {isLoading ? (
          <div className="py-6">
            <div className="overflow-x-auto">
              <table className="w-full">
                <tbody>
                  <TableSkeleton columns={3} rows={6} />
                </tbody>
              </table>
            </div>
          </div>
        ) : currentPlans.length > 0 ? (
          <div className={`flex flex-col lg:flex-row items-center justify-center gap-6 lg:gap-0 lg:items-stretch relative transition-all duration-300 ease-out origin-top ${getAnimationClass()}`}>
            {currentPlans.map((plan, index) => {
              const isCenter = index === selectedPlanIndex || currentPlans.length === 1;
              return (
                <div
                  key={plan.id || index}
                  onClick={() => setSelectedPlanIndex(index)}
                  className={`relative flex flex-col w-full lg:w-1/3 bg-white border ${plan.borderColor} transition-all duration-300 cursor-pointer ${
                    isCenter
                      ? 'z-10 lg:scale-105 lg:-my-4 shadow-xl rounded-lg'
                      : 'z-0 lg:scale-100 shadow-sm rounded-lg hover:shadow-md hover:-translate-y-1'
                  }`}
                  style={{ borderWidth: '1px' }}
                >
                  <div className="p-8">
                    {!isRenters && (
                      <span className="inline-flex items-center gap-1 rounded-full bg-amber-50 border border-amber-200 px-2.5 py-0.5 text-[10px] font-bold uppercase tracking-wider text-amber-700 mb-3">
                        <Zap size={10} className="fill-amber-500 text-amber-500" />
                        Per Property Boost
                      </span>
                    )}
                    <h3 className="text-xl font-semibold text-gray-900 mb-4">{plan.name}</h3>
                    <div className="flex items-baseline gap-1 mb-6">
                      <span className="text-3xl font-semibold tracking-tight text-gray-900">{plan.price}</span>
                      <span className="text-sm font-medium text-gray-700">/ {plan.durationDays} Days</span>
                    </div>

                    <button
                      onClick={(e) => { e.stopPropagation(); handleBuyPlan(plan); }}
                      disabled={plan.isFree}
                      className={`w-full py-2.5 rounded-sm font-semibold text-sm transition-colors disabled:opacity-60 disabled:cursor-default ${plan.buttonStyle}`}
                    >
                      {plan.buttonText}
                    </button>
                  </div>

                  <div className="px-8 pb-8 flex-1">
                    {plan.description ? (
                      <div
                        className="prose prose-sm max-w-none text-gray-700 text-xs leading-relaxed font-medium break-words overflow-wrap-anywhere whitespace-normal"
                        dangerouslySetInnerHTML={{ __html: plan.description }}
                      />
                    ) : (
                      <ul className="space-y-4">
                        {plan.features.map((feature, fIndex) => (
                          <li key={fIndex} className="flex items-center gap-3">
                            <div
                              className="w-4 h-4 rounded-full flex items-center justify-center shrink-0"
                              style={{ backgroundColor: primaryColor }}
                            >
                              <Check size={10} className="text-white" strokeWidth={3} />
                            </div>
                            <span className="text-sm font-normal leading-relaxed text-gray-700 break-words">{feature}</span>
                          </li>
                        ))}
                      </ul>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        ) : (
          <div className="text-center py-12 bg-white rounded-lg border border-gray-100 shadow-sm">
            <p className="text-gray-500 font-medium">No plans available.</p>
          </div>
        )}
      </section>

      {/* Feature Banner */}
      <div className={`w-full transition-colors duration-300 ease-out ${bannerData.primaryBg} py-12 my-6`}>
        <div className={`max-w-7xl mx-auto px-6 lg:px-16 flex flex-col lg:flex-row items-center gap-10 transition-all duration-300 ease-out origin-top ${getAnimationClass()}`}>

          {/* Left Side */}
          <div className="lg:w-1/3 space-y-4 text-center lg:text-left">
            <h4 className="font-bold text-gray-900 text-sm tracking-wide">{bannerData.label}</h4>
            <h2 className="text-2xl lg:text-3xl font-semibold tracking-tight text-gray-900 leading-tight">
              {bannerData.titleMain}
              <br className="hidden lg:block" />
              <span className={bannerData.primaryColor}>{bannerData.titleHighlight}</span>
            </h2>
            <p className="text-sm font-medium text-gray-700 leading-relaxed lg:max-w-sm mx-auto lg:mx-0">
              {bannerData.description}
            </p>
          </div>

          {/* Right Side: Features */}
          <div className="lg:w-2/3 grid grid-cols-2 lg:grid-cols-4 gap-6 lg:gap-4 w-full">
            {bannerData.features.map((feature, i) => {
              const Icon = feature.icon;
              return (
                <div key={i} className="flex flex-col items-center text-center space-y-3">
                  <div className={`w-14 h-14 rounded-full flex items-center justify-center ${bannerData.iconBg}`}>
                    <Icon size={28} strokeWidth={2.5} />
                  </div>
                  <h4 className="font-bold text-gray-900 text-sm leading-tight px-2">{feature.title}</h4>
                  <p className="text-xs text-gray-600 font-medium max-w-[140px] leading-relaxed">
                    {feature.desc}
                  </p>
                </div>
              );
            })}
          </div>
        </div>
      </div>

      {/* Landlord Property Selection Modal */}
      {boostModalPlan && (
        <div
          className="fixed inset-0 z-[9999] bg-slate-900/60 backdrop-blur-sm flex items-center justify-center p-4"
          onClick={() => !isInitiatingCheckout && setBoostModalPlan(null)}
        >
          <div
            className="bg-white rounded-2xl max-w-xl w-full max-h-[85vh] overflow-hidden shadow-2xl border border-gray-100 flex flex-col"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-start justify-between p-5 border-b border-gray-100">
              <div>
                <div className="inline-flex items-center gap-1.5 text-amber-600 text-[11px] font-bold uppercase tracking-wider mb-1">
                  <Zap size={13} className="fill-amber-500 text-amber-500" />
                  Select Property to Boost
                </div>
                <h3 className="text-lg font-bold text-gray-900">
                  {boostModalPlan.name} — {boostModalPlan.price} / {boostModalPlan.durationDays} Days
                </h3>
                <p className="text-xs text-gray-500 mt-0.5">
                  Choose which approved property should appear at the top of StayPrime.
                </p>
              </div>
              <button
                type="button"
                onClick={() => setBoostModalPlan(null)}
                disabled={isInitiatingCheckout}
                className="p-1.5 rounded-full hover:bg-gray-100 text-gray-500"
              >
                <X size={18} />
              </button>
            </div>

            <div className="p-5 overflow-y-auto flex-1 space-y-3">
              {loadingProperties ? (
                <div className="py-12 flex flex-col items-center justify-center text-gray-500 gap-2">
                  <Loader2 size={24} className="animate-spin text-[#7C3AED]" />
                  <span className="text-xs font-medium">Loading your approved properties...</span>
                </div>
              ) : landlordProperties.length === 0 ? (
                <div className="py-10 text-center space-y-3 bg-gray-50 rounded-xl border border-dashed border-gray-200 px-4">
                  <Home size={28} className="mx-auto text-gray-400" />
                  <h4 className="font-bold text-gray-900 text-sm">No Eligible Approved Properties</h4>
                  <p className="text-xs text-gray-500 max-w-sm mx-auto">
                    Only approved, active (non-archived, non-booked, non-sold) properties can be boosted. Add a property for free and wait for admin approval first.
                  </p>
                  <button
                    type="button"
                    onClick={() => navigate(ROUTES.LandlordAddProperty)}
                    className="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-primary text-white text-xs font-bold hover:bg-blue-700"
                  >
                    Add Property Free
                  </button>
                </div>
              ) : (
                landlordProperties.map((prop) => {
                  const activeBoost = isListingActivelyBoosted(prop);
                  const isSelected = String(selectedListingId) === String(prop.listingId);
                  return (
                    <button
                      key={prop.listingId}
                      type="button"
                      disabled={activeBoost || isInitiatingCheckout}
                      onClick={() => setSelectedListingId(prop.listingId)}
                      className={`w-full text-left p-3 rounded-xl border-2 transition-all flex items-center gap-3 ${
                        activeBoost
                          ? 'border-gray-200 bg-gray-50 opacity-65 cursor-not-allowed'
                          : isSelected
                          ? 'border-[#7C3AED] bg-purple-50/50 shadow-sm'
                          : 'border-gray-200 hover:border-purple-300 bg-white cursor-pointer'
                      }`}
                    >
                      <img
                        src={getImageUrl(prop.images)}
                        alt={prop.title}
                        onError={(e) => { e.currentTarget.onerror = null; e.currentTarget.src = dummyPic; }}
                        className="w-16 h-16 rounded-lg object-cover bg-gray-100 shrink-0"
                      />
                      <div className="min-w-0 flex-1">
                        <div className="flex items-center gap-2 flex-wrap">
                          <span className="font-bold text-gray-900 text-sm truncate">{prop.title}</span>
                          <span className="text-[10px] font-bold uppercase px-2 py-0.5 rounded bg-blue-50 text-blue-700">
                            {prop.purpose === 'sale' ? 'For Sale' : 'For Rent'}
                          </span>
                        </div>
                        <div className="flex items-center gap-1 text-xs text-gray-500 mt-0.5 truncate">
                          <MapPin size={12} className="shrink-0" />
                          <span className="truncate">{prop.city || prop.address1 || 'Location N/A'}</span>
                          <span>•</span>
                          <span className="font-mono text-[11px]">{prop.listingId}</span>
                        </div>
                        {activeBoost && (
                          <span className="mt-1 inline-flex items-center gap-1 text-[10px] font-bold text-amber-700 bg-amber-50 border border-amber-200 px-2 py-0.5 rounded-full">
                            <Zap size={10} className="fill-amber-500 text-amber-500" />
                            Already boosted until {new Date(prop.boostExpiresAt).toLocaleDateString()}
                          </span>
                        )}
                      </div>
                      {!activeBoost && (
                        <div className={`w-5 h-5 rounded-full border-2 flex items-center justify-center shrink-0 ${
                          isSelected ? 'border-[#7C3AED] bg-[#7C3AED]' : 'border-gray-300'
                        }`}>
                          {isSelected && <Check size={12} className="text-white" strokeWidth={3} />}
                        </div>
                      )}
                    </button>
                  );
                })
              )}
            </div>

            <div className="p-5 border-t border-gray-100 bg-gray-50 flex items-center justify-end gap-3">
              <button
                type="button"
                onClick={() => setBoostModalPlan(null)}
                disabled={isInitiatingCheckout}
                className="px-4 py-2.5 rounded-lg text-xs font-bold text-gray-700 bg-white border border-gray-200 hover:bg-gray-100"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={handleConfirmBoostCheckout}
                disabled={isInitiatingCheckout || !selectedListingId || loadingProperties || landlordProperties.length === 0}
                className="px-5 py-2.5 rounded-lg text-xs font-bold text-white bg-[#7C3AED] hover:bg-[#6D28D9] disabled:opacity-50 inline-flex items-center gap-2"
              >
                {isInitiatingCheckout ? (
                  <>
                    <Loader2 size={14} className="animate-spin" /> Redirecting...
                  </>
                ) : (
                  <>
                    <Zap size={14} className="fill-white" /> Pay {boostModalPlan.price} via Stripe
                  </>
                )}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default PricingSection;
