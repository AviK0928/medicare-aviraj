package com.medicare.lab.dto;
import com.medicare.lab.entity.LabStatus;

import jakarta.validation.constraints.NotNull;

public record LabStatusRequest(@NotNull LabStatus status) {
}