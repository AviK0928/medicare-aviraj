package com.medicare.doctor.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.medicare.doctor.entity.Doctor;
import com.medicare.doctor.entity.Timings;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public record DoctorProfile(
        Long id,
        String name,
        String specialization,
        String qualifications,
        int experienceYears,
        BigDecimal rating,
        BigDecimal consultationFee,
        String bio,
        Timings timings,
        long reviewCount,
        @JsonFormat(pattern = "yyyy-MM-dd'T'HH:mm") LocalDateTime nextSlot
) {
    public static DoctorProfile from(Doctor d, long reviewCount, LocalDateTime nextSlot) {
        return new DoctorProfile(d.getId(), d.getUser().getName(), d.getSpecialization(), d.getQualifications(),
                d.getExperienceYears(), d.getRating(), d.getConsultationFee(), d.getBio(), d.getTimings(),
                reviewCount, nextSlot);
    }
}