package com.medicare.order.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.util.List;

public record OrderRequest(
        @NotEmpty @Size(max = 30) List<@Valid Item> items,
        Long prescriptionId
) {
    public record Item(@NotNull Long medicineId, @NotNull @Min(1) @Max(100) Integer qty) {
    }
}