package com.medicare.admin.dto;

import com.medicare.doctor.dto.DoctorProfileRequest;
import com.medicare.patient.dto.PatientProfileRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record AdminUpdateUserRequest(
        @NotBlank @Size(max = 100) String name,
        @NotBlank @Pattern(regexp = "^[6-9]\\d{9}$", message = "must be a valid 10-digit mobile number") String phone,
        @Valid PatientProfileRequest patient,
        @Valid DoctorProfileRequest doctor
) {
}