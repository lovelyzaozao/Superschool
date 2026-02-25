package com.superschool.controller;

import com.superschool.dto.ApiResponse;
import com.superschool.dto.UpdateProfileRequest;
import com.superschool.dto.UserVO;
import com.superschool.entity.User;
import com.superschool.repository.UserRepository;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.Optional;

@RestController
@RequestMapping("/users")
public class UserController {

    private final UserRepository userRepository;

    public UserController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @GetMapping("/{id}")
    public ApiResponse<UserVO> getById(@PathVariable Long id) {
        Optional<User> opt = userRepository.findById(id);
        if (opt.isEmpty()) {
            return ApiResponse.fail(404, "用户不存在");
        }
        UserVO vo = UserVO.from(opt.get(), "");
        return ApiResponse.success(vo);
    }

    @PutMapping("/{id}")
    public ApiResponse<UserVO> updateProfile(
            @PathVariable Long id,
            @Valid @RequestBody UpdateProfileRequest request) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        if (request.getName() != null && !request.getName().isBlank()) {
            user.setName(request.getName().trim());
        }
        if (request.getAvatar() != null) {
            user.setAvatar(request.getAvatar());
        }
        if (request.getSignature() != null) {
            user.setSignature(request.getSignature().trim());
        }
        user = userRepository.save(user);
        UserVO vo = UserVO.from(user, "");
        return ApiResponse.success("保存成功", vo);
    }
}
