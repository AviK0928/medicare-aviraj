package com.medicare.admin.controller;

import com.medicare.admin.dto.ActiveRequest;
import com.medicare.admin.dto.AdminCreateUserRequest;
import com.medicare.admin.dto.AdminUpdateUserRequest;
import com.medicare.admin.dto.AdminUserView;
import com.medicare.admin.service.AdminUserService;
import com.medicare.auth.security.AuthUser;
import com.medicare.common.PageResponse;
import com.medicare.user.entity.Role;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin/users")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class AdminUserController {

    private final AdminUserService adminUserService;

    @GetMapping
    public PageResponse<AdminUserView> list(@RequestParam(required = false) Role role,
                                            @RequestParam(required = false) String q,
                                            @RequestParam(required = false) Boolean active,
                                            @RequestParam(defaultValue = "0") int page) {
        return adminUserService.list(role, q, active, page);
    }

    @GetMapping("/{id}")
    public AdminUserView get(@PathVariable Long id) {
        return adminUserService.get(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public AdminUserView create(@Valid @RequestBody AdminCreateUserRequest req) {
        return adminUserService.create(req);
    }

    @PutMapping("/{id}")
    public AdminUserView update(@PathVariable Long id, @Valid @RequestBody AdminUpdateUserRequest req) {
        return adminUserService.update(id, req);
    }

    @PatchMapping("/{id}/active")
    public AdminUserView setActive(@AuthenticationPrincipal AuthUser me, @PathVariable Long id,
                                   @Valid @RequestBody ActiveRequest req) {
        return adminUserService.setActive(me, id, req.active());
    }
}