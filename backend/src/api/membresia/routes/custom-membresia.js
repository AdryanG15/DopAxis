module.exports = {
    routes: [
      {
        method: 'POST',
        path: '/membresias/create-from-native-payment',
        handler: 'membresia.createMembershipFromNativePayment',
      },
      {
        method: 'POST',
        path: '/membresias/verify-payment',
        handler: 'membresia.verifyPaymentStatus',
      },
      {
        method: 'POST',
        path: '/membresias/cancel',
        handler: 'membresia.cancelMembership',
      },
      {
        method: 'POST',
        path: '/membresias/renew',
        handler: 'membresia.renewMembership',
      },
      {
        method: 'GET',
        path: '/membresias/products',
        handler: 'membresia.getAvailableProducts',
      },
      {
        method: 'GET',
        path: '/membresias/user/:userId',
        handler: 'membresia.getUserMembership',
      }
    ]
  }