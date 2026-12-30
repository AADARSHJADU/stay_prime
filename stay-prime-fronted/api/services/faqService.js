import api from "./api";
import { API_ROUTES } from "../constants/apiRoutes";

const faqService = {
  // Get all FAQs (optionally filter by type: TENANT or LANDLORD)
  getAll: ({ type, page, limit, category, search }) => {
    return api.get(API_ROUTES.ADMIN.FAQS, {
      params: { type, page, limit, category, search },
    });
  },

  getPublicFaqs: (type = "All", category = 'All') => {
    const extractItems = (res, defaultCategory) => {
      let data = res?.data;
      if (data && data.data) data = data.data; // unwrap if nested under data.data
      if (!data) return [];

      // If array
      if (Array.isArray(data)) {
        return data.map(item => ({ ...item, category: defaultCategory }));
      }
      
      // If object
      if (typeof data === 'object') {
        const list = [];
        Object.keys(data).forEach(cat => {
          const catItems = data[cat];
          if (Array.isArray(catItems)) {
            catItems.forEach(item => list.push({ ...item, category: defaultCategory }));
          }
        });
        return list;
      }
      return [];
    };

    const isRenterOnly = type === "renter" || type === "For Renters" || type === "TENANT";
    const isLandlordOnly = type === "landlord" || type === "For Landlords" || type === "LANDLORD";

    if (isRenterOnly) {
      return api.get(API_ROUTES.TENANT.FAQS, { params: category && category !== 'All' ? { category } : {} })
        .then(res => ({ data: extractItems(res, 'renter') }));
    }
    if (isLandlordOnly) {
      return api.get(API_ROUTES.LANDLORD.FAQS, { params: category && category !== 'All' ? { category } : {} })
        .then(res => ({ data: extractItems(res, 'landlord') }));
    }

    // Fetch both if All
    const params = category && category !== 'All' ? { category } : {};
    return Promise.all([
      api.get(API_ROUTES.TENANT.FAQS, { params }),
      api.get(API_ROUTES.LANDLORD.FAQS, { params })
    ]).then(([tenantRes, landlordRes]) => {
      const tenantItems = extractItems(tenantRes, 'renter');
      const landlordItems = extractItems(landlordRes, 'landlord');
      return { data: [...tenantItems, ...landlordItems] };
    });
  },

  // Create a new FAQ
  create: (data) => {
    return api.post(API_ROUTES.ADMIN.FAQS, data);
  },

  // Update an existing FAQ
  update: (id, data) => {
    return api.put(`${API_ROUTES.ADMIN.FAQS}/${id}`, data);
  },

  // Delete an FAQ
  delete: (id) => {
    return api.delete(`${API_ROUTES.ADMIN.FAQS}/${id}`);
  },
};

export default faqService;
