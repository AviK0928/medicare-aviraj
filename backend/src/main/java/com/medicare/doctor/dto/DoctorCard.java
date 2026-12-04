package com.medicare.doctor.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.medicare.doctor.entity.Doctor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public record DoctorCard(
        Long id,
        String name,
        String specialization,
        int experienceYears,
        BigDecimal rating,
        BigDecimal consultationFee,
        @JsonFormat(pattern = "yyyy-MM-dd'T'HH:mm") LocalDateTime nextSlot
) {
    public static DoctorCard from(Doctor d, LocalDateTime nextSlot) {
        return new DoctorCard(d.getId(), d.getUser().getName(), d.getSpecialization(), d.getExperienceYears(),
                d.getRating(), d.getConsultationFee(), nextSlot);
    }
}