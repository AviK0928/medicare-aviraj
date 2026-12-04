package com.medicare.user.service;

import com.medicare.common.ApiException;
import com.medicare.doctor.dto.DoctorProfileRequest;
import com.medicare.doctor.dto.DoctorSettings;
import com.medicare.doctor.entity.Doctor;
import com.medicare.doctor.repository.DoctorRepository;
import com.medicare.doctor.service.DoctorService;
import com.medicare.patient.dto.PatientProfile;
import com.medicare.patient.dto.PatientProfileRequest;
import com.medicare.patient.entity.Patient;
import com.medicare.patient.repository.PatientRepository;
import com.medicare.user.dto.ChangePasswordRequest;
import com.medicare.user.dto.MeResponse;
import com.medicare.user.dto.UpdateProfileRequest;
import com.medicare.user.entity.Role;
import com.medicare.user.entity.User;
import com.medicare.user.repository.UserRepository;
import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final PatientRepository patientRepository;
    private final DoctorRepository doctorRepository;
    private final DoctorService doctorService;
    private final PasswordEncoder passwordEncoder;

    @Transactional(readOnly = true)
    public MeResponse getMe(Long userId) {
        return toMe(find(userId));
    }

    @Transactional
    public MeResponse updateMe(Long userId, UpdateProfileRequest req) {
        User user = find(userId);
        user.setName(req.name().trim());
        user.setPhone(req.phone());
        return toMe(user);
    }

    @Transactional
    public MeResponse updatePatientProfile(Long userId, PatientProfileRequest req) {
        Patient p = patientRepository.findByUserId(userId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient profile not found"));
        req.applyTo(p);
        return toMe(p.getUser());
    }

    @Transactional
    public MeResponse updateDoctorProfile(Long userId, DoctorProfileRequest req) {
        Doctor d = doctorRepository.findByUserId(userId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Doctor profile not found"));
        doctorService.applyProfile(d, req);
        return toMe(d.getUser());
    }

    @Transactional
    public void changePassword(Long userId, ChangePasswordRequest req) {
        User user = find(userId);
        if (!passwordEncoder.matches(req.currentPassword(), user.getPasswordHash())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Current password is incorrect");
        }
        if (req.currentPassword().equals(req.newPassword())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "New password must be different from the current one");
        }
        user.setPasswordHash(passwordEncoder.encode(req.newPassword()));
    }

    MeResponse toMe(User user) {
        PatientProfile patient = user.getRole() == Role.PATIENT
                ? patientRepository.findByUserId(user.getId()).map(PatientProfile::from).orElse(null)
                : null;
        DoctorSettings doctor = user.getRole() == Role.DOCTOR
                ? doctorRepository.findByUserId(user.getId()).map(DoctorSettings::from).orElse(null)
                : null;
        return new MeResponse(user.getId(), user.getName(), user.getEmail(), user.getPhone(), user.getRole(),
                patient, doctor);
    }

    private User find(Long userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "User not found"));
    }

    private String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}