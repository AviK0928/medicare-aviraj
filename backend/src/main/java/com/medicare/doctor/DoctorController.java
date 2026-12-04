package com.medicare.doctor;

import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
@PreAuthorize("hasAnyRole('PATIENT','ADMIN')")
public class DoctorController {

    private final DoctorService doctorService;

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