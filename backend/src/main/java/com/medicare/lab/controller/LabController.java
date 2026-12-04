package com.medicare.lab.controller;

import com.medicare.auth.security.AuthUser;
import com.medicare.common.PageResponse;
import com.medicare.lab.dto.LabBookingRequest;
import com.medicare.lab.dto.LabBookingView;
import com.medicare.lab.dto.LabReport;
import com.medicare.lab.dto.LabStatusRequest;
import com.medicare.lab.entity.LabStatus;
import com.medicare.lab.entity.LabTest;
import com.medicare.lab.service.LabService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class LabController {

    private final LabService labService;

    @GetMapping("/lab-tests")
    public List<LabTest> tests(@RequestParam(required = false) String q) {
        return labService.tests(q);
    }

    @PostMapping("/lab-bookings")
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasAnyRole('PATIENT','DOCTOR','ADMIN')")
    public LabBookingView book(@AuthenticationPrincipal AuthUser me, @Valid @RequestBody LabBookingRequest req) {
        return labService.book(me, req);
    }

    @GetMapping("/lab-bookings")
    @PreAuthorize("hasAnyRole('PATIENT','DOCTOR','ADMIN')")
    public PageResponse<LabBookingView> list(@AuthenticationPrincipal AuthUser me,
                                             @RequestParam(required = false) LabStatus status,
                                             @RequestParam(defaultValue = "0") int page) {
        return labService.list(me, status, page);
    }

    @GetMapping("/lab-bookings/{id}")
    @PreAuthorize("hasAnyRole('PATIENT','DOCTOR','ADMIN')")
    public LabBookingView get(@AuthenticationPrincipal AuthUser me, @PathVariable Long id) {
        return labService.get(me, id);
    }

    @PatchMapping("/lab-bookings/{id}/status")
    @PreAuthorize("hasRole('ADMIN')")
    public LabBookingView updateStatus(@PathVariable Long id, @Valid @RequestBody LabStatusRequest req) {
        return labService.updateStatus(id, req);
    }

    @GetMapping("/lab-bookings/{id}/report")
    @PreAuthorize("hasAnyRole('PATIENT','DOCTOR','ADMIN')")
    public LabReport report(@AuthenticationPrincipal AuthUser me, @PathVariable Long id) {
        return labService.report(me, id);
    }
}