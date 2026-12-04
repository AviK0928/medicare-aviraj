package com.medicare.patient.dto;
import com.medicare.patient.entity.Patient;

public record PatientProfile(
        Integer age,
        String gender,
        String bloodGroup,
        String address,
        String allergies,
        String emergencyContact
) {
    public static PatientProfile from(Patient p) {
        return new PatientProfile(p.getAge(), p.getGender(), p.getBloodGroup(), p.getAddress(), p.getAllergies(),
                p.getEmergencyContact());
    }
}