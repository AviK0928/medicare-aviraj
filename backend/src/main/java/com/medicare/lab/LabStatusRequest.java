package com.medicare.lab;

import jakarta.validation.constraints.NotNull;

public record LabStatusRequest(@NotNull LabStatus status) {
}