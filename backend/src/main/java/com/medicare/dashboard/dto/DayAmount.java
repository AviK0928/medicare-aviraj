package com.medicare.dashboard.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

public record DayAmount(LocalDate date, BigDecimal amount) {
}