class AppAPI {
  // Base URL - Sử dụng IP để mobile app có thể kết nối từ thiết bị thật
  static const baseUrl = "http://192.168.1.8:3000";

  // Profile User (current logged in user)
  static const profileUser = '$baseUrl/profileUser';

  // Checkout
  static const checkout = '$baseUrl/checkout';
  static const checkoutGetCustomer = '$baseUrl/checkout/getcustomer';

  // VNPay Payment - Mobile
  static const createVNPayPaymentUrlMobile =
      '$baseUrl/checkout/create-vnpay-payment-url';
  static String updatePaymentStatus(int orderId) =>
      '$baseUrl/checkout/mobile/update-payment-status/$orderId';
}
