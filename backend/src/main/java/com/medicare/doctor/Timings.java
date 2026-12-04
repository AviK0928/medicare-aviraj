package com.medicare.doctor;

import java.util.List;

public record Timings(List<String> days, String start, String end, Integer slotMinutes) {
}
