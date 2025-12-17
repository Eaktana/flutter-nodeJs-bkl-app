const jwt = require("jsonwebtoken");

function authMiddleware(req, res, next) {
  const authHeader = req.headers.authorization;

  // เช็กว่ามี Header และขึ้นต้นด้วย Bearer ไหม
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res.status(401).json({
      code: "UNAUTHORIZED",
      message: "No token provided",
    });
  }

  // ✅ แก้ไขตรงนี้: ย้ายวงเล็บ [1] ออกมาข้างนอก
  const token = authHeader.split(" ")[1];

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (err) {
    console.error("JWT Verify Error:", err.message); // แนะนำให้ log error ดูด้วย
    return res.status(401).json({
      code: "UNAUTHORIZED",
      message: "Invalid token",
    });
  }
}

module.exports = authMiddleware;