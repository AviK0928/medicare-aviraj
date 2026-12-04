package com.medicare.dashboard;

import java.time.LocalDate;

public record DayCount(LocalDate date, long count) {
}