package com.medicare.appointment.dto;

import java.time.LocalDate;
import java.time.LocalTime;

public record BookedSlot(Long doctorId, LocalDate date, LocalTime time) {
}