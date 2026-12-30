import React, { useState, useMemo, useRef, useEffect } from "react";
import { createPortal } from "react-dom";
import { useNavigate } from "react-router-dom";
import {
  ArrowLeft,
  ChevronDown,
  Calendar,
  UploadCloud,
  Info,
  ArrowRight,
  X,
  Trash2,
  AlertCircle,
  MapPin,
  Locate,
  Check,
  Wifi,
  Wind,
  Thermometer,
  Sparkles,
  Sun,
  Utensils,
  Snowflake,
  Cpu,
  Tv,
  GlassWater,
  Home,
  Tag,
  Car,
  Dumbbell,
  Waves,
  Trees,
  PawPrint,
  Cigarette,
  Accessibility,
  ShieldCheck,
  Plus,
  Send,
  Edit3,
  PlayCircle,
  Lock,
  FileText,
  Maximize,
  Minimize,
  Loader2
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import { usePropertyAttributesData } from "../../hooks/usePropertyAttributesData";
import { useCreateAdminListing } from "../../hooks/queries/useAdminListings";
import { ROUTES } from "../../routes/routeConstants";
import { formatFurnishing } from "../../utils/propertyUtils";
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { MapContainer, TileLayer, Marker, Popup, useMapEvents } from "react-leaflet";

// Fix for default marker icon in react-leaflet
delete L.Icon.Default.prototype._getIconUrl;
L.Icon.Default.mergeOptions({
  iconRetinaUrl: "https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png",
  iconUrl: "https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png",
  shadowUrl: "https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png",
});

const LocationMarker = ({ position, setPosition }) => {
  const [addressDetails, setAddressDetails] = useState("Fetching location details...");

  const fetchAddress = async (lat, lng) => {
    try {
      setAddressDetails("Fetching location details...");
      const response = await fetch(`https://nominatim.openstreetmap.org/reverse?format=json&lat=${lat}&lon=${lng}`);
      const data = await response.json();
      if (data && data.display_name) {
        setAddressDetails(data.display_name);
      } else {
        setAddressDetails("Location details not found.");
      }
    } catch (err) {
      setAddressDetails("Failed to fetch location details.");
    }
  };

  const map = useMapEvents({
    click(e) {
      setPosition([e.latlng.lat, e.latlng.lng]);
      fetchAddress(e.latlng.lat, e.latlng.lng);
    },
  });

  useEffect(() => {
    if (position) {
      map.flyTo(position, map.getZoom());
      fetchAddress(position[0], position[1]);
    }
  }, [position, map]);

  return position === null ? null : (
    <Marker 
      position={position} 
      draggable={true} 
      eventHandlers={{
        dragend: (e) => {
          const marker = e.target;
          const pos = marker.getLatLng();
          setPosition([pos.lat, pos.lng]);
          fetchAddress(pos.lat, pos.lng);
        },
      }} 
    >
      <Popup>
        <div className="text-xs font-medium max-w-[250px] leading-relaxed">
          <strong className="text-slate-800">Selected Location:</strong><br/>
          <span className="text-slate-600">{addressDetails}</span>
        </div>
      </Popup>
    </Marker>
  );
};

const FullscreenControl = ({ isFullscreen }) => {
  const map = useMapEvents({});
  useEffect(() => {
    setTimeout(() => {
      map.invalidateSize();
    }, 100);
  }, [isFullscreen, map]);
  return null;
};

const AddProperty = () => {
  const { propertyTypes, listingTypes, amenities } = usePropertyAttributesData();
  const navigate = useNavigate();
  const fileInputRef = useRef(null);

  // Active Step State
  const [currentStep, setCurrentStep] = useState(1);
  const [animationDirection, setAnimationDirection] = useState("right");
  const [isMapFullscreen, setIsMapFullscreen] = useState(false);
  const [returnToReview, setReturnToReview] = useState(false);

  const { mutate: createListing, isPending: isCreating } = useCreateAdminListing();

  // Scroll to top whenever step changes
  useEffect(() => {
    window.scrollTo({ top: 0, behavior: "instant" });
    const scrollableContainers = [
      document.querySelector("main"),
      document.querySelector(".overflow-y-auto"),
      document.documentElement,
      document.body
    ];
    scrollableContainers.forEach((container) => {
      if (container) {
        container.scrollTo({ top: 0, behavior: "instant" });
      }
    });
  }, [currentStep]);

  // Form State
  const [formData, setFormData] = useState({
    // Step 1: Basic Information
    purpose: "rent",
    salePrice: "",
    currency: "XAF",
    sellerType: "owner",
    bedrooms: "",
    landUseType: "",
    roadAccess: "",
    utilities: "",
    titleSurveyInfo: "",
    videoUrl: "",
    title: "",
    propertyTypeId: "",
    listingTypeId: "",
    stayType: "long_stay",
    roomDetails: "",
    bathrooms: "",
    propertyArea: "",
    propertyUnit: "sqft",
    furnishingStatus: "unfurnished",
    rentPrice: "",
    rentPriceUnit: "per_month",
    securityDeposit: "",
    availableFrom: "",
    about: "",

    // Step 2: Location & Details Fields
    country: "India",
    state: "",
    city: "",
    address1: "",
    address2: "",
    pincode: "",
    latitude1: "",
    longitude1: "",
    latitude2: "",
    longitude2: "",

    // Step 3: Amenities
    popularAmenities: [],
    additionalFeatures: [],
    customAmenities: []
  });

  // Images State
  const [images, setImages] = useState([]);
  const [authorityDocument, setAuthorityDocument] = useState(null);

  const [isGeocoding, setIsGeocoding] = useState(false);

  const handleGeocode = async (index = 1) => {
    const { address1, city, state, country, pincode } = formData;
    if (!city || !state || !country) {
      toast.error("Please fill City, State, and Country first.");
      return;
    }
    
    setIsGeocoding(true);
    
    // Create an array of queries from most specific to least specific
    const queries = [
      `${address1}, ${city}, ${state}, ${pincode}, ${country}`.trim(),
      `${city}, ${state}, ${pincode}, ${country}`.trim(),
      `${city}, ${state}, ${country}`.trim(),
      `${state}, ${country}`.trim()
    ];
    
    try {
      let found = false;
      for (const query of queries) {
        if (!query || query.length < 3) continue;
        const response = await fetch(`https://nominatim.openstreetmap.org/search?format=json&q=${encodeURIComponent(query)}`);
        const data = await response.json();
        
        if (data && data.length > 0) {
          setFormData(prev => ({
            ...prev,
            [`latitude${index}`]: data[0].lat,
            [`longitude${index}`]: data[0].lon
          }));
          toast.success(`Location ${index} synchronized successfully!`);
          found = true;
          break; // Stop searching once we find a match
        }
      }
      
      if (!found) {
        toast.error("Could not find coordinates for this address. Please enter manually.");
      }
    } catch (err) {
      toast.error("Error fetching coordinates.");
    } finally {
      setIsGeocoding(false);
    }
  };

  const handleDetectLocation = (index = 1) => {
    if (!navigator.geolocation) {
      toast.error("Geolocation is not supported by your browser");
      return;
    }

    toast.loading("Detecting your location...", { id: "geo" });
    navigator.geolocation.getCurrentPosition(
      (position) => {
        setFormData(prev => ({
          ...prev,
          [`latitude${index}`]: position.coords.latitude.toString(),
          [`longitude${index}`]: position.coords.longitude.toString()
        }));
        toast.success(`Current location ${index} detected!`, { id: "geo" });
      },
      (error) => {
        console.error(error);
        toast.error("Failed to detect location. Please allow location access.", { id: "geo" });
      },
      { enableHighAccuracy: true, timeout: 10000, maximumAge: 0 }
    );
  };

  const togglePopularAmenity = (id) => {
    setFormData((prev) => {
      const isSelected = prev.popularAmenities.includes(id);
      const updated = isSelected
        ? prev.popularAmenities.filter((item) => item !== id)
        : [...prev.popularAmenities, id];
      return { ...prev, popularAmenities: updated };
    });
  };



  const allSelectedAmenities = useMemo(() => {
    if (!amenities) return [];
    return formData.popularAmenities.map(id => {
      const amenity = amenities.find(a => a.id === id);
      return amenity ? amenity.name : `Amenity ${id}`;
    });
  }, [formData.popularAmenities, amenities]);

  const handleClearAllAmenities = () => {
    setFormData((prev) => ({
      ...prev,
      popularAmenities: [],
      additionalFeatures: [],
      customAmenities: []
    }));
    toast.success("Cleared all selected amenities.");
  };

  const handleRemoveAmenity = (name) => {
    setFormData((prev) => {
      if (prev.popularAmenities.includes(name)) {
        return {
          ...prev,
          popularAmenities: prev.popularAmenities.filter((item) => item !== name)
        };
      }
      if (prev.additionalFeatures.includes(name)) {
        return {
          ...prev,
          additionalFeatures: prev.additionalFeatures.filter((item) => item !== name)
        };
      }
      if (prev.customAmenities.includes(name)) {
        return {
          ...prev,
          customAmenities: prev.customAmenities.filter((item) => item !== name)
        };
      }
      return prev;
    });
  };

  // Handles input values
  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: value
    }));
  };

  // Trigger file explorer selection
  const handleUploadClick = () => {
    fileInputRef.current?.click();
  };

  // Handle uploaded images
  const handleImageChange = (e) => {
    const files = Array.from(e.target.files || []);
    if (files.length === 0) return;

    if (images.length + files.length > 12) {
      toast.error(`You can upload a maximum of 12 images. You are trying to add ${images.length + files.length} images.`);
      return;
    }

    // Filter and map to object URLs for local preview
    const newImages = files.map((file, idx) => ({
      
      id: Math.random().toString(36).substring(2, 9),
      file,
      preview: URL.createObjectURL(file)
    ,
      isMain: images.length === 0 && idx === 0,
      sortOrder: images.length + idx
    }));

    setImages((prev) => [...prev, ...newImages]);
    toast.success(`Uploaded ${files.length} image(s) successfully!`);
  };

  // Remove uploaded image
  const removeImage = (id) => {
    setImages((prev) => {
      const target = prev.find((img) => img.id === id);
      if (target) {
        URL.revokeObjectURL(target.preview);
      }
      return prev.filter((img) => img.id !== id);
    });
  };

  // Format Price display inside the dynamic summary
  const displayPrice = useMemo(() => {
    if (!formData.rentPrice) return "-";
    const formatted = Number(formData.rentPrice).toLocaleString();
    let suffix = "";
    if (formData.rentPriceUnit === "per_month") suffix = " /month";
    else if (formData.rentPriceUnit === "per_year") suffix = " /year";
    else if (formData.rentPriceUnit === "per_week") suffix = " /week";
    else if (formData.rentPriceUnit === "per_day") suffix = " /day";
    else if (formData.rentPriceUnit) suffix = ` (${formData.rentPriceUnit})`;
    return `XAF ${formatted}${suffix}`;
  }, [formData.rentPrice, formData.rentPriceUnit]);

  // Form Validation and Submission
  const handleSubmit = (e) => {
    e.preventDefault();

    const proceedToNext = (nextStep, successMessage) => {
      setAnimationDirection("right");
      if (returnToReview) {
        setCurrentStep(5);
        setReturnToReview(false);
        window.scrollTo(0, 0);
        toast.success("Changes saved! Returned to Review.", { icon: "✅" });
      } else {
        setCurrentStep(nextStep);
        window.scrollTo(0, 0);
        toast.success(successMessage, { icon: "✅" });
      }
    };

    if (currentStep === 1) {
      // Step 1 Validations
      if (!formData.title.trim()) { toast.error("Property Title is required!"); return; }
      if (!formData.propertyTypeId) { toast.error("Property Type ID is required!"); return; }
      if (!formData.listingTypeId) { toast.error("Listing Type is required!"); return; }
      if (formData.purpose === 'rent' && !formData.roomDetails) { toast.error("Room Details are required!"); return; }
      if (formData.purpose === 'sale' && (!formData.salePrice || Number(formData.salePrice) <= 0)) { toast.error("A valid sale price is required!"); return; }
      if (formData.purpose === 'sale' && !/^[A-Za-z]{3}$/.test(formData.currency)) { toast.error("Enter a valid three-letter currency code."); return; }
      if (formData.purpose === 'rent' && formData.bathrooms === '') { toast.error("Bathrooms count is required!"); return; }
      if (!formData.propertyArea || Number(formData.propertyArea) <= 0) { toast.error("Enter a valid property area!"); return; }
      if (formData.purpose === 'rent' && !formData.furnishingStatus) { toast.error("Furnishing status is required!"); return; }
      if (formData.purpose === 'rent' && (!formData.rentPrice || Number(formData.rentPrice) <= 0)) { toast.error("Rent Price is required!"); return; }
      if (formData.purpose === 'rent' && !formData.availableFrom) { toast.error("Availability Date is required!"); return; }
      if (!formData.about.trim()) { toast.error("About description is required!"); return; }

      proceedToNext(2, "Basic Information saved! Proceeding to Location & Details.");
      return;
    }

    if (currentStep === 2) {
      // Step 2 Validations
      if (!formData.country.trim()) { toast.error("Country is required!"); return; }
      if (!formData.state.trim()) { toast.error("State / Province is required!"); return; }
      if (!formData.city.trim()) { toast.error("City is required!"); return; }
      if (!formData.address1.trim()) { toast.error("Address 1 is required!"); return; }
      if (!formData.pincode.trim()) { toast.error("Pincode is required!"); return; }
      const lat = Number(formData.latitude1), lng = Number(formData.longitude1);
      if (formData.latitude1 === '' || formData.longitude1 === '' || !Number.isFinite(lat) || !Number.isFinite(lng) || Math.abs(lat) > 90 || Math.abs(lng) > 180) { toast.error("Please select a valid location on the map."); return; }
      if ((formData.latitude2 === '') !== (formData.longitude2 === '')) { toast.error("Enter both secondary coordinates or leave both blank."); return; }
      if (formData.latitude2 !== '' && (!Number.isFinite(Number(formData.latitude2)) || !Number.isFinite(Number(formData.longitude2)) || Math.abs(Number(formData.latitude2)) > 90 || Math.abs(Number(formData.longitude2)) > 180)) { toast.error("Enter valid secondary coordinates."); return; }

      proceedToNext(3, "Location & Details saved! Proceeding to Amenities & Features.");
      return;
    }

    if (currentStep === 3) {
      proceedToNext(4, "Amenities & Features saved! Proceeding to Photos & Media.");
      return;
    }

    if (currentStep === 4) {
      if (images.length < 5) {
        toast.error("Please upload at least 5 images to proceed.");
        return;
      }
      proceedToNext(5, "Photos & Media saved! Proceeding to Review & Publish.");
      return;
    }

    if (currentStep === 5) {
      // Final Submission
      try {
        const apiFormData = new FormData();
        
        // Append fields for the selected listing type only.
        const excludedFields = formData.purpose === 'sale'
          ? ['stayType', 'roomDetails', 'furnishingStatus', 'rentPrice', 'rentPriceUnit', 'securityDeposit', 'availableFrom']
          : ['salePrice', 'currency', 'sellerType', 'bedrooms', 'landUseType', 'roadAccess', 'utilities', 'titleSurveyInfo', 'videoUrl'];
        Object.keys(formData).forEach((key) => {
          if (excludedFields.includes(key)) return;
          if (key === 'utilities') {
            if (formData.utilities.trim()) apiFormData.append('utilities', JSON.stringify(formData.utilities.split(',').map(value => value.trim()).filter(Boolean)));
            return;
          }
          if (formData[key] !== null && formData[key] !== undefined && formData[key] !== '') {
            if (key !== 'popularAmenities' && key !== 'additionalFeatures' && key !== 'customAmenities' && key !== 'about') {
              apiFormData.append(key, key === 'currency' ? formData[key].trim().toUpperCase() : formData[key]);
            }
          }
        });

        // Handle 'about' field with custom amenities appended
        const customStrings = [...formData.additionalFeatures, ...formData.customAmenities];
        let finalAbout = formData.about || '';
        if (customStrings.length > 0) {
          finalAbout += `\n\nAdditional Features: ${customStrings.join(', ')}`;
        }
        apiFormData.append('about', finalAbout);

        // Append amenities as comma-separated string (backend expects integers)
        if (formData.popularAmenities.length > 0) {
          apiFormData.append('amenityIds', formData.popularAmenities.join(','));
        }

        // Append images
        images.forEach((img) => {
          if (img.file) {
            apiFormData.append('images', img.file);
          }
        });

        if (formData.purpose === 'sale' && authorityDocument) apiFormData.append('authority_document', authorityDocument);

        createListing(apiFormData, {
          onSuccess: () => {
            navigate(ROUTES.AdminProperties);
          }
        });

      } catch (err) {
        console.error(err);
        toast.error("Failed to prepare property data.");
      }
    }
  };

  const steps = [
    { id: 1, label: "Basic Information" },
    { id: 2, label: "Location & Details" },
    { id: 3, label: "Amenities & Features" },
    { id: 4, label: "Photos & Media" },
    { id: 5, label: "Review & Publish" }
  ];

  const renderListingSummaryFields = () => {
    return (
      <>
        {formData.title && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Title</span>
            <span className="text-[#0F172A] max-w-[60%] truncate text-right">{formData.title}</span>
          </div>
        )}
        {formData.propertyTypeId && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Property Type</span>
            <span className="text-[#0F172A]">
              {propertyTypes?.find(pt => String(pt.id) === String(formData.propertyTypeId))?.name || "Unknown"}
            </span>
          </div>
        )}
        <div className="flex items-center justify-between text-xs font-semibold"><span className="text-slate-500">Purpose</span><span className="text-[#0F172A]">{formData.purpose === 'sale' ? 'For Sale' : 'For Rent'}</span></div>
        {formData.purpose === 'sale' && formData.salePrice && <div className="flex items-center justify-between text-xs font-semibold"><span className="text-slate-500">Sale Price</span><span className="text-[#0F172A]">{formData.currency} {Number(formData.salePrice).toLocaleString()}</span></div>}
        {formData.purpose === 'rent' && formData.stayType && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Stay Type</span>
            <span className="text-[#0F172A] capitalize">
              {formData.stayType === "long_stay" ? "Long Stay" : formData.stayType === "short_stay" ? "Short Stay" : formData.stayType}
            </span>
          </div>
        )}
        {formData.listingTypeId && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Listing For</span>
            <span className="text-[#0F172A]">
              {listingTypes?.find(lt => String(lt.id) === String(formData.listingTypeId))?.name || "Unknown"}
            </span>
          </div>
        )}
        {formData.purpose === 'rent' && formData.rentPrice && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Rent Price</span>
            <span className="text-[#0F172A]">{displayPrice}</span>
          </div>
        )}
        {formData.purpose === 'rent' && formData.securityDeposit && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Security Deposit</span>
            <span className="text-[#0F172A]">XAF {Number(formData.securityDeposit).toLocaleString()}</span>
          </div>
        )}
        {formData.purpose === 'rent' && formData.availableFrom && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Available From</span>
            <span className="text-[#0F172A]">{formData.availableFrom}</span>
          </div>
        )}
        {formData.purpose === 'rent' && formData.roomDetails && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Room Details</span>
            <span className="text-[#0F172A]">{formData.roomDetails} BHK</span>
          </div>
        )}
        {formData.bathrooms && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Bathrooms</span>
            <span className="text-[#0F172A]">{formData.bathrooms} Bath</span>
          </div>
        )}
        {formData.propertyArea && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Area</span>
            <span className="text-[#0F172A]">
              {formData.propertyArea} {formData.propertyUnit === 'sqft' ? 'Sq Ft' : formData.propertyUnit === 'sqyd' ? 'Sq Yd' : 'Sq M'}
            </span>
          </div>
        )}
        {formData.purpose === 'rent' && formData.furnishingStatus && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Furnishing</span>
            <span className="text-[#0F172A]">{formatFurnishing(formData.furnishingStatus)}</span>
          </div>
        )}
        {formData.address1 && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Address Line 1</span>
            <span className="text-[#0F172A] max-w-[60%] truncate text-right">
              {formData.address1}
            </span>
          </div>
        )}
        {formData.address2 && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Address Line 2</span>
            <span className="text-[#0F172A] max-w-[60%] truncate text-right">
              {formData.address2}
            </span>
          </div>
        )}
        {formData.city && formData.state && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Location</span>
            <span className="text-[#0F172A] text-right max-w-[60%] truncate">
              {formData.city}, {formData.state}
            </span>
          </div>
        )}
        {images?.length > 0 && (
          <div className="flex items-center justify-between text-xs font-semibold">
            <span className="text-slate-500">Photos</span>
            <span className="text-[#0F172A]">{images.length} uploaded</span>
          </div>
        )}
        {(!formData.title && !formData.propertyTypeId && !formData.listingTypeId && !formData.rentPrice && !formData.roomDetails && !formData.bathrooms) && (
          <div className="text-center py-2 text-xs font-semibold text-slate-400">
            Fill in the details to see the summary here.
          </div>
        )}
      </>
    );
  };

  return (
    <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-[#F8FAFC]">
      <Toaster position="top-right" />

      {/* CUSTOM KEYFRAME STEP TRANSITION ANIMATIONS */}
      <style>{`
        @keyframes slideInRight {
          from {
            opacity: 0;
            transform: translateX(18px) scale(0.995);
          }
          to {
            opacity: 1;
            transform: translateX(0) scale(1);
          }
        }
        @keyframes slideInLeft {
          from {
            opacity: 0;
            transform: translateX(-18px) scale(0.995);
          }
          to {
            opacity: 1;
            transform: translateX(0) scale(1);
          }
        }
        .animate-slide-in-right {
          animation: slideInRight 0.4s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }
        .animate-slide-in-left {
          animation: slideInLeft 0.4s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }
      `}</style>

      {/* HEADER SECTION */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-4">
        <div>
          <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">Add New Property</h1>
          <div className="flex items-center gap-2 mt-1 text-sm text-[#64748B]">
            <span
              className="hover:text-[#2563EB] cursor-pointer transition-colors"
              onClick={() => navigate("/admin/properties")}
            >
              Property Listings
            </span>
            <span>&gt;</span>
            <span className="text-[#0F172A] font-medium">Add Property</span>
          </div>
        </div>
      </div>

      {/* HORIZONTAL STEPPER - Free Standing & Pixel-Perfect */}
      <div className="w-full rounded-2xl border border-[#E2E8F0] bg-white px-4 sm:px-6 py-6 mb-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
        <div className="flex items-center justify-between relative max-w-4xl mx-auto">
          {steps.map((step) => {
            const isCompleted = step.id < currentStep;
            const isActive = step.id === currentStep;

            return (
              <div key={step.id} className="flex flex-col items-center relative flex-1">
                {/* Stepper Connecting Background Line - Only between steps */}
                {step.id < 5 && (
                  <div
                    className={`absolute top-5 h-[1px] z-0 transition-colors duration-300 ${
                      step.id < currentStep ? "bg-[#0052FF]" : "bg-[#E2E8F0]"
                    }`}
                    style={{ left: "50%", right: "-50%" }}
                  ></div>
                )}

                <div
                  className={`w-10 h-10 rounded-full flex items-center justify-center font-bold text-sm transition-all duration-300 relative z-10 ${
                    isCompleted
                      ? "bg-[#DCFCE7] border border-[#86EFAC] text-[#15803D]"
                      : isActive
                      ? "bg-[#0052FF] text-white shadow-xs"
                      : "bg-white border border-[#CBD5E1] text-[#0F172A]"
                  }`}
                >
                  {isCompleted ? (
                    <Check size={16} className="text-[#16A34A] stroke-[3]" />
                  ) : (
                    step.id
                  )}
                </div>
                <span
                  className={`mt-3 text-[11px] font-semibold text-center transition-colors duration-300 relative z-10 ${
                    isActive ? "text-[#0F172A] font-bold" : "text-[#475569]"
                  }`}
                >
                  {step.label}
                </span>
              </div>
            );
          })}
        </div>
      </div>

      <div className="w-full mb-5 rounded-2xl border border-[#E2E8F0] bg-white px-6 py-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between sm:gap-6">
          <div>
            <h2 className="text-base font-bold text-[#0F172A]">Listing Purpose <span className="text-[#DC2626]">*</span></h2>
            <p className="mt-1 text-sm text-[#64748B]">Choose how you want to list this property.</p>
          </div>
          <div className="grid grid-cols-2 gap-2 sm:w-auto" role="group" aria-label="Listing purpose">
            {[["rent", "For Rent", Home], ["sale", "For Sale", Tag]].map(([value, label, Icon]) => (
              <button
                key={value}
                type="button"
                aria-pressed={formData.purpose === value}
                onClick={() => {
                  if (formData.purpose !== value) {
                    setFormData(prev => ({ ...prev, purpose: value }));
                    setCurrentStep(1);
                    setReturnToReview(false);
                  }
                }}
                className={`flex items-center justify-center gap-2 rounded-lg border px-5 py-2.5 text-sm font-semibold transition-all sm:min-w-[130px] ${formData.purpose === value ? 'border-[#2563EB] bg-[#EFF6FF] text-[#2563EB]' : 'border-[#E2E8F0] bg-white text-[#64748B] hover:border-[#CBD5E1] hover:bg-[#F8FAFC]'}`}
              >
                <Icon size={15} /> {label}
              </button>
            ))}
          </div>
        </div>
      </div>


      {/* FORM BODY GRID LAYOUT */}
      <form onSubmit={handleSubmit} className="grid grid-cols-1 lg:grid-cols-3 gap-6 flex-1 items-start">
        
        {/* LEFT COLUMN (2/3 width) - Step Form Conditional Render */}
        <div
          key={currentStep}
          className={`lg:col-span-2 bg-white rounded-2xl border border-[#E2E8F0] shadow-[0_4px_24px_rgba(0,0,0,0.015)] p-6 flex flex-col ${
            animationDirection === "right" ? "animate-slide-in-right" : "animate-slide-in-left"
          }`}
        >
          
          {currentStep === 1 ? (
            // ==================== STEP 1: BASIC INFORMATION ====================
            <>

              <div className="mb-6">
                <h2 className="text-lg font-bold text-[#0F172A]">Basic Information</h2>
                <p className="text-sm text-[#64748B] mt-0.5">Provide basic details about your property.</p>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-12 gap-x-5 gap-y-5">
                


                {/* Property Title */}
                <div className="md:col-span-6 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Property Title <span className="text-[#DC2626]">*</span>
                  </label>
                  <div className="relative flex items-center">
                    <input
                      type="text"
                      name="title"
                      value={formData.title}
                      onChange={handleChange}
                      placeholder="e.g. Modern 2BHK Apartment in Downtown"
                      maxLength={100}
                      className="w-full pl-3.5 pr-14 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                      required
                    />
                    <span className="absolute right-3.5 text-slate-400 text-xs font-semibold">
                      {formData.title.length}/100
                    </span>
                  </div>
                </div>

                {/* Property Type */}
                <div className="md:col-span-6 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Property Type <span className="text-[#DC2626]">*</span>
                  </label>
                  <div className="relative">
                    <select
                      name="propertyTypeId"
                      value={formData.propertyTypeId}
                      onChange={handleChange}
                      className="w-full appearance-none px-3.5 py-2.5 pr-10 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs cursor-pointer font-medium"
                      required
                    >
                      <option value="">Select Property Type</option>
                      {propertyTypes?.map(pt => (
                        <option key={pt.id} value={pt.id}>{pt.name}</option>
                      ))}
                    </select>
                    <ChevronDown className="absolute right-3.5 top-1/2 -translate-y-1/2 pointer-events-none text-slate-400" size={16} />
                  </div>
                </div>

                {formData.purpose === 'rent' && <>
                {/* Stay Type */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Stay Type <span className="text-[#DC2626]">*</span>
                  </label>
                  <div className="relative">
                    <select
                      name="stayType"
                      value={formData.stayType}
                      onChange={handleChange}
                      className="w-full appearance-none px-3.5 py-2.5 pr-10 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-none transition-all shadow-sm cursor-pointer font-medium"
                      required
                    >
                      <option value="long_stay">Long Stay</option>
                      <option value="short_stay">Short Stay</option>
                    </select>
                    <ChevronDown className="absolute right-3.5 top-1/2 -translate-y-1/2 pointer-events-none text-slate-400" size={16} />
                  </div>
                </div>

                </>}

                {/* Listing Type ID */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Listing Type ID <span className="text-[#DC2626]">*</span>
                  </label>
                  <select
                    name="listingTypeId"
                    value={formData.listingTypeId}
                    onChange={handleChange}
                    className="w-full appearance-none px-3.5 py-2.5 pr-10 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-none transition-all shadow-sm font-medium cursor-pointer"
                    required
                  >
                    <option value="">Select Listing Type</option>
                    {listingTypes?.map(lt => (
                      <option key={lt.id} value={lt.id}>{lt.name}</option>
                    ))}
                  </select>
                  <ChevronDown className="absolute right-3.5 top-1/2 -translate-y-1/2 pointer-events-none text-slate-400" size={16} />
                </div>
{formData.purpose === 'rent' && <>
                {/* Room Details */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Room Details<span className="text-[#DC2626]">*</span>
                  </label>
                  <div className="relative">
                    <select
                      name="roomDetails"
                      value={formData.roomDetails}
                      onChange={handleChange}
                      className="w-full appearance-none px-3.5 py-2.5 pr-10 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs cursor-pointer font-medium"
                      required
                    >
                      <option value="">Select Room Details</option>
                      <option value="1">1 BHK</option>
                      <option value="2">2 BHK</option>
                      <option value="3">3 BHK</option>
                      <option value="4">4 BHK</option>
                    </select>
                    <ChevronDown className="absolute right-3.5 top-1/2 -translate-y-1/2 pointer-events-none text-slate-400" size={16} />
                  </div>
                </div>

                </>}

                {/* Bathrooms */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Bathrooms {formData.purpose === 'rent' && <span className="text-[#DC2626]">*</span>}
                  </label>
                  <div className="relative">
                    <select
                      name="bathrooms"
                      value={formData.bathrooms}
                      onChange={handleChange}
                      className="w-full appearance-none px-3.5 py-2.5 pr-10 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs cursor-pointer font-medium"
                      required={formData.purpose === 'rent'}
                    >
                      <option value="">Select Bathrooms</option>
                      <option value="0">0 Bathrooms</option>
                      <option value="1">1 Bathroom</option>
                      <option value="2">2 Bathrooms</option>
                      <option value="3">3 Bathrooms</option>
                    </select>
                    <ChevronDown className="absolute right-3.5 top-1/2 -translate-y-1/2 pointer-events-none text-slate-400" size={16} />
                  </div>
                </div>

                {/* Property Area */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Property Area<span className="text-[#DC2626]">*</span>
                  </label>
                  <div className="relative flex items-center">
                    <input
                      type="number"
                      name="propertyArea"
                      value={formData.propertyArea}
                      onChange={handleChange}
                      placeholder="e.g. 1200"
                      className="w-full pl-3.5 pr-18 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                      required
                    />
                    <div className="absolute right-1 top-1 bottom-1 bg-[#F8FAFC] border-l border-[#E2E8F0] rounded-r-lg flex items-center px-2">
                      <select
                        name="propertyUnit"
                        value={formData.propertyUnit}
                        onChange={handleChange}
                        className="bg-transparent border-0 outline-hidden text-xs font-semibold text-slate-500 py-1 cursor-pointer"
                      >
                        <option value="sqft">Sq Ft</option>
                        <option value="sqyd">Sq Yd</option>
                        <option value="sqm">Sq M</option>
                      </select>
                    </div>
                  </div>
                </div>

                {formData.purpose === 'rent' && <>
                {/* Furnishing */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Furnishing <span className="text-[#DC2626]">*</span>
                  </label>
                  <div className="relative">
                    <select
                      name="furnishingStatus"
                      value={formData.furnishingStatus}
                      onChange={handleChange}
                      className="w-full appearance-none px-3.5 py-2.5 pr-10 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs cursor-pointer font-medium"
                      required
                    >
                      <option value="">Select Furnishing</option>
                      <option value="furnished">Fully Furnished</option>
                      <option value="semi-furnished">Semi-Furnished</option>
                      <option value="unfurnished">Unfurnished</option>
                    </select>
                    <ChevronDown className="absolute right-3.5 top-1/2 -translate-y-1/2 pointer-events-none text-slate-400" size={16} />
                  </div>
                </div>

                </>}

                {formData.purpose === 'rent' && <>
                {/* Rent Price */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Rent Price<span className="text-[#DC2626]">*</span>
                  </label>
                  <div className="relative flex items-center">
                    <span className="absolute left-3.5 text-slate-400 text-sm font-semibold select-none">$</span>
                    <input
                      type="number"
                      name="rentPrice"
                      value={formData.rentPrice}
                      onChange={handleChange}
                      placeholder="Enter price"
                      className="w-full pl-8 pr-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                      required
                    />
                  </div>
                </div>

                </>}

                {formData.purpose === 'rent' && <>
                {/* Rent Price Unit */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <div className="flex items-center gap-1">
                    <label className="text-xs font-bold text-[#475569]">Rent Price Unit<span className="text-[#DC2626]">*</span>
                    </label>
                    <div className="group relative cursor-pointer text-slate-400 hover:text-slate-600 transition-colors">
                      <AlertCircle size={13} />
                      <span className="pointer-events-none absolute bottom-full left-1/2 -translate-x-1/2 mb-1.5 scale-0 group-hover:scale-100 transition-all origin-bottom bg-slate-800 text-white text-[10px] font-medium py-1 px-2 rounded-md whitespace-nowrap shadow-md">
                        Specifies how payment is structured (e.g. monthly)
                      </span>
                    </div>
                  </div>
                  <div className="relative">
                    <select
                      name="rentPriceUnit"
                      value={formData.rentPriceUnit}
                      onChange={handleChange}
                      className="w-full appearance-none px-3.5 py-2.5 pr-10 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs cursor-pointer font-medium"
                      required
                    >
                      <option value="">Select Price Type</option>
                      <option value="per_day">Daily</option>
                      <option value="per_week">Weekly</option>
                      <option value="per_month">Monthly</option>
                      <option value="per_year">Yearly</option>
                    </select>
                    <ChevronDown className="absolute right-3.5 top-1/2 -translate-y-1/2 pointer-events-none text-slate-400" size={16} />
                  </div>
                </div>

                </>}

                {formData.purpose === 'rent' && <>
                {/* Security Deposit */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Security Deposit</label>
                  <div className="relative flex items-center">
                    <span className="absolute left-3.5 text-slate-400 text-sm font-semibold select-none">$</span>
                    <input
                      type="number"
                      name="securityDeposit"
                      value={formData.securityDeposit}
                      onChange={handleChange}
                      placeholder="Enter amount"
                      className="w-full pl-8 pr-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                    />
                  </div>
                </div>

                </>}

                {formData.purpose === 'rent' && <>
                {/* Available From */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Available From <span className="text-[#DC2626]">*</span>
                  </label>
                  <div className="relative flex items-center">
                    <Calendar className="absolute left-3.5 text-slate-400 pointer-events-none" size={16} />
                    <input
                      type="date"
                      name="availableFrom"
                      value={formData.availableFrom}
                      onChange={handleChange}
                      className="w-full pl-10 pr-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs cursor-pointer font-medium"
                      required
                    />
                  </div>
                </div>

                </>}

                {formData.purpose === 'sale' && <>
                  {[['salePrice', 'Asking Price *', 'number'], ['currency', 'Currency Code *', 'text'], ['bedrooms', 'Bedrooms', 'number'], ['landUseType', 'Land Use', 'text'], ['roadAccess', 'Road Access', 'text'], ['utilities', 'Utilities (comma separated)', 'text'], ['videoUrl', 'Property Video URL', 'url']].map(([name, label, type]) => <label key={name} className="md:col-span-4 flex flex-col gap-1.5 text-xs font-bold text-[#475569]">{label}<input name={name} type={type} value={formData[name]} onChange={handleChange} required={name === 'salePrice' || name === 'currency'} min={name === 'salePrice' ? '0.01' : name === 'bedrooms' ? '0' : undefined} step={name === 'salePrice' ? 'any' : name === 'bedrooms' ? '1' : undefined} maxLength={name === 'currency' ? 3 : undefined} className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] focus:border-[#2563EB] outline-none" /></label>)}
                  <label className="md:col-span-4 flex flex-col gap-1.5 text-xs font-bold text-[#475569]">Seller Type *<select name="sellerType" value={formData.sellerType} onChange={handleChange} required className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A]"><option value="owner">Owner</option><option value="agent">Estate agent</option><option value="developer">Developer</option><option value="representative">Authorised representative</option></select></label>
                  <label className="md:col-span-12 flex flex-col gap-1.5 text-xs font-bold text-[#475569]">Public Title / Survey Information<textarea name="titleSurveyInfo" value={formData.titleSurveyInfo} onChange={handleChange} rows={3} className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A]" /></label>
                  <label className="md:col-span-12 flex flex-col gap-1.5 text-xs font-bold text-[#475569]">Authority or Ownership Document (private, optional)<input type="file" accept="application/pdf,image/jpeg,image/png,image/webp" onChange={(event) => setAuthorityDocument(event.target.files?.[0] || null)} className="text-sm font-medium text-slate-600" />{authorityDocument && <span className="text-xs text-blue-600">{authorityDocument.name}</span>}</label>
                </>}

                {/* About */}
                <div className="md:col-span-12 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Property Description (About)<span className="text-[#DC2626]">*</span>
                  </label>
                  <div className="relative">
                    <textarea
                      name="about"
                      value={formData.about}
                      onChange={handleChange}
                      placeholder="Provide detailed description about the property, locality, and key highlights..."
                      maxLength={2000}
                      rows={5}
                      className="w-full px-3.5 py-2.5 pb-8 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs resize-none font-medium"
                      required
                    />
                    <span className="absolute right-3.5 bottom-2.5 text-slate-400 text-xs font-semibold">
                      {formData.about.length}/2000
                    </span>
                  </div>
                </div>

              </div>

              {/* CANCEL & SAVE & NEXT BUTTONS */}
              <div className="flex items-center justify-between border-t border-[#F1F5F9] pt-6 mt-6">
                <button
                  type="button"
                  onClick={() => navigate("/admin/properties")}
                  className="px-5 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] hover:text-[#0F172A] text-[#475569] rounded-lg text-sm font-semibold transition-all duration-200 shadow-xs cursor-pointer select-none"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="flex items-center gap-2 px-6 py-2.5 bg-[#0052FF] hover:bg-[#0041CC] text-white rounded-lg text-sm font-semibold transition-all duration-200 shadow-sm hover:shadow-[#0052FF]/10 cursor-pointer select-none"
                >
                  <span>Save & Next</span>
                  <ArrowRight size={16} />
                </button>
              </div>
            </>
          ) : currentStep === 2 ? (
            // ==================== STEP 2: LOCATION & DETAILS ====================
            <>
              <div className="mb-6">
                <h2 className="text-lg font-bold text-[#0F172A]">Location & Details</h2>
                <p className="text-sm text-[#64748B] mt-0.5">Provide location and additional details about your property.</p>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-12 gap-x-5 gap-y-5">
                
                {/* Country */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Country <span className="text-[#DC2626]">*</span>
                  </label>
                  <input
                    type="text"
                    name="country"
                    value={formData.country}
                    onChange={handleChange}
                    placeholder="e.g. United States"
                    className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                    required
                  />
                </div>

                {/* State / Province */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    State / Province <span className="text-[#DC2626]">*</span>
                  </label>
                  <input
                    type="text"
                    name="state"
                    value={formData.state}
                    onChange={handleChange}
                    placeholder="e.g. California"
                    className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                    required
                  />
                </div>

                {/* City */}
                <div className="md:col-span-4 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    City <span className="text-[#DC2626]">*</span>
                  </label>
                  <input
                    type="text"
                    name="city"
                    value={formData.city}
                    onChange={handleChange}
                    placeholder="e.g. San Francisco"
                    className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                    required
                  />
                </div>

                {/* Address Line 1 */}
                <div className="md:col-span-6 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Address Line 1<span className="text-[#DC2626]">*</span>
                  </label>
                  <input
                    type="text"
                    name="address1"
                    value={formData.address1}
                    onChange={handleChange}
                    placeholder="e.g. 123 Mission Street"
                    className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                    required
                  />
                </div>

                {/* Address Line 2 */}
                <div className="md:col-span-6 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Address Line 2 (Apartment, Suite, etc. Optional)</label>
                  <input
                    type="text"
                    name="address2"
                    value={formData.address2}
                    onChange={handleChange}
                    placeholder="e.g. Apt 4B"
                    className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                  />
                </div>

                {/* Zip / Postal Code */}
                <div className="md:col-span-6 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">
                    Zip / Postal Code <span className="text-[#DC2626]">*</span>
                  </label>
                  <input
                    type="text"
                    name="pincode"
                    value={formData.pincode}
                    onChange={handleChange}
                    placeholder="e.g. 94105"
                    className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                    required
                  />
                </div>

                {/* Latitude */}
                <div className="md:col-span-3 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Latitude</label>
                  <input
                    type="text"
                    name="latitude1"
                    value={formData.latitude1}
                    onChange={handleChange}
                    placeholder="37.7749"
                    className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                  />
                </div>

                {/* Longitude */}
                <div className="md:col-span-3 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Longitude</label>
                  <input
                    type="text"
                    name="longitude1"
                    value={formData.longitude1}
                    onChange={handleChange}
                    placeholder="-122.4194"
                    className="w-full px-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-hidden transition-all shadow-xs font-medium"
                  />
                </div>

                {/* Map Action Buttons */}
                <div className="md:col-span-6 flex items-end gap-3">
                  <button
                    type="button"
                    onClick={() => handleGeocode(1)}
                    disabled={isGeocoding}
                    className="flex-1 h-[42px] border border-[#0052FF] text-[#0052FF] bg-[#EFF6FF]/10 hover:bg-[#EFF6FF]/30 rounded-lg flex items-center justify-center gap-2 text-sm font-semibold transition-all cursor-pointer select-none disabled:opacity-50 disabled:cursor-not-allowed"
                  >
                    <Locate size={16} className={isGeocoding ? "animate-spin" : ""} />
                    <span>{isGeocoding ? "Locating..." : "From Address"}</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => handleDetectLocation(1)}
                    className="flex-1 h-[42px] border border-slate-300 text-slate-700 bg-white hover:bg-slate-50 rounded-lg flex items-center justify-center gap-2 text-sm font-semibold transition-all cursor-pointer select-none"
                  >
                    <MapPin size={16} className="text-[#0052FF]" />
                    <span>My Location</span>
                  </button>
                </div>



                {/* Latitude 2 */}
                <div className="md:col-span-6 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Latitude 2 (Optional)</label>
                  <div className="relative flex items-center">
                    <Locate className="absolute left-3.5 text-slate-400 pointer-events-none" size={16} />
                    <input
                      type="text"
                      name="latitude2"
                      value={formData.latitude2}
                      onChange={handleChange}
                      placeholder="e.g. 37.7749"
                      className="w-full pl-10 pr-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-none transition-all shadow-sm font-medium"
                    />
                  </div>
                </div>

                {/* Longitude 2 */}
                <div className="md:col-span-6 flex flex-col gap-1.5">
                  <label className="text-xs font-bold text-[#475569]">Longitude 2 (Optional)</label>
                  <div className="relative flex items-center">
                    <Locate className="absolute left-3.5 text-slate-400 pointer-events-none" size={16} />
                    <input
                      type="text"
                      name="longitude2"
                      value={formData.longitude2}
                      onChange={handleChange}
                      placeholder="e.g. -122.4194"
                      className="w-full pl-10 pr-3.5 py-2.5 bg-white border border-[#E2E8F0] rounded-lg text-sm text-[#0F172A] placeholder-[#94A3B8] focus:border-[#2563EB] focus:ring-1 focus:ring-[#2563EB] outline-none transition-all shadow-sm font-medium"
                    />
                  </div>
                </div>
                
                {/* Map Action Buttons 2 */}
                <div className="md:col-span-6 flex items-end gap-3">
                  <button
                    type="button"
                    onClick={() => handleGeocode(2)}
                    disabled={isGeocoding}
                    className="flex-1 h-[42px] border border-[#0052FF] text-[#0052FF] bg-[#EFF6FF]/10 hover:bg-[#EFF6FF]/30 rounded-lg flex items-center justify-center gap-2 text-sm font-semibold transition-all cursor-pointer select-none disabled:opacity-50 disabled:cursor-not-allowed"
                  >
                    <Locate size={16} className={isGeocoding ? "animate-spin" : ""} />
                    <span>{isGeocoding ? "Locating..." : "From Address"}</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => handleDetectLocation(2)}
                    className="flex-1 h-[42px] border border-slate-300 text-slate-700 bg-white hover:bg-slate-50 rounded-lg flex items-center justify-center gap-2 text-sm font-semibold transition-all cursor-pointer select-none"
                  >
                    <MapPin size={16} className="text-[#0052FF]" />
                    <span>My Location</span>
                  </button>
                </div>

              </div>

              {/* STEP 2 PREVIOUS & SAVE & NEXT BUTTONS */}
              <div className="flex items-center justify-between border-t border-[#F1F5F9] pt-6 mt-6">
                <button
                  type="button"
                  onClick={() => {
                    setAnimationDirection("left");
                    setCurrentStep(1);
                    window.scrollTo(0, 0);
                  }}
                  className="flex items-center gap-2 px-5 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] hover:text-[#0F172A] text-[#475569] rounded-lg text-sm font-semibold transition-all duration-200 shadow-xs cursor-pointer select-none"
                >
                  <ArrowLeft size={16} />
                  <span>Previous</span>
                </button>
                <button
                  type="submit"
                  className="flex items-center gap-2 px-6 py-2.5 bg-[#0052FF] hover:bg-[#0041CC] text-white rounded-lg text-sm font-semibold transition-all duration-200 shadow-sm hover:shadow-[#0052FF]/10 cursor-pointer select-none"
                >
                  <span>Save & Next</span>
                  <ArrowRight size={16} />
                </button>
              </div>
            </>
          ) : currentStep === 3 ? (
            // ==================== STEP 3: AMENITIES & FEATURES ====================
            <>
              <div className="mb-6 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
                <div>
                  <h2 className="text-lg font-bold text-[#0F172A]">Amenities & Features</h2>
                  <p className="text-sm text-[#64748B] mt-0.5">Select all amenities and features available in this property.</p>
                </div>
              </div>

              {/* Amenities */}
              <div className="mb-6">
                <h3 className="text-sm font-bold text-[#0F172A] mb-3">Amenities</h3>
                <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-3">
                  {amenities?.map((amenity) => {
                    const isChecked = formData.popularAmenities.includes(amenity.id);
                    return (
                      <button
                        key={amenity.id}
                        type="button"
                        onClick={() => togglePopularAmenity(amenity.id)}
                        className={`flex items-center gap-3 p-3 bg-white border rounded-xl text-left transition-all duration-200 group select-none cursor-pointer ${
                          isChecked
                            ? "border-[#0052FF] bg-[#EFF6FF]/10 text-[#0052FF] shadow-xs"
                            : "border-[#E2E8F0] hover:border-slate-300 text-slate-600 hover:text-slate-800"
                        }`}
                      >
                        <div
                          className={`w-[18px] h-[18px] rounded-md border flex items-center justify-center transition-all shrink-0 ${
                            isChecked
                              ? "bg-[#0052FF] border-[#0052FF] text-white"
                              : "border-[#CBD5E1] group-hover:border-slate-400 bg-white"
                          }`}
                        >
                          {isChecked && <Check size={12} strokeWidth={3} />}
                        </div>

                        {amenity.icon ? (
                          <img src={amenity.icon.startsWith('http') ? amenity.icon : `${import.meta.env.VITE_UPLOADS_URL ? import.meta.env.VITE_UPLOADS_URL.replace(/\/uploads\/?$/, '') : 'http://localhost:7000'}${amenity.icon}`} alt={amenity.name} className="w-4 h-4 object-contain opacity-70 group-hover:opacity-100" />
                        ) : (
                          <Sparkles size={16} className={isChecked ? "text-[#0052FF]" : "text-slate-400 group-hover:text-slate-500"} />
                        )}
                        <span className="text-xs font-bold tracking-tight truncate">{amenity.name}</span>
                      </button>
                    );
                  })}
                </div>
              </div>

              {/* STEP 3 PREVIOUS & SAVE & NEXT BUTTONS */}
              <div className="flex items-center justify-between border-t border-[#F1F5F9] pt-6 mt-6">
                <button
                  type="button"
                  onClick={() => {
                    setAnimationDirection("left");
                    setCurrentStep(2);
                    window.scrollTo(0, 0);
                  }}
                  className="flex items-center gap-2 px-5 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] hover:text-[#0F172A] text-[#475569] rounded-lg text-sm font-semibold transition-all duration-200 shadow-xs cursor-pointer select-none"
                >
                  <ArrowLeft size={16} />
                  <span>Previous</span>
                </button>
                <button
                  type="submit"
                  className="flex items-center gap-2 px-6 py-2.5 bg-[#0052FF] hover:bg-[#0041CC] text-white rounded-lg text-sm font-semibold transition-all duration-200 shadow-sm hover:shadow-[#0052FF]/10 cursor-pointer select-none"
                >
                  <span>Save & Next</span>
                  <ArrowRight size={16} />
                </button>
              </div>
            </>
          ) : currentStep === 4 ? (
            // ==================== STEP 4: PHOTOS & MEDIA ====================
            <>
              <div className="mb-6">
                <h2 className="text-lg font-bold text-[#0F172A]">Photos & Media</h2>
                <p className="text-sm text-[#64748B] mt-0.5">
                  Upload high-quality photos of your property. Add between 5 and 12 images to make your listing stand out.
                </p>
              </div>

              {/* Drag & Drop Upload Zone */}
              <div className="mb-6">
                <input
                  type="file"
                  ref={fileInputRef}
                  onChange={handleImageChange}
                  accept="image/*"
                  multiple
                  className="hidden"
                />

                {images.length === 0 ? (
                  <div
                    onClick={handleUploadClick}
                    className="w-full border-2 border-dashed border-[#CBD5E1] hover:border-[#0052FF] rounded-2xl py-12 px-6 flex flex-col items-center justify-center gap-3 bg-[#F8FAFC]/50 hover:bg-[#EFF6FF]/10 transition-all duration-300 cursor-pointer select-none group"
                  >
                    <div className="w-12 h-12 rounded-full bg-[#EFF6FF] text-[#0052FF] flex items-center justify-center transition-colors group-hover:bg-[#0052FF] group-hover:text-white">
                      <UploadCloud size={24} />
                    </div>
                    <div className="text-center">
                      <p className="text-sm font-bold text-slate-700">Drag & drop images here</p>
                      <p className="text-xs text-slate-400 font-semibold mt-0.5">or click to browse from computer</p>
                    </div>
                    <button
                      type="button"
                      className="px-6 py-2 border border-[#0052FF] text-[#0052FF] hover:bg-[#0052FF] hover:text-white text-xs font-bold rounded-lg transition-all duration-200 cursor-pointer"
                    >
                      Upload Images
                    </button>
                    <p className="text-[10px] text-slate-400 font-semibold mt-1">JPG, PNG, WebP up to 5MB each</p>
                  </div>
                ) : (
                  <div className="space-y-6">
                    {/* Thumbnails Workspace Grid */}
                    <div className="grid grid-cols-2 sm:grid-cols-4 gap-4">
                      {images.map((img, idx) => (
                        <div key={img.id} className="relative aspect-square rounded-xl overflow-hidden border border-slate-200 group shadow-xs">
                          <img
                            src={img.preview}
                            alt="preview"
                            className="w-full h-full object-cover"
                          />
                          <div className="absolute inset-0 bg-black/40 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center gap-2">
                            <button
                              type="button"
                              onClick={() => removeImage(img.id)}
                              className="p-1.5 bg-red-600 hover:bg-red-700 text-white rounded-lg transition-colors cursor-pointer"
                            >
                              <Trash2 size={16} />
                            </button>
                          </div>
                          {idx === 0 ? (
                            <span className="absolute top-2 left-2 bg-[#0052FF] text-[9px] font-bold text-white px-2 py-0.5 rounded-md shadow-xs select-none">
                              Cover Photo
                            </span>
                          ) : (
                            <span className="absolute top-2 left-2 bg-slate-900/60 text-[9px] font-bold text-white px-2 py-0.5 rounded-md shadow-xs select-none">
                              #{idx + 1}
                            </span>
                          )}
                        </div>
                      ))}

                      {/* Spacious '+' card invitation to upload more */}
                      {images.length < 12 && (
                        <div
                          onClick={handleUploadClick}
                          className="aspect-square border-2 border-dashed border-slate-300 hover:border-[#0052FF] rounded-xl flex flex-col items-center justify-center gap-2 cursor-pointer bg-[#F8FAFC] hover:bg-[#EFF6FF]/10 transition-colors group"
                        >
                          <span className="text-slate-400 group-hover:text-[#0052FF] font-bold text-2xl transition-colors">+</span>
                          <span className="text-xs font-bold text-slate-500 group-hover:text-[#0052FF] transition-colors">Add More</span>
                        </div>
                      )}
                    </div>

                    {images.length < 12 && (
                      <button
                        type="button"
                        onClick={handleUploadClick}
                        className="px-6 py-2.5 bg-slate-50 border border-slate-200 hover:bg-slate-100 text-slate-700 text-xs font-bold rounded-lg transition-colors cursor-pointer text-center"
                      >
                        Browse More Files
                      </button>
                    )}
                  </div>
                )}
              </div>

              {/* Guidelines checklist banner */}
              <div className="mt-4 border-t border-[#F1F5F9] pt-5">
                <h4 className="text-xs font-bold text-[#0F172A] tracking-wider uppercase mb-3.5">Image Upload Guidelines</h4>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <div className="flex items-start gap-2 text-xs">
                    <Check size={16} className="text-[#0052FF] shrink-0" />
                    <span className={`font-semibold ${images.length >= 5 ? "text-[#15803D] font-bold" : "text-slate-500"}`}>
                      Upload at least 5 high-quality images ({images.length}/5)
                    </span>
                  </div>
                  <div className="flex items-start gap-2 text-xs">
                    <Check size={16} className="text-[#0052FF] shrink-0" />
                    <span className="font-semibold text-slate-500">First image will be chosen as the cover photo</span>
                  </div>
                  <div className="flex items-start gap-2 text-xs">
                    <Check size={16} className="text-[#0052FF] shrink-0" />
                    <span className="font-semibold text-slate-500">Maximum file size: 5MB per file</span>
                  </div>
                  <div className="flex items-start gap-2 text-xs">
                    <Check size={16} className="text-[#0052FF] shrink-0" />
                    <span className="font-semibold text-slate-500">Supported formats: JPG, PNG, and WebP</span>
                  </div>
                </div>
              </div>

              {/* STEP 4 PREVIOUS & SAVE & NEXT BUTTONS */}
              <div className="flex items-center justify-between border-t border-[#F1F5F9] pt-6 mt-8">
                <button
                  type="button"
                  onClick={() => {
                    setAnimationDirection("left");
                    setCurrentStep(3);
                    window.scrollTo(0, 0);
                  }}
                  className="flex items-center gap-2 px-5 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] hover:text-[#0F172A] text-[#475569] rounded-lg text-sm font-semibold transition-all duration-200 shadow-xs cursor-pointer select-none"
                >
                  <ArrowLeft size={16} />
                  <span>Previous</span>
                </button>
                <button
                  type="submit"
                  disabled={images.length < 5}
                  className={`flex items-center gap-2 px-6 py-2.5 rounded-lg text-sm font-semibold transition-all duration-200 select-none ${
                    images.length < 5
                      ? "bg-slate-100 text-slate-400 cursor-not-allowed border border-slate-200"
                      : "bg-[#0052FF] hover:bg-[#0041CC] text-white shadow-sm hover:shadow-[#0052FF]/10 cursor-pointer"
                  }`}
                >
                  <span>{returnToReview ? "Save & Return" : "Save & Next"}</span>
                  <ArrowRight size={16} />
                </button>
              </div>
            </>
          ) : (
            // ==================== STEP 5: REVIEW & PUBLISH ====================
            <>
              {/* Review Header */}
              <div className="flex items-center justify-between border-b border-[#F1F5F9] pb-4 mb-6">
                <div>
                  <h2 className="text-xl font-bold text-[#0F172A]">Review & Publish</h2>
                  <p className="text-xs text-[#64748B] mt-0.5 font-medium">Review all details of your property before publishing.</p>
                </div>
                <button
                  type="button"
                  onClick={() => {
                    setAnimationDirection("left");
                    setCurrentStep(1);
                    window.scrollTo(0, 0);
                  }}
                  className="px-3.5 py-1.5 border border-[#E2E8F0] hover:bg-slate-50 text-slate-700 text-xs font-bold rounded-lg transition-colors cursor-pointer select-none"
                >
                  Edit
                </button>
              </div>

              {/* Review Sections Stack */}
              <div className="space-y-5">
                
                {/* 1. Basic Information Section */}
                <div className="border border-[#F1F5F9] rounded-xl p-5 bg-white relative">
                  <div className="flex items-center justify-between mb-4">
                    <div className="flex items-center gap-3">
                      <div className="w-9 h-9 rounded-full bg-[#EFF6FF] text-[#0052FF] flex items-center justify-center">
                        <FileText size={16} />
                      </div>
                      <h3 className="text-sm font-bold text-[#0F172A]">Basic Information</h3>
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        setReturnToReview(true);
                        setAnimationDirection("left");
                        setCurrentStep(1);
                        window.scrollTo(0, 0);
                      }}
                      className="text-xs font-bold text-[#0052FF] hover:underline cursor-pointer bg-transparent border-0 p-0"
                    >
                      Edit
                    </button>
                  </div>

                  <div className="grid grid-cols-2 sm:grid-cols-4 gap-x-5 gap-y-4 text-xs font-semibold">
                    {[
                      ['Property Title', formData.title], ['Purpose', formData.purpose === 'sale' ? 'For Sale' : 'For Rent'],
                      ['Property Type', propertyTypes?.find(item => String(item.id) === String(formData.propertyTypeId))?.name],
                      ['Listing Type', listingTypes?.find(item => String(item.id) === String(formData.listingTypeId))?.name],
                      ['Property Area', `${formData.propertyArea} ${formData.propertyUnit}`], ['Bathrooms', formData.bathrooms],
                      ...(formData.purpose === 'sale' ? [['Asking Price', `${formData.currency} ${Number(formData.salePrice).toLocaleString()}`], ['Seller Type', formData.sellerType], ['Bedrooms', formData.bedrooms], ['Land Use', formData.landUseType], ['Road Access', formData.roadAccess], ['Utilities', formData.utilities], ['Title / Survey', formData.titleSurveyInfo], ['Video URL', formData.videoUrl], ['Private Document', authorityDocument?.name]] : [['Stay Type', formData.stayType.replaceAll('_', ' ')], ['Rent Price', displayPrice], ['Room Details', formData.roomDetails], ['Furnishing', formatFurnishing(formData.furnishingStatus)], ['Security Deposit', formData.securityDeposit ? `XAF ${Number(formData.securityDeposit).toLocaleString()}` : 'Not provided'], ['Available From', formData.availableFrom]]),
                    ].map(([label, value]) => <div key={label}><span className="text-slate-400 block mb-0.5">{label}</span><span className="text-[#0F172A] break-words">{value || 'Not provided'}</span></div>)}
                    <div className="col-span-2 sm:col-span-4"><span className="text-slate-400 block mb-0.5">Description</span><span className="text-[#0F172A] whitespace-pre-wrap break-words">{formData.about || 'Not provided'}</span></div>
                  </div>
                </div>

                {/* 2. Location & Details Section */}
                <div className="border border-[#F1F5F9] rounded-xl p-5 bg-white relative">
                  <div className="flex items-center justify-between mb-4">
                    <div className="flex items-center gap-3">
                      <div className="w-9 h-9 rounded-full bg-[#DCFCE7] text-[#15803D] flex items-center justify-center">
                        <MapPin size={16} />
                      </div>
                      <h3 className="text-sm font-bold text-[#0F172A]">Location & Details</h3>
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        setReturnToReview(true);
                        setAnimationDirection("left");
                        setCurrentStep(2);
                        window.scrollTo(0, 0);
                      }}
                      className="text-xs font-bold text-[#0052FF] hover:underline cursor-pointer bg-transparent border-0 p-0"
                    >
                      Edit
                    </button>
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-3 gap-x-5 gap-y-4 text-xs font-semibold">
                    <div className="sm:col-span-2">
                      <span className="text-slate-400 block mb-0.5">Address</span>
                      <span className="text-[#0F172A] leading-relaxed">
                        {formData.address1 ? `${formData.address1}, ${formData.address2 ? formData.address2 + ", " : ""}${formData.city}, ${formData.state} ${formData.pincode}, ${formData.country}` : "Not provided"}
                      </span>
                    </div>
                    <div>
                      <span className="text-slate-400 block mb-0.5">Latitude / Longitude</span>
                      <span className="text-[#0F172A]">{formData.latitude1 && formData.longitude1 ? `${formData.latitude1}, ${formData.longitude1}` : "Not selected"}</span>
                    </div>
                    {(formData.latitude2 !== '' || formData.longitude2 !== '') && <div><span className="text-slate-400 block mb-0.5">Secondary Latitude / Longitude</span><span className="text-[#0F172A]">{formData.latitude2}, {formData.longitude2}</span></div>}
                    
                    
                    
                    
                  </div>
                </div>

                {/* 3. Amenities & Features Section */}
                <div className="border border-[#F1F5F9] rounded-xl p-5 bg-white relative">
                  <div className="flex items-center justify-between mb-4">
                    <div className="flex items-center gap-3">
                      <div className="w-9 h-9 rounded-full bg-[#F3E8FF] text-[#7E22CE] flex items-center justify-center">
                        <Sparkles size={16} />
                      </div>
                      <h3 className="text-sm font-bold text-[#0F172A]">Amenities & Features</h3>
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        setReturnToReview(true);
                        setAnimationDirection("left");
                        setCurrentStep(3);
                        window.scrollTo(0, 0);
                      }}
                      className="text-xs font-bold text-[#0052FF] hover:underline cursor-pointer bg-transparent border-0 p-0"
                    >
                      Edit
                    </button>
                  </div>

                  <div className="flex flex-col sm:flex-row sm:items-center gap-4 text-xs font-semibold">
                    <span className="bg-[#EFF6FF] border border-[#DBEAFE] text-[#0052FF] px-3 py-1.5 rounded-lg font-bold text-[10px] select-none self-start sm:self-auto shrink-0">
                      Amenities ({allSelectedAmenities.length})
                    </span>
                    {allSelectedAmenities.length === 0 ? (
                      <span className="text-slate-400">No amenities selected.</span>
                    ) : (
                      <div className="flex flex-wrap gap-2 items-center">
                        {allSelectedAmenities.map((amenity) => (
                          <span
                            key={amenity}
                            className="bg-slate-50 border border-slate-100 rounded-lg px-2.5 py-1 text-[11px] text-slate-600 font-bold select-none"
                          >
                            {amenity}
                          </span>
                        ))}
                      </div>
                    )}
                  </div>
                </div>

                {/* 4. Photos & Media Section */}
                <div className="border border-[#F1F5F9] rounded-xl p-5 bg-white relative">
                  <div className="flex items-center justify-between mb-4">
                    <div className="flex items-center gap-3">
                      <div className="w-9 h-9 rounded-full bg-[#FFF7ED] text-[#C2410C] flex items-center justify-center">
                        <PlayCircle size={16} />
                      </div>
                      <h3 className="text-sm font-bold text-[#0F172A]">Photos & Media</h3>
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        setReturnToReview(true);
                        setAnimationDirection("left");
                        setCurrentStep(4);
                        window.scrollTo(0, 0);
                      }}
                      className="text-xs font-bold text-[#0052FF] hover:underline cursor-pointer bg-transparent border-0 p-0"
                    >
                      Edit
                    </button>
                  </div>

                  <div className="space-y-3.5">
                    {images.length === 0 ? (
                      <div className="flex items-center gap-2 text-xs font-semibold text-slate-400">
                        <span className="w-2 h-2 rounded-full bg-slate-300"></span>
                        <span>No photos uploaded. Default cover image will be used.</span>
                      </div>
                    ) : (
                      <div className="flex gap-2.5 overflow-x-auto pb-1 max-w-full">
                        {images.map((img) => (
                          <div key={img.id} className="w-20 h-14 rounded-lg overflow-hidden border border-slate-100 shrink-0">
                            <img src={img.preview} alt="review preview" className="w-full h-full object-cover" />
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                </div>

                {/* 5. Description Section */}
                <div className="border border-[#F1F5F9] rounded-xl p-5 bg-white relative">
                  <div className="flex items-center justify-between mb-3">
                    <div className="flex items-center gap-3">
                      <div className="w-9 h-9 rounded-full bg-[#EFF6FF] text-[#0052FF] flex items-center justify-center">
                        <FileText size={16} />
                      </div>
                      <h3 className="text-sm font-bold text-[#0F172A]">Description</h3>
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        setReturnToReview(true);
                        setAnimationDirection("left");
                        setCurrentStep(1);
                        window.scrollTo(0, 0);
                      }}
                      className="text-xs font-bold text-[#0052FF] hover:underline cursor-pointer bg-transparent border-0 p-0"
                    >
                      Edit
                    </button>
                  </div>

                  <p className="text-xs font-medium text-slate-500 leading-relaxed pl-12 pr-4 break-words whitespace-pre-wrap overflow-hidden max-w-full">
                    {formData.about || "Modern apartment with great natural light."}
                  </p>
                </div>

              </div>

              {/* STEP 5 PREVIOUS & PROCEED TO PUBLISH FOOTER BUTTONS */}
              <div className="flex items-center justify-between border-t border-[#F1F5F9] pt-6 mt-8">
                <button
                  type="button"
                  disabled={isCreating}
                  onClick={() => {
                    setAnimationDirection("left");
                    setCurrentStep(4);
                    window.scrollTo(0, 0);
                  }}
                  className={`flex items-center gap-2 px-5 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] hover:text-[#0F172A] text-[#475569] rounded-lg text-sm font-semibold transition-all duration-200 shadow-xs select-none ${isCreating ? 'opacity-50 cursor-not-allowed' : 'cursor-pointer'}`}
                >
                  <ArrowLeft size={16} />
                  <span>Previous</span>
                </button>
                <button
                  type="submit"
                  disabled={isCreating}
                  className={`flex items-center gap-2 px-6 py-2.5 rounded-lg text-sm font-semibold transition-all duration-200 shadow-sm select-none ${isCreating ? 'bg-blue-400 cursor-not-allowed text-white opacity-80' : 'bg-[#0052FF] hover:bg-[#0041CC] text-white hover:shadow-[#0052FF]/10 cursor-pointer'}`}
                >
                  {isCreating && <Loader2 size={16} className="animate-spin" />}
                  <span>{isCreating ? 'Publishing...' : 'Proceed to Publish'}</span>
                  {!isCreating && <ArrowRight size={16} />}
                </button>
              </div>
            </>
          )}

        </div>

        {/* RIGHT PANEL COLUMN (1/3 width) - Media Upload & Summary Card */}
        <div
          key={`right-${currentStep}`}
          className={`space-y-6 flex flex-col ${
            animationDirection === "right" ? "animate-slide-in-right" : "animate-slide-in-left"
          }`}
        >
          
          {currentStep === 1 ? (
            // ==================== STEP 1 RIGHT SIDE CARDS ====================
            <>
              {/* LISTING SUMMARY CARD */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
                <div className="flex items-center justify-between border-b border-[#F1F5F9] pb-3 mb-3">
                  <h3 className="text-sm font-bold text-[#0F172A]">Listing Summary</h3>
                </div>
                
                <div className="space-y-3.5">
                  {renderListingSummaryFields()}
                </div>
              </div>


            </>
          ) : currentStep === 2 ? (
            // ==================== STEP 2 RIGHT SIDE CARDS ====================
            <>
              {/* LOCATION PREVIEW MAP CARD */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
                <h3 className="text-sm font-bold text-[#0F172A] mb-3">Location Preview</h3>
                
                {/* Map preview */}
                <div className="relative aspect-[4/3] rounded-xl overflow-hidden border border-slate-100 shadow-xs bg-[#F8FAFC]">
                  {/* Normal Map */}
                  {formData.latitude1 && formData.longitude1 && (
                    <button 
                      type="button" 
                      onClick={() => setIsMapFullscreen(true)}
                      className="absolute top-3 right-3 z-[400] bg-white text-slate-800 p-2 rounded-lg shadow-md hover:bg-slate-50 transition-colors border border-slate-200"
                      title="Enter Fullscreen"
                    >
                      <Maximize size={16} />
                    </button>
                  )}

                  {formData.latitude1 && formData.longitude1 ? (
                    <MapContainer 
                      center={[parseFloat(formData.latitude1), parseFloat(formData.longitude1)]} 
                      zoom={15} 
                      scrollWheelZoom={true} 
                      style={{ height: "100%", width: "100%", zIndex: 1 }}
                    >
                      <TileLayer
                        attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
                        url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
                      />
                      <LocationMarker 
                        position={[parseFloat(formData.latitude1), parseFloat(formData.longitude1)]}
                        setPosition={(pos) => setFormData(prev => ({...prev, latitude1: pos[0].toString(), longitude1: pos[1].toString()}))}
                      />
                    </MapContainer>
                  ) : (
                    <div className="w-full h-full flex flex-col items-center justify-center text-slate-400 gap-2 bg-[#F1F5F9]">
                      <MapPin size={32} className="opacity-50" />
                      <span className="text-xs font-semibold px-4 text-center">Enter address and click "Locate on Map" to preview</span>
                    </div>
                  )}
                </div>

                {/* Fullscreen Map Modal via Portal */}
                {isMapFullscreen && formData.latitude1 && formData.longitude1 && createPortal(
                  <div className="admin-portal fixed inset-0 z-[99999] flex items-center justify-center bg-white p-0">
                    <div className="bg-white w-full h-full flex flex-col overflow-hidden">
                      <div className="px-6 py-4 border-b border-slate-200 flex items-center justify-between bg-white z-[10000] shadow-sm">
                        <div>
                          <h2 className="text-xl font-bold text-slate-800">Pinpoint Location</h2>
                          <p className="text-sm text-slate-500 font-medium mt-1">Drag the pin or click anywhere on the map to accurately set your property's location.</p>
                        </div>
                        <button 
                          type="button" 
                          onClick={() => setIsMapFullscreen(false)}
                          className="p-3 bg-slate-100 hover:bg-slate-200 rounded-full text-slate-700 transition-colors shadow-sm"
                        >
                          <X size={24} />
                        </button>
                      </div>
                      <div className="flex-1 w-full relative">
                        <MapContainer 
                          center={[parseFloat(formData.latitude1), parseFloat(formData.longitude1)]} 
                          zoom={16} 
                          scrollWheelZoom={true} 
                          style={{ height: "100%", width: "100%", zIndex: 1 }}
                        >
                          <TileLayer
                            attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
                            url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
                          />
                          <LocationMarker 
                            position={[parseFloat(formData.latitude1), parseFloat(formData.longitude1)]}
                            setPosition={(pos) => setFormData(prev => ({...prev, latitude1: pos[0].toString(), longitude1: pos[1].toString()}))}
                          />
                        </MapContainer>
                      </div>
                    </div>
                  </div>,
                  document.body
                )}

                {/* Address preview block */}
                <div className="flex items-start gap-2.5 mt-3.5 bg-slate-50/50 border border-[#F1F5F9] rounded-xl p-3">
                  <MapPin size={16} className="text-[#0052FF] shrink-0 mt-0.5" />
                  <div className="flex flex-col gap-0.5">
                    <p className="text-[11px] font-bold text-slate-800 leading-snug">
                      {formData.address1 ? `${formData.address1}${formData.address2 ? ", " + formData.address2 : ""}` : "Address Preview"}
                    </p>
                    <p className="text-[10px] font-semibold text-slate-500 leading-relaxed">
                      {formData.city || formData.state || formData.country ? `${formData.city ? formData.city + ", " : ""}${formData.state ? formData.state + " " : ""}${formData.pincode ? formData.pincode + ", " : ""}${formData.country || ""}` : "City, State, Country"}
                    </p>
                  </div>
                </div>
              </div>

              {/* LISTING SUMMARY CARD */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
                <div className="flex items-center justify-between border-b border-[#F1F5F9] pb-3 mb-3">
                  <h3 className="text-sm font-bold text-[#0F172A]">Listing Summary</h3>
                </div>
                
                <div className="space-y-3.5">
                  {renderListingSummaryFields()}
                </div>
              </div>

              {/* COMPLETE ALL FIELDS TO PROCEED BLUE INFO CARD */}
              <div className="bg-[#EFF6FF]/40 border border-[#BFDBFE]/50 rounded-xl p-4 flex gap-3 items-start">
                <Info className="text-[#2563EB] shrink-0 mt-0.5" size={18} />
                <div className="flex flex-col gap-0.5">
                  <h4 className="text-xs font-bold text-[#1E3A8A]">Complete all required fields to proceed</h4>
                  <p className="text-[11px] font-semibold text-[#1E40AF]/80 leading-relaxed">
                    Fill in all the required details to move to the next step.
                  </p>
                </div>
              </div>
            </>
          ) : currentStep === 3 ? (
            // ==================== STEP 3 RIGHT SIDE CARDS ====================
            <>
              {/* SELECTED AMENITIES CARD */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
                <div className="flex items-center justify-between border-b border-[#F1F5F9] pb-3 mb-3">
                  <h3 className="text-sm font-bold text-[#0F172A]">Selected Amenities ({allSelectedAmenities.length})</h3>
                  {allSelectedAmenities.length > 0 && (
                    <button
                      type="button"
                      onClick={handleClearAllAmenities}
                      className="text-xs font-bold text-[#DC2626] hover:underline cursor-pointer select-none bg-transparent border-0 p-0"
                    >
                      Clear All
                    </button>
                  )}
                </div>

                {allSelectedAmenities.length === 0 ? (
                  <div className="py-6 text-center text-xs text-slate-400 font-semibold">
                    No amenities selected yet.
                  </div>
                ) : (
                  <div className="flex flex-wrap gap-2 max-h-[220px] overflow-y-auto pr-1">
                    {allSelectedAmenities.map((amenity) => (
                      <div
                        key={amenity}
                        onClick={() => handleRemoveAmenity(amenity)}
                        className="bg-[#F1F5F9] hover:bg-[#E2E8F0] text-[#334155] rounded-lg px-2.5 py-1 text-xs font-bold flex items-center gap-1.5 cursor-pointer transition-colors duration-150 select-none border border-slate-100"
                      >
                        <span>{amenity}</span>
                        <X size={12} className="text-slate-400 hover:text-slate-600 transition-colors" />
                      </div>
                    ))}
                  </div>
                )}

                {/* Select only amenities available banner */}
                <div className="flex gap-2.5 mt-4 bg-[#EFF6FF] border border-[#DBEAFE] rounded-xl p-3.5 text-xs text-[#1E40AF]">
                  <Info size={16} className="shrink-0 mt-0.5" />
                  <p className="font-semibold leading-relaxed text-[#1E40AF]/90">
                    Select only the amenities available in the property. This will help tenants find accurate information.
                  </p>
                </div>
              </div>

              {/* LISTING SUMMARY CARD */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
                <div className="flex items-center justify-between border-b border-[#F1F5F9] pb-3 mb-3">
                  <h3 className="text-sm font-bold text-[#0F172A]">Listing Summary</h3>
                </div>
                
                <div className="space-y-3.5">
                  {renderListingSummaryFields()}
                </div>
              </div>

              {/* ALMOST THERE INFO ALERT CARD */}
              <div className="bg-[#EFF6FF]/40 border border-[#BFDBFE]/50 rounded-xl p-4 flex gap-3 items-start">
                <Info className="text-[#2563EB] shrink-0 mt-0.5" size={18} />
                <div className="flex flex-col gap-0.5">
                  <h4 className="text-xs font-bold text-[#1E3A8A]">Almost there!</h4>
                  <p className="text-[11px] font-semibold text-[#1E40AF]/80 leading-relaxed">
                    Add photos of your property in the next step.
                  </p>
                </div>
              </div>
            </>
          ) : currentStep === 4 ? (
            // ==================== STEP 4 RIGHT SIDE CARDS ====================
            <>
              {/* PHOTO UPLOAD OVERVIEW */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
                <h3 className="text-sm font-bold text-[#0F172A] mb-3">Upload Overview</h3>
                <div className="space-y-3.5">
                  <div className="flex items-center justify-between text-xs font-semibold">
                    <span className="text-slate-500">Total Uploaded</span>
                    <span className="text-[#0F172A]">{images.length} images</span>
                  </div>
                  <div className="flex items-center justify-between text-xs font-semibold">
                    <span className="text-slate-500">Required Minimum</span>
                    <span className="text-[#0F172A]">5 images</span>
                  </div>
                  <div className="flex items-center justify-between text-xs font-semibold">
                    <span className="text-slate-500">Maximum Allowed</span>
                    <span className="text-[#0F172A]">12 images</span>
                  </div>
                  <div className="flex items-center justify-between text-xs font-semibold">
                    <span className="text-slate-500">Status</span>
                    {images.length >= 5 ? (
                      <span className="text-[#16A34A] font-bold">{images.length === 12 ? "Max Reached" : "Ready"}</span>
                    ) : (
                      <span className="text-[#EA580C] font-bold">Needs {5 - images.length} More</span>
                    )}
                  </div>
                </div>
              </div>

              {/* LISTING SUMMARY CARD */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
                <div className="flex items-center justify-between border-b border-[#F1F5F9] pb-3 mb-3">
                  <h3 className="text-sm font-bold text-[#0F172A]">Listing Summary</h3>
                </div>
                
                <div className="space-y-3.5">
                  {renderListingSummaryFields()}
                </div>
              </div>

              {/* SELECTED AMENITIES CARD */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)] mt-6">
                <div className="flex items-center justify-between border-b border-[#F1F5F9] pb-3 mb-3">
                  <h3 className="text-sm font-bold text-[#0F172A]">Selected Amenities ({allSelectedAmenities.length})</h3>
                </div>

                {allSelectedAmenities.length === 0 ? (
                  <div className="py-6 text-center text-xs text-slate-400 font-semibold">
                    No amenities selected.
                  </div>
                ) : (
                  <div className="flex flex-wrap gap-2 max-h-[160px] overflow-y-auto pr-1">
                    {allSelectedAmenities.map((amenity) => (
                      <div
                        key={amenity}
                        className="bg-[#F1F5F9] text-[#334155] rounded-lg px-2.5 py-1 text-xs font-bold border border-slate-100"
                      >
                        {amenity}
                      </div>
                    ))}
                  </div>
                )}
              </div>


            </>
          ) : (
            // ==================== STEP 5 RIGHT SIDE CARDS ====================
            <>
              {/* LISTING SUMMARY CARD */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)]">
                <div className="flex items-center justify-between border-b border-[#F1F5F9] pb-3 mb-3.5">
                  <h3 className="text-sm font-bold text-[#0F172A]">Listing Summary</h3>
                  <button
                    type="button"
                    onClick={() => {
                      setAnimationDirection("left");
                      setCurrentStep(1);
                      window.scrollTo(0, 0);
                    }}
                    className="text-xs font-bold text-[#0052FF] hover:underline cursor-pointer bg-transparent border-0 p-0"
                  >
                    Edit
                  </button>
                </div>
                
                <div className="space-y-3 font-semibold text-xs text-slate-500">
                  {renderListingSummaryFields()}
                  <div className="flex items-center justify-between">
                    <span>Amenities</span>
                    <span className="text-[#0F172A]">{allSelectedAmenities.length} selected</span>
                  </div>

                </div>
              </div>

              {/* PUBLISH ACTION CARD */}
              <div className="bg-white border border-[#E2E8F0] rounded-2xl p-5 shadow-[0_4px_24px_rgba(0,0,0,0.015)] space-y-4 mt-6">

                {/* Submit Action */}
                <button
                  type="submit"
                  disabled={isCreating}
                  className={`w-full flex items-center justify-center gap-2 py-3 rounded-xl text-xs font-extrabold transition-all duration-200 shadow-sm select-none ${isCreating ? 'bg-blue-400 cursor-not-allowed text-white' : 'bg-[#0052FF] hover:bg-[#0041CC] text-white cursor-pointer'}`}
                >
                  <span>{isCreating ? 'Publishing...' : 'Publish Property'}</span>
                  {!isCreating && <Send size={14} />}
                </button>
                
                <p className="text-[10px] text-center text-slate-400 font-semibold leading-relaxed">
                  You can edit or unpublish the property anytime.
                </p>
              </div>
            </>
          )}

        </div>

      </form>
    </div>
  );
};

export default AddProperty;
