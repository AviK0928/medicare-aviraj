package com.medicare.appointment.dto;
import com.medicare.appointment.entity.AppointmentStatus;

import jakarta.validation.constraints.NotNull;

public record StatusUpdateRequest(@NotNull AppointmentStatus status) {
}