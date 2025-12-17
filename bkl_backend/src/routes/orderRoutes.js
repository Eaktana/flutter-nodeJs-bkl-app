const express = require("express")
const router = express.Router();

const authMiddleware = require("../middlewares/authMiddleware");
const orderController = require("../controllers/orderController");

router.use(authMiddleware);

router.post("/", orderController.createOrder);

router.get("/available", orderController.getAvailableOrders);

router.get("/my-job", orderController.getMyCurrentJob);

router.patch("/:id/pick", orderController.pickOrder);

router.patch("/:id/complete", orderController.completeJob)

router.get("/:id", orderController.getOrderById);

module.exports = router;