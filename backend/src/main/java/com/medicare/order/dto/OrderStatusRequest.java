package com.medicare.order.dto;
import com.medicare.order.entity.OrderStatus;

import jakarta.validation.constraints.NotNull;

public record OrderStatusRequest(@NotNull OrderStatus status) {
}