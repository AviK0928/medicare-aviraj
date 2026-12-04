package com.medicare.prescription.controller;

import com.medicare.auth.security.AuthUser;
import com.medicare.common.PageResponse;
import com.medicare.prescription.dto.PrescriptionDetail;
import com.medicare.prescription.dto.PrescriptionRequest;
import com.medicare.prescription.dto.PrescriptionSummary;
import com.medicare.prescription.service.PrescriptionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class PrescriptionController {

    private final PrescriptionService prescriptionService;

    @PostMapping("/appointments/{appointmentId}/prescription")
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    public PrescriptionDetail create(@AuthenticationPrincipal AuthUser me, @PathVariable Long appointmentId,
                                     @Valid @RequestBody PrescriptionRequest req) {
        return prescriptionService.create(me, appointmentId, req);
    }

    @GetMapping("/appointments/{appointmentId}/prescription")
    public PrescriptionDetail getByAppointment(@AuthenticationPrincipal AuthUser me,
                                               @PathVariable Long appointmentId) {
        return prescriptionService.getByAppointment(me, appointmentId);
    }

    @GetMapping("/prescriptions")
    public PageResponse<PrescriptionSummary> list(@AuthenticationPrincipal AuthUser me,
                                                  @RequestParam(required = false) String q,
                                                  @RequestParam(defaultValue = "0") int page) {
        return prescriptionService.list(me, q, page);
    }

    @GetMapping("/prescriptions/{id}")
    public PrescriptionDetail get(@AuthenticationPrincipal AuthUser me, @PathVariable Long id) {
        return prescriptionService.get(me, id);
    }

    @PutMapping("/prescriptions/{id}")
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    public PrescriptionDetail update(@AuthenticationPrincipal AuthUser me, @PathVariable Long id,
                                     @Valid @RequestBody PrescriptionRequest req) {
        return prescriptionService.update(me, id, req);
    }
}