package com.superschool.dto;

import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class UpdateProfileRequest {

    @Size(max = 50)
    private String name;

    private String avatar;

    @Size(max = 500)
    private String signature;
}
