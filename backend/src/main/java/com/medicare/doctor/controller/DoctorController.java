package com.medicare.doctor.controller;

import com.medicare.auth.security.AuthUser;
import com.medicare.common.PageResponse;
import com.medicare.doctor.dto.*;
import com.medicare.doctor.service.DoctorService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
@PreAuthorize("hasAnyRole('PATIENT','ADMIN')")
public class DoctorController {

    private final DoctorService doctorService;

    @GetMapping("/doctors")
    public PageResponse<DoctorCard> search(@RequestParam(required = false) String q,
                                           @RequestParam(required = false) String spec,
                                           @RequestParam(required = false) BigDecimal minFee,
                                           @RequestParam(required = false) BigDecimal maxFee,
                                           @RequestParam(required = false) BigDecimal minRating,
                                           @RequestParam(required = false) Integer minExp,
                                           @RequestParam(required = false) String available,
                                           @RequestParam(required = false) String sort,
                                           @RequestParam(defaultValue = "0") int page) {
        return doctorService.search(new DoctorSearch(q, spec, minFee, maxFee, minRating, minExp, available, sort, page));
    }

    @GetMapping("/doctors/{id}")
    public DoctorProfile profile(@PathVariable Long id) {
        return doctorService.profile(id);
    }

    @GetMapping("/doctors/{id}/reviews")
    public PageResponse<ReviewView> reviews(@PathVariable Long id, @RequestParam(defaultValue = "0") int page) {
        return doctorService.reviews(id, page);
    }

    @PostMapping("/doctors/{id}/reviews")
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasRole('PATIENT')")
    public ReviewView addReview(@AuthenticationPrincipal AuthUser me, @PathVariable Long id,
                                @Valid @RequestBody ReviewRequest req) {
        return doctorService.addReview(me, id, req);
    }

    @GetMapping("/doctors/{id}/slots")
    public DaySlots slots(@PathVariable Long id,
                          @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        return doctorService.slots(id, date);
    }

    @GetMapping("/specializations")
    public List<String> specializations() {
        return doctorService.specializations();
    }
}