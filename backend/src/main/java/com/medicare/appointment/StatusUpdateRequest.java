package com.medicare.appointment;

import jakarta.validation.constraints.NotNull;

public record StatusUpdateRequest(@NotNull AppointmentStatus status) {
}