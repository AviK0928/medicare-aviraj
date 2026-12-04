package com.medicare.appointment;

import com.medicare.auth.AuthUser;
import com.medicare.common.PageResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/appointments")
@RequiredArgsConstructor
public class AppointmentController {

    private final AppointmentService appointmentService;

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasAnyRole('PATIENT','ADMIN')")
    public AppointmentView book(@AuthenticationPrincipal AuthUser me, @Valid @RequestBody BookRequest req) {
        return appointmentService.book(me, req);
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('PATIENT','DOCTOR','ADMIN')")
    public PageResponse<AppointmentView> list(@AuthenticationPrincipal AuthUser me,
                                              @RequestParam(required = false) String scope,
                                              @RequestParam(required = false) AppointmentStatus status,
                                              @RequestParam(required = false) String q,
                                              @RequestParam(defaultValue = "0") int page) {
        return appointmentService.list(me, scope, status, q, page);
    }
}