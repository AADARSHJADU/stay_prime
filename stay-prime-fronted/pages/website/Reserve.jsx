import React, { useState, useEffect } from 'react';
import { useParams, Link, useNavigate } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import {
  MapPin, Star, User, Mail, Calendar, ArrowLeft, Building, Loader2, CheckCircle2, ShieldCheck, Home, Lock, CreditCard, AlertCircle
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';
import listingService from '../../api/services/listingService';
import bookingService from '../../api/services/bookingService';
import api from '../../api/services/api';
import useAuth from '../../hooks/useAuth';
import toast from 'react-hot-toast';
import config from '../../config/env';
import dummyPic from '../../assets/images/dummy-pic.png';
import getImageUrl from '../../utils/imageUtils';

const Reserve = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const { user, isAuthenticated } = useAuth();
  const [isSubmitting, setIsSubmitting] = useState(false);

  // Short stay payment states
  const [selectedGateway, setSelectedGateway] = useState('mtn');
  const [payerMobileNumber, setPayerMobileNumber] = useState('');
  const [stripeKey, setStripeKey] = useState(null);
  const [stripeLoaded, setStripeLoaded] = useState(false);
  const [stripeInstance, setStripeInstance] = useState(null);
  const [cardElement, setCardElement] = useState(null);
  const [pollingStatus, setPollingStatus] = useState(null); // 'checking' | 'success' | 'failed' | null
  const [pollingMessage, setPollingMessage] = useState('');

  // Fetch Property Details
  const { data: listingData, isLoading } = useQuery({
    queryKey: ['propertyDetail', id],
    queryFn: async () => {
      const res = await listingService.getListingDetails(id);
      return res.data || res;
    },
    enabled: !!id,
    staleTime: 5 * 60 * 1000,
  });

  const property = listingData || {};
  const rawStayType = property.stayType || '';
  const isShortStay = String(rawStayType).toLowerCase().includes('short');
  const isLongStay = !isShortStay;

  const totalAmount = Number(property.rentPrice || 0) + Number(property.securityDeposit || 0);

  // Dynamic Stripe.js Script Loading
  useEffect(() => {
    if (isShortStay) {
      if (window.Stripe) {
        setStripeLoaded(true);
      } else {
        const script = document.createElement('script');
        script.src = 'https://js.stripe.com/v3/';
        script.async = true;
        script.onload = () => setStripeLoaded(true);
        document.body.appendChild(script);
      }
    }
  }, [isShortStay]);

  // Fetch Stripe public key if short stay
  useEffect(() => {
    const fetchStripeKey = async () => {
      try {
        const res = await api.get('/common/payments/stripe-key');
        if (res?.data?.stripePublicKey) {
          setStripeKey(res.data.stripePublicKey);
        }
      } catch (err) {
        console.error("Failed to load Stripe key", err);
      }
    };
    if (isShortStay) {
      fetchStripeKey();
    }
  }, [isShortStay]);

  // Initialize a single instance of Stripe
  useEffect(() => {
    if (stripeKey && stripeLoaded && window.Stripe && !stripeInstance) {
      setStripeInstance(window.Stripe(stripeKey));
    }
  }, [stripeKey, stripeLoaded, stripeInstance]);

  // Mount Stripe Elements Card Input
  useEffect(() => {
    let card;
    if (selectedGateway === 'stripe' && stripeInstance) {
      const elements = stripeInstance.elements();
      card = elements.create('card', {
        style: {
          base: {
            fontSize: '14px',
            color: '#1e293b',
            fontFamily: 'sans-serif',
            '::placeholder': {
              color: '#94a3b8',
            },
          },
        },
      });

      // Delay mount slightly to ensure the DOM node exists
      const timer = setTimeout(() => {
        const cardNode = document.getElementById('card-element');
        if (cardNode) {
          card.mount('#card-element');
          setCardElement(card);

          card.on('change', (event) => {
            const displayError = document.getElementById('card-errors');
            if (displayError) {
              displayError.textContent = event.error ? event.error.message : '';
            }
          });
        }
      }, 100);

      return () => {
        clearTimeout(timer);
        if (card) {
          card.destroy();
        }
      };
    }
  }, [selectedGateway, stripeInstance]);

  // Booking form states pre-filled with logged-in user profile info
  const formData = {
    fullName: user?.name || user?.fullName || 'Logged User',
    email: user?.email || '',
    country: 'India',
    phone: user?.mobile || user?.phone || 'N/A',
  };

  const pollPaymentStatus = (paymentId) => {
    let attempts = 0;
    const interval = setInterval(async () => {
      attempts++;
      if (attempts > 30) {
        clearInterval(interval);
        setPollingStatus('failed');
        setPollingMessage('Payment confirmation timeout. Please check your transaction history.');
        toast.error('Payment confirmation timed out.');
        setIsSubmitting(false);
        return;
      }

      try {
        const res = await api.get(`/tenant/payments/status/${paymentId}`);
        const status = res?.data?.status || res?.status;
        if (status === 'successful') {
          clearInterval(interval);
          setPollingStatus('success');
          setPollingMessage('Payment confirmed! Your reservation is complete.');
          toast.success('Payment confirmed successfully!');
          setTimeout(() => {
            navigate(ROUTES.MyBookings);
          }, 2000);
        } else if (status === 'failed') {
          clearInterval(interval);
          setPollingStatus('failed');
          setPollingMessage('Payment failed or cancelled. Please try again.');
          toast.error('Payment failed.');
          setIsSubmitting(false);
        }
      } catch (err) {
        console.error('Polling error:', err);
      }
    }, 3000);
    return interval;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!isAuthenticated) {
      toast.error('Please log in to complete your reservation.');
      navigate(ROUTES.Login);
      return;
    }

    setIsSubmitting(true);

    if (isLongStay) {
      // Long stay = apply and pay at property (free registration)
      try {
        const targetId = property.listingId || id || property.id;
        const res = await bookingService.applyLongStayBooking(targetId);
        if (res?.data || res?.success) {
          toast.success('Long Stay Reservation submitted! Pay at property upon move-in.');
          navigate(ROUTES.MyBookings);
        }
      } catch (err) {
        console.error('Booking submission error:', err);
        toast.error(err?.response?.data?.message || err?.message || 'Failed to submit reservation.');
      } finally {
        setIsSubmitting(false);
      }
    } else {
      // Short stay = Online collection (MTN MoMo, Orange Money, or Stripe Card)
      if ((selectedGateway === 'mtn' || selectedGateway === 'orange') && !payerMobileNumber.trim()) {
        toast.error('Please enter your mobile money phone number for payment.');
        setIsSubmitting(false);
        return;
      }

      setPollingStatus('checking');
      setPollingMessage(
        selectedGateway === 'stripe'
          ? 'Initiating card checkout session...'
          : `Sending ${selectedGateway.toUpperCase()} payment prompt to your phone...`
      );

      try {
        const targetId = property.listingId || id || property.id;
        const initRes = await api.post('/tenant/payments/initiate', {
          listingId: targetId,
          amount: totalAmount,
          paymentGateway: selectedGateway,
          payerMobileNumber: payerMobileNumber.trim() || 'card',
          currency: 'XAF',
        });

        const payData = initRes?.data || initRes;

        if (selectedGateway === 'stripe') {
          // Stripe Card Elements flow
          if (!stripeInstance) {
            throw new Error('Stripe client is not initialized yet. Please wait a moment.');
          }

          setPollingMessage('Processing credit card authorization...');

          const stripeResult = await stripeInstance.confirmCardPayment(payData.clientSecret, {
            payment_method: {
              card: cardElement,
              billing_details: {
                name: formData.fullName,
                email: formData.email,
              },
            },
          });

          if (stripeResult.error) {
            setPollingStatus('failed');
            setPollingMessage(`Card Authorization Failed: ${stripeResult.error.message}`);
            toast.error(stripeResult.error.message);
            setIsSubmitting(false);
          } else {
            if (stripeResult.paymentIntent.status === 'succeeded') {
              setPollingMessage('Payment authorized successfully! Creating your booking details...');
              pollPaymentStatus(payData.paymentId);
            } else {
              setPollingStatus('failed');
              setPollingMessage('Card transaction could not be processed.');
              toast.error('Card transaction could not be processed.');
              setIsSubmitting(false);
            }
          }
        } else {
          // MTN or Orange Mobile Money prompt flow (Campay)
          setPollingMessage(`Prompt sent to ${payerMobileNumber}. Please approve the payment on your phone to complete reservation.`);
          pollPaymentStatus(payData.paymentId);
        }

      } catch (err) {
        console.error('Short stay payment setup error:', err);
        const errMsg = err?.response?.data?.message || err?.message || 'Failed to initiate payment.';
        setPollingStatus('failed');
        setPollingMessage(`Payment initiation failed: ${errMsg}`);
        toast.error(errMsg);
        setIsSubmitting(false);
      }
    }
  };

  const propertyImage = getImageUrl(property.images || property.image || property.imageUrl);
  const propertyTitle = property.title || 'Property Reservation';
  const propertyLocation = [property.address1, property.locality, property.city].filter(Boolean).join(', ') || 'Location N/A';
  const propertyPrice = property.rentPrice || 0;

  if (isLoading) {
    return (
      <div className="w-full min-h-[70vh] flex flex-col items-center justify-center py-20 bg-gray-50 font-sans">
        <Loader2 className="w-10 h-10 text-primary animate-spin mb-3" />
        <p className="text-gray-500 font-bold text-sm">Loading property details...</p>
      </div>
    );
  }

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-sans pb-24">

      {/* Top Navigation Backbar */}
      <div className="max-w-[1200px] mx-auto px-6 lg:px-8 pt-8">
        <button
          onClick={() => navigate(-1)}
          className="flex items-center gap-2 text-gray-600 hover:text-primary font-bold text-sm transition-colors mb-6 group cursor-pointer"
        >
          <ArrowLeft size={18} className="transition-transform group-hover:-translate-x-1" />
          <span>Back to Property Details</span>
        </button>
      </div>

      {/* Main Form Content */}
      <form
        onSubmit={handleSubmit}
        className="max-w-[1200px] mx-auto px-6 lg:px-8 grid grid-cols-1 lg:grid-cols-12 gap-8 items-start"
      >

        {/* Left Column: Summary & Property (4 Cols) */}
        <div className="lg:col-span-4 space-y-6">

          {/* Property Card */}
          <div className="bg-white rounded-2xl border border-gray-200 shadow-sm overflow-hidden">
            <img
              src={propertyImage}
              alt={propertyTitle}
              onError={(e) => { e.target.onerror = null; e.target.src = dummyPic; }}
              className="w-full h-48 object-cover"
            />
            <div className="p-5 space-y-3">
              <span className="bg-blue-50 text-blue-700 text-[10px] font-extrabold px-2.5 py-1 rounded-full uppercase border border-blue-100">
                {isLongStay ? 'Long Stay Property' : 'Short Stay Property'}
              </span>
              <h3 className="font-extrabold text-gray-900 text-[17px] leading-tight">
                {propertyTitle}
              </h3>
              <div className="flex items-center gap-1.5 text-[13px] text-gray-600 font-medium">
                <MapPin size={14} className="text-gray-900 flex-shrink-0" />
                <span className="truncate">{propertyLocation}</span>
              </div>

              <div className="border-t border-gray-100 pt-3 space-y-2">
                <div className="flex justify-between items-center text-xs font-semibold text-gray-600">
                  <span>Room rent</span>
                  <span>XAF {Number(property.rentPrice || 0).toLocaleString()}</span>
                </div>
                <div className="flex justify-between items-center text-xs font-semibold text-gray-600">
                  <span>Security deposit</span>
                  <span>XAF {Number(property.securityDeposit || 0).toLocaleString()}</span>
                </div>
                <div className="flex justify-between items-center pt-2 border-t border-dashed border-gray-200">
                  <span className="text-xs font-extrabold text-gray-900">Total Amount</span>
                  <span className="text-xl sm:text-2xl font-black text-gray-900">XAF {Number(totalAmount).toLocaleString()}</span>
                </div>
              </div>
            </div>
          </div>

          {/* Reservation Policy Note */}
          <div className="bg-blue-50/60 border border-blue-100 rounded-2xl p-5 space-y-2">
            <div className="flex items-center gap-2 text-blue-800 font-extrabold text-sm">
              <ShieldCheck size={18} />
              <span>{isLongStay ? 'Pay at Property Guarantee' : 'Secure Online Payment'}</span>
            </div>
            <p className="text-xs text-gray-600 font-medium leading-relaxed">
              {isLongStay
                ? 'For long stay properties, you appl y now and pay rent directly to the landlord at the property upon move-in.'
                : 'For short stay properties, online payment is required immediately to secure your booking slot.'}
            </p>
          </div>

        </div>

        {/* Right Column: Contact Info & Confirmation (8 Cols) */}
        <div className="lg:col-span-8 space-y-6">

          {/* Renter Contact Info (Read-Only / Blocked) */}
          <div className="bg-white rounded-2xl border border-gray-200 shadow-sm p-6 lg:p-8 space-y-6">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2.5 sm:gap-4 border-b border-gray-100 pb-4">
              <h2 className="text-xl font-extrabold text-gray-900">
                Your Personal Details
              </h2>
              <span className="text-[11px] font-bold text-gray-400 bg-gray-100 px-3 py-1 rounded-full flex items-center gap-1 w-fit shrink-0">
                <Lock size={12} /> Account Info Blocked
              </span>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
              <div className="space-y-2">
                <label className="text-xs font-extrabold text-gray-700 uppercase tracking-wider block">
                  Full Name
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-gray-400">
                    <User size={16} />
                  </div>
                  <input
                    type="text"
                    name="fullName"
                    readOnly
                    disabled
                    value={formData.fullName}
                    className="w-full pl-10 pr-4 py-3 rounded-xl border border-gray-200 bg-gray-100 text-gray-600 font-bold text-sm outline-none cursor-not-allowed"
                  />
                </div>
              </div>

              <div className="space-y-2">
                <label className="text-xs font-extrabold text-gray-700 uppercase tracking-wider block">
                  Email Address
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-gray-400">
                    <Mail size={16} />
                  </div>
                  <input
                    type="email"
                    name="email"
                    readOnly
                    disabled
                    value={formData.email}
                    className="w-full pl-10 pr-4 py-3 rounded-xl border border-gray-200 bg-gray-100 text-gray-600 font-bold text-sm outline-none cursor-not-allowed"
                  />
                </div>
              </div>

              <div className="space-y-2">
                <label className="text-xs font-extrabold text-gray-700 uppercase tracking-wider block">
                  Country/Region
                </label>
                <input
                  type="text"
                  name="country"
                  readOnly
                  disabled
                  value={formData.country}
                  className="w-full px-4 py-3 rounded-xl border border-gray-200 bg-gray-100 text-gray-600 font-bold text-sm outline-none cursor-not-allowed"
                />
              </div>

              <div className="space-y-2">
                <label className="text-xs font-extrabold text-gray-700 uppercase tracking-wider block">
                  Phone Number
                </label>
                <input
                  type="tel"
                  name="phone"
                  readOnly
                  disabled
                  value={formData.phone}
                  className="w-full px-4 py-3 rounded-xl border border-gray-200 bg-gray-100 text-gray-600 font-bold text-sm outline-none cursor-not-allowed"
                />
              </div>
            </div>
          </div>

          {/* Payment Selection or Pay at Property Block */}
          {isLongStay ? (
            <div className="bg-white rounded-2xl border border-gray-200 shadow-sm p-6 lg:p-8 space-y-6">
              <div className="bg-emerald-50 border-2 border-emerald-300 rounded-2xl p-6 space-y-3">
                <div className="flex items-center gap-3">
                 
                  <div>
                    <h3 className="font-extrabold text-emerald-950 text-base">Pay at Property (Landlord Direct)</h3>
                    <p className="text-xs text-emerald-700 font-semibold mt-0.5">
                      No online payment required now! Pay rent directly to the landlord upon move-in.
                    </p>
                  </div>
                </div>
                <div className="text-xs text-gray-600 font-medium pt-2 border-t border-emerald-200">
                  ✔ Your long-stay booking application will be sent directly to the property landlord.
                </div>
              </div>

              <div className="pt-2 space-y-4 flex flex-col items-center sm:items-start">
                <p className="text-xs text-gray-500 font-medium leading-relaxed text-center sm:text-left">
                  By clicking Confirm, you agree to StayPrime's{' '}
                  <Link
                    to={ROUTES.TermsConditions}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="font-bold text-gray-800 hover:underline cursor-pointer"
                  >
                    Terms & Conditions
                  </Link>{' '}
                  and{' '}
                  <Link
                    to={ROUTES.PrivacyPolicy}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="font-bold text-gray-800 hover:underline cursor-pointer"
                  >
                    Privacy Policy
                  </Link>.
                </p>

                <button
                  type="submit"
                  disabled={isSubmitting}
                  className="w-full sm:w-auto bg-primary text-white px-6 sm:px-8 py-3.5 sm:py-4 rounded-xl shadow-md hover:bg-blue-700 active:scale-98 transition-all flex items-center justify-center gap-3 cursor-pointer disabled:opacity-50"
                >
                  {isSubmitting ? (
                    <>
                      <Loader2 size={18} className="animate-spin shrink-0" />
                      <span className="font-extrabold text-sm">Submitting...</span>
                    </>
                  ) : (
                    <>
                      <CheckCircle2 size={20} className="shrink-0 text-blue-100" />
                      <div className="flex flex-col items-center sm:items-start text-center sm:text-left leading-tight">
                        <span className="text-xs sm:text-sm font-extrabold tracking-wide">
                          Confirm Long Stay Reservation
                        </span>
                        <span className="text-[10px] font-bold text-blue-200 mt-0.5">
                          Pay at Property (Landlord Direct)
                        </span>
                      </div>
                    </>
                  )}
                </button>
              </div>
            </div>
          ) : (
            // Short Stay Online Payment Form
            <div className="bg-white rounded-2xl border border-gray-200 shadow-sm p-6 lg:p-8 space-y-6">
              <div>
                <h3 className="text-lg font-black text-gray-900">Select Payout Gateway</h3>
                <p className="text-xs text-gray-500 font-medium mt-1">Please select your preferred option to pay online and secure your short stay.</p>
              </div>

              {/* Payment Methods Cards */}
              <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                {/* MTN card */}
                <div
                  onClick={() => setSelectedGateway('mtn')}
                  className={`cursor-pointer rounded-2xl border-2 p-4 flex flex-col items-center justify-center text-center space-y-2.5 transition-all ${selectedGateway === 'mtn'
                      ? 'border-[#EAB308] bg-[#FEF9C3]/20 shadow-sm scale-[1.02]'
                      : 'border-gray-200 hover:border-gray-300'
                    }`}
                >
                  <div className="w-10 h-10 rounded-full bg-[#EAB308]/10 text-[#EAB308] flex items-center justify-center font-bold">
                    M
                  </div>
                  <div>
                    <h4 className="font-extrabold text-[#854D0E] text-xs">MTN Mobile Money</h4>
                    <span className="text-[10px] text-gray-500 font-semibold block mt-0.5">Campay Aggregator</span>
                  </div>
                </div>

                {/* Orange card */}
                <div
                  onClick={() => setSelectedGateway('orange')}
                  className={`cursor-pointer rounded-2xl border-2 p-4 flex flex-col items-center justify-center text-center space-y-2.5 transition-all ${selectedGateway === 'orange'
                      ? 'border-[#EA580C] bg-[#FFEDD5]/20 shadow-sm scale-[1.02]'
                      : 'border-gray-200 hover:border-gray-300'
                    }`}
                >
                  <div className="w-10 h-10 rounded-full bg-[#EA580C]/10 text-[#EA580C] flex items-center justify-center font-bold">
                    O
                  </div>
                  <div>
                    <h4 className="font-extrabold text-[#C2410C] text-xs">Orange Money</h4>
                    <span className="text-[10px] text-gray-500 font-semibold block mt-0.5">Campay Aggregator</span>
                  </div>
                </div>

                {/* Stripe card */}
                <div
                  onClick={() => setSelectedGateway('stripe')}
                  className={`cursor-pointer rounded-2xl border-2 p-4 flex flex-col items-center justify-center text-center space-y-2.5 transition-all ${selectedGateway === 'stripe'
                      ? 'border-[#4F46E5] bg-[#EEF2FF] shadow-sm scale-[1.02]'
                      : 'border-gray-200 hover:border-gray-300'
                    }`}
                >
                  <div className="w-10 h-10 rounded-full bg-[#4F46E5]/10 text-[#4F46E5] flex items-center justify-center font-bold">
                    <CreditCard size={18} />
                  </div>
                  <div>
                    <h4 className="font-extrabold text-[#3730A3] text-xs">Credit/Debit Card</h4>
                    <span className="text-[10px] text-gray-500 font-semibold block mt-0.5">Stripe Gateway</span>
                  </div>
                </div>
              </div>

              {/* Dynamic Inputs based on Method */}
              <div className="pt-2">
                {(selectedGateway === 'mtn' || selectedGateway === 'orange') && (
                  <div className="space-y-2 max-w-md animate-in slide-in-from-top-2 duration-200">
                    <label className="text-xs font-extrabold text-gray-700 uppercase tracking-wider block">
                      {selectedGateway === 'mtn' ? 'MTN MoMo Number' : 'Orange Money Number'}
                    </label>
                    <div className="flex gap-2">
                      <div className="bg-gray-100 border border-gray-200 text-gray-500 font-bold text-sm px-3.5 py-3 rounded-xl flex items-center shrink-0">
                        +237
                      </div>
                      <input
                        type="tel"
                        value={payerMobileNumber}
                        onChange={(e) => setPayerMobileNumber(e.target.value.replace(/[^0-9]/g, ''))}
                        placeholder="e.g. 677777777"
                        maxLength={9}
                        className="w-full px-4 py-3 rounded-xl border border-gray-200 bg-gray-50 text-gray-800 font-bold text-sm outline-none focus:ring-2 focus:ring-blue-500/30 focus:border-blue-500"
                      />
                    </div>
                  </div>
                )}  

                {selectedGateway === 'stripe' && (
                  <div className="space-y-3 animate-in slide-in-from-top-2 duration-200">
                    <label className="text-xs font-extrabold text-gray-700 uppercase tracking-wider block">
                      Credit or Debit Card Details
                    </label>
                    <div className="bg-gray-50 border border-gray-200 rounded-xl p-4 min-h-[46px]">
                      <div id="card-element"></div>
                    </div>
                    <div id="card-errors" role="alert" className="text-xs text-red-500 font-semibold"></div>
                  </div>
                )}
              </div>

              {/* Submit Payment button */}
              <div className="pt-4 border-t border-gray-100 space-y-4">
                <p className="text-[11px] text-gray-500 font-medium leading-relaxed">
                  By completing the checkout, you authorize StayPrime to charge XAF {Number(totalAmount).toLocaleString()} to your payout account. You also agree to StayPrime's{' '}
                  <Link
                    to={ROUTES.TermsConditions}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="font-bold text-gray-800 hover:underline cursor-pointer"
                  >
                    Terms & Conditions
                  </Link>{' '}
                  and{' '}
                  <Link
                    to={ROUTES.PrivacyPolicy}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="font-bold text-gray-800 hover:underline cursor-pointer"
                  >
                    Privacy Policy
                  </Link>.
                </p>

                <button
                  type="submit"
                  disabled={isSubmitting}
                  className={`w-full sm:w-auto font-extrabold text-sm px-10 py-4 rounded-xl shadow-md active:scale-98 transition-all flex items-center justify-center gap-2 cursor-pointer disabled:opacity-50 ${selectedGateway === 'mtn' ? 'bg-[#EAB308] hover:bg-[#CA8A04] text-amber-950' :
                      selectedGateway === 'orange' ? 'bg-[#EA580C] hover:bg-[#C2410C] text-white' :
                        'bg-[#4F46E5] hover:bg-[#3730A3] text-white'
                    }`}
                >
                  {isSubmitting ? (
                    <>
                      <Loader2 size={18} className="animate-spin" /> Processing Payment...
                    </>
                  ) : (
                    <>
                      <CheckCircle2 size={18} /> Pay & Secure Reservation (XAF {Number(totalAmount).toLocaleString()})
                    </>
                  )}
                </button>
              </div>
            </div>
          )}

        </div>

      </form>

      {/* Real-time USSD Payment Polling Status Overlay */}
      {pollingStatus && (
        <div className="fixed inset-0 bg-slate-900/60 backdrop-blur-sm z-[9999] flex items-center justify-center p-4 animate-in fade-in duration-200">
          <div className="bg-white rounded-3xl p-6 sm:p-8 max-w-md w-full shadow-2xl border border-slate-100 flex flex-col items-center text-center space-y-6 animate-in zoom-in-95 duration-200">
            {pollingStatus === 'checking' && (
              <div className="relative">
                <div className="w-16 h-16 rounded-full border-4 border-blue-500/20 border-t-blue-500 animate-spin"></div>
                <div className="absolute inset-0 flex items-center justify-center text-blue-500">
                  <CreditCard size={24} />
                </div>
              </div>
            )}

            {pollingStatus === 'success' && (
              <div className="w-16 h-16 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center">
                <CheckCircle2 size={36} />
              </div>
            )}

            {pollingStatus === 'failed' && (
              <div className="w-16 h-16 rounded-full bg-red-100 text-red-600 flex items-center justify-center">
                <AlertCircle size={36} />
              </div>
            )}

            <div className="space-y-2">
              <h3 className="text-lg font-black text-slate-900">
                {pollingStatus === 'checking' ? 'Processing Reservation Payment' :
                  pollingStatus === 'success' ? 'Payment Completed Successfully!' :
                    'Payment Verification Failed'}
              </h3>
              <p className="text-xs text-slate-500 font-semibold leading-relaxed px-2">
                {pollingMessage}
              </p>
            </div>

            {pollingStatus === 'failed' && (
              <button
                onClick={() => setPollingStatus(null)}
                className="px-6 py-2.5 bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold text-xs rounded-xl transition-all"
              >
                Close & Try Again
              </button>
            )}
          </div>
        </div>
      )}

    </div>
  );
};

export default Reserve;
