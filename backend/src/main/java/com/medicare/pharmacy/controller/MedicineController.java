package com.medicare.pharmacy.controller;

import com.medicare.common.PageResponse;
import com.medicare.pharmacy.dto.MedicineRequest;
import com.medicare.pharmacy.dto.MedicineView;
import com.medicare.pharmacy.service.MedicineService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/medicines")
@RequiredArgsConstructor
public class MedicineController {

    private final MedicineService medicineService;

    @GetMapping
    public PageResponse<MedicineView> list(@RequestParam(required = false) String q,
                                           @RequestParam(required = false) String category,
                                           @RequestParam(defaultValue = "false") boolean lowStock,
                                           @RequestParam(defaultValue = "0") int page) {
        return medicineService.list(q, category, lowStock, page);
    }

    @GetMapping("/categories")
    public List<String> categories() {
        return medicineService.categories();
    }

    @GetMapping("/{id}")
    public MedicineView get(@PathVariable Long id) {
        return medicineService.get(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasAnyRole('PHARMACIST','ADMIN')")
    public MedicineView create(@Valid @RequestBody MedicineRequest req) {
        return medicineService.create(req);
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('PHARMACIST','ADMIN')")
    public MedicineView update(@PathVariable Long id, @Valid @RequestBody MedicineRequest req) {
        return medicineService.update(id, req);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @PreAuthorize("hasAnyRole('PHARMACIST','ADMIN')")
    public void delete(@PathVariable Long id) {
        medicineService.delete(id);
    }
}