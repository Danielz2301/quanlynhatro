const crypto = require("crypto");
const admin = require("firebase-admin");
require("dotenv").config();
// ===== ENV =====
const vnp_TmnCode = (process.env.VNP_TMN_CODE || "4695XKI0").trim();
const vnp_HashSecret = (
  process.env.VNP_HASH_SECRET || "JCF54MNM3FY59AAUYNWKZGCGD0I8335M"
).trim();
const vnp_Url = (
  process.env.VNP_URL || "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html"
).trim();
const vnp_ReturnUrl = (
  process.env.VNP_RETURN_URL || "http://localhost:3000/checkout/vnpay_return"
).trim();

// ===== Helpers chung =====
// encode theo application/x-www-form-urlencoded (space -> '+')
const enc = (s) => encodeURIComponent(String(s)).replace(/%20/g, "+");
// encode dùng để VERIFY Return/IPN (an toàn với dấu '+')
const encReturn = (s) =>
  encodeURIComponent(String(s).replace(/\+/g, " ")).replace(/%20/g, "+");

const buildSignData = (params) =>
  Object.keys(params)
    .sort()
    .map((k) => `${k}=${enc(params[k])}`)
    .join("&");

const buildQueryString = (params) =>
  Object.keys(params)
    .sort()
    .map((k) => `${enc(k)}=${enc(params[k])}`)
    .join("&");

const pad = (n) => (n < 10 ? "0" + n : "" + n);
const formatVNDateYYYYMMDDHHmmss = (d = new Date()) => {
  const VN_OFFSET_MIN = 7 * 60;
  const localOffsetMin = d.getTimezoneOffset();
  const diffMin = VN_OFFSET_MIN + localOffsetMin;
  const vn = new Date(d.getTime() + diffMin * 60 * 1000);
  return (
    vn.getFullYear().toString() +
    pad(vn.getMonth() + 1) +
    pad(vn.getDate()) +
    pad(vn.getHours()) +
    pad(vn.getMinutes()) +
    pad(vn.getSeconds())
  );
};

const sanitizeOrderInfo = (str = "") =>
  str
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/[đĐ]/g, (m) => (m === "đ" ? "d" : "D"))
    .replace(/[^a-zA-Z0-9\s,.:#\-_/]/g, "")
    .trim();

const getClientIp = (req) => {
  let ip = req.headers["x-forwarded-for"];
  if (ip && typeof ip === "string") ip = ip.split(",")[0].trim();
  else
    ip =
      req.connection?.remoteAddress ||
      req.socket?.remoteAddress ||
      req.connection?.socket?.remoteAddress ||
      "";
  if (ip === "::1" || ip === "::ffff:127.0.0.1") ip = "127.0.0.1";
  return ip;
};

// Tạo link thanh toán VNPay (không cần DB, chỉ nhận amount, orderId, orderInfo, roomId)
exports.createVNPayPaymentUrl = async (req, res) => {
  try {
    const { amount, orderId, orderInfo, roomId } = req.body;
    const amt = Number(amount);
    if (!Number.isFinite(amt) || amt <= 0)
      return res.status(400).json({ message: "amount không hợp lệ" });
    if (!roomId) return res.status(400).json({ message: "roomId là bắt buộc" });
    // Tạo mã giao dịch dựa trên orderId hoặc roomId
    const vnp_TxnRef = orderId
      ? String(orderId)
      : `ROOM_${roomId}_${Date.now()}`;
    const vnp_Params = {
      vnp_Version: "2.1.0",
      vnp_Command: "pay",
      vnp_TmnCode: vnp_TmnCode,
      vnp_Locale: "vn",
      vnp_CurrCode: "VND",
      vnp_TxnRef: vnp_TxnRef,
      vnp_OrderInfo: sanitizeOrderInfo(
        orderInfo || `Thanh toan phong #${roomId}`
      ),
      vnp_OrderType: "other",
      vnp_Amount: Math.round(amt) * 100,
      vnp_ReturnUrl: vnp_ReturnUrl,
      vnp_IpAddr: getClientIp(req),
      vnp_CreateDate: formatVNDateYYYYMMDDHHmmss(),
      // KHÔNG truyền vnp_BankCode để user được chọn ngân hàng trên trang VNPay
      // Nếu muốn truyền mặc định, thêm dòng sau:
      // vnp_BankCode: req.body.vnp_BankCode || undefined,
    };
    // Ký & URL
    const signData = buildSignData(vnp_Params);
    const vnp_SecureHash = crypto
      .createHmac("sha512", vnp_HashSecret)
      .update(signData, "utf-8")
      .digest("hex");
    const paymentUrl = `${vnp_Url}?${buildQueryString({
      ...vnp_Params,
      vnp_SecureHashType: "HmacSHA512",
      vnp_SecureHash,
    })}`;
    return res.json({ paymentUrl, vnp_TxnRef });
  } catch (err) {
    console.error("[VNPAY] create error:", err);
    return res.status(500).json({ message: "Lỗi tạo link thanh toán VNPay" });
  }
};

// Xử lý callback từ VNPay, cập nhật trạng thái phòng trên Firestore nếu thanh toán thành công
// exports.vnpayReturnHandler = async (req, res) => {
//   try {
//     const vnp_Params = { ...req.query };
//     console.log("[VNPay][RETURN] Callback query params:", vnp_Params);
//     const secureHash = vnp_Params["vnp_SecureHash"];
//     delete vnp_Params["vnp_SecureHash"];
//     delete vnp_Params["vnp_SecureHashType"];
//     const signData = Object.keys(vnp_Params)
//       .sort()
//       .map((k) => `${k}=${encReturn(vnp_Params[k])}`)
//       .join("&");
//     const localHash = crypto
//       .createHmac("sha512", vnp_HashSecret)
//       .update(signData, "utf-8")
//       .digest("hex");
//     if (String(secureHash).toLowerCase() !== localHash.toLowerCase()) {
//       console.warn("[VNPay][RETURN] Sai chữ ký VNPay", {
//         secureHash,
//         localHash,
//       });
//       return res.status(400).json({ message: "Sai chữ ký VNPay" });
//     }
//     const respCode = vnp_Params["vnp_ResponseCode"];
//     const transStatus = vnp_Params["vnp_TransactionStatus"];
//     const orderIdRaw = vnp_Params["vnp_TxnRef"];
//     const roomId =
//       vnp_Params["roomId"] || (orderIdRaw && orderIdRaw.split("_")[1]);
//     console.log(
//       `[VNPay][RETURN] respCode: ${respCode}, transStatus: ${transStatus}, orderIdRaw: ${orderIdRaw}, roomId: ${roomId}`
//     );
//     // Nếu thanh toán thành công thì cập nhật Firestore
//     if (respCode === "00" && transStatus === "00" && roomId) {
//       try {
//         const updateResult = await admin
//           .firestore()
//           .collection("Room")
//           .doc(roomId)
//           .update({ Status: "Paid" });
//         console.log(
//           `[VNPay][RETURN] Firestore update success for roomId: ${roomId}`,
//           updateResult
//         );
//       } catch (err) {
//         console.error("[VNPay][RETURN] Firestore update error:", err);
//         return res.status(500).json({
//           message: "Thanh toán thành công nhưng cập nhật phòng thất bại",
//         });
//       }
//       return res.json({
//         message: "Thanh toán thành công, phòng đã được cập nhật!",
//       });
//     }
//     console.warn(`[VNPay][RETURN] Thanh toán thất bại hoặc thiếu roomId`, {
//       respCode,
//       transStatus,
//       roomId,
//     });
//     return res
//       .status(400)
//       .json({ message: "Thanh toán thất bại hoặc thiếu roomId" });
//   } catch (err) {
//     console.error("[VNPay][RETURN] internal error:", err);
//     return res.status(500).json({ message: "Lỗi xử lý callback VNPay" });
//   }
// };
