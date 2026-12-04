package com.medicare.prescription.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.util.List;

public record PrescriptionRequest(
        @Size(max = 2000) String notes,
        @NotEmpty @Size(max = 30) List<@Valid Item> items
) {
    public record Item(
            @NotNull Long medicineId,
            @NotBlank @Size(max = 50) String dose,
            @NotBlank @Size(max = 50) String frequency,
            @NotBlank @Size(max = 50) String duration,
            @NotNull @Min(1) @Max(100) Integer quantity
    ) {
    }
}