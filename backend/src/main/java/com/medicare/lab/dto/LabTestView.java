package com.medicare.lab.dto;

import com.medicare.lab.entity.LabTest;

import java.math.BigDecimal;

public record LabTestView(Long id, String name, String description, BigDecimal price, int turnaroundHours) {

    public static LabTestView from(LabTest t) {
        return new LabTestView(t.getId(), t.getName(), t.getDescription(), t.getPrice(), t.getTurnaroundHours());
    }
}