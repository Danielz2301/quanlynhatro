require("dotenv").config();
const express = require("express");
const cors = require("cors");
const bodyParser = require("body-parser");

const app = express();
const PORT = process.env.PORT || 3000;

app.use(
  cors({
    origin: [
      process.env.CLIENT_ORIGIN || "http://localhost:3001",
      process.env.API_CLIENT || "http://localhost:3001",
    ],
    credentials: true,
  })
);
app.use(express.json());
app.use(bodyParser.json());

const checkoutRoutes = require("./src/routes/checkoutRoutes");

//payment
app.use("/checkout", checkoutRoutes);

app.listen(PORT, () => {
  console.log(
    `🚀 Server đang chạy tại ${
      process.env.API_SERVER || `http://localhost:${PORT}`
    } hẹ hẹ`
  );
});
