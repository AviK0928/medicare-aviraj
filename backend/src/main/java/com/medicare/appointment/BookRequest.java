package com.medicare.appointment;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.time.LocalTime;

public record BookRequest(
        @NotNull Long doctorId,
        @NotNull LocalDate date,
        @NotNull LocalTime slotTime,
        @Size(max = 500) String reason,
        Long patientId
) {}