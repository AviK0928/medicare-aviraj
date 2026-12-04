package com.medicare.user.controller;

import com.medicare.auth.security.AuthUser;
import com.medicare.doctor.dto.DoctorProfileRequest;
import com.medicare.patient.dto.PatientProfileRequest;
import com.medicare.user.dto.ChangePasswordRequest;
import com.medicare.user.dto.MeResponse;
import com.medicare.user.dto.UpdateProfileRequest;
import com.medicare.user.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/me")
@RequiredArgsConstructor
public class MeController {

    private final UserService userService;

    @GetMapping
    public MeResponse me(@AuthenticationPrincipal AuthUser me) {
        return userService.getMe(me.id());
    }

    @PutMapping
    public MeResponse update(@AuthenticationPrincipal AuthUser me, @Valid @RequestBody UpdateProfileRequest req) {
        return userService.updateMe(me.id(), req);
    }

    @PutMapping("/patient-profile")
    @PreAuthorize("hasRole('PATIENT')")
    public MeResponse updatePatient(@AuthenticationPrincipal AuthUser me,
                                    @Valid @RequestBody PatientProfileRequest req) {
        return userService.updatePatientProfile(me.id(), req);
    }

    @PutMapping("/doctor-profile")
    @PreAuthorize("hasRole('DOCTOR')")
    public MeResponse updateDoctor(@AuthenticationPrincipal AuthUser me,
                                   @Valid @RequestBody DoctorProfileRequest req) {
        return userService.updateDoctorProfile(me.id(), req);
    }

    @PutMapping("/password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changePassword(@AuthenticationPrincipal AuthUser me, @Valid @RequestBody ChangePasswordRequest req) {
        userService.changePassword(me.id(), req);
    }
}