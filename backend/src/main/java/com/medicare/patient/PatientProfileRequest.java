package com.medicare.patient;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record PatientProfileRequest(
        @Min(0) @Max(130) Integer age,
        @Pattern(regexp = "Male|Female|Other", message = "must be Male, Female or Other") String gender,
        @Pattern(regexp = "(A|B|AB|O)[+-]", message = "must be a valid blood group like B+") String bloodGroup,
        @Size(max = 500) String address,
        @Size(max = 500) String allergies,
        @Pattern(regexp = "^[6-9]\\d{9}$", message = "must be a valid 10-digit mobile number") String emergencyContact
) {
}