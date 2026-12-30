import React from 'react';
import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { Wallet, ShieldCheck, Star, Crown, Building2 } from 'lucide-react';
import listingService from '../../api/services/listingService';
import { ROUTES } from '../../routes/routeConstants';

/* ── Budget tiers definition ── */
const BUDGET_TIERS = [
  {
    id: 'under-1000',
    title: 'Under $1,000',
    minPrice: null,
    maxPrice: 1000,
    icon: Wallet,
    iconColor: 'text-green-600',
    bgColor: 'bg-green-50/70',
  },
  {
    id: '1000-2000',
    title: '$1,000 - $2,000',
    minPrice: 1000,
    maxPrice: 2000,
    icon: ShieldCheck,
    iconColor: 'text-blue-600',
    bgColor: 'bg-blue-50/70',
  },
  {
    id: '2000-3000',
    title: '$2,000 - $3,000',
    minPrice: 2000,
    maxPrice: 3000,
    icon: Star,
    iconColor: 'text-yellow-600',
    bgColor: 'bg-yellow-50/70',
  },
  {
    id: 'above-3000',
    title: '$3,000+',
    minPrice: 3000,
    maxPrice: null,
    icon: Crown,
    iconColor: 'text-purple-600',
    bgColor: 'bg-purple-50/70',
  },
];

/* ── Data Hook for Budget Tiers Count ── */
const useBudgetTierCounts = () =>
  useQuery({
    queryKey: ['budgetTierCounts'],
    queryFn: async () => {
      const counts = await Promise.all(
        BUDGET_TIERS.map(async (tier) => {
          try {
            const params = { limit: 1 };
            if (tier.minPrice !== null) params.minPrice = tier.minPrice;
            if (tier.maxPrice !== null) params.maxPrice = tier.maxPrice;

            const res = await listingService.getListings(params);
            const total =
              res?.data?.totalItems ||
              res?.data?.pagination?.totalItems ||
              res?.data?.total ||
              (Array.isArray(res?.data?.items) ? res.data.items.length : 0);

            return { id: tier.id, count: total };
          } catch (err) {
            return { id: tier.id, count: 0 };
          }
        })
      );

      return counts.reduce((acc, curr) => {
        acc[curr.id] = curr.count;
        return acc;
      }, {});
    },
    staleTime: 5 * 60 * 1000,
  });

/* ── Skeleton loader ── */
const SkeletonCard = () => (
  <div className="flex items-center p-5 rounded-2xl bg-gray-100 animate-pulse">
    <div className="w-7 h-7 rounded-full bg-gray-200 mr-4 shrink-0" />
    <div className="flex-1">
      <div className="h-4 w-28 bg-gray-200 rounded mb-2" />
      <div className="h-3 w-16 bg-gray-200 rounded" />
    </div>
  </div>
);

const BrowseByBudget = () => {
  const { data: countsMap = {}, isLoading } = useBudgetTierCounts();
  const totalProperties = Object.values(countsMap).reduce((acc, curr) => acc + (curr || 0), 0);

  return (
    <section className="w-full py-10 px-6 lg:px-16 mx-auto font-sans">
      <h2 className="text-2xl font-bold text-gray-900 mb-6">Browse by Budget</h2>

      {!isLoading && totalProperties === 0 ? (
        <div className="w-full py-12 px-6 rounded-2xl bg-gray-50/80 border border-gray-100 flex flex-col items-center justify-center text-center space-y-2">
          <Building2 className="w-10 h-10 text-gray-300 mb-1" />
          <h3 className="text-base font-extrabold text-gray-800">No Properties Found</h3>
          <p className="text-xs font-semibold text-gray-500 max-w-sm">
            There are currently no properties available under these budget tiers. Check back later!
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
          {isLoading
            ? Array.from({ length: 4 }).map((_, i) => <SkeletonCard key={i} />)
            : BUDGET_TIERS.map((tier) => {
                const Icon = tier.icon;
                const count = countsMap[tier.id] || 0;
                const countLabel = `${count} ${count === 1 ? 'Property' : 'Properties'}`;

                // Construct filter URL for Category Detail page
                const queryParams = new URLSearchParams();
                if (tier.minPrice !== null) queryParams.set('minPrice', tier.minPrice);
                if (tier.maxPrice !== null) queryParams.set('maxPrice', tier.maxPrice);

                return (
                  <Link
                    key={tier.id}
                    to={`/category/all?${queryParams.toString()}`}
                    onClick={() => window.scrollTo(0, 0)}
                    className={`flex items-center p-5 rounded-2xl cursor-pointer transition-all duration-200 hover:-translate-y-1 hover:shadow-md ${tier.bgColor}`}
                  >
                    <div className="mr-4 shrink-0">
                      <Icon size={28} className={tier.iconColor} strokeWidth={2.5} />
                    </div>
                    <div>
                      <h3 className="font-bold text-gray-900 text-[15px]">{tier.title}</h3>
                      <p className="text-xs text-gray-600 mt-1">{countLabel}</p>
                    </div>
                  </Link>
                );
              })}
        </div>
      )}
    </section>
  );
};

export default BrowseByBudget;

