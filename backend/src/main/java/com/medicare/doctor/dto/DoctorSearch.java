package com.medicare.doctor.dto;

import java.math.BigDecimal;

public record DoctorSearch(
        String q,
        String spec,
        BigDecimal minFee,
        BigDecimal maxFee,
        BigDecimal minRating,
        Integer minExp,
        String available,
        String sort,
        int page
) {
}