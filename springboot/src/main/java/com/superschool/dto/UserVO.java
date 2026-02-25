package com.superschool.dto;

import com.superschool.entity.User;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
public class UserVO {

    private Long id;
    private String name;
    private Integer age;
    private LocalDate birthDate;
    private String phone;
    private String email;
    private String avatar;
    private String signature;
    private String role;
    private LocalDateTime createTime;
    private String token;

    public static UserVO from(User user, String token) {
        UserVO vo = new UserVO();
        vo.setId(user.getId());
        vo.setName(user.getName());
        vo.setAge(user.getAge());
        vo.setBirthDate(user.getBirthDate());
        vo.setPhone(user.getPhone());
        vo.setEmail(user.getEmail());
        vo.setAvatar(user.getAvatar());
        vo.setSignature(user.getSignature() != null ? user.getSignature() : "");
        vo.setRole(user.getRole().name());
        vo.setCreateTime(user.getCreateTime());
        vo.setToken(token);
        return vo;
    }
}
