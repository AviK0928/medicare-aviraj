package com.medicare.doctor;

import com.fasterxml.jackson.annotation.JsonFormat;

import java.time.LocalTime;

public record SlotView(@JsonFormat(pattern = "HH:mm") LocalTime time, boolean available) {
}