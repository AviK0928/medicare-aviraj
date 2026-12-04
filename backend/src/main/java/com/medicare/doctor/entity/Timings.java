package com.medicare.doctor.entity;

import java.util.List;

public record Timings(List<String> days, String start, String end, Integer slotMinutes) {
}
