package com.medicare.order.controller;

import com.medicare.auth.security.AuthUser;
import com.medicare.common.PageResponse;
import com.medicare.order.dto.OrderRequest;
import com.medicare.order.dto.OrderStatusRequest;
import com.medicare.order.dto.OrderView;
import com.medicare.order.entity.OrderStatus;
import com.medicare.order.service.OrderService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
@PreAuthorize("hasAnyRole('PATIENT','PHARMACIST','ADMIN')")
public class OrderController {

    private final OrderService orderService;

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasRole('PATIENT')")
    public OrderView place(@AuthenticationPrincipal AuthUser me, @Valid @RequestBody OrderRequest req) {
        return orderService.place(me, req);
    }

    @GetMapping
    public PageResponse<OrderView> list(@AuthenticationPrincipal AuthUser me,
                                        @RequestParam(required = false) OrderStatus status,
                                        @RequestParam(required = false) String q,
                                        @RequestParam(defaultValue = "0") int page) {
        return orderService.list(me, status, q, page);
    }

    @GetMapping("/{id}")
    public OrderView get(@AuthenticationPrincipal AuthUser me, @PathVariable Long id) {
        return orderService.get(me, id);
    }

    @PatchMapping("/{id}/status")
    public OrderView updateStatus(@AuthenticationPrincipal AuthUser me, @PathVariable Long id,
                                  @Valid @RequestBody OrderStatusRequest req) {
        return orderService.updateStatus(me, id, req);
    }
}