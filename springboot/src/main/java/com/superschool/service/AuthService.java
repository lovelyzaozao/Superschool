package com.superschool.service;

import com.superschool.dto.LoginRequest;
import com.superschool.dto.RegisterRequest;
import com.superschool.dto.UserVO;
import com.superschool.entity.User;
import com.superschool.repository.UserRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.Optional;
import java.util.UUID;

@Service
public class AuthService {

    private final UserRepository userRepository;

    public AuthService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public UserVO register(RegisterRequest request) {
        if (userRepository.existsByPhone(request.getPhone())) {
            throw new RuntimeException("手机号已被注册");
        }
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("邮箱已被注册");
        }

        User user = new User();
        user.setName(request.getName());
        user.setAge(request.getAge());
        user.setBirthDate(parseBirthDate(request.getBirthDate()));
        user.setPhone(request.getPhone());
        user.setEmail(request.getEmail());
        user.setPassword(request.getPassword());

        if ("ADMIN".equalsIgnoreCase(request.getRole())) {
            user.setRole(User.Role.ADMIN);
        } else {
            user.setRole(User.Role.USER);
        }

        user = userRepository.save(user);
        String token = UUID.randomUUID().toString();
        return UserVO.from(user, token);
    }

    public UserVO login(LoginRequest request) {
        String account = request.getAccount().trim();
        String password = request.getPassword();

        User user;
        if (account.contains("@")) {
            user = userRepository.findByEmail(account)
                    .orElseThrow(() -> new RuntimeException("邮箱或密码错误"));
        } else {
            user = userRepository.findByPhone(account)
                    .orElseThrow(() -> new RuntimeException("手机号或密码错误"));
        }

        if (!password.equals(user.getPassword())) {
            throw new RuntimeException("手机号/邮箱或密码错误");
        }

        String token = UUID.randomUUID().toString();
        return UserVO.from(user, token);
    }

    private LocalDate parseBirthDate(String birthDateStr) {
        if (birthDateStr == null || birthDateStr.isBlank()) {
            return null;
        }
        try {
            return LocalDate.parse(birthDateStr.trim(), DateTimeFormatter.ISO_LOCAL_DATE);
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    public Optional<User> findUserByPhoneOrEmail(String account) {
        if (account.contains("@")) {
            return userRepository.findByEmail(account);
        }
        return userRepository.findByPhone(account);
    }
}
