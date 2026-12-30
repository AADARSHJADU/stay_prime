# Backend handler excerpts

These are source snapshots for routes missing from the existing OpenAPI. They are not complete API contracts: validation, uploads, services and dynamic response fields can live elsewhere. Consult the route middleware and service before implementation.

## GET /api/v1/admin/activity-logs

Source: backend/src/modules/admin/controllers/activityLog.controller.js:getActivityLogs

```js
exports.getActivityLogs = asyncHandler(async (req, res) => {
  const { page, limit, search, status, role, location, sort, dateFilter, startDate, endDate } = req.query;
  const data = await activityLogService.getActivityLogs(page, limit, search, status, role, location, sort, dateFilter, startDate, endDate);
  
  return successResponse(res, data, 'Activity logs fetched successfully', 200);
})
```

## DELETE /api/v1/admin/activity-logs/:id

Source: backend/src/modules/admin/controllers/activityLog.controller.js:deleteLog

```js
exports.deleteLog = asyncHandler(async (req, res) => {
  await activityLogService.deleteLog(req.params.id);
  return successResponse(res, null, 'Activity log deleted successfully', 200);
})
```

## DELETE /api/v1/admin/activity-logs/clear-all

Source: backend/src/modules/admin/controllers/activityLog.controller.js:clearAllLogs

```js
exports.clearAllLogs = asyncHandler(async (req, res) => {
  await activityLogService.clearAllLogs();
  return successResponse(res, null, 'All activity logs deleted successfully', 200);
})
```

## GET /api/v1/admin/bookings/long-stay

Source: backend/src/modules/admin/controllers/booking.controller.js:getLongStayBookings

```js
getLongStayBookings = asyncHandler(async (req, res, next) => {
    const { search, status, page = 1, limit = 10 } = req.query;

    const result = await adminBookingRepository.getLongStayBookings({
      search,
      status,
      page: parseInt(page, 10),
      limit: parseInt(limit, 10)
    });

    return successResponse(res, result, 'Long stay bookings fetched successfully', 200);
  });
```

## POST /api/v1/admin/bookings/payments/:paymentId/disburse

Source: backend/src/modules/admin/controllers/booking.controller.js:retryLandlordPayout

```js
retryLandlordPayout = asyncHandler(async (req, res, next) => {
    const { paymentId } = req.params;
    const PaymentService = require('../../../shared/services/payment.service');
    const { ListingPayment, User } = require('../../../database');
    const { NotFoundError, BadRequestError } = require('../../../shared/exceptions');

    const payment = await ListingPayment.findOne({
      where: { id: paymentId },
      include: [{ model: User, as: 'landlord' }]
    });

    if (!payment) {
      return next(new NotFoundError('Payment record not found'));
    }

    if (payment.disbursementStatus === 'successful') {
      return next(new BadRequestError('Payout for this payment has already succeeded'));
    }

    const landlord = payment.landlord;
    if (!landlord) {
      return next(new NotFoundError('Landlord details not found for this payment'));
    }

    const landlordPayoutNumber = payment.paymentGateway === 'mtn'
      ? (landlord.verifiedMtnNumber || landlord.mobile || landlord.phone)
      : (landlord.verifiedOrangeNumber || landlord.mobile || landlord.phone);

    if (!landlordPayoutNumber) {
      return next(new BadRequestError('Landlord does not have a registered Mobile Money phone number'));
    }

    const payoutResult = await PaymentService.disburseToLandlord(
      payment.id,
      payment.amount,
      landlordPayoutNumber,
      payment.paymentGateway
    );

    await payment.reload();

    if (payment.disbursementStatus === 'successful') {
      return successResponse(res, { payment }, 'Payout disbursed to landlord successfully', 200);
    } else {
      const detailMsg = payoutResult?.message || 'Payout attempt failed. Please check Campay account balance or landlord mobile money number.';
      return res.status(400).json({
        status: 'fail',
        message: detailMsg
      });
    }
  });
```

## GET /api/v1/admin/bookings/short-stay

Source: backend/src/modules/admin/controllers/booking.controller.js:getShortStayBookings

```js
getShortStayBookings = asyncHandler(async (req, res, next) => {
    const { search, status, page = 1, limit = 10 } = req.query;

    const result = await adminBookingRepository.getShortStayBookings({
      search,
      status,
      page: parseInt(page, 10),
      limit: parseInt(limit, 10)
    });

    return successResponse(res, result, 'Short stay bookings fetched successfully', 200);
  });
```

## DELETE /api/v1/admin/contact-messages

Source: backend/src/modules/common/controllers/contact.controller.js:deleteBulkContactMessages

```js
exports.deleteBulkContactMessages = asyncHandler(async (req, res) => {
  const { ids, deleteAll } = req.body;

  if (deleteAll) {
    await ContactMessage.destroy({ where: {}, truncate: false });
    return successResponse(res, null, 'All contact messages deleted successfully');
  }

  if (!ids || !Array.isArray(ids) || ids.length === 0) {
    throw new BadRequestError('Please provide message IDs to delete');
  }

  await ContactMessage.destroy({
    where: {
      id: ids
    }
  });

  return successResponse(res, null, `${ids.length} contact messages deleted successfully`);
})
```

## DELETE /api/v1/admin/contact-messages/:id

Source: backend/src/modules/common/controllers/contact.controller.js:deleteContactMessage

```js
exports.deleteContactMessage = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const message = await ContactMessage.findByPk(id);

  if (!message) {
    throw new NotFoundError('Contact message not found');
  }

  await message.destroy();
  return successResponse(res, null, 'Contact message deleted successfully');
})
```

## GET /api/v1/admin/dashboard/stats

Source: backend/src/modules/admin/controllers/dashboard.controller.js:getStats

```js
exports.getStats = async (req, res) => {
  try {
    const { range } = req.query; // 'this_month', 'today', etc.
    const stats = await dashboardService.getDashboardStats(range || 'this_month');
    
    res.status(200).json({
      success: true,
      data: stats
    });
  } catch (error) {
    console.error('Error fetching dashboard stats:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch dashboard stats',
      error: error.message
    });
  }
}
```

## GET /api/v1/admin/faqs

Source: backend/src/modules/admin/controllers/faq.controller.js:getFaqs

```js
exports.getFaqs = asyncHandler(async (req, res) => {
  const { type, page = 1, limit = 10, category, search } = req.query;
  const faqs = await faqService.getAllFaqs(type, page, limit, category, search);
  
  return successResponse(res, faqs, 'FAQs fetched successfully', 200);
})
```

## POST /api/v1/admin/faqs

Source: backend/src/modules/admin/controllers/faq.controller.js:createFaq

```js
exports.createFaq = asyncHandler(async (req, res) => {
  const createDTO = CreateFaqDTO.fromRequest(req.body);
  const newFaq = await faqService.createFaq(createDTO);

  await recentActivityService.logActivity({
    adminId: req.user?.id,
    action: 'faq_created',
    title: 'FAQ Created',
    description: newFaq.question || 'New FAQ added',
    entityType: 'faq',
    entityId: newFaq.id,
  });

  return successResponse(res, newFaq, 'FAQ created successfully', 201);
})
```

## DELETE /api/v1/admin/faqs/:id

Source: backend/src/modules/admin/controllers/faq.controller.js:deleteFaq

```js
exports.deleteFaq = asyncHandler(async (req, res) => {
  const { id } = req.params;
  await faqService.deleteFaq(id);

  await recentActivityService.logActivity({
    adminId: req.user?.id,
    action: 'faq_deleted',
    title: 'FAQ Deleted',
    description: `FAQ #${id} deleted`,
    entityType: 'faq',
    entityId: id,
  });

  return successResponse(res, null, 'FAQ deleted successfully', 200);
})
```

## PUT /api/v1/admin/faqs/:id

Source: backend/src/modules/admin/controllers/faq.controller.js:updateFaq

```js
exports.updateFaq = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const updateDTO = UpdateFaqDTO.fromRequest(req.body);
  const updatedFaq = await faqService.updateFaq(id, updateDTO);

  await recentActivityService.logActivity({
    adminId: req.user?.id,
    action: 'faq_updated',
    title: 'FAQ Updated',
    description: updatedFaq.question || `FAQ #${id} updated`,
    entityType: 'faq',
    entityId: id,
  });

  return successResponse(res, updatedFaq, 'FAQ updated successfully', 200);
})
```

## GET /api/v1/admin/listings

Source: backend/src/modules/admin/controllers/listing.controller.js:getListings

```js
getListings = asyncHandler(async (req, res, next) => {
    const { search, status, city, propertyType, purpose, saleStatus, sellerType, visibility, listingTypeId, isFeatured, isTrending, isBoosted, amenities, stayType, furnishingStatus, sortBy, page = 1, limit = 10 } = req.query;
    for (const [name, value, options] of [['saleStatus', saleStatus, ['for_sale', 'under_offer', 'sold']], ['sellerType', sellerType, ['owner', 'agent', 'developer', 'representative']], ['visibility', visibility, ['visible', 'suspended']]]) {
      if (value && !options.includes(value)) throw new ApiError(400, `Invalid ${name}`);
    }
    if (listingTypeId && (!Number.isInteger(Number(listingTypeId)) || Number(listingTypeId) < 1)) throw new ApiError(400, 'Invalid listing category');

    let parsedAmenities = [];
    if (amenities) {
      parsedAmenities = amenities.split(',').map(id => parseInt(id, 10)).filter(id => !isNaN(id));
    }

    const result = await adminListingRepository.getAllListings({
      search,
      status,
      city,
      propertyType,
      purpose,
      saleStatus,
      sellerType,
      visibility,
      listingTypeId: listingTypeId ? Number(listingTypeId) : undefined,
      isFeatured: isFeatured === 'true',
      isTrending: isTrending === 'true',
      isBoosted: isBoosted === 'true',
      stayType,
      furnishingStatus,
      sortBy,
      amenities: parsedAmenities.length > 0 ? parsedAmenities : undefined,
      page: parseInt(page, 10),
      limit: parseInt(limit, 10)
    });

    return successResponse(res, result, 'Listings fetched successfully', 200);
  });
```

## POST /api/v1/admin/listings

Source: backend/src/modules/admin/controllers/listing.controller.js:createListing

```js
createListing = asyncHandler(async (req, res, next) => {
    const dto = CreateListingDTO.fromRequest(req);
    // Assuming admin is creating this, they will be the owner for now.
    const result = await landlordListingService.createListing(req.user.id, dto);

    // Auto-approve since it's added by admin
    if (result && result.id) {
      await adminListingRepository.changeStatus(result.id, 'approved', req.user.id);
      result.status = 'approved';
    }

    await recentActivityService.logActivity({
      adminId: req.user?.id,
      action: 'listing_created',
      title: 'Property Added by Admin',
      description: result.title,
      entityType: 'listing',
      entityId: result.id,
    });

    return successResponse(res, result, 'Listing created and approved successfully', 201);
  });
```

## DELETE /api/v1/admin/listings/:id

Source: backend/src/modules/admin/controllers/listing.controller.js:deleteListing

```js
deleteListing = asyncHandler(async (req, res, next) => {
    const { id } = req.params;
    const reason = req.body?.reason || 'Deleted by Admin';
    const listing = await adminListingRepository.deleteListing(id, reason);
    if (!listing) throw new ApiError(404, 'Listing not found');

    await recentActivityService.logActivity({
      adminId: req.user?.id,
      action: 'listing_deleted',
      title: 'Listing Deleted',
      description: listing.title || `Listing #${id}`,
      entityType: 'listing',
      entityId: id,
      metadata: { reason },
    });

    return successResponse(res, listing, 'Listing deleted successfully', 200);
  });
```

## GET /api/v1/admin/listings/:id

Source: backend/src/modules/admin/controllers/listing.controller.js:getListingDetails

```js
getListingDetails = asyncHandler(async (req, res, next) => {
    const { id } = req.params;

    const listing = await adminListingRepository.getListingById(id);

    if (!listing) {
      throw new ApiError(404, 'Listing not found');
    }

    return successResponse(res, listing, 'Listing details fetched successfully', 200);
  });
```

## PUT /api/v1/admin/listings/:id/approve

Source: backend/src/modules/admin/controllers/listing.controller.js:approveListing

```js
approveListing = asyncHandler(async (req, res, next) => {
    const { id } = req.params;
    const adminId = req.user?.id;
    const listing = await adminListingRepository.changeStatus(id, 'approved', adminId);
    if (!listing) throw new ApiError(404, 'Listing not found');

    await recentActivityService.logActivity({
      adminId,
      action: 'listing_approved',
      title: 'Listing Approved',
      description: listing.title || `Listing #${id}`,
      entityType: 'listing',
      entityId: id,
    });

    return successResponse(res, listing, 'Listing approved successfully', 200);
  });
```

## PUT /api/v1/admin/listings/:id/featured

Source: backend/src/modules/admin/controllers/listing.controller.js:toggleFeatured

```js
toggleFeatured = asyncHandler(async (req, res, next) => {
    const { id } = req.params;
    const listing = await adminListingRepository.toggleFeatured(id);
    if (!listing) throw new ApiError(404, 'Listing not found');

    await recentActivityService.logActivity({
      adminId: req.user?.id,
      action: 'property_featured',
      title: listing.isFeatured ? 'Property Marked as Featured' : 'Property Removed from Featured',
      description: listing.title || `Listing #${id}`,
      entityType: 'listing',
      entityId: id,
      metadata: { isFeatured: listing.isFeatured },
    });

    return successResponse(res, listing, `Listing ${listing.isFeatured ? 'marked as featured' : 'removed from featured'}`, 200);
  });
```

## PUT /api/v1/admin/listings/:id/reject

Source: backend/src/modules/admin/controllers/listing.controller.js:rejectListing

```js
rejectListing = asyncHandler(async (req, res, next) => {
    const { id } = req.params;
    const { reason, rejectionReason } = req.body;
    const existing = await adminListingRepository.getListingById(id);
    if (!existing) throw new ApiError(404, 'Listing not found');
    if (existing.purpose === 'sale' && !(reason || rejectionReason || '').trim()) throw new ApiError(400, 'A rejection reason is required');
    const rejectReason = reason || rejectionReason || 'Not provided';
    const adminId = req.user?.id;
    const listing = await adminListingRepository.changeStatus(id, 'rejected', adminId, rejectReason);
    if (!listing) throw new ApiError(404, 'Listing not found');

    await recentActivityService.logActivity({
      adminId,
      action: 'listing_rejected',
      title: 'Listing Rejected',
      description: listing.title || `Listing #${id}`,
      entityType: 'listing',
      entityId: id,
      metadata: { reason: rejectReason },
    });

    return successResponse(res, listing, 'Listing rejected successfully', 200);
  });
```

## GET /api/v1/admin/listings/:id/sale-documents

Source: backend/src/modules/admin/controllers/listing.controller.js:getSaleDocuments

```js
getSaleDocuments = asyncHandler(async (req, res) => {
    const listing = await adminListingRepository.getListingById(req.params.id);
    if (!listing || listing.purpose !== 'sale') throw new ApiError(404, 'Sale listing not found');
    const documents = await SaleListingDocument.findAll({ where: { listingId: listing.id }, attributes: ['id', 'originalName', 'createdAt'] });
    return successResponse(res, documents, 'Private sale documents fetched');
  });
```

## GET /api/v1/admin/listings/:id/sale-documents/:documentId

Source: backend/src/modules/admin/controllers/listing.controller.js:getSaleDocument

```js
getSaleDocument = asyncHandler(async (req, res) => {
    const listing = await adminListingRepository.getListingById(req.params.id);
    if (!listing || listing.purpose !== 'sale') throw new ApiError(404, 'Sale listing not found');
    const document = await SaleListingDocument.findOne({ where: { id: req.params.documentId, listingId: listing.id } });
    if (!document || document.filename !== path.basename(document.filename) || document.filename.includes('\\')) throw new ApiError(404, 'Document not found');
    res.set('Cache-Control', 'private, no-store');
    res.set('X-Content-Type-Options', 'nosniff');
    res.download(path.resolve(__dirname, '../../../private_uploads/sale_documents', document.filename), document.originalName);
  });
```

## PATCH /api/v1/admin/listings/:id/sale-visibility

Source: backend/src/modules/admin/controllers/listing.controller.js:setSaleVisibility

```js
setSaleVisibility = asyncHandler(async (req, res) => {
    if (typeof req.body.isActive !== 'boolean') throw new ApiError(400, 'isActive must be a boolean');
    const listing = await adminListingRepository.setSaleVisibility(req.params.id, req.body.isActive);
    if (!listing) throw new ApiError(404, 'Sale listing not found');
    await recentActivityService.logActivity({
      adminId: req.user.id,
      action: 'general',
      title: req.body.isActive ? 'Sale listing restored' : 'Sale listing suspended',
      description: listing.title || listing.listingId,
      entityType: 'listing', entityId: String(listing.id),
    });
    return successResponse(res, listing, 'Sale listing visibility updated', 200);
  });
```

## PUT /api/v1/admin/listings/:id/trending

Source: backend/src/modules/admin/controllers/listing.controller.js:toggleTrending

```js
toggleTrending = asyncHandler(async (req, res, next) => {
    const { id } = req.params;
    const listing = await adminListingRepository.toggleTrending(id);
    if (!listing) throw new ApiError(404, 'Listing not found');

    await recentActivityService.logActivity({
      adminId: req.user?.id,
      action: 'property_trending',
      title: listing.isTrending ? 'Property Marked as Trending' : 'Property Removed from Trending',
      description: listing.title || `Listing #${id}`,
      entityType: 'listing',
      entityId: id,
      metadata: { isTrending: listing.isTrending },
    });

    return successResponse(res, listing, `Listing ${listing.isTrending ? 'marked as trending' : 'removed from trending'}`, 200);
  });
```

## GET /api/v1/admin/listings/stats

Source: backend/src/modules/admin/controllers/listing.controller.js:getListingStats

```js
getListingStats = asyncHandler(async (req, res, next) => {
    const stats = await adminListingRepository.getListingStats(req.query.purpose);
    return successResponse(res, stats, 'Listing stats fetched successfully', 200);
  });
```

## GET /api/v1/admin/notifications

Source: backend/src/modules/admin/controllers/notification.controller.js:getNotifications

```js
exports.getNotifications = asyncHandler(async (req, res) => {
  const userId = req.user.id;
  const page = parseInt(req.query.page, 10) || 1;
  const limit = parseInt(req.query.limit, 10) || 50;

  const paginatedResult = await notificationService.getUserNotifications(userId, page, limit);
  
  return successResponse(res, paginatedResult, 'Notifications fetched successfully', 200);
})
```

## PUT /api/v1/admin/notifications/:id/read

Source: backend/src/modules/admin/controllers/notification.controller.js:markAsRead

```js
exports.markAsRead = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user.id;
  
  const notification = await Notification.findOne({ where: { id, userId } });
  if (!notification) {
    return errorResponse(res, 'Notification not found', 404);
  }
  
  notification.isRead = true;
  await notification.save();

  const io = getIO();
  if (io) {
    const unreadCount = await Notification.count({ where: { userId, isRead: false } });
    io.to(`user_${userId}`).emit('notification_read', { id: Number(id) });
    io.to(`user_${userId}`).emit('unread_count_update', { count: unreadCount });
  }
  
  return successResponse(res, notification, 'Notification marked as read', 200);
})
```

## DELETE /api/v1/admin/notifications/clear

Source: backend/src/modules/admin/controllers/notification.controller.js:clearAll

```js
exports.clearAll = asyncHandler(async (req, res) => {
  const userId = req.user.id;
  
  await Notification.destroy({ where: { userId } });
  
  const io = getIO();
  if (io) {
    io.to(`user_${userId}`).emit('notifications_cleared');
    io.to(`user_${userId}`).emit('unread_count_update', { count: 0 });
  }
  
  return successResponse(res, null, 'All notifications cleared', 200);
})
```

## PUT /api/v1/admin/notifications/read-all

Source: backend/src/modules/admin/controllers/notification.controller.js:markAllAsRead

```js
exports.markAllAsRead = asyncHandler(async (req, res) => {
  const userId = req.user.id;
  
  await Notification.update({ isRead: true }, { where: { userId, isRead: false } });
  
  const io = getIO();
  if (io) {
    io.to(`user_${userId}`).emit('notifications_read_all');
    io.to(`user_${userId}`).emit('unread_count_update', { count: 0 });
  }
  
  return successResponse(res, null, 'All notifications marked as read', 200);
})
```

## GET /api/v1/admin/onboardings/:id/documents/:field

Source: backend/src/modules/admin/controllers/onboarding.controller.js:getPrivateDocument

```js
exports.getPrivateDocument = asyncHandler(async (req, res) => {
  const field = req.params.field;
  if (!['governmentId', 'proofOfAddress'].includes(field)) throw new NotFoundError('Document not found');
  const onboarding = await LandlordOnboarding.findByPk(req.params.id);
  const prefix = '/uploads/documents/';
  const value = onboarding?.[field];
  if (!value?.startsWith(prefix)) throw new NotFoundError('Document not found');
  const filename = value.slice(prefix.length);
  if (!filename || filename !== path.basename(filename) || filename.includes('\\')) throw new NotFoundError('Document not found');
  res.set('Cache-Control', 'private, no-store');
  res.set('X-Content-Type-Options', 'nosniff');
  if (path.extname(filename).toLowerCase() === '.svg') res.set('Content-Disposition', 'attachment');
  res.sendFile(path.resolve(__dirname, '../../../uploads/documents', filename));
})
```

## GET /api/v1/admin/payment-config

Source: backend/src/modules/admin/controllers/paymentConfig.controller.js:getConfig

```js
exports.getConfig = async (req, res) => {
  try {
    let config = await PaymentConfig.findOne();
    if (!config) {
      config = await PaymentConfig.create({});
    }
    res.status(200).json({ success: true, data: config });
  } catch (error) {
    console.error('Error fetching payment config:', error);
    res.status(500).json({ success: false, message: 'Server error', error: error.message });
  }
}
```

## PUT /api/v1/admin/payment-config

Source: backend/src/modules/admin/controllers/paymentConfig.controller.js:updateConfig

```js
exports.updateConfig = async (req, res) => {
  try {
    const allowedFields = [
      'stripeSecretKey',
      'stripePublicKey',
      'stripeWebhookSecret',
      'mtnCollectionSubscriptionKey',
      'mtnCollectionApiUserId',
      'mtnCollectionApiSecret',
      'mtnDisbursementSubscriptionKey',
      'mtnDisbursementApiUserId',
      'mtnDisbursementApiSecret',
      'orangePayClientId',
      'orangePayClientSecret',
      'campayAppUsername',
      'campayAppPassword',
      'campayEnvironment',
    ];
    const updates = {};
    for (const field of allowedFields) {
      if (Object.prototype.hasOwnProperty.call(req.body, field)) {
        updates[field] = req.body[field];
      }
    }

    let config = await PaymentConfig.findOne();
    if (!config) {
      config = await PaymentConfig.create(updates);
    } else {
      await config.update(updates);
    }
    res.status(200).json({ success: true, message: 'Payment configuration updated successfully', data: config });
  } catch (error) {
    console.error('Error updating payment config:', error);
    res.status(500).json({ success: false, message: 'Server error', error: error.message });
  }
}
```

## POST /api/v1/admin/payment-config/verify/campay

Source: backend/src/modules/admin/controllers/paymentConfig.controller.js:verifyCampay

```js
exports.verifyCampay = async (req, res) => {
  try {
    const { username, password, environment } = req.body;
    if (!username || !password) {
      return res.status(400).json({ success: false, message: 'Campay Username and Password are required' });
    }

    const baseUrl = environment === 'production' 
      ? 'https://campay.net' 
      : 'https://demo.campay.net';

    const response = await axios.post(`${baseUrl}/api/token/`, {
      username,
      password,
    });

    if (response.data && response.data.token) {
      let config = await PaymentConfig.findOne();
      if (!config) config = await PaymentConfig.create({});
      await config.update({ 
        campayAppUsername: username, 
        campayAppPassword: password,
        campayEnvironment: environment || 'demo'
      });

      return res.status(200).json({ success: true, message: 'Campay API keys verified & saved successfully!' });
    } else {
      return res.status(400).json({ success: false, message: 'Invalid Campay credentials' });
    }
  } catch (error) {
    console.error('Campay verification error:', error?.response?.data || error.message);
    return res.status(400).json({ 
      success: false, 
      message: 'Failed to verify Campay connection. Check your Username & Password.', 
      error: error?.response?.data || error.message 
    });
  }
}
```

## POST /api/v1/admin/payment-config/verify/mtn

Source: backend/src/modules/admin/controllers/paymentConfig.controller.js:verifyMtn

```js
exports.verifyMtn = async (req, res) => {
  try {
    const { subscriptionKey, apiUserId, apiSecret, type } = req.body;
    if (!subscriptionKey || !apiUserId || !apiSecret) {
      return res.status(400).json({ success: false, message: 'All MTN credentials are required for verification' });
    }

    // Determine target URL (collection or disbursement sandbox)
    const targetUrl = type === 'disbursement' 
        ? 'https://sandbox.momodeveloper.mtn.com/disbursement/token/'
        : 'https://sandbox.momodeveloper.mtn.com/collection/token/';
    
    const authHeader = Buffer.from(`${apiUserId}:${apiSecret}`).toString('base64');

    const response = await axios.post(targetUrl, {}, {
      headers: {
        'Ocp-Apim-Subscription-Key': subscriptionKey,
        'Authorization': `Basic ${authHeader}`
      }
    });

    if (response.data && response.data.access_token) {
      // Auto-save on verification success
      let config = await PaymentConfig.findOne();
      if (!config) config = await PaymentConfig.create({});
      
      if (type === 'collection') {
        await config.update({ 
          mtnCollectionSubscriptionKey: subscriptionKey,
          mtnCollectionApiUserId: apiUserId,
          mtnCollectionApiSecret: apiSecret
        });
      } else {
        await config.update({ 
          mtnDisbursementSubscriptionKey: subscriptionKey,
          mtnDisbursementApiUserId: apiUserId,
          mtnDisbursementApiSecret: apiSecret
        });
      }

      res.status(200).json({ success: true, message: 'MTN connection verified successfully' });
    } else {
      res.status(400).json({ success: false, message: 'Invalid MTN credentials' });
    }
  } catch (error) {
    console.error('MTN verification error:', error?.response?.data || error.message);
    res.status(400).json({ success: false, message: 'Failed to verify MTN connection', error: error?.response?.data || error.message });
  }
}
```

## POST /api/v1/admin/payment-config/verify/orange-pay

Source: backend/src/modules/admin/controllers/paymentConfig.controller.js:verifyOrangePay

```js
exports.verifyOrangePay = async (req, res) => {
  try {
    const { clientId, clientSecret } = req.body;
    if (!clientId || !clientSecret) {
      return res.status(400).json({ success: false, message: 'Orange Pay credentials are required' });
    }

    const authHeader = Buffer.from(`${clientId}:${clientSecret}`).toString('base64');
    const response = await axios.post('https://api.orange.com/oauth/v3/token', 'grant_type=client_credentials', {
      headers: {
        'Authorization': `Basic ${authHeader}`,
        'Content-Type': 'application/x-www-form-urlencoded'
      }
    });

    if (response.data && response.data.access_token) {
      let config = await PaymentConfig.findOne();
      if (!config) config = await PaymentConfig.create({});
      await config.update({ orangePayClientId: clientId, orangePayClientSecret: clientSecret });

      res.status(200).json({ success: true, message: 'Orange Pay connection verified successfully' });
    } else {
      res.status(400).json({ success: false, message: 'Invalid Orange Pay credentials' });
    }
  } catch (error) {
    console.error('Orange Pay verification error:', error?.response?.data || error.message);
    res.status(400).json({ success: false, message: 'Failed to verify Orange Pay connection', error: error?.response?.data || error.message });
  }
}
```

## POST /api/v1/admin/payment-config/verify/stripe

Source: backend/src/modules/admin/controllers/paymentConfig.controller.js:verifyStripe

```js
exports.verifyStripe = async (req, res) => {
  try {
    const { stripeSecretKey, stripePublicKey } = req.body;
    if (!stripeSecretKey || !stripePublicKey) {
      return res.status(400).json({ success: false, message: 'Stripe Secret Key and Public Key are required' });
    }
    
    // Basic format validation for Stripe Public Key
    if (!stripePublicKey.startsWith('pk_test_') && !stripePublicKey.startsWith('pk_live_')) {
      return res.status(400).json({ success: false, message: 'Invalid Stripe Public Key format' });
    }

    const stripeInstance = stripe(stripeSecretKey);
    // Verify by retrieving account info or balance
    await stripeInstance.balance.retrieve();
    
    // Auto-save on verification success
    let config = await PaymentConfig.findOne();
    if (!config) config = await PaymentConfig.create({});
    await config.update({ stripeSecretKey, stripePublicKey });

    res.status(200).json({ success: true, message: 'Stripe keys verified successfully' });
  } catch (error) {
    res.status(400).json({ success: false, message: 'Invalid Stripe key or connection error', error: error.message });
  }
}
```

## GET /api/v1/admin/profile/me

Source: backend/src/modules/admin/controllers/profile.controller.js:getAdminProfile

```js
exports.getAdminProfile = asyncHandler(async (req, res) => {
  const adminId = req.user.id;
  const admin = await User.findByPk(adminId, {
    attributes: ['id', 'name', 'email', 'mobile', 'role']
  });
  
  if (!admin) {
    return errorResponse(res, 'Admin not found', 404);
  }
  
  return successResponse(res, admin, 'Admin profile fetched successfully', 200);
})
```

## PUT /api/v1/admin/profile/me

Source: backend/src/modules/admin/controllers/profile.controller.js:updateAdminProfile

```js
exports.updateAdminProfile = asyncHandler(async (req, res) => {
  const adminId = req.user.id;
  const { name, email, mobile, password } = req.body;
  
  const admin = await User.findByPk(adminId);
  
  if (!admin) {
    return errorResponse(res, 'Admin not found', 404);
  }
  
  if (name) admin.name = name;
  if (email) {
    // Check if email already taken
    const existingEmail = await User.findOne({ where: { email } });
    if (existingEmail && existingEmail.id !== admin.id) {
       return errorResponse(res, 'Email already in use', 400);
    }
    admin.email = email;
  }
  if (mobile) {
    // Check if mobile already taken
    const existingMobile = await User.findOne({ where: { mobile } });
    if (existingMobile && existingMobile.id !== admin.id) {
       return errorResponse(res, 'Mobile already in use', 400);
    }
    admin.mobile = mobile;
  }
  
  if (password) {
    admin.password = password; // The beforeUpdate hook will hash it
  }
  
  await admin.save();
  
  const updatedAdmin = await User.findByPk(adminId, {
    attributes: ['id', 'name', 'email', 'mobile', 'role']
  });
  
  return successResponse(res, updatedAdmin, 'Profile updated successfully', 200);
})
```

## DELETE /api/v1/admin/recent-activities

Source: backend/src/modules/admin/controllers/recentActivity.controller.js:clearAllActivities

```js
exports.clearAllActivities = asyncHandler(async (req, res) => {
  await recentActivityService.clearAllActivities();
  
  return successResponse(res, null, 'All recent activities cleared successfully', 200);
})
```

## GET /api/v1/admin/recent-activities

Source: backend/src/modules/admin/controllers/recentActivity.controller.js:getRecentActivities

```js
exports.getRecentActivities = asyncHandler(async (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const limit = parseInt(req.query.limit) || 10;
  
  const data = await recentActivityService.getRecentActivities(page, limit);

  return successResponse(res, data, 'Recent activities fetched successfully', 200);
})
```

## GET /api/v1/admin/social-links

Source: backend/src/modules/admin/controllers/socialLink.controller.js:getSocialLinks

```js
exports.getSocialLinks = asyncHandler(async (req, res) => {
  let socialLinks = await SocialLink.findOne();
  if (!socialLinks) {
    socialLinks = await SocialLink.create({});
  }
  return successResponse(res, socialLinks, 'Social links fetched successfully', 200);
})
```

## PUT /api/v1/admin/social-links

Source: backend/src/modules/admin/controllers/socialLink.controller.js:updateSocialLinks

```js
exports.updateSocialLinks = asyncHandler(async (req, res) => {
  const { facebookUrl, instagramUrl, twitterUrl, linkedinUrl } = req.body;

  let socialLinks = await SocialLink.findOne();
  if (!socialLinks) {
    socialLinks = await SocialLink.create({ facebookUrl, instagramUrl, twitterUrl, linkedinUrl });
  } else {
    await socialLinks.update({ facebookUrl, instagramUrl, twitterUrl, linkedinUrl });
  }

  await recentActivityService.logActivity({
    adminId: req.user?.id,
    action: 'social_links_updated',
    title: 'Social Links Updated',
    description: 'Social media links updated',
    entityType: 'social_link',
  });

  return successResponse(res, socialLinks, 'Social links updated successfully', 200);
})
```

## GET /api/v1/admin/subscriptions/stats

Source: backend/src/modules/admin/controllers/subscription.controller.js:getStats

```js
exports.getStats = asyncHandler(async (req, res) => {
  const { period } = req.query;
  const stats = await subscriptionService.getStats(period);
  return successResponse(res, stats, 'Subscription stats fetched successfully', 200);
})
```

## GET /api/v1/admin/subscriptions/transactions

Source: backend/src/modules/admin/controllers/subscription.controller.js:getAllTransactions

```js
exports.getAllTransactions = asyncHandler(async (req, res) => {
  const { status, search, page, limit, period, paymentMethod, userType } = req.query;
  const filters = { status, search, period, paymentMethod, userType };
  const transactions = await subscriptionService.getAllTransactions(filters, page, limit);
  return successResponse(res, transactions, 'Transactions fetched successfully', 200);
})
```

## GET /api/v1/admin/subscriptions/transactions/:id

Source: backend/src/modules/admin/controllers/subscription.controller.js:getTransactionById

```js
exports.getTransactionById = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const transaction = await subscriptionService.getTransactionById(id);
  return successResponse(res, transaction, 'Transaction fetched successfully', 200);
})
```

## GET /api/v1/admin/subscriptions/user-subscriptions

Source: backend/src/modules/admin/controllers/subscription.controller.js:getAllUserSubscriptions

```js
exports.getAllUserSubscriptions = asyncHandler(async (req, res) => {
  const { page, limit } = req.query;
  const subscriptions = await subscriptionService.getAllUserSubscriptions(page, limit);
  return successResponse(res, subscriptions, 'User subscriptions fetched successfully', 200);
})
```

## GET /api/v1/admin/users

Source: backend/src/modules/admin/controllers/user.controller.js:getUsers

```js
exports.getUsers = asyncHandler(async (req, res) => {
  const { page, limit, search, role, status, sort, subscription, verification, date } = req.query;
  const users = await userService.getAllUsers(page, limit, search, role, status, sort, subscription, verification, date);
  
  return successResponse(res, users, 'Users fetched successfully', 200);
})
```

## POST /api/v1/admin/users

Source: backend/src/modules/admin/controllers/user.controller.js:createUser

```js
exports.createUser = asyncHandler(async (req, res) => {
  const userData = { ...req.body };
  if (req.file) {
    userData.profilePicUrl = `/uploads/profile_pics/${req.file.filename}`;
  }
  
  // Convert boolean fields if they come as strings from FormData
  if (userData.isActive === 'true') userData.isActive = true;
  if (userData.isActive === 'false') userData.isActive = false;

  const user = await userService.createUser(userData);

  await recentActivityService.logActivity({
    adminId: req.user?.id,
    action: 'user_created',
    title: 'New User Created',
    description: `${user.name || userData.name} (${user.email || userData.email})`,
    entityType: 'user',
    entityId: user.id,
    metadata: { role: user.role || userData.role },
  });

  notificationService.notifyAdmins('New User Created', `Admin has created a new user: ${user.name || userData.name}`, 'info');
  
  return successResponse(res, user, 'User created successfully', 201);
})
```

## DELETE /api/v1/admin/users/:id

Source: backend/src/modules/admin/controllers/user.controller.js:deleteUser

```js
exports.deleteUser = asyncHandler(async (req, res) => {
  const { id } = req.params;
  await userService.deleteUser(id);

  await recentActivityService.logActivity({
    adminId: req.user?.id,
    action: 'user_deleted',
    title: 'User Deleted',
    description: `User #${id} has been deleted`,
    entityType: 'user',
    entityId: id,
  });

  notificationService.notifyAdmins('User Deleted', `User #${id} has been deleted by an admin.`, 'system');
  
  return successResponse(res, null, 'User deleted successfully', 200);
})
```

## GET /api/v1/admin/users/:id

Source: backend/src/modules/admin/controllers/user.controller.js:getUser

```js
exports.getUser = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const user = await userService.getUserById(id);
  
  return successResponse(res, user, 'User fetched successfully', 200);
})
```

## PUT /api/v1/admin/users/:id

Source: backend/src/modules/admin/controllers/user.controller.js:updateUser

```js
exports.updateUser = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userData = { ...req.body };
  
  if (req.file) {
    userData.profilePicUrl = `/uploads/profile_pics/${req.file.filename}`;
  } else if (req.body.removeProfilePic === 'true') {
    userData.profilePicUrl = null;
  }
  
  const oldUser = await userService.getUserById(id).catch(() => null);
  const user = await userService.updateUser(id, userData);

  let title = 'User Updated';
  let description = `${user.name || userData.name || 'User'} profile updated`;

  // Check if this was a specific quick-action (like toggle active or verify)
  const keys = Object.keys(req.body);
  if (keys.length === 1 && keys.includes('isActive')) {
    title = userData.isActive ? 'User Activated' : 'User Deactivated';
    description = `User #${id} has been ${userData.isActive ? 'activated' : 'deactivated'}`;
  } else if (keys.length === 1 && keys.includes('isVerified')) {
    title = 'User Verification Updated';
    description = `User #${id} verification changed to ${userData.isVerified}`;
  }

  await recentActivityService.logActivity({
    adminId: req.user?.id,
    action: 'user_updated',
    title: title,
    description: description,
    entityType: 'user',
    entityId: id,
  });

  // Send push notification if verification status changed
  if (req.body.isVerified && oldUser && oldUser.isVerifiedRaw !== user.isVerifiedRaw) {
    if (user.isVerifiedRaw === 'approved') {
      await notificationService.sendNotification(
        id,
        'Account Verified',
        'Congratulations! Your account has been verified successfully.',
        'system'
      ).catch(err => console.error('Push notification failed:', err));
    } else if (user.isVerifiedRaw === 'rejected') {
      await notificationService.sendNotification(
        id,
        'Verification Rejected',
        'Your account verification was rejected. Please contact support.',
        'system'
      ).catch(err => console.error('Push notification failed:', err));
    }
  }
  
  return successResponse(res, user, 'User updated successfully', 200);
})
```

## PUT /api/v1/admin/users/:id/reset-password

Source: backend/src/modules/admin/controllers/user.controller.js:resetPassword

```js
exports.resetPassword = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { password } = req.body;
  
  const user = await userService.resetPassword(id, password);
  if (!user) {
    return errorResponse(res, 'User not found', 404);
  }

  await recentActivityService.logActivity({
    adminId: req.user?.id,
    action: 'user_password_reset',
    title: 'Password Reset',
    description: `Password reset for User #${id}`,
    entityType: 'user',
    entityId: id,
  });
  
  return successResponse(res, null, 'Password reset successfully', 200);
})
```

## POST /api/v1/auth/logout

Source: backend/src/modules/auth/auth.controller.js:logout

```js
logout = asyncHandler(async (req, res) => {
  res.clearCookie('token', getCookieOptions(req));
  res.status(200).json({
    success: true,
    message: 'Logged out successfully'
  });
})
```

## GET /api/v1/common/favorites/ids

Source: backend/src/modules/common/controllers/favorite.controller.js:getFavoriteIds

```js
exports.getFavoriteIds = asyncHandler(async (req, res) => {
  const repository = require('../repositories/favorite.repository');
  const ids = await repository.getFavoriteListingIds(req.user.id);
  return successResponse(res, ids, 'Favorite IDs fetched successfully');
})
```

## GET /api/v1/common/notifications

Source: backend/src/modules/common/controllers/notification.controller.js:getMyNotifications

```js
getMyNotifications = asyncHandler(async (req, res) => {
    const userId = req.user.id;
    const page = req.query.page ? Number(req.query.page) : 1;
    const limit = req.query.limit ? Number(req.query.limit) : 10;
    
    const result = await notificationService.getMyNotifications(userId, page, limit);
    return successResponse(res, result, 'Notifications fetched successfully', 200);
  });
```

## DELETE /api/v1/common/notifications/:id

Source: backend/src/modules/common/controllers/notification.controller.js:deleteNotification

```js
deleteNotification = asyncHandler(async (req, res) => {
    const userId = req.user.id;
    const { id } = req.params;
    
    const result = await notificationService.deleteNotification(id, userId);
    return successResponse(res, null, result.message, 200);
  });
```

## PATCH /api/v1/common/notifications/:id/read

Source: backend/src/modules/common/controllers/notification.controller.js:markAsRead

```js
markAsRead = asyncHandler(async (req, res) => {
    const userId = req.user.id;
    const { id } = req.params;
    
    const result = await notificationService.markAsRead(id, userId);
    return successResponse(res, result, 'Notification marked as read', 200);
  });
```

## PUT /api/v1/common/notifications/:id/read

Source: backend/src/modules/common/controllers/notification.controller.js:markAsRead

```js
markAsRead = asyncHandler(async (req, res) => {
    const userId = req.user.id;
    const { id } = req.params;
    
    const result = await notificationService.markAsRead(id, userId);
    return successResponse(res, result, 'Notification marked as read', 200);
  });
```

## DELETE /api/v1/common/notifications/all

Source: backend/src/modules/common/controllers/notification.controller.js:deleteAllNotifications

```js
deleteAllNotifications = asyncHandler(async (req, res) => {
    const userId = req.user.id;
    
    const result = await notificationService.deleteAllNotifications(userId);
    return successResponse(res, null, result.message, 200);
  });
```

## PATCH /api/v1/common/notifications/read-all

Source: backend/src/modules/common/controllers/notification.controller.js:markAllAsRead

```js
markAllAsRead = asyncHandler(async (req, res) => {
    const userId = req.user.id;
    
    const result = await notificationService.markAllAsRead(userId);
    return successResponse(res, null, result.message, 200);
  });
```

## PUT /api/v1/common/notifications/read-all

Source: backend/src/modules/common/controllers/notification.controller.js:markAllAsRead

```js
markAllAsRead = asyncHandler(async (req, res) => {
    const userId = req.user.id;
    
    const result = await notificationService.markAllAsRead(userId);
    return successResponse(res, null, result.message, 200);
  });
```

## GET /api/v1/common/notifications/unread-count

Source: backend/src/modules/common/controllers/notification.controller.js:getUnreadCount

```js
getUnreadCount = asyncHandler(async (req, res) => {
    const userId = req.user.id;
    const count = await notificationService.getUnreadCount(userId);
    return successResponse(res, { count }, 'Unread count fetched successfully', 200);
  });
```

## GET /api/v1/common/subscriptions/active-boosts

Source: backend/src/modules/common/controllers/subscription.controller.js:getMyActiveBoosts

```js
exports.getMyActiveBoosts = asyncHandler(async (req, res) => {
  const userId = req.user.id;
  const boosts = await subscriptionService.getMyActiveBoosts(userId);
  return successResponse(res, boosts, 'Active property boosts fetched successfully', 200);
})
```

## POST /api/v1/common/subscriptions/create-intent

Source: backend/src/modules/common/controllers/subscription.controller.js:createPaymentIntent

```js
exports.createPaymentIntent = asyncHandler(async (req, res) => {
  requireLandlordApproval(req.user);
  const { planId, listingId } = req.body;
  const userId = req.user.id;
  const userRole = req.user.role;
  const origin = req.headers.origin || req.get('origin');

  const result = await subscriptionService.createPaymentIntent(userId, planId, userRole, origin, listingId);
  return successResponse(res, result, 'Payment session created successfully', 201);
})
```

## GET /api/v1/enquiries/:enquiryId/messages/:messageId/attachment

Source: backend/src/modules/enquiry/enquiry.controller.js:getAttachment

```js
getAttachment = asyncHandler(async (req, res) => {
  const enquiry = await Enquiry.findByPk(req.params.enquiryId);
  if (!enquiry || (enquiry.tenantId !== req.user.id && enquiry.landlordId !== req.user.id)) throw new NotFoundError('Attachment not found');
  const message = await Message.findOne({ where: { id: req.params.messageId, enquiryId: enquiry.id } });
  const prefix = '/uploads/chat_attachments/';
  if (!message?.attachmentUrl?.startsWith(prefix)) throw new NotFoundError('Attachment not found');
  const filename = message.attachmentUrl.slice(prefix.length);
  if (!filename || filename !== path.basename(filename) || filename.includes('\\')) throw new NotFoundError('Attachment not found');
  res.set('Cache-Control', 'private, no-store');
  res.set('X-Content-Type-Options', 'nosniff');
  if (path.extname(filename).toLowerCase() === '.svg') res.set('Content-Disposition', 'attachment');
  res.sendFile(path.resolve(__dirname, '../../uploads/chat_attachments', filename));
})
```

## PUT /api/v1/enquiries/:enquiryId/status

Source: backend/src/modules/enquiry/enquiry.controller.js:changeStatus

```js
changeStatus = asyncHandler(async (req, res) => {
  const { enquiryId } = req.params;
  const userId = req.user.id;
  const { status } = req.body;

  const result = await enquiryService.changeStatus(enquiryId, userId, status);

  res.status(200).json({
    success: true,
    message: 'Enquiry status updated successfully',
    data: EnquiryDTO.fromEnquiry(result),
  });
})
```

## POST /api/v1/enquiries/sale

Source: backend/src/modules/enquiry/enquiry.controller.js:openSaleConversation

```js
openSaleConversation = asyncHandler(async (req, res) => {
  const enquiry = await enquiryService.openSaleConversation(req.user.id, req.body.listingId);
  res.status(200).json({ success: true, data: { enquiryId: enquiry.id } });
})
```

## GET /api/v1/landlord/faqs

Source: backend/src/modules/landlord/controllers/faq.controller.js:getLandlordFaqs

```js
exports.getLandlordFaqs = asyncHandler(async (req, res) => {
  const { category } = req.query;
  const faqs = await faqService.getLandlordFaqs(category);
  
  // Group FAQs by category for easier frontend rendering (as per UI)
  const groupedFaqs = faqs.reduce((acc, faq) => {
    if (!acc[faq.category]) {
      acc[faq.category] = [];
    }
    acc[faq.category].push(faq);
    return acc;
  }, {});

  return successResponse(res, groupedFaqs, 'Landlord FAQs fetched successfully', 200);
})
```

## PUT /api/v1/landlord/listings/:listingId

Source: backend/src/modules/landlord/controllers/listing.controller.js:updateListing

```js
exports.updateListing = asyncHandler(async (req, res) => {
  const listingId = req.params.listingId;
  const parsed = CreateListingDTO.fromRequest(req);
  const dto = Object.fromEntries(Object.keys(req.body).filter((key) => key !== 'purpose' && Object.hasOwn(parsed, key)).map((key) => [key, parsed[key]]));
  dto.images = parsed.images;
  dto.authorityDocument = parsed.authorityDocument;
  if (req.body.retainedImageIds !== undefined) {
    try {
      dto.retainedImageIds = JSON.parse(req.body.retainedImageIds);
    } catch {
      throw new ApiError(400, 'Invalid retained image IDs');
    }
  }
  const result = await listingService.updateListing(req.user.id, listingId, dto);
  return successResponse(res, result, 'Listing updated successfully', 200);
})
```

## PUT /api/v1/landlord/listings/:listingId/archive

Source: backend/src/modules/landlord/controllers/listing.controller.js:toggleArchive

```js
exports.toggleArchive = asyncHandler(async (req, res) => {
  const listingId = req.params.listingId;
  const { isArchived } = req.body;
  const result = await listingService.toggleArchive(req.user.id, listingId, isArchived);
  return successResponse(res, result, 'Listing archive status updated successfully', 200);
})
```

## PATCH /api/v1/landlord/listings/:listingId/booked

Source: backend/src/modules/landlord/controllers/listing.controller.js:toggleBooked

```js
exports.toggleBooked = asyncHandler(async (req, res) => {
  const listingId = req.params.listingId;
  const { isBooked } = req.body;
  const result = await listingService.toggleBooked(req.user.id, listingId, isBooked);
  return successResponse(res, result, 'Listing booked status updated successfully', 200);
})
```

## PUT /api/v1/landlord/listings/:listingId/booked

Source: backend/src/modules/landlord/controllers/listing.controller.js:toggleBooked

```js
exports.toggleBooked = asyncHandler(async (req, res) => {
  const listingId = req.params.listingId;
  const { isBooked } = req.body;
  const result = await listingService.toggleBooked(req.user.id, listingId, isBooked);
  return successResponse(res, result, 'Listing booked status updated successfully', 200);
})
```

## GET /api/v1/landlord/listings/:listingId/sale-documents/:documentId

Source: backend/src/modules/landlord/controllers/listing.controller.js:getSaleDocument

```js
exports.getSaleDocument = asyncHandler(async (req, res) => {
  const path = require('path');
  const { Listing } = require('../../../database');
  const SaleListingDocument = require('../../../database/models/saleListingDocument.model');
  const { NotFoundError } = require('../../../shared/exceptions');
  const listing = await Listing.findOne({ where: { listingId: req.params.listingId, userId: req.user.id, purpose: 'sale' } });
  if (!listing) throw new NotFoundError('Listing not found');
  const document = await SaleListingDocument.findOne({ where: { id: req.params.documentId, listingId: listing.id, uploadedBy: req.user.id } });
  if (!document) throw new NotFoundError('Document not found');
  return res.download(path.resolve(__dirname, '../../../private_uploads/sale_documents', path.basename(document.filename)), document.originalName);
})
```

## PATCH /api/v1/landlord/listings/:listingId/sale-status

Source: backend/src/modules/landlord/controllers/listing.controller.js:updateSaleStatus

```js
exports.updateSaleStatus = asyncHandler(async (req, res) => {
  const result = await listingService.updateSaleStatus(req.user.id, req.params.listingId, req.body.saleStatus);
  return successResponse(res, result, 'Sale status updated successfully', 200);
})
```

## PUT /api/v1/landlord/long-stay-bookings/:bookingId/status

Source: backend/src/modules/landlord/controllers/longStayBooking.controller.js:updateBookingStatus

```js
async updateBookingStatus(req, res, next) {
    try {
      const landlordId = req.user.id;
      const { bookingId } = req.params;
      const { status } = req.body;

      const result = await longStayBookingService.updateBookingStatus(landlordId, bookingId, status);
      
      return successResponse(res, result, result.message, 200);
    } catch (error) {
      next(error);
    }
  }
```

## GET /api/v1/landlord/onboarding

Source: backend/src/modules/landlord/controllers/onboarding.controller.js:getOnboarding

```js
exports.getOnboarding = asyncHandler(async (req, res) => {
  const { LandlordOnboarding } = require('../../../database');
  const record = await LandlordOnboarding.findOne({ where: { userId: req.user.id } });
  const data = record ? record.toJSON() : null;
  if (data) { data.hasGovernmentId = !!data.governmentId; data.hasProofOfAddress = !!data.proofOfAddress; delete data.governmentId; delete data.proofOfAddress; }
  return successResponse(res, data, 'Onboarding fetched successfully');
})
```

## GET /api/v1/tenant/faqs

Source: backend/src/modules/tenant/controllers/faq.controller.js:getTenantFaqs

```js
exports.getTenantFaqs = asyncHandler(async (req, res) => {
  const { category } = req.query;
  const faqs = await faqService.getTenantFaqs(category);
  
  // Group FAQs by category for easier frontend rendering (as per UI)
  const groupedFaqs = faqs.reduce((acc, faq) => {
    if (!acc[faq.category]) {
      acc[faq.category] = [];
    }
    acc[faq.category].push(faq);
    return acc;
  }, {});

  return successResponse(res, groupedFaqs, 'Tenant FAQs fetched successfully', 200);
})
```

## PUT /api/v1/tenant/listings/reviews/:reviewId

Source: backend/src/modules/tenant/controllers/review.controller.js:updateReview

```js
exports.updateReview = asyncHandler(async (req, res) => {
  const { reviewId } = req.params;
  const userId = req.user.id;
  const data = req.body;
  const images = req.files ? req.files.map(file => '/' + file.path.replace(/\\/g, '/').replace(/^src\//, '')) : [];

  const result = await reviewService.updateReview(userId, reviewId, data, images);
  return successResponse(res, result, 'Review updated successfully', 200);
})
```

## GET /api/v1/tenant/listings/sale/filter-options

Source: backend/src/modules/tenant/controllers/listing.controller.js:getSaleFilterOptions

```js
exports.getSaleFilterOptions = asyncHandler(async (req, res) => {
  const { Listing } = require('../../../database');
  const { Op, fn, col } = require('sequelize');
  const fields = ['country', 'city', 'landUseType', 'bedrooms', 'bathrooms'];
  const options = await Promise.all(fields.map(async (field) => {
    const rows = await Listing.findAll({
      attributes: [[fn('DISTINCT', col(field)), field]],
      where: { purpose: 'sale', status: 'approved', isActive: true, isArchived: false, isBooked: false, [field]: { [Op.ne]: null } },
      order: [[col(field), 'ASC']], raw: true,
    });
    return [field, rows.map((row) => row[field]).filter((value) => value !== '')];
  }));
  return successResponse(res, Object.fromEntries(options), 'Sale filter options fetched');
})
```

## GET /api/v1/tenant/listings/sale/recent-views

Source: backend/src/modules/tenant/controllers/listing.controller.js:getRecentSaleViews

```js
exports.getRecentSaleViews = asyncHandler(async (req, res) => {
  const SaleRecentView = require('../../../database/models/saleRecentView.model');
  const views = await SaleRecentView.findAll({ where: { userId: req.user.id }, include: [{ association: 'listing', where: { purpose: 'sale', status: 'approved', isActive: true, isArchived: false }, include: [{ association: 'images', where: { isMain: true }, required: false, attributes: ['imageUrl', 'isMain'] }] }], order: [['updatedAt', 'DESC']], limit: 20 });
  return successResponse(res, views.map((view) => view.listing), 'Recent sale listings fetched');
})
```

