package com.medicare.admin.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.medicare.doctor.dto.DoctorSettings;
import com.medicare.patient.dto.PatientProfile;
import com.medicare.user.entity.Role;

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