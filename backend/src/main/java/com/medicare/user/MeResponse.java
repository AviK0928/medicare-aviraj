package com.medicare.user;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.medicare.doctor.DoctorSettings;
import com.medicare.patient.PatientProfile;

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