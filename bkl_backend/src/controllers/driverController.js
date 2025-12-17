const prisma = require("../config/prisma");

exports.getProfile = async (req, res) => {
  try {
    // ✅ แก้จาก req.user.body เป็น req.user.id
    // เช็กให้ชัวร์ว่า Middleware ถอด Token ออกมาใส่ req.user ไว้แล้ว
    const userId = req.user.id; 

    console.log("📥 UserID requesting profile:", userId); // Log ดูว่า ID มาไหม

    const profile = await prisma.driverProfile.findUnique({
      where: { userId: userId }, // ค้นหาด้วย userId
      include: {
        user: {
          select: {
            id: true,
            username: true,
            role: true,
          },
        },
        subdistrict: {
          include: {
            district: {
              include: {
                province: true,
              },
            },
          },
        },
        documents: true,
        helpers: true,
      },
    });

    if (!profile) {
      console.log("❌ Profile not found for UserID:", userId);
      return res.status(404).json({
        code: "PROFILE_NOT_FOUND",
        message: "Driver profile not found",
      });
    }

    // ✅ ส่ง object profile กลับไปเลย (Flutter จะได้ใช้ง่ายๆ ไม่ต้องแกะ p['profile'])
    return res.json(profile);

  } catch (err) {
    console.error("🔥 GET_DRIVER_PROFILE_ERROR:", err);
    return res.status(500).json({
      code: "INTERNAL_SERVER_ERROR",
      message: "Server error",
    });
  }
};