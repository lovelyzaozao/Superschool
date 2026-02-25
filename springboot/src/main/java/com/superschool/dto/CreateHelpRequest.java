package com.superschool.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class CreateHelpRequest {

    @NotBlank(message = "求助标题不能为空")
    @Size(max = 200)
    private String title;

    private String content;

    private String imageBase64;

    @NotNull(message = "创建人ID不能为空")
    private Long creatorId;
}
