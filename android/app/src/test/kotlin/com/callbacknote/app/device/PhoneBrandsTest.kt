package com.callbacknote.app.device

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PhoneBrandsTest {
    @Test
    fun brandsAreRecognised() {
        assertEquals(PhoneBrand.XIAOMI, PhoneBrands.of("Xiaomi", "Redmi"))
        assertEquals(PhoneBrand.XIAOMI, PhoneBrands.of("Xiaomi", "POCO"))
        assertEquals(PhoneBrand.VIVO, PhoneBrands.of("vivo", "vivo"))
        assertEquals(PhoneBrand.VIVO, PhoneBrands.of("vivo", "iQOO"))
        assertEquals(PhoneBrand.OPPO, PhoneBrands.of("OPPO", "OPPO"))
        assertEquals(PhoneBrand.REALME, PhoneBrands.of("realme", "realme"))
        // Newer OnePlus phones report OPPO as the maker.
        assertEquals(PhoneBrand.ONEPLUS, PhoneBrands.of("OPPO", "OnePlus"))
        assertEquals(PhoneBrand.OTHER, PhoneBrands.of("Google", "google"))
        assertEquals(PhoneBrand.OTHER, PhoneBrands.of("samsung", "samsung"))
    }

    @Test
    fun everyListedBrandHasAPageToTry() {
        for (brand in PhoneBrand.entries - PhoneBrand.OTHER) {
            assertTrue(brand.name, PhoneBrands.autostartPages(brand).isNotEmpty())
        }
    }
}
