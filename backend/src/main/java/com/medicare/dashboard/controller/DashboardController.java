package com.medicare.dashboard.controller;

import com.medicare.auth.security.AuthUser;
import com.medicare.dashboard.dto.AdminDashboard;
import com.medicare.dashboard.dto.DoctorDashboard;
import com.medicare.dashboard.dto.PatientDashboard;
import com.medicare.dashboard.dto.PharmacistDashboard;
import com.medicare.dashboard.service.DashboardService;
import lombok.RequiredArgsConstructor;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/dashboard")
@RequiredArgsConstructor
public class DashboardController {

    private final DashboardService dashboardService;

    @GetMapping("/patient")
    @PreAuthorize("hasRole('PATIENT')")
    public PatientDashboard patient(@AuthenticationPrincipal AuthUser me) {
        return dashboardService.patient(me);
    }

    @GetMapping("/doctor")
    @PreAuthorize("hasRole('DOCTOR')")
    public DoctorDashboard doctor(@AuthenticationPrincipal AuthUser me) {
        return dashboardService.doctor(me);
    }

    @GetMapping("/pharmacist")
    @PreAuthorize("hasRole('PHARMACIST')")
    public PharmacistDashboard pharmacist() {
        return dashboardService.pharmacist();
    }

    @GetMapping("/admin")
    @PreAuthorize("hasRole('ADMIN')")
    public AdminDashboard admin() {
        return dashboardService.admin();
    }
}