module.exports = {
  vnp_TmnCode: "4695XKI0",
  vnp_HashSecret: "JCF54MNM3FY59AAUYNWKZGCGD0I8335M",
  vnp_Url: "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html",
  vnp_ReturnUrl: `${
    process.env.API_SERVER || "http://localhost:3000"
  }/vnpay_return`,
};
