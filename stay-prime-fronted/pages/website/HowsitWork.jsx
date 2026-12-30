import React from 'react'
import HeroSection from '../../components/website/HeroSection'
import bgImage from '../../assets/images/bg-b.png'
import HowItWorksSteps from '../../components/website/HowItWorksSteps'
import StatsCallToAction from '../../components/website/StatsCallToAction'
import { Search, Home, MessageCircle, ClipboardList, Key, ShieldCheck, CreditCard, FileCheck, Tag } from 'lucide-react'

const renterSteps = [
  {
    title: "Search",
    description: "Browse verified rental properties based on your location, budget and preferences",
    icon: Search,
    iconColor: "text-blue-600",
    iconBg: "bg-blue-50/70"
  },
  {
    title: "Explore",
    description: "View detailed listings, photos, amenities and connect with trusted landlords",
    icon: Home,
    iconColor: "text-green-600",
    iconBg: "bg-green-50/70"
  },
  {
    title: "Connect",
    description: "Message landlords directly ask questions and get all the information you need",
    icon: MessageCircle,
    iconColor: "text-purple-600",
    iconBg: "bg-purple-50/70"
  },
  {
    title: "Book",
    description: "Reserve your preferred property securely through our platform",
    icon: ClipboardList,
    iconColor: "text-orange-500",
    iconBg: "bg-orange-50/70"
  },
  {
    title: "Move In",
    description: "Complete the process and move into your perfect new home",
    icon: Key,
    iconColor: "text-blue-500",
    iconBg: "bg-blue-50/70"
  }
];

const landlordSteps = [
  {
    title: "List Property",
    description: "Complete landlord onboarding, wait for approval and choose a plan before adding your rental.",
    icon: Search,
    iconColor: "text-blue-600",
    iconBg: "bg-blue-50/70"
  },
  {
    title: "Get Discovered",
    description: "Add photos, pricing and property details, then submit your listing for review.",
    icon: Home,
    iconColor: "text-green-600",
    iconBg: "bg-green-50/70"
  },
  {
    title: "Connect",
    description: "Respond to enquiries from prospective tenants through messages.",
    icon: MessageCircle,
    iconColor: "text-purple-600",
    iconBg: "bg-purple-50/70"
  },
  {
    title: "Screen & Approve",
    description: "Review applications and manage bookings for your rental.",
    icon: ClipboardList,
    iconColor: "text-orange-500",
    iconBg: "bg-orange-50/70"
  },
  {
    title: "Rent & Earn",
    description: "Manage your rental and receive payouts according to the booking method.",
    icon: Key,
    iconColor: "text-blue-500",
    iconBg: "bg-blue-50/70"
  }
];

const buyerSteps = [
  { title: 'Browse Sales', description: 'Explore properties for sale and filter by location, price and property details.', icon: Search, iconColor: 'text-blue-600', iconBg: 'bg-blue-50/70' },
  { title: 'Explore Details', description: 'Review photos, asking price, property information and available amenities.', icon: Home, iconColor: 'text-green-600', iconBg: 'bg-green-50/70' },
  { title: 'Save Properties', description: 'Add properties to your favorites so you can return to them later.', icon: Tag, iconColor: 'text-purple-600', iconBg: 'bg-purple-50/70' },
  { title: 'Contact Seller', description: 'Sign in and message the seller directly to ask questions or arrange a visit.', icon: MessageCircle, iconColor: 'text-orange-500', iconBg: 'bg-orange-50/70' },
  { title: 'Complete Your Purchase', description: 'Discuss the terms and complete the sale directly with the seller.', icon: Key, iconColor: 'text-blue-500', iconBg: 'bg-blue-50/70' }
];

const sellerSteps = [
  { title: 'Join & Verify', description: 'Sign up as a landlord and submit your onboarding details for admin review.', icon: ShieldCheck, iconColor: 'text-blue-600', iconBg: 'bg-blue-50/70' },
  { title: 'Choose a Plan', description: 'After your onboarding is approved, purchase a landlord subscription plan.', icon: CreditCard, iconColor: 'text-green-600', iconBg: 'bg-green-50/70' },
  { title: 'Create a Sale Listing', description: 'Choose For Sale and add your price, photos, location and property details.', icon: ClipboardList, iconColor: 'text-purple-600', iconBg: 'bg-purple-50/70' },
  { title: 'Submit for Review', description: 'Submit the listing for admin approval; approved properties can appear to buyers.', icon: FileCheck, iconColor: 'text-orange-500', iconBg: 'bg-orange-50/70' },
  { title: 'Connect & Manage', description: 'Message interested buyers and update the sale status as your sale progresses.', icon: MessageCircle, iconColor: 'text-blue-500', iconBg: 'bg-blue-50/70' }
];

const HowsitWork = () => {
  return (
    <>
      <HeroSection 
        title={
          <>
            Renting &amp; Buying<br />
            Made Simple
          </>
        }
        subtitle="Discover how to rent, buy or list a property on StayPrime."
        bgImage={bgImage}
        hideSearchBar={true}
        overlayClassName="hidden"
        titleClassName="font-['Inter',sans-serif] text-4xl md:text-5xl lg:text-[52px] font-semibold tracking-tight text-gray-900 leading-tight mb-6"
        subtitleClassName="font-['Inter',sans-serif] text-base md:text-lg text-gray-600 leading-relaxed max-w-md"
      />

      <div className="py-8 flex flex-col gap-8 bg-white">
        <HowItWorksSteps 
          title="For Renters" 
          subtitle="Find your perfect place in just a few easy steps." 
          steps={renterSteps} 
        />
        <HowItWorksSteps 
          title="For Landlords" 
          subtitle="List your property and find great tenants with ease" 
          steps={landlordSteps} 
        />
        <HowItWorksSteps title="For Buyers" subtitle="Find a property for sale and connect with the seller." steps={buyerSteps} />
        <HowItWorksSteps title="For Sellers" subtitle="Create a sale listing and reach interested buyers." steps={sellerSteps} />
      </div>

      <div className="bg-white pb-8">
        <StatsCallToAction />
      </div>
    </>
  )
}

export default HowsitWork
