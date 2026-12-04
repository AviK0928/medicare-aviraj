package com.medicare.doctor.dto;

import java.time.LocalDate;
import java.util.List;

public record DaySlots(LocalDate date, boolean workingDay, List<SlotView> slots) {
}