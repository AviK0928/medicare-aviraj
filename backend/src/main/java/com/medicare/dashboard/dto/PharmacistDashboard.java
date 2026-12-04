package com.medicare.dashboard.dto;

import com.medicare.pharmacy.dto.MedicineView;

import java.math.BigDecimal;
import java.util.List;

public record PharmacistDashboard(
        long lowStock,
        long outOfStock,
        long expired,
        long pendingOrders,
        long ordersToday,
        BigDecimal revenueThisMonth,
        List<MedicineView> lowStockMedicines
) {
}