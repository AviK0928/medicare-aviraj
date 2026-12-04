package com.medicare.user.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.medicare.doctor.dto.DoctorSettings;
import com.medicare.patient.dto.PatientProfile;
import com.medicare.user.entity.Role;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record MeResponse(
        Long id,
        String name,
        String email,
        String phone,
        Role role,
        PatientProfile patient,
        DoctorSettings doctor
) {
}