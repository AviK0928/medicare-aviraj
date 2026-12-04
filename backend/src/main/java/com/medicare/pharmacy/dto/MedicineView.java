package com.medicare.pharmacy.dto;

import com.medicare.pharmacy.entity.Medicine;
import com.medicare.pharmacy.service.MedicineService;

import java.math.BigDecimal;
import java.time.LocalDate;

public record MedicineView(
        Long id,
        String name,
        String category,
        String description,
        BigDecimal price,
        int stock,
        LocalDate expiryDate,
        boolean lowStock,
        boolean outOfStock,
        boolean expired
) {
    public static MedicineView from(Medicine m, LocalDate today) {
        return new MedicineView(m.getId(), m.getName(), m.getCategory(), m.getDescription(), m.getPrice(),
                m.getStock(), m.getExpiryDate(),
                m.getStock() < MedicineService.LOW_STOCK_THRESHOLD,
                m.getStock() == 0,
                m.getExpiryDate().isBefore(today));
    }
}