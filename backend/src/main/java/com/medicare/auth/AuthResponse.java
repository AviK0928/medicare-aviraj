package com.medicare.auth;

import com.medicare.user.UserResponse;

public record AuthResponse(String token, UserResponse user) {
}