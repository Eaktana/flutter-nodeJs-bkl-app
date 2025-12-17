const prisma = require("../config/prisma");

exports.getProvinces = async (req, res) => {
  try {
    const provinces = await prisma.province.findMany({
      // แก้ provinceName -> name
      select: { id: true, name: true },
      orderBy: { name: "asc" },
    });
    return res.json(provinces);
  } catch (err) {
    console.error("getProvinces error:", err);
    return res.status(500).json({ message: "Failed to load provinces" });
  }
};

exports.getDistrictsByProvince = async (req, res) => {
  try {
    const provinceId = Number(req.query.provinceId);
    if (!provinceId || Number.isNaN(provinceId)) {
      return res.status(400).json({ message: "provinceId is required (number)" });
    }

    const provinceExists = await prisma.province.findUnique({
      where: { id: provinceId },
      select: { id: true },
    });
    if (!provinceExists) {
      return res.status(404).json({ message: "Province not found" });
    }

    const districts = await prisma.district.findMany({
      where: { provinceId },
      // แก้ districtName -> name
      select: { id: true, name: true, provinceId: true },
      orderBy: { name: "asc" },
    });

    return res.json(districts);
  } catch (err) {
    console.error("getDistrictsByProvince error:", err);
    return res.status(500).json({ message: "Failed to load districts" });
  }
};

exports.getSubdistrictsByDistrict = async (req, res) => {
  try {
    const districtId = Number(req.query.districtId);
    if (!districtId || Number.isNaN(districtId)) {
      return res.status(400).json({ message: "districtId is required (number)" });
    }

    const districtExists = await prisma.district.findUnique({
      where: { id: districtId },
      select: { id: true },
    });
    if (!districtExists) {
      return res.status(404).json({ message: "District not found" });
    }

    const subdistricts = await prisma.subdistrict.findMany({
      where: { districtId },
      // แก้ subDistrictName -> name
      select: { id: true, name: true, zipCode: true, districtId: true },
      orderBy: { name: "asc" },
    });

    return res.json(subdistricts);
  } catch (err) {
    console.error("getSubdistrictsByDistrict error:", err);
    return res.status(500).json({ message: "Failed to load subdistricts" });
  }
};

exports.getZipcodeBySubdistrict = async (req, res) => {
  try {
    const subDistrictId = Number(req.query.subDistrictId);
    if (!subDistrictId || Number.isNaN(subDistrictId)) {
      return res.status(400).json({ message: "subDistrictId is required (number)" });
    }

    const sub = await prisma.subdistrict.findUnique({
      where: { id: subDistrictId },
      select: { id: true, zipCode: true },
    });

    if (!sub) return res.status(404).json({ message: "Subdistrict not found" });

    return res.json(sub);
  } catch (err) {
    console.error("getZipcodeBySubdistrict error:", err);
    return res.status(500).json({ message: "Failed to load zipcode" });
  }
};