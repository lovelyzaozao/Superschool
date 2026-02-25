package com.superschool.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class LoginRequest {

    @NotBlank(message = "手机号或邮箱不能为空")
    private String account;

    @NotBlank(message = "密码不能为空")
    private String password;
}
