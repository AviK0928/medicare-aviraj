package com.medicare.auth.security;

import com.medicare.user.entity.Role;

public record AuthUser(Long id, String email, Role role) {
}