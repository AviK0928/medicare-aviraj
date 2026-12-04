package com.medicare.doctor;

import java.math.BigDecimal;

public record DoctorSettings(
        Long doctorId,
        String specialization,
        String qualifications,
        int experienceYears,
        BigDecimal consultationFee,
        String bio,
        Timings timings,
        boolean available
) {
    public static DoctorSettings from(Doctor d) {
        return new DoctorSettings(d.getId(), d.getSpecialization(), d.getQualifications(), d.getExperienceYears(),
                d.getConsultationFee(), d.getBio(), d.getTimings(), d.isAvailable());
    }
}