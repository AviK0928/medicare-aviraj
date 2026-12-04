package com.medicare.user;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.medicare.doctor.DoctorSettings;
import com.medicare.patient.PatientProfile;

import java.time.LocalDateTime;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record AdminUserView(
        Long id,
        String name,
        String email,
        String phone,
        Role role,
        boolean active,
        LocalDateTime createdAt,
        PatientProfile patient,
        DoctorSettings doctor
) {
}