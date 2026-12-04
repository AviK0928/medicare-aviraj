package com.medicare.patient.dto;
import com.medicare.patient.entity.Patient;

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
    public void applyTo(Patient p) {
        p.setAge(age);
        p.setGender(blankToNull(gender));
        p.setBloodGroup(blankToNull(bloodGroup));
        p.setAddress(blankToNull(address));
        p.setAllergies(blankToNull(allergies));
        p.setEmergencyContact(blankToNull(emergencyContact));
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}