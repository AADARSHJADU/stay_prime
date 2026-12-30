import React, { useState, useEffect } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import toast from "react-hot-toast";
import { House as PresetHouse, Building2 as PresetBuilding2, Building as PresetBuilding, Hotel as PresetHotel, Warehouse as PresetWarehouse, Store as PresetStore, Factory as PresetFactory, Church as PresetChurch, School as PresetSchool, Hospital as PresetHospital, Landmark as PresetLandmark, Castle as PresetCastle, Tent as PresetTent, Trees as PresetTrees, TreePine as PresetTreePine, Mountain as PresetMountain, Palmtree as PresetPalmtree, Waves as PresetWaves, Ship as PresetShip, HousePlus as PresetHousePlus, HouseHeart as PresetHouseHeart, HouseWifi as PresetHouseWifi, DoorOpen as PresetDoorOpen, KeyRound as PresetKeyRound, BedDouble as PresetBedDouble, Bath as PresetBath, Sofa as PresetSofa, Car as PresetCar, Fence as PresetFence, MapPin as PresetMapPin, Map as PresetMap, Compass as PresetCompass, Ruler as PresetRuler, Sun as PresetSun, Leaf as PresetLeaf, BriefcaseBusiness as PresetBriefcaseBusiness, Laptop as PresetLaptop, Coffee as PresetCoffee, UtensilsCrossed as PresetUtensilsCrossed, ShoppingBag as PresetShoppingBag, ShoppingCart as PresetShoppingCart, Dumbbell as PresetDumbbell, GraduationCap as PresetGraduationCap, ShieldCheck as PresetShieldCheck, Accessibility as PresetAccessibility, Blocks as PresetBlocks, HousePlug as PresetHousePlug, TentTree as PresetTentTree, TreeDeciduous as PresetTreeDeciduous, Sprout as PresetSprout, Flower2 as PresetFlower2, Wheat as PresetWheat, Tractor as PresetTractor, CloudSun as PresetCloudSun, Moon as PresetMoon, Sunset as PresetSunset, Sunrise as PresetSunrise, CloudRain as PresetCloudRain, Snowflake as PresetSnowflake, Flame as PresetFlame, Thermometer as PresetThermometer, AirVent as PresetAirVent, Fan as PresetFan, Wind as PresetWind, Wifi as PresetWifi, Cable as PresetCable, Tv as PresetTv, Refrigerator as PresetRefrigerator, CookingPot as PresetCookingPot, Microwave as PresetMicrowave, WashingMachine as PresetWashingMachine, ShowerHead as PresetShowerHead, Toilet as PresetToilet, Heater as PresetHeater, Lamp as PresetLamp, LampDesk as PresetLampDesk, Lightbulb as PresetLightbulb, Armchair as PresetArmchair, BedSingle as PresetBedSingle, Bed as PresetBed, Table as PresetTable, Bike as PresetBike, Bus as PresetBus, TrainFront as PresetTrainFront, Plane as PresetPlane, CarFront as PresetCarFront, CarTaxiFront as PresetCarTaxiFront, Truck as PresetTruck, ParkingSquare as PresetParkingSquare, DoorClosed as PresetDoorClosed, Blinds as PresetBlinds, PanelTop as PresetPanelTop, LockKeyhole as PresetLockKeyhole, Shield as PresetShield, BatteryCharging as PresetBatteryCharging, Plug as PresetPlug, Zap as PresetZap, SolarPanel as PresetSolarPanel, Droplets as PresetDroplets, GlassWater as PresetGlassWater, Fish as PresetFish, Anchor as PresetAnchor, Sailboat as PresetSailboat, LifeBuoy as PresetLifeBuoy, Umbrella as PresetUmbrella, MountainSnow as PresetMountainSnow, Footprints as PresetFootprints, Route as PresetRoute, Signpost as PresetSignpost, MapPinned as PresetMapPinned, Navigation as PresetNavigation, Globe as PresetGlobe, Earth as PresetEarth, Camera as PresetCamera, Video as PresetVideo, Eye as PresetEye, Users as PresetUsers, UserRound as PresetUserRound, Baby as PresetBaby, PawPrint as PresetPawPrint, Dog as PresetDog, Cat as PresetCat, Bird as PresetBird, Birdhouse as PresetBirdhouse, LayoutGrid as PresetLayoutGrid, Boxes as PresetBoxes, Construction as PresetConstruction, HardHat as PresetHardHat, Hammer as PresetHammer, Wrench as PresetWrench, Drill as PresetDrill, Paintbrush as PresetPaintbrush, PaintRoller as PresetPaintRoller, BrickWall as PresetBrickWall, Layers as PresetLayers, MessageCircle as PresetMessageCircle, Phone as PresetPhone, Mail as PresetMail, Calendar as PresetCalendar, Clock as PresetClock, Wallet as PresetWallet, CreditCard as PresetCreditCard, Banknote as PresetBanknote, ChartPie as PresetChartPie, ClipboardCheck as PresetClipboardCheck, FileText as PresetFileText, BookOpen as PresetBookOpen, Library as PresetLibrary, Stethoscope as PresetStethoscope, HeartPulse as PresetHeartPulse, ShoppingBasket as PresetShoppingBasket, Package as PresetPackage, Pizza as PresetPizza, Utensils as PresetUtensils, Wine as PresetWine, Gamepad2 as PresetGamepad2, Volleyball as PresetVolleyball, Trophy as PresetTrophy, Caravan as PresetCaravan, Pyramid as PresetPyramid, TowerControl as PresetTowerControl } from "lucide-react";

const Icons = { House: PresetHouse, Building2: PresetBuilding2, Building: PresetBuilding, Hotel: PresetHotel, Warehouse: PresetWarehouse, Store: PresetStore, Factory: PresetFactory, Church: PresetChurch, School: PresetSchool, Hospital: PresetHospital, Landmark: PresetLandmark, Castle: PresetCastle, Tent: PresetTent, Trees: PresetTrees, TreePine: PresetTreePine, Mountain: PresetMountain, Palmtree: PresetPalmtree, Waves: PresetWaves, Ship: PresetShip, HousePlus: PresetHousePlus, HouseHeart: PresetHouseHeart, HouseWifi: PresetHouseWifi, DoorOpen: PresetDoorOpen, KeyRound: PresetKeyRound, BedDouble: PresetBedDouble, Bath: PresetBath, Sofa: PresetSofa, Car: PresetCar, Fence: PresetFence, MapPin: PresetMapPin, Map: PresetMap, Compass: PresetCompass, Ruler: PresetRuler, Sun: PresetSun, Leaf: PresetLeaf, BriefcaseBusiness: PresetBriefcaseBusiness, Laptop: PresetLaptop, Coffee: PresetCoffee, UtensilsCrossed: PresetUtensilsCrossed, ShoppingBag: PresetShoppingBag, ShoppingCart: PresetShoppingCart, Dumbbell: PresetDumbbell, GraduationCap: PresetGraduationCap, ShieldCheck: PresetShieldCheck, Accessibility: PresetAccessibility, Blocks: PresetBlocks, HousePlug: PresetHousePlug, TentTree: PresetTentTree, TreeDeciduous: PresetTreeDeciduous, Sprout: PresetSprout, Flower2: PresetFlower2, Wheat: PresetWheat, Tractor: PresetTractor, CloudSun: PresetCloudSun, Moon: PresetMoon, Sunset: PresetSunset, Sunrise: PresetSunrise, CloudRain: PresetCloudRain, Snowflake: PresetSnowflake, Flame: PresetFlame, Thermometer: PresetThermometer, AirVent: PresetAirVent, Fan: PresetFan, Wind: PresetWind, Wifi: PresetWifi, Cable: PresetCable, Tv: PresetTv, Refrigerator: PresetRefrigerator, CookingPot: PresetCookingPot, Microwave: PresetMicrowave, WashingMachine: PresetWashingMachine, ShowerHead: PresetShowerHead, Toilet: PresetToilet, Heater: PresetHeater, Lamp: PresetLamp, LampDesk: PresetLampDesk, Lightbulb: PresetLightbulb, Armchair: PresetArmchair, BedSingle: PresetBedSingle, Bed: PresetBed, Table: PresetTable, Bike: PresetBike, Bus: PresetBus, TrainFront: PresetTrainFront, Plane: PresetPlane, CarFront: PresetCarFront, CarTaxiFront: PresetCarTaxiFront, Truck: PresetTruck, ParkingSquare: PresetParkingSquare, DoorClosed: PresetDoorClosed, Blinds: PresetBlinds, PanelTop: PresetPanelTop, LockKeyhole: PresetLockKeyhole, Shield: PresetShield, BatteryCharging: PresetBatteryCharging, Plug: PresetPlug, Zap: PresetZap, SolarPanel: PresetSolarPanel, Droplets: PresetDroplets, GlassWater: PresetGlassWater, Fish: PresetFish, Anchor: PresetAnchor, Sailboat: PresetSailboat, LifeBuoy: PresetLifeBuoy, Umbrella: PresetUmbrella, MountainSnow: PresetMountainSnow, Footprints: PresetFootprints, Route: PresetRoute, Signpost: PresetSignpost, MapPinned: PresetMapPinned, Navigation: PresetNavigation, Globe: PresetGlobe, Earth: PresetEarth, Camera: PresetCamera, Video: PresetVideo, Eye: PresetEye, Users: PresetUsers, UserRound: PresetUserRound, Baby: PresetBaby, PawPrint: PresetPawPrint, Dog: PresetDog, Cat: PresetCat, Bird: PresetBird, Birdhouse: PresetBirdhouse, LayoutGrid: PresetLayoutGrid, Boxes: PresetBoxes, Construction: PresetConstruction, HardHat: PresetHardHat, Hammer: PresetHammer, Wrench: PresetWrench, Drill: PresetDrill, Paintbrush: PresetPaintbrush, PaintRoller: PresetPaintRoller, BrickWall: PresetBrickWall, Layers: PresetLayers, MessageCircle: PresetMessageCircle, Phone: PresetPhone, Mail: PresetMail, Calendar: PresetCalendar, Clock: PresetClock, Wallet: PresetWallet, CreditCard: PresetCreditCard, Banknote: PresetBanknote, ChartPie: PresetChartPie, ClipboardCheck: PresetClipboardCheck, FileText: PresetFileText, BookOpen: PresetBookOpen, Library: PresetLibrary, Stethoscope: PresetStethoscope, HeartPulse: PresetHeartPulse, ShoppingBasket: PresetShoppingBasket, Package: PresetPackage, Pizza: PresetPizza, Utensils: PresetUtensils, Wine: PresetWine, Gamepad2: PresetGamepad2, Volleyball: PresetVolleyball, Trophy: PresetTrophy, Caravan: PresetCaravan, Pyramid: PresetPyramid, TowerControl: PresetTowerControl };
import { Plus, Edit2, Trash2, Home, List, Star, Building, Wifi, Droplet, Key, Tag, X, Briefcase, Search } from "lucide-react";
import { useDispatch, useSelector } from "react-redux";
import Modal from "../../components/common/Modal";
import {
  getAmenities,
  createAmenity,
  updateAmenity,
  deleteAmenity,
  getBusinessTypes,
  createBusinessType,
  updateBusinessType,
  deleteBusinessType,
  getPropertyTypes,
  createPropertyType,
  updatePropertyType,
  deletePropertyType,
  getListingTypes,
  createListingType,
  updateListingType,
  deleteListingType,
} from "../../store/propertyAttributes/propertyAttributesThunk";
import config from "../../config/env";
import TableSkeleton from "../../components/common/TableSkeleton";
import usePagination from "../../hooks/usePagination";
import Pagination from "../../components/common/Pagination";
import DeleteConfirmModal from "../../components/common/DeleteConfirmModal";
import useDebounce from "../../hooks/useDebounce";

const IconMap = {
  Building,
  Home,
  Wifi,
  Droplet,
  Key,
  Tag,
  Briefcase
};

const propertyIconOptions = [
  ["House", "House"], ["Building2", "Apartment"], ["Building", "Building"], ["Hotel", "Hotel"],
  ["Warehouse", "Warehouse"], ["Store", "Shop"], ["Factory", "Factory"],
  ["Church", "Church"], ["School", "School"], ["Hospital", "Hospital"], ["Landmark", "Landmark"],
  ["Castle", "Castle"], ["Tent", "Tent"], ["Trees", "Land"], ["TreePine", "Forest"],
  ["Mountain", "Mountain"], ["Palmtree", "Resort"], ["Waves", "Waterfront"], ["Ship", "Boat"],
  ["HousePlus", "New home"], ["HouseHeart", "Family home"], ["HouseWifi", "Connected home"], ["DoorOpen", "Door"],
  ["KeyRound", "Keys"], ["BedDouble", "Bedroom"], ["Bath", "Bathroom"], ["Sofa", "Furnished"],
  ["Car", "Parking"], ["Fence", "Fenced land"], ["MapPin", "Location"], ["Map", "Plot"],
  ["Compass", "Compass"], ["Ruler", "Area"], ["Sun", "Sunny"], ["Leaf", "Garden"],
  ["BriefcaseBusiness", "Office"], ["Laptop", "Workspace"], ["Coffee", "Cafe"], ["UtensilsCrossed", "Restaurant"],
  ["ShoppingBag", "Retail"], ["ShoppingCart", "Market"], ["Dumbbell", "Gym"], ["GraduationCap", "Campus"],
  ["ShieldCheck", "Secure"], ["Accessibility", "Accessible"], ["Building2", "Commercial"], ["Blocks", "Development"],
  ["HousePlug", "Smart home"],
  ["TentTree", "Camping"],
  ["TreeDeciduous", "Tree"],
  ["Sprout", "Farm"],
  ["Flower2", "Flower"],
  ["Wheat", "Farmland"],
  ["Tractor", "Agriculture"],
  ["CloudSun", "Pleasant weather"],
  ["Moon", "Night"],
  ["Sunset", "Sunset"],
  ["Sunrise", "Sunrise"],
  ["CloudRain", "Rain"],
  ["Snowflake", "Air conditioning"],
  ["Flame", "Fire"],
  ["Thermometer", "Temperature"],
  ["AirVent", "Ventilation"],
  ["Fan", "Fan"],
  ["Wind", "Breeze"],
  ["Wifi", "Wi-Fi"],
  ["Cable", "Cable TV"],
  ["Tv", "Television"],
  ["Refrigerator", "Refrigerator"],
  ["CookingPot", "Kitchen"],
  ["Microwave", "Microwave"],
  ["WashingMachine", "Laundry"],
  ["ShowerHead", "Shower"],
  ["Toilet", "Toilet"],
  ["Heater", "Heating"],
  ["Lamp", "Lamp"],
  ["LampDesk", "Desk lamp"],
  ["Lightbulb", "Lighting"],
  ["Armchair", "Armchair"],
  ["BedSingle", "Single bed"],
  ["Bed", "Bed"],
  ["Table", "Dining table"],
  ["Bike", "Bicycle"],
  ["Bus", "Bus"],
  ["TrainFront", "Train"],
  ["Plane", "Airport"],
  ["CarFront", "Car park"],
  ["CarTaxiFront", "Taxi"],
  ["Truck", "Transport"],
  ["ParkingSquare", "Parking area"],
  ["DoorClosed", "Entrance"],
  ["Blinds", "Blinds"],
  ["PanelTop", "Window"],
  ["LockKeyhole", "Lock"],
  ["Shield", "Security"],
  ["BatteryCharging", "Charging"],
  ["Plug", "Electricity"],
  ["Zap", "Power"],
  ["SolarPanel", "Solar power"],
  ["Droplets", "Water supply"],
  ["GlassWater", "Drinking water"],
  ["Fish", "Fishing"],
  ["Anchor", "Marina"],
  ["Sailboat", "Sailing"],
  ["LifeBuoy", "Pool safety"],
  ["Umbrella", "Beach"],
  ["MountainSnow", "Mountain view"],
  ["Footprints", "Walkable"],
  ["Route", "Road"],
  ["Signpost", "Directions"],
  ["MapPinned", "Map location"],
  ["Navigation", "Navigation"],
  ["Globe", "International"],
  ["Earth", "World"],
  ["Camera", "Security camera"],
  ["Video", "Video"],
  ["Eye", "View"],
  ["Users", "Community"],
  ["UserRound", "Resident"],
  ["Baby", "Child friendly"],
  ["PawPrint", "Pet friendly"],
  ["Dog", "Dog friendly"],
  ["Cat", "Cat friendly"],
  ["Bird", "Nature"],
  ["Birdhouse", "Bird house"],
  ["LayoutGrid", "Layout"],
  ["Boxes", "Storage"],
  ["Construction", "Construction"],
  ["HardHat", "Building work"],
  ["Hammer", "Repairs"],
  ["Wrench", "Maintenance"],
  ["Drill", "Tools"],
  ["Paintbrush", "Renovation"],
  ["PaintRoller", "Painting"],
  ["BrickWall", "Brick wall"],
  ["Layers", "Floors"],
  ["MessageCircle", "Messaging"],
  ["Phone", "Telephone"],
  ["Mail", "Mail"],
  ["Calendar", "Availability"],
  ["Clock", "Hours"],
  ["Wallet", "Budget"],
  ["CreditCard", "Payment"],
  ["Banknote", "Cash"],
  ["ChartPie", "Investment"],
  ["ClipboardCheck", "Inspection"],
  ["FileText", "Documents"],
  ["BookOpen", "Reading"],
  ["Library", "Library"],
  ["Stethoscope", "Medical"],
  ["HeartPulse", "Health"],
  ["ShoppingBasket", "Shopping"],
  ["Package", "Delivery"],
  ["Pizza", "Food"],
  ["Utensils", "Dining"],
  ["Wine", "Wine"],
  ["Gamepad2", "Games"],
  ["Volleyball", "Sports"],
  ["Trophy", "Recreation"],
  ["Caravan", "Caravan"],
  ["Pyramid", "Pyramid"],
  ["TowerControl", "Tower"],
].filter(([name]) => Icons[name]);

const PropertyAttributes = () => {
  const dispatch = useDispatch();
  const { amenities, businessTypes, propertyTypes, listingTypes, loading } = useSelector((state) => state.propertyAttributes);

  const [activeTab, setActiveTab] = useState("propertyTypes");
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [modalMode, setModalMode] = useState("add"); // "add" or "edit"
  const [currentItem, setCurrentItem] = useState({ id: "", name: "", icon: "" });
  const [selectedFile, setSelectedFile] = useState(null);
  const [iconSearch, setIconSearch] = useState("");
  const [presetIcon, setPresetIcon] = useState("");
  const [previewUrl, setPreviewUrl] = useState("");
  useEffect(() => {
    if (!selectedFile) { setPreviewUrl(""); return; }
    const url = URL.createObjectURL(selectedFile);
    setPreviewUrl(url);
    return () => URL.revokeObjectURL(url);
  }, [selectedFile]);

  // Delete Modal State
  const [isDeleteModalOpen, setIsDeleteModalOpen] = useState(false);
  const [itemToDelete, setItemToDelete] = useState(null);
  
  const [searchInput, setSearchInput] = useState("");
  const debouncedSearch = useDebounce(searchInput, 500);

  const lastSearchRef = React.useRef({
    propertyTypes: "",
    amenities: "",
    listingTypes: "",
    businessTypes: ""
  });

  // Fetch data with search & caching logic
  useEffect(() => {
    const lastSearch = lastSearchRef.current[activeTab];
    const dataLength = 
      activeTab === "propertyTypes" ? propertyTypes.length :
      activeTab === "amenities" ? amenities.length :
      activeTab === "listingTypes" ? listingTypes.length :
      businessTypes.length;

    if (dataLength === 0 || debouncedSearch !== lastSearch) {
      lastSearchRef.current[activeTab] = debouncedSearch;
      
      if (activeTab === "propertyTypes") dispatch(getPropertyTypes({ page: 1, limit: 100, search: debouncedSearch }));
      else if (activeTab === "amenities") dispatch(getAmenities({ page: 1, limit: 100, search: debouncedSearch }));
      else if (activeTab === "listingTypes") dispatch(getListingTypes({ page: 1, limit: 100, search: debouncedSearch }));
      else if (activeTab === "businessTypes") dispatch(getBusinessTypes({ search: debouncedSearch }));
    }
  }, [activeTab, debouncedSearch, dispatch, propertyTypes.length, amenities.length, listingTypes.length, businessTypes.length]);

  const getTableData = () => {
    switch (activeTab) {
      case "propertyTypes": return propertyTypes;
      case "amenities": return amenities;
      case "listingTypes": return listingTypes;
      case "businessTypes": return businessTypes;
      default: return [];
    }
  };
  
  const currentData = getTableData();
  const { currentPage, totalPages, paginatedItems, goToPage } = usePagination(currentData, 5); // Using 5 items per page for better visibility

  // Reset search when tab changes
  useEffect(() => {
    setSearchInput("");
  }, [activeTab]);

  // Reset pagination when tab or search changes
  useEffect(() => {
    goToPage(1);
  }, [activeTab, debouncedSearch, goToPage]);

  const handleOpenModal = (mode, item = null) => {
    setModalMode(mode);
    setIconSearch("");
    setPresetIcon("");
    setSelectedFile(null);
    if (item) {
      setCurrentItem(item);
    } else {
      setCurrentItem({ id: "", name: "", icon: "" });
    }
    setIsModalOpen(true);
  };

  const handleCloseModal = () => {
    setIsModalOpen(false);
    setCurrentItem({ id: "", name: "", icon: "" });
    setSelectedFile(null);
  };

  const handleSave = async () => {
    try {
      const isEdit = modalMode === "edit";
      
      {
        const formData = new FormData();
        formData.append("name", currentItem.name);
        if (selectedFile) {
          let iconFile = selectedFile;
          // Library icons are SVG; convert to PNG so the server's image optimizer can process them.
          if (selectedFile.type === "image/svg+xml") {
            const imageUrl = URL.createObjectURL(selectedFile);
            try {
              const image = new Image();
              image.src = imageUrl;
              await image.decode();
              const canvas = document.createElement("canvas");
              canvas.width = image.naturalWidth || 256;
              canvas.height = image.naturalHeight || 256;
              const context = canvas.getContext("2d");
              if (!context) throw new Error("Could not prepare the icon image");
              context.drawImage(image, 0, 0);
              const png = await new Promise((resolve, reject) => canvas.toBlob((blob) => blob ? resolve(blob) : reject(new Error("Could not prepare the icon image")), "image/png"));
              iconFile = new File([png], `${selectedFile.name.replace(/\.svg$/i, "")}.png`, { type: "image/png" });
            } catch (error) {
              toast.error("Could not prepare this icon. Please choose another image.");
              throw error;
            } finally {
              URL.revokeObjectURL(imageUrl);
            }
          }
          formData.append("icon", iconFile);
        }

        if (activeTab === "propertyTypes") {
          isEdit ? await dispatch(updatePropertyType({ id: currentItem.id, data: formData })).unwrap() : await dispatch(createPropertyType(formData)).unwrap();
        } else if (activeTab === "amenities") {
          isEdit ? await dispatch(updateAmenity({ id: currentItem.id, data: formData })).unwrap() : await dispatch(createAmenity(formData)).unwrap();
        } else if (activeTab === "listingTypes") {
          isEdit ? await dispatch(updateListingType({ id: currentItem.id, data: formData })).unwrap() : await dispatch(createListingType(formData)).unwrap();
        } else if (activeTab === "businessTypes") {
          isEdit ? await dispatch(updateBusinessType({ id: currentItem.id, data: formData })).unwrap() : await dispatch(createBusinessType(formData)).unwrap();
        }
      }
      handleCloseModal(); // Only close on success
    } catch (error) {
      // The error is already handled by the thunk (toast notification),
      // we just catch it here to prevent the modal from closing.
      console.error("Save failed:", error);
    }
  };

  const handleDeleteClick = (id) => {
    setItemToDelete(id);
    setIsDeleteModalOpen(true);
  };

  const confirmDelete = async () => {
    if (!itemToDelete) return;
    
    try {
      if (activeTab === "propertyTypes") await dispatch(deletePropertyType(itemToDelete)).unwrap();
      if (activeTab === "amenities") await dispatch(deleteAmenity(itemToDelete)).unwrap();
      if (activeTab === "listingTypes") await dispatch(deleteListingType(itemToDelete)).unwrap();
      if (activeTab === "businessTypes") await dispatch(deleteBusinessType(itemToDelete)).unwrap();
    } finally {
      setIsDeleteModalOpen(false);
      setItemToDelete(null);
    }
  };

  const getTabTitle = () => {
    switch (activeTab) {
      case "propertyTypes": return "Property Types";
      case "amenities": return "Amenities";
      case "listingTypes": return "Listing Types";
      case "businessTypes": return "Business Types";
      default: return "";
    }
  };

  const tabs = [
    { id: "propertyTypes", label: "Property Types", icon: Home },
    { id: "amenities", label: "Amenities", icon: Star },
    { id: "listingTypes", label: "Listing Types", icon: List },
    { id: "businessTypes", label: "Business Types", icon: Briefcase },
  ];

  const getIconUrl = (iconPath) => {
    if (!iconPath) return "";
    if (iconPath.startsWith("http") || iconPath.startsWith("blob:") || iconPath.startsWith("data:")) {
      return iconPath;
    }
    
    let normalizedPath = iconPath;
    // Prevent double /uploads if the backend already includes it
    if (normalizedPath.startsWith('/uploads')) {
      normalizedPath = normalizedPath.replace('/uploads', '');
    }
    
    // Ensure we don't have double slashes
    if (!normalizedPath.startsWith('/')) {
      normalizedPath = '/' + normalizedPath;
    }

    return `${config.uploadsUrl}${normalizedPath}`;
  };

  return (
    <div className="admin-content-section -m-4 p-4 sm:p-6 min-h-[calc(100vh-4rem)] flex flex-col font-['Inter',sans-serif] bg-gray-50 space-y-6">
      <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
        <div>
          <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">
            Property Attributes
          </h1>
          <p className="text-sm text-[#64748B]">
            Manage property categories and amenities shared by rent and sale listings.
          </p>
        </div>
        <button
          onClick={() => handleOpenModal("add")}
          className="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-md font-semibold text-sm flex items-center gap-2 transition-colors"
        >
          <Plus size={16} /> Add {getTabTitle()}
        </button>
      </div>

      <div className="rounded-lg border border-blue-100 bg-blue-50 px-4 py-3 text-sm text-blue-800"><strong>Rent &amp; Sale:</strong> Listing types such as House, Apartment, Land and Commercial appear in both property flows. Seller status and sale pricing are managed on each listing.</div>

      {/* TABS & SEARCH */}
      <div className="flex flex-col md:flex-row gap-4 justify-between items-start md:items-center">
        <div className="flex w-full flex-wrap gap-1 bg-white p-1 rounded-lg shadow-sm border border-slate-200 md:w-auto">
          {tabs.map((tab) => {
            const Icon = tab.icon;
            return (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id)}
                className={`flex items-center gap-2 px-4 py-2 rounded-md text-sm font-semibold transition-all ${
                  activeTab === tab.id
                    ? "bg-blue-50 text-blue-700"
                    : "text-slate-600 hover:bg-slate-50 hover:text-slate-900"
                }`}
              >
                <Icon size={16} className="shrink-0" />
                {tab.label}
              </button>
            );
          })}
        </div>
        
        <div className="relative w-full md:w-64">
          <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
            <Search size={16} className="text-slate-400" />
          </div>
          <input
            type="text"
            placeholder={`Search ${getTabTitle().toLowerCase()}...`}
            value={searchInput}
            onChange={(e) => setSearchInput(e.target.value)}
            className="w-full pl-9 pr-4 py-2 bg-white border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 transition-all shadow-sm placeholder:text-slate-400"
          />
        </div>
      </div>

      {/* DATA TABLE */}
      <div className="bg-white rounded-lg shadow-sm border border-slate-200 overflow-hidden relative min-h-[200px]">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm leading-5 text-slate-700">
            <thead className="bg-slate-50 text-slate-600 text-sm [&_th]:font-semibold">
              <tr>
                <th className="px-6 py-4 border-b border-slate-200">S.No.</th>
                <th className="px-6 py-4 border-b border-slate-200">Name</th>
                <th className="px-6 py-4 border-b border-slate-200">Icon</th>
                <th className="px-6 py-4 border-b border-slate-200 text-right">Actions</th>
              </tr>
            </thead>
            <tbody>
              {loading && currentData.length === 0 ? (
                <TableSkeleton columns={4} rows={5} />
              ) : (
                <>
                  {paginatedItems.map((item, index) => (
                    <tr key={item.id} className="hover:bg-slate-50 border-b border-slate-100 last:border-0 transition-colors">
                      <td className="px-6 py-4 font-medium text-slate-900">{(currentPage - 1) * 5 + index + 1}</td>
                      <td className="px-6 py-4">{item.name}</td>
                      <td className="px-6 py-4">
                        {item.icon ? (
                          <div className="w-10 h-10 rounded-lg border border-slate-200 overflow-hidden bg-slate-50 flex items-center justify-center shadow-sm">
                            <img src={getIconUrl(item.icon)} alt={item.name} className="w-full h-full object-contain p-1" onError={(e) => { e.target.style.display = 'none' }} />
                          </div>
                        ) : (
                          <div className="w-10 h-10 rounded-lg border border-slate-200 bg-slate-50 flex items-center justify-center text-slate-400 text-sm font-semibold shadow-sm">-</div>
                        )}
                      </td>
                      <td className="px-6 py-4 text-right">
                        <div className="flex items-center justify-end gap-1">
                          <button
                            onClick={() => handleOpenModal("edit", item)}
                            className="inline-flex h-9 w-9 items-center justify-center rounded-lg text-slate-500 hover:bg-blue-50 hover:text-blue-600 transition-colors"
                            title="Edit"
                            aria-label={`Edit ${item.name}`}
                          >
                            <Edit2 size={18} />
                          </button>
                          <button
                            onClick={() => handleDeleteClick(item.id)}
                            className="inline-flex h-9 w-9 items-center justify-center rounded-lg text-slate-500 hover:bg-red-50 hover:text-red-600 transition-colors"
                            title="Delete"
                            aria-label={`Delete ${item.name}`}
                          >
                            <Trash2 size={18} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                  {paginatedItems.length === 0 && (
                    <tr>
                      <td colSpan={4} className="px-6 py-8 text-center text-slate-500">
                        No {getTabTitle().toLowerCase()} found.
                      </td>
                    </tr>
                  )}
                </>
              )}
            </tbody>
          </table>
        </div>
        
        {/* PAGINATION COMPONENT */}
        {totalPages > 1 && (
          <div className="border-t border-slate-200 px-6 pb-6">
            <Pagination 
              currentPage={currentPage}
              totalPages={totalPages}
              onPageChange={goToPage}
              disabled={loading}
            />
          </div>
        )}
      </div>

      {/* MODAL */}
      <Modal
        isOpen={isModalOpen}
        onClose={handleCloseModal}
        title={modalMode === "add" ? `Add ${getTabTitle()}` : `Edit ${getTabTitle()}`}
        footer={
          <div className="flex justify-end gap-3 w-full">
            <button
              onClick={handleCloseModal}
              disabled={loading}
              className="px-4 py-2 rounded-md text-sm font-semibold text-slate-700 bg-white border border-slate-300 hover:bg-slate-50 transition-colors shadow-sm disabled:opacity-50"
            >
              Cancel
            </button>
            <button
              onClick={handleSave}
              disabled={loading || !currentItem.name.trim() || (!currentItem.icon && !selectedFile)}
              className="px-4 py-2 rounded-md text-sm font-semibold text-white shadow-sm transition-colors flex items-center justify-center gap-2 bg-blue-600 hover:bg-blue-700 disabled:bg-blue-400 disabled:cursor-not-allowed disabled:hover:bg-blue-400 min-w-[80px]"
            >
              {loading && <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white"></div>}
              Save
            </button>
          </div>
        }
      >
        <div className="space-y-4 pt-2">
          <div>
            <label className="block text-sm font-semibold text-slate-700 mb-1">
              Name <span className="text-red-500">*</span>
            </label>
            <input
              type="text"
              value={currentItem.name}
              onChange={(e) => setCurrentItem({ ...currentItem, name: e.target.value })}
              placeholder={`Enter ${getTabTitle().toLowerCase()} name`}
              className="w-full px-3 py-2 border border-slate-300 rounded-md shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-500 text-sm"
            />
          </div>
          
          <div>
            <label className="block text-sm font-semibold text-slate-700 mb-1">
              Icon <span className="text-red-500">*</span>
            </label>
            <div className="mt-2 flex items-center gap-3 rounded-lg border border-slate-200 bg-slate-50 p-3">
              <div className="flex h-14 w-14 shrink-0 items-center justify-center overflow-hidden rounded-lg border border-slate-200 bg-white">
                {(currentItem.icon || selectedFile) ? <img src={selectedFile ? previewUrl : getIconUrl(currentItem.icon)} alt="Selected icon preview" className="h-full w-full object-contain p-1.5" /> : <Building size={23} className="text-slate-300" />}
              </div>
              <div className="min-w-0 flex-1"><p className="text-sm font-semibold text-slate-700">{selectedFile ? selectedFile.name : currentItem.icon ? 'Icon selected' : 'Choose an icon'}</p><p className="text-xs text-slate-500">Select an icon from the library.</p></div>
              {(currentItem.icon || selectedFile) && <button type="button" aria-label="Remove selected icon" onClick={() => { setCurrentItem((current) => ({ ...current, icon: "" })); setSelectedFile(null); setPresetIcon(""); }} className="rounded-md p-2 text-slate-400 hover:bg-white hover:text-red-600"><X size={16} /></button>}
            </div>
            <div className="mt-4">
              <p className="mb-2 text-sm font-semibold text-slate-700">Icon library</p>
              <div className="mt-3">
                <input type="search" value={iconSearch} onChange={(e) => setIconSearch(e.target.value)} placeholder="Search icons..." aria-label="Search icons" className="w-full rounded-md border border-slate-300 bg-white px-3 py-2 text-sm focus:border-blue-500 focus:outline-none focus:ring-2 focus:ring-blue-500/20" />
                <div className="mt-3 grid max-h-56 grid-cols-3 gap-2 overflow-y-auto pr-1 sm:grid-cols-5">
                  {propertyIconOptions.filter(([, label]) => label.toLowerCase().includes(iconSearch.toLowerCase().trim())).map(([name, label]) => {
                    const Icon = Icons[name];
                    const selected = presetIcon === label;
                    return <button type="button" key={label} title={label} aria-label={`Use ${label} icon`} aria-pressed={selected} onClick={() => {
                      const svg = renderToStaticMarkup(<Icon xmlns="http://www.w3.org/2000/svg" size={64} color="#000000" strokeWidth={1.7} />);
                      setSelectedFile(new File([svg], `${label.toLowerCase().replace(/[^a-z0-9]+/g, '-')}.svg`, { type: 'image/svg+xml' }));
                      setPresetIcon(label);
                    }} className={`flex min-w-0 flex-col items-center gap-1.5 rounded-lg border px-1 py-3 text-xs ${selected ? 'border-blue-600 bg-blue-50 text-blue-700' : 'border-slate-200 text-slate-600 hover:border-blue-400 hover:bg-blue-50/50'}`}><Icon size={24} color="#000000" /><span className="w-full truncate text-center">{label}</span></button>;
                  })}
                </div>
                {!propertyIconOptions.some(([, label]) => label.toLowerCase().includes(iconSearch.toLowerCase().trim())) && <p className="py-4 text-center text-xs text-slate-500">No icons found.</p>}
              </div>

            </div>
          </div>
        </div>
      </Modal>

      {/* DELETE CONFIRMATION MODAL */}
      <DeleteConfirmModal
        isOpen={isDeleteModalOpen}
        onClose={() => {
          setIsDeleteModalOpen(false);
          setItemToDelete(null);
        }}
        onConfirm={confirmDelete}
        title={`Delete ${getTabTitle()}`}
        message={`Are you sure you want to delete this ${getTabTitle().toLowerCase()}? This action cannot be undone.`}
        isLoading={loading}
      />
    </div>
  );
};

export default PropertyAttributes;

