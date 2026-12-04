package com.medicare.auth.dto;

import com.medicare.user.dto.UserResponse;

public record AuthResponse(String token, UserResponse user) {
}