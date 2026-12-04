package com.medicare.auth;

import com.medicare.user.Role;

public record AuthUser(Long id, String email, Role role) {
}