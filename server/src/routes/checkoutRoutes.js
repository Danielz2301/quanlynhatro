const express = require("express");
const {
  createVNPayPaymentUrl,
  vnpayReturnHandler,
} = require("../app/controller/CheckoutController");
const router = express.Router();

router.post("/create-vnpay-payment-url", createVNPayPaymentUrl);
// router.get("/vnpay_return", vnpayReturnHandler);

module.exports = router;
