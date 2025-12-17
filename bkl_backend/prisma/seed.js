require("dotenv").config();

const fs = require("fs");
const path = require("path");
const prisma = require("../src/config/prisma");

async function main() {
  const filePath = path.join(__dirname, "thai_data.json");
  const rows = JSON.parse(fs.readFileSync(filePath, "utf8"));

  console.log(`📦 Thai data rows: ${rows.length}`);

  const provinceCache = new Map();
  const districtCache = new Map();
  const subCache = new Set();

  let provinceCount = 0;
  let districtCount = 0;
  let subdistrictCount = 0;

  for (let i = 0; i < rows.length; i++) {
    const r = rows[i];

    const provinceName = String(r.province || "").trim();
    const districtName = String(r.district || "").trim();
    const subDistrictName = String(r.subdistrict || "").trim();
    const zipCode = r.zipcode == null ? "00000" : String(r.zipcode);

    if (!provinceName || !districtName || !subDistrictName) continue;

    // --- แก้ไขจุดที่ 1: Province ---
    let provinceId = provinceCache.get(provinceName);
    if (!provinceId) {
      provinceCount++;
      console.log(`🏙️  [${provinceCount}] จังหวัด: ${provinceName}`);

      const found = await prisma.province.findFirst({
        where: { name: provinceName }, // แก้จาก provinceName เป็น name
        select: { id: true },
      });

      if (found) provinceId = found.id;
      else {
        const created = await prisma.province.create({
          data: { name: provinceName }, // แก้จาก provinceName เป็น name
          select: { id: true },
        });
        provinceId = created.id;
      }

      provinceCache.set(provinceName, provinceId);
    }

    // --- แก้ไขจุดที่ 2: District ---
    const dKey = `${provinceId}|${districtName}`;
    let districtId = districtCache.get(dKey);
    if (!districtId) {
      districtCount++;

      const found = await prisma.district.findFirst({
        where: { 
            provinceId, 
            name: districtName // แก้จาก districtName เป็น name
        }, 
        select: { id: true },
      });

      if (found) districtId = found.id;
      else {
        const created = await prisma.district.create({
          data: { 
            provinceId, 
            name: districtName // แก้จาก districtName เป็น name
          },
          select: { id: true },
        });
        districtId = created.id;
      }

      districtCache.set(dKey, districtId);
    }

    // --- แก้ไขจุดที่ 3: Subdistrict ---
    const sKey = `${districtId}|${subDistrictName}`;
    if (!subCache.has(sKey)) {
      const exists = await prisma.subdistrict.findFirst({
        where: { 
            districtId, 
            name: subDistrictName // แก้จาก subDistrictName เป็น name
        },
        select: { id: true },
      });

      if (!exists) {
        await prisma.subdistrict.create({
          data: { 
            districtId, 
            name: subDistrictName, // แก้จาก subDistrictName เป็น name
            zipCode 
          },
        });
        subdistrictCount++;
      }

      subCache.add(sKey);
    }

    if ((i + 1) % 500 === 0) {
      console.log(
        `⏳ Progress: ${i + 1}/${rows.length} | จังหวัด ${provinceCount} | อำเภอ ${districtCount} | ตำบล ${subdistrictCount}`
      );
    }
  }

  console.log("=================================");
  console.log("✅ Seed completed");
  console.log(`🏙️  จังหวัดทั้งหมด: ${provinceCount}`);
  console.log(`🏘️  อำเภอทั้งหมด: ${districtCount}`);
  console.log(`🏡  ตำบลทั้งหมด: ${subdistrictCount}`);
}

main()
  .catch((e) => {
    console.error("❌ Seed failed:", e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });