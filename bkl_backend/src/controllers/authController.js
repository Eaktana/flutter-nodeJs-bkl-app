const prisma = require("../config/prisma");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

// ------------------------ helper --------------------------
const json = (res, status, body) => res.status(status).json(body);

const fail = (res, status, code, message, details) =>
  json(res, status, { code, message, ...(details ? { details } : {}) });

const signToken = (user) =>
  jwt.sign(
    {id: user.id, username: user.username, role: user.role},
    process.env.JWT_SECRET,
    {expiresIn: process.env.JWT_EXPIRES_IN ?? "7d"}
  );

const tobool = (v) => (typeof v === "boolean" ? v : String(v).toLowerCase() === "true");

const parseJsonArray = (raw) => {
  if (!raw) return [];
  try {
    const v = JSON.parse(raw);
    return Array.isArray(v) ? v : [];
  } catch {
    return [];
  }
};

const filePath = (files, field) => {
  const f = (files ?? []).find((x) => x.fieldname === field);
  return f ? f.path : null; 
};

const safeUser = (u) => ({id : u.id, username: u.username, role: u.role});

// ---------------------------- login ----------------------
exports.login = async (req, res) => {
  try {
    const username = (req.body.username ?? "").trim();
    const password = req.body.password ?? "";

    if (!username || !password) {
      return fail(res, 400, "VALIDATION_ERROR", "username/password is required");
    }

    const user = await prisma.user.findUnique({ where: { username } });
    if (!user) {
      return fail(res, 401, "INVALID_CREDENTIALS", "invalid credentials");
    }

    const ok = await bcrypt.compare(password, user.password);
    if (!ok) {
      return fail(res, 401, "INVALID_CREDENTIALS", "invalid credentials");
    }

    const token = signToken(user);
    return json(res, 200, { token, user: safeUser(user) });
  } catch (err) {
    console.error("LOGIN_ERROR:", err);
    return fail(res, 500, "INTERNAL_SERVER_ERROR", "Server error");
  }
};

// ---------------------------- register -------------------
exports.register = async (req, res) => {
  try {
    const b = req.body ?? {};

    const username = (b.username ?? "").trim();
    const password = b.password ?? "";

    if (!username || !password) 
      return fail(res, 400, "VALIDATION_ERROR", "username/password is required");
    
    if (!b.name) 
      return fail(res, 400, "VALIDATION_ERROR", "name is require");
    
    const dobRaw = b.dateOfBirth ?? null;
    const dateOfBirth = dobRaw ? new Date(dobRaw) : null;
    if (dobRaw && Number.isNaN(dateOfBirth.getTime()))
      return fail(res, 400, "VALIDATION_ERROR", "dateOfBirth is invalid");

    if (b.subdistrictId == null)
      return fail(res, 400, "VALIDATION_ERROR", "subdistrictId is required");
    
    if (!b.emergencyContactName) 
      return fail(res, 400, "VALIDATION_ERROR", "emergencyContactName is required");
    
    if (!tobool(b.acceptTerms)) 
      return fail(res, 400, "VALIDATION_ERROR", "acceptTerms must be true");

    const subId = Number(b.subdistrictId);
    if (Number.isNaN(subId))
      return fail(res, 400, "VALIDATION_ERROR", "subdistrictId must be a number");

    const exist = await prisma.user.findUnique({ where: { username } });
    if (exist) 
      return fail(res, 409, "USERNAME_EXISTS", "username already exists");

    const helpersData = parseJsonArray(b.helpers);

    const files = req.files ?? [];

    const hash = await bcrypt.hash(password, 10);

    const result = await prisma.$transaction(async (tx) => {
      const user = await tx.user.create({
        data: { username, password: hash, role: "DRIVER" },
      });

      const profile = await tx.driverProfile.create({
        data: {
          userId: user.id,

          prefix: b.prefix ?? "",
          name: b.name,
          dateOfBirth: dateOfBirth,
          phone: b.phone ?? "",
          
          addressDetail: b.addressDetail ?? "",
          addressBuilding: b.addressBuilding ?? null,
          addressStreet: b.addressStreet ?? null,

          subdistrictId: subId,

          emergencyContactPrefix: b.emergencyContactPrefix ?? "",
          emergencyContactName: b.emergencyContactName,
          emergencyContactPhone: b.emergencyContactPhone ?? "",
          emergencyContactRelation: b.emergencyContactRelation ?? "",

          acceptTerms: true,

          documents: {
            create: {
              driverLicenseImageUrl: filePath(files, "driverLicenseImage"),
              driverIdCardImageUrl:  filePath(files, "driverCardImage"),
              driverFaceImageUrl: filePath(files, "driverFaceImage"),

              vehicleRegistrationImageUrl: filePath(files, "vehicleRegistrationImage"),

              vehicleFrontImageUrl: filePath(files, "vehicleFrontImage"),
              vehicleBackImageUrl: filePath(files, "vehicleBackImage"),
              vehicleLeftImageUrl: filePath(files, "vehicleLeftImage"),
              vehicleRightImageUrl: filePath(files, "vehicleRightImage"),

              safetyVestImageUrl: filePath(files, "safetyVestImage"),
              safetyShoesImageUrl: filePath(files, "safetyShoesImage"),
              wheelChockImageUrl: filePath(files, "wheelChockImage"),
            },
          },

          helpers: {
            create: helpersData.map((h, index) => ({
              prefix: h?.prefix ?? "",
              name: h?.name ?? "",
              phone: h?.phone ?? "",
              idCardImageUrl: filePath(files, `helperIdCardImage_${index}`),
            })),
          },
        },
      });

      return { user, profile};
    });
    const token = signToken(result.user);
    return json(res, 201, {
      token,
      user: safeUser(result.user),
      driverProfileId: result.profile.id,
    });
  } catch (err) {
    console.error("REGISTER_ERROR:", err);
    if (err?.code === "P2002")
      return fail(res, 409, "CONFLICT", "uniqueconstraint faild");
    
    return fail(res, 500, "INTERNAL_SERVER_ERROR", err.message ?? "Server error");
  }
}
