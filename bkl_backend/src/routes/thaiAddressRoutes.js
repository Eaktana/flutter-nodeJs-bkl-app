const express = require('express');
const router = express.Router();
const thaiAddressController = require('../controllers/thaiAddressController');

router.get('/provinces', thaiAddressController.getProvinces);

router.get('/districts', thaiAddressController.getDistrictsByProvince);

router.get('/subdistricts', thaiAddressController.getSubdistrictsByDistrict);

router.get('/zipcode', thaiAddressController.getZipcodeBySubdistrict);

module.exports = router;