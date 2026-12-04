package com.medicare.order.dto;

import com.medicare.order.entity.MedicineOrder;
import com.medicare.order.entity.OrderStatus;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record OrderView(
        Long id,
        OrderStatus status,
        BigDecimal totalAmount,
        LocalDateTime createdAt,
        Long prescriptionId,
        Long patientId,
        String patientName,
        List<Line> items
) {
    public record Line(Long medicineId, String medicineName, int qty, BigDecimal price, BigDecimal lineTotal) {
    }

    public static OrderView from(MedicineOrder o) {
        List<Line> lines = o.getItems().stream()
                .map(i -> new Line(i.getMedicine().getId(), i.getMedicine().getName(), i.getQty(), i.getPrice(),
                        i.getPrice().multiply(BigDecimal.valueOf(i.getQty()))))
                .toList();
        return new OrderView(o.getId(), o.getStatus(), o.getTotalAmount(), o.getCreatedAt(),
                o.getPrescription() == null ? null : o.getPrescription().getId(),
                o.getPatient().getId(), o.getPatient().getUser().getName(), lines);
    }
}