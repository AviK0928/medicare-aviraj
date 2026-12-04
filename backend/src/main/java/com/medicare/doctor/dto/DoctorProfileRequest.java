package com.medicare.doctor.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.math.BigDecimal;

public record DoctorProfileRequest(
        @NotBlank @Size(max = 60) String specialization,
        @Size(max = 200) String qualifications,
        @NotNull @Min(0) @Max(60) Integer experienceYears,
        @NotNull @DecimalMin("0.00") @Digits(integer = 8, fraction = 2) BigDecimal consultationFee,
        @Size(max = 2000) String bio,
        @NotNull @Valid TimingsRequest timings,
        @NotNull Boolean available
) {
}