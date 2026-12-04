package com.medicare.admin.dto;

import com.medicare.doctor.dto.DoctorProfileRequest;
import com.medicare.patient.dto.PatientProfileRequest;
import com.medicare.user.entity.Role;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

public record AdminCreateUserRequest(
        @NotBlank @Size(max = 100) String name,
        @NotBlank @Email @Size(max = 150) String email,
        @NotBlank @Size(min = 6, max = 72, message = "must be at least 6 characters") String password,
        @NotBlank @Pattern(regexp = "^[6-9]\\d{9}$", message = "must be a valid 10-digit mobile number") String phone,
        @NotNull Role role,
        @Valid PatientProfileRequest patient,
        @Valid DoctorProfileRequest doctor
) {
}