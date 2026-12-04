package com.medicare.dashboard.dto;

import java.time.LocalDate;

public record DayCount(LocalDate date, long count) {
}