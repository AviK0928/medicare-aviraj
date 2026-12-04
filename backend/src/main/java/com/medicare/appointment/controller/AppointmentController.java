package com.medicare.appointment.controller;

import com.medicare.appointment.dto.*;
import com.medicare.appointment.entity.AppointmentStatus;
import com.medicare.appointment.service.AppointmentService;
import com.medicare.auth.security.AuthUser;
import com.medicare.common.PageResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class AppointmentController {

    private final AppointmentService appointmentService;

    @PostMapping("/appointments")
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasAnyRole('PATIENT','ADMIN')")
    public AppointmentView book(@AuthenticationPrincipal AuthUser me, @Valid @RequestBody BookRequest req) {
        return appointmentService.book(me, req);
    }

    @GetMapping("/appointments")
    @PreAuthorize("hasAnyRole('PATIENT','DOCTOR','ADMIN')")
    public PageResponse<AppointmentView> list(@AuthenticationPrincipal AuthUser me,
                                              @RequestParam(required = false) String scope,
                                              @RequestParam(required = false) AppointmentStatus status,
                                              @RequestParam(required = false) String q,
                                              @RequestParam(defaultValue = "0") int page) {
        return appointmentService.list(me, scope, status, q, page);
    }

    @PatchMapping("/appointments/{id}/cancel")
    @PreAuthorize("hasAnyRole('PATIENT','ADMIN')")
    public AppointmentView cancel(@AuthenticationPrincipal AuthUser me, @PathVariable Long id) {
        return appointmentService.cancel(me, id);
    }

    @PatchMapping("/appointments/{id}/reschedule")
    @PreAuthorize("hasAnyRole('PATIENT','ADMIN')")
    public AppointmentView reschedule(@AuthenticationPrincipal AuthUser me, @PathVariable Long id,
                                      @Valid @RequestBody RescheduleRequest req) {
        return appointmentService.reschedule(me, id, req);
    }

    @PatchMapping("/appointments/{id}/status")
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    public AppointmentView updateStatus(@AuthenticationPrincipal AuthUser me, @PathVariable Long id,
                                        @Valid @RequestBody StatusUpdateRequest req) {
        return appointmentService.updateStatus(me, id, req);
    }

    @GetMapping("/doctor/queue")
    @PreAuthorize("hasRole('DOCTOR')")
    public List<QueueItem> queue(@AuthenticationPrincipal AuthUser me,
                                 @RequestParam(required = false)
                                 @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        return appointmentService.queue(me, date);
    }
}