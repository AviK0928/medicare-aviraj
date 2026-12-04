package com.medicare.doctor.dto;
import com.medicare.doctor.entity.Review;

import java.time.LocalDateTime;

public record ReviewView(Long id, String patientName, int rating, String comment, LocalDateTime createdAt) {

    public static ReviewView from(Review r) {
        return new ReviewView(r.getId(), r.getPatient().getUser().getName(), r.getRating(), r.getComment(),
                r.getCreatedAt());
    }
}