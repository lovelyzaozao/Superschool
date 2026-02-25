package com.superschool.controller;

import com.superschool.dto.ApiResponse;
import com.superschool.dto.LoginRequest;
import com.superschool.dto.RegisterRequest;
import com.superschool.dto.UserVO;
import com.superschool.service.AuthService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    public ApiResponse<UserVO> register(@Valid @RequestBody RegisterRequest request) {
        try {
            UserVO user = authService.register(request);
            return ApiResponse.success("注册成功", user);
        } catch (RuntimeException e) {
            return ApiResponse.fail(400, e.getMessage());
        }
    }

    @PostMapping("/login")
    public ApiResponse<UserVO> login(@Valid @RequestBody LoginRequest request) {
        try {
            UserVO user = authService.login(request);
            return ApiResponse.success("登录成功", user);
        } catch (RuntimeException e) {
            return ApiResponse.fail(401, e.getMessage());
        }
    }
}
