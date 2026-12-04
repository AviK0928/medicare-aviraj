package com.medicare.lab.dto;

import jakarta.validation.constraints.NotNull;

import java.time.LocalDate;

public record LabBookingRequest(@NotNull Long labTestId, @NotNull LocalDate date, Long patientId) {
}