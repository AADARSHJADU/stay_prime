export const API_ROUTES = {
  AUTH: {
    LOGIN: "auth/login",
    REGISTER: "auth/register",
    PROFILE: "auth/me",
    LOGOUT: "auth/logout",
    FORGOT_PASSWORD: "auth/forgot-password",
    RESEND_OTP: "auth/resend-otp",
    VERIFY_OTP: "auth/verify-otp",
    RESET_PASSWORD: "auth/reset-password",
    REQUEST_EMAIL_CHANGE: "auth/me/change-email/request",
    RESEND_EMAIL_CHANGE_OTP: "auth/me/change-email/resend",
    VERIFY_EMAIL_CHANGE: "auth/me/change-email/verify",
  },
  ADMIN: {
    PRIVACY_POLICY: "admin/privacy-policies",
    TERMS_CONDITION: "admin/terms-conditions",
    SUPPORT_CONTACT: "admin/support-contacts",
    FAQS: "admin/faqs",
    CONTACT_MESSAGES: "admin/contact-messages",
    SOCIAL_LINKS: "admin/social-links",
  },
  TENANT: {
    PRIVACY_POLICY: "tenant/privacy-policy",
    TERMS_CONDITION: "tenant/terms-conditions",
    FAQS: "tenant/faqs",
  },
  LANDLORD: {
    PRIVACY_POLICY: "landlord/privacy-policy",
    TERMS_CONDITION: "landlord/terms-conditions",
    FAQS: "landlord/faqs",
    ONBOARDING: "landlord/onboarding",
    BUSINESS_TYPES: "landlord/business-types",
  },
  COMMON: {
    SUBSCRIPTION_PLANS: "common/subscriptions/plans",
    SUPPORT_CONTACT: "common/support-contacts",
    CONTACT: "common/contact",
    SOCIAL_LINKS: "common/social-links",
  }
};  