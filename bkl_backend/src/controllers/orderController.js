const prisma = require("../config/prisma");

// ------------------------ Helpers --------------------------
const json = (res, status, body) => res.status(status).json(body);
const fail = (res, status, code, message, details) =>
  json(res, status, { code, message, ...(details ? { details } : {}) });

// ------------------------ Controller --------------------------

// =======================================================
// [ADMIN ONLY] ส่วนของ Admin (สร้างงาน)
// =======================================================

// 1. สร้างใบงานลงในระบบ (Pool กลาง)
exports.createOrder = async (req, res) => {
  try {
    const {
      shippingNoteNumber,
      priceAmount,
      plannerName,
      truckType,
      deliveryOrders = [], 
    } = req.body;

    // Validation
    if (!shippingNoteNumber || !plannerName || !truckType) {
      return fail(res, 400, "VALIDATION_ERROR", "Missing required fields");
    }

    const existing = await prisma.shippingNote.findUnique({
      where: { shippingNoteNumber },
    });
    if (existing) {
      return fail(res, 409, "DUPLICATE_ENTRY", "Shipping Note Number already exists");
    }

    // สร้างงาน โดย default status เป็น 'PENDING' (รอคนขับมากดรับ)
    // และยังไม่ใส่ driverProfileId
    const newShippingNote = await prisma.shippingNote.create({
      data: {
        shippingNoteNumber,
        priceAmount: Number(priceAmount) || 0,
        plannerName,
        truckType,
        status: "PENDING", // สถานะเริ่มต้น คือรอรับงาน
        
        deliveryOrders: {
          create: deliveryOrders.map((order) => ({
            deliveryOrderNumber: order.deliveryOrderNumber,
            customerName: order.customerName,
            customerPhone: order.customerPhone,
            customerAddress: order.customerAddress,
            area: order.area,
            pickupContactName: order.pickupContactName,
            pickupContactPhone: order.pickupContactPhone,
            pickupAddress: order.pickupAddress,
            brand: order.brand,
            plannedReceiveAt: order.plannedReceiveAt ? new Date(order.plannedReceiveAt) : null,
            dueAt: order.dueAt ? new Date(order.dueAt) : null,
            
            models: {
              create: (order.models || []).map((model) => ({
                modelName: model.modelName,
                cubicMeters: Number(model.cubicMeters),
                quantity: Number(model.quantity),
              })),
            },
          })),
        },
      },
      include: {
        deliveryOrders: { include: { models: true } },
      },
    });

    return json(res, 201, newShippingNote);
  } catch (err) {
    console.error("CREATE_ORDER_ERROR:", err);
    return fail(res, 500, "INTERNAL_SERVER_ERROR", err.message);
  }
};

// =======================================================
// [DRIVER] ส่วนของคนขับ (เลือกงาน / ดูงาน)
// =======================================================

// 2. ดึงงานที่ "ว่าง" อยู่ (Available Jobs)
exports.getAvailableOrders = async (req, res) => {
  try {
    const { page = 1, limit = 20 } = req.query;
    const skip = (Number(page) - 1) * Number(limit);

    // หาเฉพาะงานที่ยังไม่มีคนขับ (driverProfileId is null) และสถานะ PENDING
    const where = {
      status: "PENDING",
      driverProfileId: null 
    };

    const [total, orders] = await prisma.$transaction([
      prisma.shippingNote.count({ where }),
      prisma.shippingNote.findMany({
        where,
        skip,
        take: Number(limit),
        orderBy: { createdAt: "desc" }, // งานใหม่สุดขึ้นก่อน
        include: {
          _count: { select: { deliveryOrders: true } } // ให้รู้ว่ามีกี่จุดส่ง
        },
      }),
    ]);

    return json(res, 200, {
      total,
      page: Number(page),
      totalPages: Math.ceil(total / Number(limit)),
      data: orders,
    });
  } catch (err) {
    console.error("GET_AVAILABLE_ERROR:", err);
    return fail(res, 500, "INTERNAL_SERVER_ERROR", err.message);
  }
};

// 3. คนขับกด "รับงาน" (Pick Job) **สำคัญที่สุด**
exports.pickOrder = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const result = await prisma.$transaction(async (tx) => {
      // 1. หา Driver Profile
      const driver = await tx.driverProfile.findUnique({
        where: { userId },
      });
      if (!driver) throw new Error("NOT_DRIVER");

      // 2. 🔥 เช็คงานค้าง (แก้ชื่อ Status ให้ตรง Schema)
      const activeJob = await tx.shippingNote.findFirst({
        where: {
          driverProfileId: driver.id,
          status: { 
            in: ["ACCEPTED", "SHIPPED"] // ✅ แก้ตรงนี้ (เดิมคือ ASSIGNED, IN_TRANSIT)
          },
        },
      });

      if (activeJob) throw new Error("JOB_LIMIT_REACHED");

      // 3. 🔥 แย่งงาน (Atomic Update)
      const updateResult = await tx.shippingNote.updateMany({
        where: {
          id: Number(id),
          status: "PENDING",     
          driverProfileId: null, 
        },
        data: {
          driverProfileId: driver.id,
          status: "ACCEPTED", // ✅ แก้ตรงนี้ (เดิมคือ ASSIGNED)
        },
      });

      if (updateResult.count === 0) throw new Error("JOB_TAKEN");

      return await tx.shippingNote.findUnique({ where: { id: Number(id) } });
    });

    return json(res, 200, { message: "รับงานสำเร็จ", job: result });

  } catch (err) {
    console.error("PICK_ORDER_ERROR:", err.message);

    if (err.message === "NOT_DRIVER") return fail(res, 403, "FORBIDDEN", "User is not a driver");
    if (err.message === "JOB_LIMIT_REACHED") return fail(res, 400, "JOB_LIMIT_REACHED", "มีงานค้างอยู่ ห้ามรับเพิ่ม");
    if (err.message === "JOB_TAKEN") return fail(res, 409, "JOB_TAKEN", "งานนี้ถูกรับไปแล้ว");
    
    return fail(res, 500, "INTERNAL_SERVER_ERROR", err.message);
  }
};

// 4. ดูงานปัจจุบันของฉัน (My Current Job)
exports.getMyCurrentJob = async (req, res) => {
  try {
    const userId = req.user.id;
    
    // หา Profile ก่อน
    const driver = await prisma.driverProfile.findUnique({ where: { userId } });
    if (!driver) return fail(res, 404, "DRIVER_NOT_FOUND", "Driver profile not found");

    // หางานที่สถานะยังไม่ Completed
    const currentJob = await prisma.shippingNote.findFirst({
      where: {
        driverProfileId: driver.id,
        status: { not: "COMPLETED" }, // หรือระบุ in: ['ASSIGNED', 'IN_TRANSIT']
      },
      include: {
        deliveryOrders: {
            include: { models: true }
        }
      }
    });

    if (!currentJob) {
      return json(res, 200, null); // ไม่มีงานค้าง
    }

    return json(res, 200, currentJob);
  } catch (err) {
    console.error("GET_MY_JOB_ERROR:", err);
    return fail(res, 500, "INTERNAL_SERVER_ERROR", err.message);
  }
};

// 5. ปิดงาน (Complete Job) - เพื่อให้รับงานใหม่ได้
exports.completeJob = async (req, res) => {
    try {
        const { id } = req.params; // ShippingNote ID
        const userId = req.user.id;

        const driver = await prisma.driverProfile.findUnique({ where: { userId } });
        if (!driver) return fail(res, 403, "FORBIDDEN", "Not a driver");

        // เช็กว่าเป็นงานของคนนี้จริงไหม
        const job = await prisma.shippingNote.findFirst({
            where: { id: Number(id), driverProfileId: driver.id }
        });

        if (!job) return fail(res, 404, "NOT_FOUND", "Job not found or not yours");

        // อัปเดตสถานะ
        const completed = await prisma.shippingNote.update({
            where: { id: Number(id) },
            data: { status: "COMPLETED" } // จบงาน -> ทำให้เงื่อนไข activeJob เป็น false ในครั้งหน้า
        });

        return json(res, 200, completed);
    } catch (err) {
        console.error("COMPLETE_JOB_ERROR:", err);
        return fail(res, 500, "INTERNAL_SERVER_ERROR", err.message);
    }
};

// =======================================================
// [SHARED] ดูรายละเอียดงาน
// =======================================================
exports.getOrderById = async (req, res) => {
  try {
    const { id } = req.params;
    const order = await prisma.shippingNote.findUnique({
      where: { id: Number(id) },
      include: {
        driverProfile: { include: { user: { select: { username: true } } } },
        deliveryOrders: { include: { models: true } },
      },
    });

    if (!order) return fail(res, 404, "NOT_FOUND", "Order not found");
    return json(res, 200, order);
  } catch (err) {
    return fail(res, 500, "INTERNAL_SERVER_ERROR", err.message);
  }
};